pragma ComponentBehavior: Bound
import QtQuick
import "Surface.js" as Surface
import "Network.js" as Network

Rectangle {
    id: scene
    implicitWidth: 960
    implicitHeight: 540
    color: "black"
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    property var saverSettings: ({})
    property var liveValues: null
    readonly property var config: Network.options(liveValues ?? saverSettings)
    property real speed: 5.2 * config.growthSpeed / 100
    property int pipeCount: config.pipeCount
    property string joints: "mixed"

    // The host owns focus, authentication and any pending save.
    property bool gameMode: false
    property var pendingDefaults: undefined
    readonly property var defaultValues: config
    property bool standalone: false
    property bool saved: false
    signal savePreview()
    onSaverSettingsChanged: liveValues = null
    onLiveValuesChanged: saved = false
    function gameAction(direction: string, down: bool) {
        if (!gameMode || !visible || (!playing && !standalone)) return
        if (direction === "restore" && down) {
            editor.panel?.control("cancel", true)
            liveValues = null
        } else editor.panel?.control(direction, down)
    }
    function gameConfirm(): string { return "close" }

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
            art.tick(elapsed / 1000)
        }
    }

    Canvas {
        id: art
        anchors.centerIn: parent
        // Keep the work per frame bounded even with six simultaneous pipes.
        readonly property real pixelBudget: 360000 * Math.min(1, 3 / Math.max(1, scene.pipeCount))
        readonly property real ratio: Math.max(1, Math.max(scene.width, scene.height) / 1280,
                                               Math.sqrt(scene.width * scene.height / pixelBudget))
        width: Math.max(1, Math.round(scene.width / ratio))
        height: Math.max(1, Math.round(scene.height / ratio))
        scale: ratio
        property real delta: 0
        readonly property real pauseSeconds: 0.5
        readonly property real fadeSeconds: 0.42
        property real hold: 0
        property int generation: 0
        property bool resetPending: true

        onWidthChanged: scene.restart()
        onHeightChanged: scene.restart()
        onAvailableChanged: if (available) requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        function tick(seconds: real) {
            if (hold > 0) {
                hold = Math.max(0, hold - seconds)
                opacity = Math.min(1, hold / fadeSeconds)
                if (hold > 0) return
                ++generation
                resetPending = true
            } else delta = Math.min(0.1, delta + seconds)
            requestPaint()
        }

        function grow(ctx, distance) {
            if (!Surface.grow(ctx, distance, scene.config)) hold = pauseSeconds + fadeSeconds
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
                grow(ctx, dt * Math.min(31.2, Math.max(0.2, scene.speed)))
            }
        }
    }

    Loader {
        id: editor
        readonly property var panel: item
        active: scene.gameMode
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(100, Math.min(320, scene.width - 28))
        height: Math.max(100, Math.min(implicitHeight, scene.height - 28))
        sourceComponent: PipeSettings {
            compact: scene.height < 550
            fields: Network.fields
            values: scene.config
            standalone: scene.standalone
            saved: scene.saved
            pendingDefaults: scene.pendingDefaults
            onAdjusted: (key, value) => {
                const next = Object.assign({}, scene.config)
                next[key] = value
                scene.liveValues = next
            }
            onRestore: scene.gameAction("restore", true)
            onReset: scene.liveValues = Network.options({})
            onSaveDefault: scene.savePreview()
            onDone: scene.gameMode = false
        }
    }
}
