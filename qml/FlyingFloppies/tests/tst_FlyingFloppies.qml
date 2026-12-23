import QtQuick
import QtTest
import ".."
import "../Flight.js" as Flight

TestCase {
    id: test
    name: "FlyingFloppies"
    when: windowShown
    width: 800
    height: 450
    visible: true

    FlyingFloppies { id: scene; anchors.fill: parent; playing: false; seed: 782524 }

    function init() {
        scene.playing = false
        scene.gameMode = false
        scene.pendingDefaults = undefined
        scene.saverSettings = ({})
        scene.seed = 782524
    }

    function test_flight() {
        for (const w of [200, 320, 800, 1200, 1800]) {
            const s = Flight.create(247282, w)
            const count = s.disks.length
            verify(count >= 4 && count <= 42)
            const colors = {}
            const previous = s.disks.map(d => d.x)
            let wraps = 0
            let gold = 0
            let vintage = 0
            for (let tick = 0; tick < 24000; ++tick) {
                for (let i = 0; i < count; ++i) {
                    const d = s.disks[i]
                    const p = Flight.pose(d, tick, 1.6)
                    if (!(p.wing >= 0 && p.wing < 32 && p.size > 0 && p.color >= 0 && p.color <= 8))
                        fail("Invalid sprite")
                    if (p.x > 0 && p.x < w && p.y > 0 && p.y < 450) colors[p.color] = true
                    if (d.x > previous[i]) {
                        ++wraps
                        if (!(p.x > w + 80 || p.y < -60)) fail("Visible restart")
                        if (d.color === 7) ++gold
                        if (d.color === 8) ++vintage
                    }
                    previous[i] = d.x
                    if (d.ahead >= 0) {
                        const gap = (d.x - s.disks[d.ahead].x + d.length) % d.length
                        if (gap < 164.99) fail("Disks caught up on the same lane")
                    }
                }
                Flight.step(s)
            }
            compare(s.disks.length, count)
            compare(Object.keys(colors).length, 9)
            verify(wraps > 100 && gold > 0 && vintage > 0)
            verify(gold < 14 && vintage < 6)
        }
    }

    function test_liveControls() {
        function tap(action) {
            scene.gameAction(action, true)
            scene.gameAction(action, false)
        }
        scene.playing = true
        const first = scene.fleet.disks[0]
        tap("right")
        compare(scene.config.flightSpeed, 100)
        scene.gameMode = true
        tap("right")
        tap("back")
        tap("left")
        tap("back")
        tap("right")
        compare(scene.config, {flightSpeed: 105, variation: 30, flybyRate: 110})
        scene.pendingDefaults = JSON.stringify(scene.defaultValues)
        scene.gameMode = false
        compare(scene.config.variation, 30)
        scene.gameMode = true
        tap("restore")
        compare(scene.config, Flight.defaults)
        compare(JSON.parse(scene.pendingDefaults).flybyRate, 110)
        verify(scene.fleet.disks[0] === first)
    }

    function test_tempo() {
        const s = Flight.create(42, 800)
        const d = s.disks[0]
        for (const percent of [10,100,300]) {
            const start = d.x
            Flight.step(s, Flight.options({flightSpeed: percent, variation: 0}), 0.5)
            fuzzyCompare(start - d.x, d.speed * percent / 200, 0.00001)
        }
        verify(s.disks.some(p => p.drift > 0) && s.disks.some(p => p.drift < 0))
        d.x = d.left + 0.01
        const drift = d.drift
        Flight.step(s)
        verify(d.drift !== drift)
        compare(Flight.options({flightSpeed: 0, variation: 200, flybyRate: -1}), Flight.defaults)
    }

    function test_fastFlybys() {
        const s = Flight.create(72, 800)
        const d = s.dash
        const off = Flight.options({flybyRate: 0})
        s.dashIn = 1
        for (let i=0; i<2000; ++i) Flight.step(s, off)
        verify(!d.active)
        Flight.step(s)
        verify(d.active)
        const start = Flight.pose(d, 1, 1)
        verify(start.x > 880 || start.y < -60)
        let visible = false, ticks = 0
        while (d.active && ++ticks < 80) {
            Flight.step(s, off)
            const p = Flight.pose(d, ticks, 1)
            if (p.x > 0 && p.x < 800 && p.y > 0 && p.y < 450) visible = true
        }
        verify(visible && ticks >= 39 && ticks <= 61)
        verify(s.dashIn >= 416 && s.dashIn <= 1084)
        s.dashIn = 10
        const frequent = Flight.options({flybyRate:500})
        Flight.step(s, frequent)
        verify(!d.active)
        Flight.step(s, frequent)
        verify(d.active && d === s.dash)
    }

    function test_advance() {
        scene.seed = 111
        const first = scene.fleet.disks[0]
        const x = first.x
        const phase = first.phase
        scene.advance()
        verify(first.x < x && first.phase !== phase)
        compare(scene.frame, 1)
        scene.seed = 112
        compare(scene.frame, 0)
    }

    function test_pause() {
        scene.playing = true
        tryVerify(() => scene.frame > 0)
        scene.playing = false
        const frame = scene.frame
        wait(155)
        compare(scene.frame, frame)
        scene.visible = false
        scene.playing = true
        wait(155)
        compare(scene.frame, frame)
        scene.visible = true
        tryVerify(() => scene.frame > frame)
        scene.playing = false
    }

    function test_aspectRatios() {
        for (const w of [1800, 300, 1120, 0, 800]) {
            width = w
            wait(25)
            const n = scene.fleet.disks.length
            verify(n >= 4 && n <= 42)
            scene.advance()
        }
    }
}
