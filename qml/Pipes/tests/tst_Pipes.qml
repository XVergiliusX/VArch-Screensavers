import QtQuick
import QtTest
import ".."
import "../Network.js" as Grid
import "../Surface.js" as Renderer

TestCase {
    id: test
    name: "Pipes"
    when: windowShown
    width: 320
    height: 180
    visible: true

    Pipes { id: scene; anchors.fill: parent; playing: false; seed: 782524 }
    readonly property var canvas: scene.children[0]
    SignalSpy { id: paints; target: test.canvas; signalName: "painted" }

    function test_networks() {
        for (let i = 0; i < 24; ++i) {
            const size = [[800,450], [450,800], [240,180], [600,600]][i % 4]
            const count = 1 + i % 6
            const joints = ["balls", "elbows", "mixed"][Math.floor(i / 6) % 3]
            const s = Grid.create(size[0], size[1], i * 7919, count, joints)
            compare(s.tips.length, count)
            let arcs = 0, balls = 0, valid = true
            function draw(a, b, r, color, bend) {
                if (bend) ++arcs
                if (r > 0.35) ++balls
                if (!color || !(r > 0 && a[2] > 0 && b[2] > 0)
                    || !Number.isFinite(a[0]+a[1]+a[2]+b[0]+b[1]+b[2])) valid = false
            }
            let frames = 0
            while (Grid.advance(s, 0.5, draw) && ++frames < 1300) {}
            verify(valid)
            verify(frames > 0 && frames < 1300)
            verify(s.travel >= s.limit)
            if (joints === "balls") compare(arcs, 0)
            else verify(arcs > 0)
            if (joints === "elbows") compare(balls, 0)
            else verify(balls > 0)
            let cells = 0
            for (const n of s.taken) cells += n
            compare(s.used, cells)
        }
    }

    function test_depth() {
        const buf = {scene: {width: 65, height: 65, focal: 64, distance: 10},
                     image: {data: new Uint8Array(64 * 64 * 4)},
                     depth: [], changed: [], covered: 0}
        const ctx = {putImageData: function() {}}
        Renderer.stroke(ctx, buf, [-2,0,9], [2,0,9], 0.3, [255,0,0])
        const near = buf.depth[32][32]
        verify(near > 0)
        Renderer.stroke(ctx, buf, [0,-2,12], [0,2,12], 0.3, [0,0,255])
        compare(buf.depth[32][32], near)
        Renderer.stroke(ctx, buf, [0,-2,8], [0,2,8], 0.3, [0,255,0])
        verify(buf.depth[32][32] < near)
        compare(buf.changed.length, 0)
    }

    function test_pause_and_restart() {
        scene.playing = true
        paints.clear()
        tryVerify(() => paints.count >= 2)
        scene.playing = false
        wait(100)
        paints.clear()
        wait(160)
        compare(paints.count, 0)
        scene.visible = false
        scene.playing = true
        wait(100)
        paints.clear()
        wait(160)
        compare(paints.count, 0)
        scene.visible = true
        const round = canvas.generation
        canvas.hold = 0.01
        tryVerify(() => canvas.generation > round)
        scene.playing = false
    }

    function test_resolution() {
        width = 3840
        height = 2160
        compare(canvas.width, 800)
        compare(canvas.height, 450)
        width = 2160
        height = 3840
        compare(canvas.width, 450)
        compare(canvas.height, 800)
        width = 320
        height = 180
    }
}
