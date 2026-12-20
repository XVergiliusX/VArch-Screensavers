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

    function test_flight() {
        for (const w of [200, 320, 800, 1200, 1800]) {
            const s = Flight.create(247282, w)
            const count = s.disks.length
            verify(count >= 4 && count <= 42)
            const colors = {}
            let wraps = 0
            let gold = 0
            let vintage = 0
            for (let tick = 0; tick < 24000; ++tick) {
                for (const d of s.disks) {
                    const p = Flight.pose(d, tick, 1.6)
                    if (!(p.wing >= 0 && p.wing < 32 && p.size > 0 && p.color >= 0 && p.color <= 8))
                        fail("Invalid sprite")
                    if (p.x > 0 && p.x < w && p.y > 0 && p.y < 450) colors[p.color] = true
                    if (d.x > d.left + d.length - d.speed && tick > 0) {
                        ++wraps
                        if (!(p.x > w + 80 || p.y < -60)) fail("Visible restart")
                        if (d.color === 7) ++gold
                        if (d.color === 8) ++vintage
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
