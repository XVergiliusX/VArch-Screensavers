import QtQuick
import QtTest
import ".."
import "../Maze.js" as Grid

TestCase {
    name: "Maze"
    when: windowShown
    width: 640
    height: 360
    visible: true

    Maze { id: scene; anchors.fill: parent; playing: false; seed: 2 }

    function init() {
        scene.gameMode = false
        scene.playing = false
        scene.phase = 0
        scene.seed = 2
        scene.visible = true
    }

    function test_exit_and_walls() {
        const offsets = [1, 16, -1, -16]
        for (let i = 0; i < 250; ++i) {
            const map = Grid.generate(i * 7919)
            const start = Grid.playerAt(map.path, 0).cell
            const goal = map.exit >> 2, facing = map.exit % 4
            compare(map.doors[goal], 1 << ((facing + 2) % 4))
            verify(!map.path.some(p => p.x + 16 * p.y === goal))
            const queue = [start], seen = new Set(queue)
            for (let head = 0; head < queue.length; ++head) {
                const cell = queue[head]
                for (let d = 0; d < 4; ++d) {
                    const walker = {cell, d, held: [], pending: "forward"}
                    const result = Grid.step(map, walker)
                    if (!(map.doors[cell] & (1 << d))) {
                        if (walker.cell !== cell || result !== (cell * 4 + d === map.exit ? "exit" : ""))
                            fail("Wall collision at " + cell + " in maze " + i)
                        continue
                    }
                    const next = cell + offsets[d]
                    if (result !== "walk" || walker.cell !== next) fail("Blocked corridor")
                    walker.pending = "back"
                    if (Grid.step(map, walker) !== "walk" || walker.cell !== cell) fail("Cannot walk back")
                    if (!seen.has(next)) { seen.add(next); queue.push(next) }
                }
            }
            verify(seen.has(goal))
            const eye = Grid.pose({cell: goal, d: facing})
            verify(Grid.faces(map, eye, 1, true).some(w => w.picture === "exit"))
            verify(!Grid.faces(map, eye, 1, false).some(w => w.picture === "exit"))
        }
    }

    function tap(action) {
        scene.gameAction(action, true)
        scene.gameAction(action, false)
        tryVerify(() => !scene.motion, 1500)
    }

    function test_takeover() {
        scene.phase = 0.35
        scene.gameMode = true
        scene.playing = true
        tap("forward") // a tap during the alignment is queued
        compare(scene.eye.x, 4)
        compare(scene.eye.y, 2)
        tap("left")
        compare(scene.eye.sin, -1)
        tap("forward")
        compare(scene.eye.y, 2)
        tap("right")
        tap("back")
        compare(scene.eye.x, 3)
        compare(scene.phase, 0.35)
        scene.gameMode = false
        tryVerify(() => scene.phase > 0.35, 1000)
        verify(!scene.player)
        verify(!scene.motion)
    }

    function test_hold_release_pause() {
        scene.gameMode = true
        scene.playing = true
        scene.gameAction("forward", true)
        tryVerify(() => scene.eye.x > 4.2, 2000)
        scene.playing = false
        const x = scene.eye.x
        wait(100)
        compare(scene.eye.x, x)
        compare(scene.player.held.length, 0)
        scene.playing = true
        tryVerify(() => !scene.motion, 1000)
        const stopped = scene.eye.x
        wait(100)
        compare(scene.eye.x, stopped)
        scene.gameAction("left", true)
        scene.visible = false
        compare(scene.player.held.length, 0)
        scene.gameMode = false
        verify(!scene.motion)
    }

    function test_new_maze() {
        const old = scene.seed
        scene.gameMode = true
        scene.playing = true
        tryVerify(() => !scene.motion, 1000)
        scene.player.cell = scene.world.exit >> 2
        scene.player.d = scene.world.exit % 4
        scene.manualEye = Grid.pose(scene.player)
        tap("forward")
        verify(scene.seed !== old)
        verify(scene.gameMode)
        compare(scene.phase, 0)
        compare(scene.eye.x, 3)
        compare(scene.eye.y, 2)
        compare(scene.player.held.length, 0)
    }

    function test_tours() {
        const first = Grid.generate(2)
        const entry = Grid.faces(first, Grid.camera(first.path, 0), 1)
        for (let seed = 0; seed < 100; ++seed) {
            const map = Grid.generate(7919 * seed)
            const n = map.path.length
            compare(Grid.faces(map, Grid.camera(map.path, n), 1), entry)
            for (let i = 0; i < n; ++i) {
                const p = map.path[i], next = map.path[(i + 1) % n]
                compare(Math.abs(p.x - next.x) + Math.abs(p.y - next.y), 1)
                verify((map.doors[p.x + 16 * p.y] & (1 << p.d)) !== 0)
                for (const t of [0, 0.25, 0.5, 0.75]) {
                    const camera = Grid.camera(map.path, i + t)
                    verify(Grid.faces(map, camera, 1).length > 0)
                    verify(Grid.floorStrips(camera).length > 0)
                }
            }
        }
    }

    function test_playback() {
        const oldSeed = scene.seed
        scene.phase = scene.world.path.length - 0.01
        scene.playing = true
        tryVerify(() => scene.seed !== oldSeed, 1500)
        scene.playing = false
        const paused = scene.phase
        wait(100)
        compare(scene.phase, paused)
        scene.visible = false
        scene.playing = true
        wait(100)
        compare(scene.phase, paused)
        scene.playing = false
        scene.visible = true
    }
}
