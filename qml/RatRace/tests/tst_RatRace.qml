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
