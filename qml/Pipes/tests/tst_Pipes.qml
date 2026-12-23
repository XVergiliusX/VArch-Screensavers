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

    function init() {
        scene.playing = false
        scene.gameMode = false
        scene.pendingDefaults = undefined
        scene.saverSettings = ({})
        scene.restart()
    }

    function test_liveControls() {
        function tap(action) {
            scene.gameAction(action, true)
            scene.gameAction(action, false)
        }
        const start = {pipeCount: 3, growthSpeed: 150}
        scene.saverSettings = start
        scene.playing = true
        tap("right")
        compare(scene.pipeCount, 3)
        scene.gameMode = true
        tap("right")
        compare(scene.pipeCount, 4)
        tap("back")
        tap("left")
        compare(scene.config.growthSpeed, 145)
        fuzzyCompare(scene.speed, 5.2 * 1.45, 0.0001)
        tap("back")
        tap("right")
        compare(scene.config.fillLevel, 46)
        tap("back")
        tap("right")
        compare(scene.config.pipeLength, 108)
        tap("back")
        tap("left")
        compare(scene.config.bends, 39)
        tap("back")
        tap("left")
        compare(scene.config.ballJoints, 22)
        scene.pendingDefaults = JSON.stringify(scene.defaultValues)
        scene.gameMode = false
        tap("right")
        compare(scene.config.ballJoints, 22)
        scene.gameMode = true
        tap("restore")
        compare(scene.config, Grid.options(start))
        compare(JSON.parse(scene.pendingDefaults).pipeCount, 4)
        compare(start, {pipeCount: 3, growthSpeed: 150})
    }

    function test_ranges() {
        compare(Grid.options({pipeCount: 0, growthSpeed: 108, fillLevel: "10",
                              pipeLength: -3, bends: 101, ballJoints: null}), Grid.defaults)
        for (const f of Grid.fields) {
            compare(Grid.options({[f.key]: f.min})[f.key], f.min)
            compare(Grid.options({[f.key]: f.max})[f.key], f.max)
        }
        scene.saverSettings = {pipeCount: 6, growthSpeed: 300}
        compare(scene.pipeCount, 6)
        fuzzyCompare(scene.speed, 15.6, 0.0001)
    }

    function test_fixedTransition() {
        compare(Grid.fields.length, 6)
        for (const percent of [5, 100, 300, 600]) {
            scene.saverSettings = {growthSpeed: percent, overallSpeed: 200}
            verify(!("overallSpeed" in scene.defaultValues))
            fuzzyCompare(scene.speed, 5.2 * percent / 100, 0.000001)
            const before = canvas.generation
            canvas.hold = canvas.pauseSeconds + canvas.fadeSeconds
            canvas.tick(0.5)
            fuzzyCompare(canvas.opacity, 1, 0.000001)
            canvas.tick(0.21)
            fuzzyCompare(canvas.opacity, 0.5, 0.000001)
            compare(canvas.generation, before)
            canvas.tick(0.211)
            compare(canvas.generation, before + 1)
        }
    }

    function test_lengthAndBends() {
        function sample(length, bends, balls) {
            const cfg = Grid.options({pipeLength: length, bends: bends, ballJoints: balls})
            const s = Grid.create(800, 450, 7919, 1, "mixed")
            let longest = 0, ends = 0, turns = 0
            function draw(a, b, radius, color, bend) {
                if (radius === 0.325) {
                    ++ends
                    longest = Math.max(longest, s.tips[0].steps - 1)
                }
                if (radius > 0.35 || bend) ++turns
            }
            Grid.advance(s, 350, draw, cfg)
            return {longest, ends, turns}
        }
        const short = sample(3, 40, 100)
        const long = sample(300, 40, 100)
        verify(short.longest <= 3 && long.longest > 3 && long.longest <= 300)
        verify(short.ends > long.ends)
        verify(sample(107, 100, 100).turns > sample(107, 0, 100).turns)
        const cfg = Grid.options({bends: 100, ballJoints: 0})
        const s = Grid.create(800, 450, 124, 1, "mixed")
        let balls = 0, curves = 0
        function track(a, b, r, color, bend) {
            if (r > 0.35) ++balls
            if (bend) ++curves
        }
        Grid.advance(s, 25, track, cfg)
        verify(curves > 0 && balls === 0)
        const before = curves
        cfg.ballJoints = 100
        Grid.advance(s, 1, track, cfg) // Finish any bend already in progress.
        const settled = curves
        Grid.advance(s, 24, track, cfg)
        verify(settled >= before && curves === settled && balls > 0)
    }

    function test_fillLevel() {
        const ctx = {
            createImageData: (w,h) => ({data: new Uint8Array(w*h*4)}),
            putImageData: function() {}
        }
        const cfg = Grid.options({fillLevel: 2})
        Renderer.setup(ctx, 240, 150, 782524, 2, "mixed")
        let frames = 0
        while (Renderer.grow(ctx, 0.5, cfg) && ++frames < 100) {}
        verify(frames > 0 && frames < 100)
        const pixels = 240 * 150
        verify(Renderer.buffer.covered >= pixels*0.02 && Renderer.buffer.covered < pixels*0.04)
        cfg.fillLevel = 45
        verify(Renderer.grow(ctx, 0.5, cfg))
        while (Renderer.grow(ctx, 0.5, cfg) && ++frames < 1200) {}
        verify(frames < 1200)
        verify(Renderer.buffer.covered >= pixels*0.45 && Renderer.buffer.covered < pixels*0.47)
    }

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
            const bound = s.taken.length * 2 + 1
            while (Grid.advance(s, 0.5, draw) && ++frames < bound) {}
            verify(valid)
            verify(frames > 0 && frames < bound)
            compare(s.search, s.taken.length)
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
                     image: {data: new Uint8Array(Renderer.tileSize * Renderer.tileSize * 4)},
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
        scene.saverSettings = {pipeCount: 6}
        verify(canvas.width * canvas.height < 181000)
        scene.saverSettings = ({})
        width = 2160
        height = 3840
        compare(canvas.width, 450)
        compare(canvas.height, 800)
        width = 320
        height = 180
    }
}
