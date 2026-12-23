import QtQuick
import QtTest
import ".."
import "../Race.js" as Race

TestCase {
    id: test
    name: "RatRace"
    when: windowShown
    width: 640
    height: 360
    visible: true

    RatRace { id: scene; anchors.fill: parent; playing: false; seed: 782524 }

    function test_roster() {
        const pool = Race.roster({mode:"pool",names:[" Änne ", "änne", "Käpt'n    Käse", "Turbo",
                                                      "Minna", "", "12345678901234567", "A,B"]})
        compare(pool.names, ["Änne", "Käpt'n Käse", "Turbo", "Minna"])
        compare(Race.roster({mode:"pool",names:["A","B"]}).mode, "mixed")
        for (let i=1; i<=50; ++i) {
            const seed = i*7919
            const race = Race.create(seed)
            const state = race.seed
            const normal = race.rats.map(r => r.name)
            compare(Race.lineup(seed,race,Race.roster({})),normal)
            compare(Race.lineup(seed,race,{mode:"random",names:pool.names}),normal)
            const own = Race.lineup(seed,race,pool)
            compare(Race.unique(own).length,3)
            verify(own.every(n => pool.names.includes(n)))
            const both = Race.lineup(seed,race,{mode:"mixed",names:pool.names})
            compare(Race.unique(both).length,3)
            verify(both.some(n => pool.names.includes(n)) && both.some(n => normal.includes(n)))
            const single = Race.lineup(seed,race,{mode:"mixed",names:[normal[0].toLowerCase()]})
            compare(Race.unique(single).length,3)
            verify(single.includes(normal[0].toLowerCase()))
            compare(race.seed,state)
        }
    }

    function test_confirm_name_then_lineup() {
        compare(scene.gameConfirm(),"")
        scene.gameMode = true
        scene.customNames = ["A","B","C"]
        function tap(button) {
            const pad = findChild(scene,button)
            verify(!!pad,button)
            const p = pad.mapToItem(scene,pad.width/2,pad.height/2)
            compare(scene.gameClick(p.x,p.y),"handled")
        }
        tap("name1")
        compare(scene.gameConfirm(),"handled")
        compare(scene.names,["A","B","C"])
        tap("keyD")
        compare(scene.gameConfirm(),"handled")
        compare(scene.names,["A","D","C"])
        compare(scene.gameConfirm(),"close")
        scene.gameMode = false
        compare(scene.names,["A","D","C"])
        scene.customNames = null
    }

    function test_skip_occupied_names() {
        const pool = ["Anna","Berta","Caro","Dora","Emma"]
        scene.saverSettings = {roster:{mode:"pool",names:pool}}
        scene.customNames = ["Anna","Berta","Caro"]
        scene.gameMode = true
        scene.gameAction("right",true)
        compare(scene.names, ["Dora","Berta","Caro"])
        scene.gameAction("left",true)
        compare(scene.names, ["Anna","Berta","Caro"])
        scene.gameAction("left",true)
        compare(scene.names, ["Emma","Berta","Caro"])
        scene.gameAction("back",true)
        scene.gameAction("right",true)
        compare(scene.names, ["Emma","Dora","Caro"])
        scene.gameAction("back",true)
        scene.gameAction("right",true)
        compare(scene.names, ["Emma","Dora","Anna"])
        scene.gameAction("left",true)
        compare(scene.names, ["Emma","Dora","Caro"])
        scene.gameMode = false
        scene.saverSettings = ({})
    }

    function test_generated_names_and_back() {
        scene.seed = 123456
        scene.gameMode = true
        const before = scene.names.slice()
        scene.gameAction("right",true)
        verify(scene.names[0] !== before[0])
        compare(scene.names.slice(1),before.slice(1))
        scene.gameAction("left",true)
        compare(scene.names,before)
        scene.gameMode = false
    }

    function test_change_names_and_pause() {
        const names = ["Anna","Berta","Caro"]
        compare(Race.rename(names,1,"Anna"),names)
        compare(Race.rename(names,1,"  aNNa "),names)
        compare(Race.rename(names,1,"BERTA"),["Anna","BERTA","Caro"])
        compare(Race.rename(names,1,"  "),names)
        scene.seed = 78302
        scene.saverSettings = {roster:{mode:"pool",names:names}}
        scene.playing = true
        tryVerify(() => scene.frame > 0)
        scene.togglePause()
        const frame = scene.frame
        const state = JSON.stringify(scene.race)
        const before = scene.names.slice()
        scene.gameAction("right",true)
        compare(scene.names,before)
        scene.gameMode = true
        scene.gameAction("right",true)
        compare(scene.names,before)
        scene.gameAction("left",true)
        compare(scene.names,before)
        scene.gameMode = false
        wait(200)
        compare(scene.frame,frame)
        compare(JSON.stringify(scene.race),state)
        scene.togglePause()
        tryVerify(() => scene.frame > frame)
        scene.playing = false
        scene.saverSettings = ({})
    }

    function test_races() {
        const actions = {}
        for (let seed = 1; seed <= 30; ++seed) {
            const race = Race.create(seed * 7919)
            compare(race.rats.length, 3)
            const names = []
            for (const rat of race.rats) {
                verify(/^[A-Z.]+ [A-Z]+$/.test(rat.name))
                verify(!names.includes(rat.name) && rat.name.length <= 11)
                names.push(rat.name)
            }
            let ticks = 0
            while (Race.step(race) && ++ticks < 30000) {
                if (ticks % 17 !== 0) continue
                for (const rat of race.rats) {
                    const p = Race.pose(rat, ticks)
                    actions[rat.action] = true
                    if (!(p.x >= 24 && p.x <= 776 && p.y >= 24 && p.y <= 426
                          && p.heading >= 0 && p.heading < 16 && p.sprite >= 0 && p.sprite < 8))
                        fail("Outside track or sprite sheet")
                }
            }
            verify(ticks < 30000)
            compare(race.finished, 3)
            compare(race.rats[race.leader].place, 1)
            compare(race.rats.map(r => r.place).sort().join(""), "123")
        }
        for (const status of ["READY", "RUN", "BACK", "SNIFF", "NAP", "1ST", "2ND", "3RD"])
            verify(actions[status] === true, status)
    }

    function test_lanes() {
        for (const rat of Race.create(23).rats) {
            let last
            for (let d = 0; d <= rat.lap; ++d) {
                rat.distance = d
                const p = Race.pose(rat, d)
                const dx = Math.max(0, Math.abs(p.x - 400) - 280)
                const dy = Math.max(0, Math.abs(p.y - 225) - 105)
                verify(Math.abs(Math.hypot(dx, dy) - rat.radius) < 1)
                if (last)
                    verify(Math.abs(p.x - last.x) <= 1 && Math.abs(p.y - last.y) <= 1)
                last = p
            }
        }
    }

    function test_leader() {
        scene.seed = 1983
        compare(scene.leader, -1)
        scene.race.countdown = 0
        const rats = scene.race.rats
        for (const rat of rats) rat.ticks = 10
        // The inside lane is shorter. Compare progress, then simulate a reversal.
        rats[0].distance = 1000
        rats[2].distance = 900
        scene.advance()
        compare(scene.leader, 2)
        rats[2].distance = 780
        scene.advance()
        compare(scene.leader, 0)
        rats[1].distance = rats[1].lap
        scene.advance()
        compare(scene.leader, 1)
        rats[0].distance = rats[0].lap + 10
        scene.advance()
        compare(scene.leader, 1)
    }

    function test_restart() {
        scene.seed = 111222
        const old = scene.seed
        for (const rat of scene.race.rats) {
            rat.distance = rat.lap - 1
            rat.speed = 2
            rat.ticks = 1
        }
        for (let i = 0; i < 111; ++i) scene.advance()
        verify(scene.seed !== old)
        compare(scene.race.finished, 0)
        compare(scene.frame, 0)
        compare(scene.leader, -1)
        compare(scene.race.rats[0].action, "READY")
    }

    function test_pause() {
        scene.playing = true
        tryVerify(() => scene.frame > 0)
        scene.visible = false
        const frame = scene.frame
        wait(220)
        compare(scene.frame, frame)
        scene.visible = true
        tryVerify(() => scene.frame > frame)
        scene.playing = false
        const paused = scene.frame
        wait(220)
        compare(scene.frame, paused)
    }
}
