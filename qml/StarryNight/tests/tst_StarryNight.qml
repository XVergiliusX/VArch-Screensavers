import QtQuick
import QtTest
import ".."
import "../Night.js" as Night

TestCase {
    id: test
    name: "StarryNight"
    when: windowShown
    width: 800
    height: 450
    visible: true

    StarryNight { id: scene; anchors.fill: parent; playing: false; seed: 782524 }
    readonly property var sky: scene.children[0]

    function test_lightBudget() {
        for (const w of [200, 450, 800, 1200]) {
            for (let seed=1; seed<=10; ++seed) {
                const state = Night.create(seed*97871, w)
                verify(state.lights.length > w*3 && state.lights.length < w*14)
                verify(state.beacons.length <= 7)
                for (const p of state.lights) {
                    if (!(p.x>=0 && p.x<w && p.y>=0 && p.y<450 && p.color))
                        fail("Invalid light")
                }
                const m = Night.meteor(state)
                verify(m.x + m.dx > 0 && m.x + m.dx < 1)
                verify(m.y + m.dy < 0.5)
            }
        }
    }

    function test_buildUp() {
        const s = Night.create(1551, 800)
        const count = s.lights.length
        let calls = 0
        const ctx = { fillStyle: "", fillRect: function() { ++calls } }
        Night.draw(ctx, s, 0)
        verify(s.drawn > 0 && s.drawn < count*0.01)
        Night.draw(ctx, s, 750)
        verify(s.drawn > count/2 && s.drawn < count*0.52)
        Night.draw(ctx, s, 1500)
        compare(s.drawn, count)
        calls = 0
        Night.draw(ctx, s, 1650)
        verify(calls > 0 && calls <= 26)
        compare(s.lights.length, count)
    }

    function test_flightAndNewCity() {
        scene.seed = 1234
        tryVerify(() => sky.night !== null)
        verify(scene.nextMeteor >= 24*25 && scene.nextMeteor <= 42*25)
        scene.frame = scene.nextMeteor - 5
        scene.advance()
        verify(!!scene.flight)
        for (let i=0; i<25; ++i) scene.advance()
        compare(scene.flight, null)
        verify(scene.nextMeteor-scene.frame >= 45*25 && scene.nextMeteor-scene.frame <= 100*25)
        scene.frame = scene.cycle - 5
        scene.advance()
        compare(scene.frame, 0)
        verify(scene.seed !== 1234)
        tryVerify(() => sky.night !== null && sky.night.drawn < 100)
    }

    function test_pause() {
        scene.playing = true
        tryVerify(() => scene.frame > 0)
        scene.playing = false
        const paused = scene.frame
        wait(310)
        compare(scene.frame, paused)
        scene.visible = false
        scene.playing = true
        wait(310)
        compare(scene.frame, paused)
        scene.visible = true
        tryVerify(() => scene.frame > paused)
        scene.playing = false
    }

    function test_resolution() {
        width = 3840
        height = 2160
        compare(sky.width, 800)
        compare(sky.height, 450)
        width = 7680
        compare(sky.width, 1200)
        width = 800
        height = 450
    }
}
