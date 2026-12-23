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
    property bool paused: false
    property bool standalone: false
    property bool gameMode: false
    property var saverSettings: ({})
    readonly property var pool: Race.roster(saverSettings.roster)
    property var customNames: null
    readonly property var names: customNames ?? Race.lineup(seed,race,pool)
    signal savePool(var data)
    signal activity()
    onPoolChanged: customNames = null
    property int seed: Math.floor(Math.random() * 0x7fffffff)
    readonly property var race: Race.create(seed)
    property int frame: 0
    readonly property int leader: frame === 0 ? -1 : race.leader
    onSeedChanged: { frame = 0; customNames = null }

    function togglePause() { paused = !paused; activity() }
    function toggleMenu() {
        if (!standalone) return
        if (gameMode) menu.panel?.finish()
        gameMode = !gameMode
        if (!gameMode) forceActiveFocus()
    }
    function gameAction(direction: string, down: bool) {
        if (gameMode && down) { activity(); menu.panel?.navigate(direction) }
    }
    function gameConfirm(): string {
        if (!gameMode || !menu.panel) return ""
        activity()
        return menu.panel.confirm()
    }
    // The lock keeps focus. It sends a click position only inside F1 mode.
    function gameClick(x: real, y: real): string {
        if (!gameMode || standalone || !menu.panel) return ""
        const p = menu.panel.mapFromItem(scene,x,y)
        return menu.panel.tap(p.x,p.y)
    }

    function advance() {
        if (Race.step(race)) ++frame
        else if (!gameMode) seed = Math.floor(Math.random() * 0x7fffffff)
    }

    Timer {
        interval: 80
        repeat: true
        running: scene.playing && !scene.paused && scene.visible && scene.Window.visibility !== Window.Minimized
                 && scene.width > 0 && scene.height > 0
        onTriggered: scene.advance()
    }

    // Bitmap type keeps the scoreboard identical on every desktop.
    component Strip: Row {
        id: strip
        required property string word
        required property int tint
        Repeater {
            model: strip.visible ? strip.word.length : 0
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
                readonly property string label: scene.names[index]
                Strip {
                    id: bitmap
                    visible: /^[A-Z0-9. -]{1,12}$/.test(lane.label)
                    x: lane.portraitX - word.length * 3 + 1
                    y: 277
                    word: lane.label
                    tint: lane.index + 1
                }
                Text {
                    visible: !bitmap.visible
                    x: lane.portraitX - 37
                    y: 274
                    width: 74
                    height: 15
                    text: lane.label
                    textFormat: Text.PlainText
                    color: ["#ff9094","#94dcff","#bffa83"][lane.index]
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 11
                    font.bold: true
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 6
                    elide: Text.ElideRight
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
        Rectangle {
            visible: scene.paused && !scene.gameMode
            anchors.horizontalCenter: parent.horizontalCenter
            y: 304
            width: 76
            height: 17
            color: "#17172a"
            border.color: "#ffcf57"
            Strip { anchors.centerIn: parent; word: "PAUSED"; tint: 0 }
        }
    }

    Loader {
        id: menu
        readonly property var panel: item
        active: scene.gameMode
        anchors.centerIn: parent
        focus: scene.standalone
        sourceComponent: RaceMenu {
            width: Math.min(458,Math.max(346,scene.width-22))
            height: Math.min(372,Math.max(318,scene.height-20))
            scale: Math.min(1,scene.width/width,scene.height/height)
            locked: !scene.standalone
            paused: scene.paused
            names: scene.names
            pool: scene.pool
            // Extra choices for an empty pool use an independent seed, only while F1 is open.
            originals: scene.pool.mode === "pool" ? [] : scene.race.rats.map(r => r.name)
                .concat(Race.create(scene.seed ^ 0x513ad7ec).rats.map(r => r.name))
            onRename: (index, name) => scene.customNames = Race.rename(scene.names,index,name)
            onShuffle: {
                const next = Math.floor(Math.random()*0x7fffffff)
                const lineup = Race.lineup(next,Race.create(next),scene.pool)
                if (lineup.every((n,i) => n === scene.names[i])) lineup.push(lineup.shift())
                scene.customNames = lineup
            }
            onPauseRace: scene.togglePause()
            onActivity: scene.activity()
            onSave: data => { if (scene.standalone) scene.savePool(data) }
            onCloseMenu: scene.toggleMenu()
        }
    }
}
