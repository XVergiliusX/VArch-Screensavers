pragma ComponentBehavior: Bound
import QtQuick
import "Night.js" as Night

Rectangle {
    id: scene
    implicitWidth: 1280
    implicitHeight: 720
    color: "black"
    clip: true

    property bool playing: true
    property var saverSettings: ({})
    // The host keeps focus and owns any pending save. Older hosts leave
    // pendingDefaults undefined and keep the live editor temporary.
    property bool gameMode: false
    property var liveValues: null
    property var pendingDefaults: undefined
    readonly property var defaultValues: config
    readonly property var config: Night.options(liveValues ?? saverSettings)
    onSaverSettingsChanged: liveValues = null
    property bool showComplete: gameMode
    property int previousReveal: 0
    function gameAction(direction: string, down: bool) {
        if (!gameMode || !playing || !visible) return
        if (direction === "restore" && down) {
            editor.panel?.control("cancel",true)
            liveValues = null
        } else editor.panel?.control(direction, down)
    }
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    // One unit is 40 ms. The timer only runs at full speed during a meteor.
    property int frame: 0
    property int nextMeteor: 0
    property var flight: null
    readonly property int cycle: Math.max(7500,(config.revealTime+60)*25)

    function scheduleMeteor() {
        flight = null
        nextMeteor = frame + Night.delay(24 + Math.abs(seed) % 19, config.meteorRate)
    }
    function showMeteor(sample: bool) {
        if (!sky.night || frame >= cycle-125) return
        nextMeteor = frame
        const path = Night.meteor(sky.night, config.meteorRate)
        if (!path.trails && config.density < 0) path.y = 1 - path.y - path.dy
        if (sample && showComplete && !path.trails) path.x = path.dx < 0 ? 0.48 : 0.08
        flight = path
    }
    function redraw() {
        sky.night = null
        sky.requestPaint()
    }
    function restart() {
        frame = 0
        scheduleMeteor()
        redraw()
    }
    onConfigChanged: {
        if (frame >= Math.max(7500,(config.revealTime+60)*25)) frame = 0
        scheduleMeteor()
        redraw()
    }
    onShowCompleteChanged: {
        if (showComplete) previousReveal = config.revealTime
        if (!showComplete && previousReveal !== config.revealTime) {
            restart()
            return
        }
        if (!showComplete && frame < config.revealTime*25) {
            frame = config.revealTime*25
            scheduleMeteor()
        }
        redraw()
    }
    onSeedChanged: restart()
    Component.onCompleted: restart()

    function advance() {
        frame += flight ? 1 : 5
        if (frame >= cycle) {
            seed = Math.floor(Math.random() * 0x7fffffff)
            return
        }
        if (!flight || frame % 5 === 0) sky.requestPaint()
        if (flight && frame >= nextMeteor + 25) {
            nextMeteor = frame + flight.gap
            flight = null
        } else if (!flight && frame >= nextMeteor && config.meteorRate !== 0) showMeteor(false)
    }

    Timer {
        repeat: true
        interval: scene.flight ? 40 : 200
        running: scene.playing && scene.visible && scene.Window.visibility !== Window.Minimized
                 && sky.available && scene.width > 0 && scene.height > 0
        onTriggered: scene.advance()
    }

    Canvas {
        id: sky
        property var night: null
        width: Math.min(1200, Math.max(200, Math.round(450 * scene.width / Math.max(1,scene.height))))
        height: 450
        y: scene.config.density < 0 ? scene.height : 0
        transform: Scale {
            xScale: scene.width / sky.width
            yScale: (scene.config.density < 0 ? -1 : 1) * scene.height / sky.height
        }
        smooth: scene.height < height
        opacity: Math.min(1, (scene.cycle - scene.frame)/100)
        onWidthChanged: { night = null; requestPaint() }
        onAvailableChanged: if (available) { night = null; requestPaint() }
        onPaint: {
            const ctx = getContext("2d")
            if (!night) {
                ctx.fillStyle = "black"
                ctx.fillRect(0,0,width,height)
                night = Night.create(scene.seed, width, scene.config)
            }
            Night.draw(ctx, night, scene.showComplete ? scene.frame + night.reveal : scene.frame)
        }
    }

    // Keep the delegates for a storm and reuse them across successive waves.
    Repeater {
        model: Night.trailCount(scene.config.meteorRate)
        Item {
            id: streak
            required property int index
            readonly property var path: !scene.flight ? null
                : scene.flight.trails ? scene.flight.trails[index] : index === 0 ? scene.flight : null
            readonly property real t: path ? ((scene.frame - scene.nextMeteor)/25 - (path.offset ?? 0))
                                                / (path.duration ?? 1) : 0
            visible: t > 0 && t < 1
            readonly property real dx: path ? path.dx * scene.width : 0
            readonly property real dy: path ? path.dy * scene.height : 0
            x: path ? path.x * scene.width + dx * t : 0
            y: path ? path.y * scene.height + dy * t : 0
            rotation: Math.atan2(dy, dx) * 180 / Math.PI
            opacity: Math.max(0, Math.min(1, t*7, (1-t)*4))
            Rectangle {
                width: Math.sqrt(streak.dx*streak.dx + streak.dy*streak.dy) * Math.max(0,Math.min(streak.t, 0.32))
                x: -width
                height: Math.max(1, scene.height/450)
                y: -height/2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#003e7ffc" }
                    GradientStop { position: 0.74; color: streak.path?.color ?? "#997db6ff" }
                    GradientStop { position: 1; color: "#fffced" }
                }
            }
            Rectangle {
                width: Math.max(2, scene.height/220)
                height: width
                radius: width/2
                x: -width/2
                y: x
                color: "white"
            }
        }
    }

    Loader {
        id: editor
        readonly property var panel: item
        active: scene.gameMode
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 14
        width: Math.min(320, Math.max(100, scene.width - 28))
        height: Math.max(100, Math.min(574, scene.height - 28))
        sourceComponent: PreviewSettings {
            keyboardOnly: true
            pendingDefaults: scene.pendingDefaults
            values: scene.config
            onAdjusted: (key, value) => {
                const next = Object.assign({}, scene.config)
                next[key] = value
                scene.liveValues = next
            }
        }
    }
}
