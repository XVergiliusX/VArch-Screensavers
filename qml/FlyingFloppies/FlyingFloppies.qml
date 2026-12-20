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
    property int frame: 0
    readonly property var fleet: Flight.create(seed, stage.width)
    onSeedChanged: frame = 0

    function advance() {
        Flight.step(fleet)
        ++frame
    }

    Timer {
        repeat: true
        interval: 60
        running: scene.playing && scene.visible && scene.Window.visibility !== Window.Minimized
                 && scene.width > 0 && scene.height > 0
        onTriggered: scene.advance()
    }

    Item {
        id: stage
        anchors.centerIn: parent
        height: 450
        width: Math.min(1800, Math.max(200, Math.round(scene.width * height / Math.max(1, scene.height))))
        scale: scene.height / height

        Repeater {
            model: scene.fleet.disks.length
            Item {
                id: disk
                required property int index
                readonly property var pose: Flight.pose(scene.fleet.disks[index], scene.frame, stage.scale)
                width: 160
                height: 112
                x: pose.x - 80
                y: pose.y - 56
                z: pose.size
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
}
