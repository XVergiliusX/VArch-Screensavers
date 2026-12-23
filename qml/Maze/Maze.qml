pragma ComponentBehavior: Bound
import QtQuick
import "Maze.js" as Maze

Item {
    id: scene
    implicitWidth: 960
    implicitHeight: 540
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    property real speed: 1.05
    property real phase: 0
    readonly property var world: Maze.generate(seed)
    readonly property real focal: Math.max(width * 0.51, height * 0.72)
    readonly property var eye: gameMode && manualEye ? manualEye : Maze.camera(world.path, phase)
    readonly property var walls: Maze.faces(world, eye, width / (2 * Math.max(1, focal)), gameMode)

    // The host keeps keyboard focus. Only four abstract directions reach the scene.
    property bool gameMode: false
    property var player: null
    property var manualEye: null
    property var motion: null
    readonly property bool active: playing && visible && width > 0 && height > 0
    onActiveChanged: if (!active) clearControls()
    onGameModeChanged: {
        motion = null
        if (gameMode) {
            player = Maze.playerAt(world.path, phase)
            manualEye = Maze.camera(world.path, phase)
            moveToPlayer(0.18)
            hint.show("Find the hidden door    ·    WASD / Arrows    ·    F1  Autopilot")
        } else {
            player = null
            manualEye = null
            hint.show("Autopilot")
            fade.restart()
        }
    }

    function clearControls() {
        if (!player) return
        player.held.length = 0
        player.pending = ""
    }

    function gameAction(action: string, down: bool) {
        if (!gameMode || !player || !active) return
        Maze.command(player, action, down)
        if (!motion) nextStep()
    }

    function moveToPlayer(seconds: real) {
        motion = {from: manualEye, to: Maze.pose(player), duration: seconds, elapsed: 0}
    }

    function nextStep() {
        const action = Maze.step(world, player)
        if (action === "exit") {
            phase = 0
            seed = (seed + 7919) & 0x7fffffff
            player = Maze.playerAt(world.path, 0)
            manualEye = Maze.pose(player)
            fade.restart()
            hint.show("Secret exit found    ·    New maze")
        } else if (action) {
            moveToPlayer(action === "turn" ? 0.24 : 0.32)
        }
    }

    FrameAnimation {
        running: scene.active && (!scene.gameMode || !!scene.motion)
        onTriggered: {
            const dt = Math.min(frameTime, 0.08)
            if (scene.gameMode) {
                const step = scene.motion
                if (!step) return
                step.elapsed += dt
                const t = step.elapsed / step.duration
                scene.manualEye = t >= 1 ? step.to : Maze.between(step.from, step.to, t)
                if (t >= 1) {
                    scene.motion = null
                    scene.nextStep()
                }
                return
            }
            const next = scene.phase + dt * scene.speed
            const length = scene.world.path.length
            if (next >= length) {
                scene.phase = next - length
                scene.seed = (scene.seed + 7919) & 0x7fffffff
            } else {
                scene.phase = next
            }
        }
    }

    // Map a textured rectangle to the screen using its two world-space
    // tangents. The last row supplies the perspective divide in Qt Quick.
    function project(x, y, h, ux, uy, vx, vy, vh): matrix4x4 {
        const c = eye.cos, s = eye.sin
        const z = x * c + y * s, uz = ux * c + uy * s, vz = vx * c + vy * s
        const w2 = width * 0.5, h2 = height * 0.5
        return Qt.matrix4x4(
            w2*uz + focal*(uy*c-ux*s), w2*vz + focal*(vy*c-vx*s), 0, w2*z + focal*(y*c-x*s),
            h2*uz, h2*vz + focal*vh, 0, h2*z + focal*h,
            0, 0, 1, 0,
            uz, vz, 0, z)
    }

    Rectangle { anchors.fill: parent; color: "#17131b" }
    readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software
    readonly property var planes: software ? Maze.floorStrips(eye) : [{x: 0, y: 0, w: 16, h: 16}]
    Repeater {
        model: scene.planes.length * 2
        Image {
            id: plane
            required property int index
            readonly property var part: scene.planes[index >> 1] || null
            readonly property real unit: scene.software ? 0.5 : 1
            width: part ? 256 * part.w : 0
            height: part ? 256 * part.h : 0
            source: index % 2 ? "textures/sand.png" : "textures/granite.png"
            fillMode: Image.Tile
            mipmap: true
            transform: Matrix4x4 {
                matrix: plane.part ? scene.project(plane.part.x * plane.unit - scene.eye.x,
                    plane.part.y * plane.unit - scene.eye.y, plane.index % 2 ? 0.5 : -0.5,
                    plane.unit / 256, 0, 0, plane.unit / 256, 0) : Qt.matrix4x4()
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#260d0a15" }
            GradientStop { position: 0.32; color: "#540d0a15" }
            GradientStop { position: 0.5; color: "#ff0d0a15" }
            GradientStop { position: 0.68; color: "#460d0a15" }
            GradientStop { position: 1; color: "#100d0a15" }
        }
    }

    Repeater {
        model: Math.max(20, scene.walls.length)
        Item {
            id: panel
            required property int index
            readonly property var wall: scene.walls[index] || null
            width: 256
            height: 256
            visible: !!wall
            z: wall ? 50 - wall.depth : 0
            transform: Matrix4x4 {
                matrix: panel.wall ? scene.project(panel.wall.ax, panel.wall.ay, -0.5,
                    (panel.wall.bx - panel.wall.ax) / 256, (panel.wall.by - panel.wall.ay) / 256,
                    0, 0, 1/256) : Qt.matrix4x4()
            }
            Image { anchors.fill: parent; source: "textures/brick.png"; mipmap: true }
            Image {
                id: picture
                readonly property string name: panel.wall ? panel.wall.picture : ""
                visible: name !== ""
                source: name === "exit" ? "textures/exit.svg" : name ? "textures/" + name + ".png" : ""
                anchors.centerIn: parent
                anchors.verticalCenterOffset: (256 - height) * (name === "exit" ? 0.5 : 0)
                    + (name === "sun" ? Math.sin(scene.phase * 4) * 12 : 0)
                width: name === "exit" ? 160 : name === "sun" ? 114 : 164
                height: name === "exit" ? 224 : name === "sun" ? 114 : 132
                mipmap: true
            }
            function shade(x, y) {
                const distance = Math.sqrt(x*x + y*y)
                const side = wall.d % 2 ? 0.13 : 0
                return Qt.rgba(0.035, 0.019, 0.04, Math.min(0.95, side + distance * 0.095))
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0
                        color: panel.wall ? panel.shade(panel.wall.ax, panel.wall.ay) : "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: panel.wall ? panel.shade(panel.wall.bx, panel.wall.by) : "transparent"
                    }
                }
            }
        }
    }
    Image {
        id: mouse
        readonly property real offset: (scene.phase - 0.82) * 1.35
        readonly property real distance: 2 - scene.phase
        visible: !scene.gameMode && Math.abs(offset) < 1.02
        z: 50 - distance
        source: "textures/mouse.png"
        width: 320
        height: 128
        mipmap: true
        transform: Matrix4x4 {
            matrix: scene.project(mouse.distance, mouse.offset - 0.18,
                                 0.37 - 0.006 * Math.abs(Math.sin(scene.phase * 22)),
                                 0, 0.36/320, 0, 0, 0.36/320)
        }
    }

    Rectangle {
        z: 60
        anchors.fill: parent
        color: "#090e18"
        opacity: 0
        NumberAnimation on opacity {
            id: fade
            running: false
            paused: !scene.active && running
            from: 1
            to: 0
            duration: 380
        }
    }
    Rectangle {
        id: hint
        z: 61
        opacity: 0
        visible: opacity > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(scene.height * 0.065)
        color: "#ec10121e"
        border.color: "#cda35e"
        property string message: ""
        readonly property int pixels: Math.max(12, Math.min(24, Math.round(scene.width / 74)))
        width: Math.min(scene.width * 0.94, caption.implicitWidth + 34)
        height: pixels * 2.4
        function show(message: string) {
            hint.message = message
            notice.restart()
        }
        // A passive tour never needs to load a font or render glyphs.
        Loader {
            id: caption
            active: notice.running
            anchors.centerIn: parent
            sourceComponent: Text {
                text: hint.message
                width: Math.max(1, Math.min(implicitWidth, scene.width * 0.94 - 34))
                color: "#ffe2a5"
                font.family: "monospace"
                font.pixelSize: hint.pixels
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 7
            }
        }
        SequentialAnimation {
            id: notice
            paused: !scene.active && running
            PropertyAction { target: hint; property: "opacity"; value: 1 }
            PauseAnimation { duration: 2600 }
            NumberAnimation { target: hint; property: "opacity"; to: 0; duration: 450 }
        }
    }
}
