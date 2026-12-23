pragma ComponentBehavior: Bound
import QtQuick
import "Flight.js" as Flight

Rectangle {
    id: scene
    implicitWidth: 1280
    implicitHeight: 720
    color: "black"
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    property var saverSettings: ({})
    property var liveValues: null
    readonly property var config: Flight.options(liveValues ?? saverSettings)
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

    property real frame: 0
    readonly property var fleet: Flight.create(seed, stage.width)
    property bool fastFlyby: false
    onFleetChanged: { frame = 0; fastFlyby = false }

    function advance(ticks = 1) {
        Flight.step(fleet, config, ticks)
        fastFlyby = fleet.dash.active
        frame += ticks
    }

    Timer {
        property double last: 0
        repeat: true
        interval: scene.fastFlyby || scene.config.flightSpeed > 150 ? 30 : 60
        running: scene.playing && scene.visible && scene.Window.visibility !== Window.Minimized
                 && scene.width > 0 && scene.height > 0
        onRunningChanged: last = 0
        onTriggered: {
            const now = Date.now()
            const elapsed = last ? Math.max(1, Math.min(120, now - last)) : interval
            last = now
            scene.advance(elapsed / 60)
        }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        height: 450
        width: Math.min(1800, Math.max(200, Math.round(scene.width * height / Math.max(1, scene.height))))
        scale: scene.height / height

        Repeater {
            model: scene.fleet.disks.length + 1
            Item {
                id: disk
                required property int index
                readonly property bool express: index === scene.fleet.disks.length
                readonly property var pose: Flight.pose(scene.fleet.disks[index] ?? scene.fleet.dash,
                                                        scene.frame, stage.scale)
                visible: !express || scene.fastFlyby
                width: 160
                height: 112
                x: pose.x - 80
                y: pose.y - 56
                z: express ? 2 : pose.size
                scale: pose.size
                clip: true

                // One shared wing sheet, with sixteen poses per finish.
                Image {
                    source: "wings.png"
                    smooth: false
                    x: -(disk.pose.wing % 8) * 160
                    y: -Math.floor(disk.pose.wing / 8) * 112
                }
                Image {
                    source: "disks.png"
                    smooth: false
                    x: -disk.pose.color * 160
                }
                Item {
                    visible: disk.pose.glint >= 0
                    x: disk.pose.glint < 30 ? 60 : 101
                    y: disk.pose.glint < 30 ? 40 : 57
                    scale: visible ? Math.max(0, 1 - Math.abs(disk.pose.glint % 30 - 14) / 7) : 0
                    Rectangle { x: -5; y: -1; width: 11; height: 2; color: "#ffffe0" }
                    Rectangle { y: -6; x: -1; width: 2; height: 13; color: "#ffffff" }
                    Rectangle { x: -2; y: -2; width: 4; height: 4; color: "#ffffff" }
                }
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
        sourceComponent: FlightSettings {
            compact: scene.height < 390
            fields: Flight.fields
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
            onReset: scene.liveValues = Flight.options({})
            onSaveDefault: scene.savePreview()
            onDone: scene.gameMode = false
        }
    }
}
