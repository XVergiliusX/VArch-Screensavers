import QtQuick
import "Night.js" as Night

Rectangle {
    id: scene
    implicitWidth: 1280
    implicitHeight: 720
    color: "black"
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    // One unit is 40 ms. The timer only runs at full speed during a meteor.
    property int frame: 0
    property int nextMeteor: 0
    property var flight: null
    readonly property int cycle: 7500

    function restart() {
        frame = 0
        flight = null
        nextMeteor = (24 + Math.abs(seed) % 19) * 25
        sky.night = null
        sky.requestPaint()
    }
    onSeedChanged: restart()
    Component.onCompleted: restart()

    function advance() {
        frame += flight ? 1 : 5
        if (frame >= cycle) {
            seed = Math.floor(Math.random() * 0x7fffffff)
            return
        }
        if (frame % 5 === 0) sky.requestPaint()
        if (flight && frame >= nextMeteor + 25) {
            nextMeteor = frame + flight.gap
            flight = null
        } else if (!flight && frame >= nextMeteor && sky.night && frame < cycle-125) {
            flight = Night.meteor(sky.night)
        }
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
        transform: Scale { xScale: scene.width / sky.width; yScale: scene.height / sky.height }
        smooth: scene.height < height
        opacity: Math.min(1, (scene.cycle - scene.frame)/100)
        onWidthChanged: { night = null; requestPaint() }
        onAvailableChanged: if (available) { night = null; requestPaint() }
        onPaint: {
            const ctx = getContext("2d")
            if (!night) {
                ctx.fillStyle = "black"
                ctx.fillRect(0,0,width,height)
                night = Night.create(scene.seed, width)
            }
            Night.draw(ctx, night, scene.frame)
        }
    }

    // Only the streak moves. Its tail grows from the starting point and fades.
    Item {
        id: streak
        visible: !!scene.flight
        readonly property real t: visible ? (scene.frame - scene.nextMeteor) / 25 : 0
        readonly property real dx: scene.flight ? scene.flight.dx * scene.width : 0
        readonly property real dy: scene.flight ? scene.flight.dy * scene.height : 0
        x: scene.flight ? scene.flight.x * scene.width + dx * t : 0
        y: scene.flight ? scene.flight.y * scene.height + dy * t : 0
        rotation: Math.atan2(dy, dx) * 180 / Math.PI
        opacity: Math.max(0, Math.min(1, t*7, (1-t)*4))
        Rectangle {
            width: Math.sqrt(streak.dx*streak.dx + streak.dy*streak.dy) * Math.min(streak.t, 0.32)
            x: -width
            height: Math.max(1, scene.height/450)
            y: -height/2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#003e7ffc" }
                GradientStop { position: 0.74; color: "#997db6ff" }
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
