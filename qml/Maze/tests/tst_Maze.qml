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
