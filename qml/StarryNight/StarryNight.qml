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
    // Separate countdowns keep rare meteors and active flights across city changes.
    // One unit is 40 ms. At zero reveal time give the instant city time to be seen.
    property int frame: 0
    readonly property int cycle: (config.revealTime || 8) * 25 + 50
    readonly property bool fading: !showComplete && frame >= cycle - 25
    property int nextMeteor: 0
    property int flightFrame: 0
    property var flight: null

    function scheduleMeteor() {
        flight = null
        nextMeteor = Night.delay(24 + Math.abs(seed) % 19, config.meteorRate)
    }
    function showMeteor(sample: bool) {
        if (flight || !sky.night) return
        const path = Night.meteor(sky.night, config.meteorRate)
        if (!Night.intensity(config.meteorRate)) {
            if (config.density < 0) path.y = 1 - path.y - path.dy
            if (sample && showComplete) path.x = path.dx < 0 ? 0.48 : 0.08
        }
        flightFrame = 0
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
        if (!showComplete && frame >= cycle) frame = 0
        scheduleMeteor()
        redraw()
    }
    onShowCompleteChanged: {
        if (showComplete) previousReveal = config.revealTime
        else frame = previousReveal === config.revealTime ? config.revealTime*25 : 0
        redraw()
    }
    onSeedChanged: { frame = 0; redraw() }
    Component.onCompleted: restart()

    function advance() {
        const step = flight || fading ? 1 : 5
        if (flight) {
            if (++flightFrame >= 25) {
                nextMeteor = flight.gap
                flight = null
            }
        } else if (config.meteorRate !== 0) {
            nextMeteor = Math.max(0, nextMeteor - step)
            if (!nextMeteor) showMeteor(false)
        }

        frame += step
        if (!showComplete && frame >= cycle) {
            seed = (seed + 1 + Math.floor(Math.random() * 0x7fffffff)) % 0x80000000
        } else if (step === 5 || frame % 5 === 0) sky.requestPaint()
    }

    Timer {
        id: clock
        repeat: true
        interval: scene.flight || scene.fading ? 40 : 200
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
        opacity: scene.fading ? Math.max(0, (scene.cycle - scene.frame)/25) : 1
        property int group: -1
        onNightChanged: if (!night) group = -1
        onWidthChanged: { night = null; requestPaint() }
        onAvailableChanged: if (available) { night = null; requestPaint() }
        onPaint: {
            const ctx = getContext("2d")
            if (!night) {
                ctx.fillStyle = "black"
                ctx.fillRect(0,0,width,height)
                night = Night.create(scene.seed, width, scene.config)
            }
            const frame = scene.showComplete ? scene.frame + night.reveal : scene.frame
            Night.draw(ctx,night,frame)
            group = Math.floor(frame/5)
        }

        // Draw each new group once. Only its opacity changes until the stars
        // are copied into the persistent sky and the layer can be reused.
        Repeater {
            model: scene.config.clarity > 0 && scene.config.revealTime > 0 && !scene.showComplete ? Night.layers : 0
            Canvas {
                id: batch
                required property int index
                readonly property int group: sky.group
                anchors.fill: parent
                property int first: 0
                property int end: 0
                opacity: 0
                onGroupChanged: {
                    if (group >= 0 && group % Night.layers !== index) return
                    ramp.stop()
                    opacity = 0
                    if (group < 0 || !sky.night) {
                        end = 0
                        return
                    }
                    first = Night.starEnd(sky.night,group*5-5)
                    end = Night.starEnd(sky.night,group*5)
                    if (end <= first) return
                    requestPaint()
                    ramp.start()
                }
                onPaint: {
                    if (!sky.night || end <= first || end > sky.night.lights.length) return
                    const ctx = getContext("2d")
                    ctx.clearRect(0,0,width,height)
                    Night.points(ctx,sky.night.lights,first,end,true)
                }
                NumberAnimation {
                    id: ramp
                    target: batch
                    property: "opacity"
                    duration: Night.layers * 200
                    from: 0
                    to: 1
                    easing.type: Easing.InOutSine
                    paused: running && !clock.running
                }
            }
        }
    }

    // One reusable head and tail, even at the highest frequency.
    Item {
        id: streak
        readonly property var path: scene.flight
        readonly property real t: path ? scene.flightFrame/25 : 0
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
