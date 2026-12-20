pragma ComponentBehavior: Bound
import QtQuick
import "Race.js" as Race

Rectangle {
    id: scene
    implicitWidth: 1280
    implicitHeight: 720
    color: "#358f40"
    clip: true

    property bool playing: true
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    readonly property var race: Race.create(seed)
    property int frame: 0
    readonly property int leader: frame === 0 ? -1 : race.leader
    onSeedChanged: frame = 0

    function advance() {
        if (Race.step(race)) ++frame
        else seed = Math.floor(Math.random() * 0x7fffffff)
    }

    Timer {
        interval: 80
        repeat: true
        running: scene.playing && scene.visible && scene.Window.visibility !== Window.Minimized
                 && scene.width > 0 && scene.height > 0
        onTriggered: scene.advance()
    }

    // Bitmap type keeps the scoreboard identical on every desktop.
    component Strip: Row {
        id: strip
        required property string word
        required property int tint
        Repeater {
            model: strip.word.length
            Image {
                required property int index
                readonly property int column: "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.- ".indexOf(strip.word[index] || " ")
                source: "letters.png"
                sourceClipRect: Qt.rect(6 * column, 9 * strip.tint, 6, 9)
                smooth: false
            }
        }
    }

    Image {
        id: track
        source: "oval.png"
        width: 800
        height: 450
        anchors.centerIn: parent
        scale: Math.min(scene.width / width, scene.height / height)
        smooth: false

        Repeater {
            model: 6
            Rectangle {
                required property int index
                x: 388 + index % 3 * 9
                y: index < 3 ? 5 : 105
                width: 6
                height: 3
                visible: scene.frame < 58 && scene.frame >= (index % 3) * 12
                color: scene.frame >= 36 ? "#aaff4e" : "#ff4034"
            }
        }

        // A single transparent ring moves between the three portraits.
        Image {
            source: "leader.png"
            visible: scene.leader >= 0
            x: 288 + 112 * scene.leader - width / 2
            y: 232 - height / 2
            smooth: false
        }

        Repeater {
            model: 3
            Item {
                id: lane
                required property int index
                readonly property var rat: scene.race.rats[index]
                readonly property var pose: Race.pose(rat, scene.frame)
                readonly property int portraitX: 288 + 112 * index
                Strip {
                    x: lane.portraitX - word.length * 3 + 1
                    y: 277
                    word: lane.rat.name
                    tint: lane.index + 1
                }

                // Crop the shared sheet by moving it behind a fixed-size window.
                Item {
                    width: 56
                    height: 56
                    x: lane.pose.x - 28
                    y: lane.pose.y - 28
                    clip: true
                    Image {
                        source: "rats.png"
                        smooth: false
                        x: -56 * lane.pose.heading
                        y: -56 * (lane.index * 8 + lane.pose.sprite)
                    }
                }
            }
        }
    }
}
