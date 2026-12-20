import QtQuick
import "Surface.js" as Surface

Rectangle {
    id: scene
    implicitWidth: 960
    implicitHeight: 540
    color: "black"
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    property real speed: 5.2
    property int pipeCount: 2
    property string joints: "mixed"

    function restart() {
        art.resetPending = true
        art.requestPaint()
    }

    onSeedChanged: restart()
    onPipeCountChanged: restart()
    onJointsChanged: restart()

    Timer {
        property double last: 0
        interval: 50
        repeat: true
        running: scene.playing && scene.visible && scene.Window.visibility !== Window.Minimized
                 && art.available && art.width >= 32 && art.height >= 32
        onRunningChanged: last = 0
        onTriggered: {
            const now = Date.now()
            const elapsed = last ? Math.max(0, now - last) : interval
            last = now
            art.delta = Math.min(0.1, art.delta + elapsed / 1000)
            if (art.hold > 0) {
                art.hold = Math.max(0, art.hold - art.delta)
                art.delta = 0
                art.opacity = Math.min(1, art.hold / 0.42)
                if (art.hold > 0) return
                ++art.generation
                art.resetPending = true
            }
            art.requestPaint()
        }
    }

    Canvas {
        id: art
        anchors.centerIn: parent
        // Bound both the pixel count and the longest edge on large displays.
        readonly property real ratio: Math.max(1, Math.max(scene.width, scene.height) / 1280,
                                               Math.sqrt(scene.width * scene.height / 360000))
        width: Math.max(1, Math.round(scene.width / ratio))
        height: Math.max(1, Math.round(scene.height / ratio))
        scale: ratio
        property real delta: 0
        property real hold: 0
        property int generation: 0
        property bool resetPending: true

        onWidthChanged: scene.restart()
        onHeightChanged: scene.restart()
        onAvailableChanged: if (available) requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        function grow(ctx, distance) {
            if (!Surface.grow(ctx, distance)) hold = 1.65
        }

        onPaint: {
            if (width < 32 || height < 32) return
            const ctx = getContext("2d")
            const dt = delta
            delta = 0
            if (resetPending) {
                resetPending = false
                hold = 0
                opacity = 1
                ctx.fillStyle = "black"
                ctx.fillRect(0, 0, width, height)
                Surface.setup(ctx, width, height, scene.seed + generation * 7919,
                              Math.max(1, Math.min(6, scene.pipeCount)), scene.joints)
                grow(ctx, scene.playing ? 2.4 : 7)
            } else if (hold === 0 && scene.playing && dt > 0) {
                grow(ctx, dt * Math.min(18, Math.max(0.2, scene.speed)))
            }
        }
    }
}
