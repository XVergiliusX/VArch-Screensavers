pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic
import "Race.js" as Race

Rectangle {
    id: panel
    required property bool locked
    required property bool paused
    required property var names
    required property var pool
    required property var originals
    signal rename(int index, string name)
    signal save(var data)
    signal shuffle()
    signal pauseRace()
    signal closeMenu()
    signal activity()

    property int current: 0
    property int page: 0
    property string input: ""
    property string notice: ""
    property string mode: pool.mode
    property string poolDraft: pool.names.join(", ")
    readonly property color ink: "#f7f3de"
    readonly property color amber: "#ffcf58"
    readonly property color dim: "#b8bdd4"
    readonly property var tints: ["#ff7584","#70caff","#acf266"]
    readonly property real inside: width-36
    readonly property bool compact: height < 334
    // Keep typed and shuffled names reachable when reversing direction.
    property var candidates: null
    onPoolChanged: candidates = null
    color: "#17192c"
    border.color: "#e8b44d"
    border.width: 2
    radius: 11
    focus: true

    function finish() { if (!locked) forceActiveFocus() }
    function confirm(): string {
        if (page === 0) return "close"
        if (page === 2 && Race.validName(Race.clean(input))) {
            editName(current,input)
            page = 0
        }
        return "handled"
    }
    function editName(i: int, value: string) {
        const next = Race.clean(value)
        if (!Race.validName(next)) notice = "Use 1–16 characters without commas or semicolons."
        else if (Race.taken(names,i,next)) notice = "Another racer already has that name."
        else {
            if (next !== names[i]) {
                candidates = null
                rename(i,next)
            }
            notice = ""
        }
    }
    function cycle(i: int, step: int) {
        finish()
        current = i
        if (!candidates) candidates = Race.unique(pool.names.concat(originals,names))
        const options = candidates.filter(n => !Race.taken(panel.names,i,n))
        if (options.length < 2) {
            notice = "All names are taken. Add another name to the pool."
            return
        }
        const ix = options.findIndex(n => n.toUpperCase() === panel.names[i].toUpperCase())
        rename(i,options[(ix+step+options.length)%options.length])
        notice = ""
    }
    function navigate(action: string) {
        if (page !== 0) return
        if (action === "forward" || action === "back") {
            finish()
            current = (current + (action === "back" ? 1 : 2))%3
        } else if (action === "left" || action === "right") cycle(current,action === "left" ? -1 : 1)
    }
    // Only the lock host invokes tap. It never gives this panel keyboard focus.
    function tap(px: real, py: real): string {
        if (px<0 || px>=width || py<0 || py>=height) return ""
        let item = panel.childAt(px,py)
        while (item) {
            if (item instanceof Pad) {
                const button = item as Pad
                if (item.objectName === "done") return "close"
                if (button.usable) button.activate()
                break
            }
            const point = panel.mapToItem(item,px,py)
            item = item.childAt(point.x,point.y)
        }
        return "handled"
    }
    component Pad: Rectangle {
        id: pad
        property string label: ""
        property bool highlight: false
        property bool usable: true
        property color tint: panel.amber
        signal activate()
        height: 34
        color: !usable ? "#26283b" : highlight ? tint : hit.containsMouse ? "#474d68" : "#31354e"
        border.color: highlight ? tint : "#515773"
        radius: 5
        Text {
            anchors.centerIn: parent
            width: parent.width-4
            text: pad.label
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 14
            font.bold: true
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 10
            elide: Text.ElideRight
            color: !pad.usable ? "#9497ae" : pad.highlight ? "#17192c" : panel.ink
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            enabled: !panel.locked && pad.usable
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { panel.activity(); pad.activate() }
        }
    }

    Row {
        x: 19; y: panel.compact ? 10 : 16
        spacing: 10
        Item {
            width: 24; height: 24
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    x: index%4*6; y: Math.floor(index/4)*6
                    width: 6; height: 6
                    color: (index+Math.floor(index/4))%2 ? "#111628" : panel.ink
                }
            }
        }
        Text {
            text: panel.page === 1 ? "Name pool" : panel.page === 2 ? "Rename racer" : "Rat Race"
            color: panel.ink; font.pixelSize: 20; font.bold: true
        }
    }
    Pad {
        visible: !panel.locked
        objectName: "poolTab"
        x: panel.width-width-18; y: panel.compact ? 7 : 12
        width: 111; height: 31
        label: panel.page === 1 ? "‹   Racers" : "Name pool  ›"
        onActivate: {
            panel.finish()
            panel.notice = ""
            panel.page = panel.page === 1 ? 0 : 1
        }
    }
    Text {
        visible: panel.locked && panel.page === 0
        anchors.right: parent.right; anchors.rightMargin: 18
        y: panel.compact ? 14 : 19
        text: "F1  ·  Hide"; font.pixelSize: 14; color: panel.amber
    }

    Item {
        visible: panel.page === 0
        x: 18; y: panel.compact ? 45 : 57
        width: panel.inside; height: panel.height-y-14
        Column {
            id: lanes
            width: parent.width
            spacing: panel.compact ? 5 : 8
            Repeater {
                model: 3
                Rectangle {
                    id: lane
                    required property int index
                    readonly property bool selected: panel.current === index
                    height: Math.floor((lanes.parent.height-(panel.compact ? 78 : 95))/3)-lanes.spacing
                    width: parent.width
                    radius: 6
                    color: "#24283e"
                    border.color: selected ? panel.tints[index] : "#414762"
                    Image {
                        width: Math.min(51,lane.height-3,panel.width*0.115)
                        height: width
                        anchors.left: parent.left; anchors.leftMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        source: "rats.png"
                        smooth: false
                        sourceClipRect: Qt.rect(0,(lane.index*8+4)*56,56,56)
                    }
                    Row {
                        x: Math.min(63,panel.width*0.15)
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width-x-8
                        spacing: 6
                        Pad {
                            width: 32; height: Math.min(36,lane.height-6)
                            label: "◀"; objectName: "prev"+lane.index
                            onActivate: panel.cycle(lane.index,-1)
                        }
                        Pad {
                            visible: panel.locked
                            objectName: "name"+lane.index
                            width: parent.width-76; height: Math.min(36,lane.height-6)
                            label: panel.names[lane.index]
                            highlight: true
                            tint: panel.tints[lane.index]
                            onActivate: {
                                panel.current = lane.index
                                panel.input = ""
                                panel.page = 2
                            }
                        }
                        Basic.TextField {
                            id: field
                            objectName: "racer"+lane.index
                            visible: !panel.locked
                            width: parent.width-76; height: Math.min(36,lane.height-6)
                            property string before: panel.names[lane.index]
                            text: before
                            onBeforeChanged: if (!activeFocus) text = before
                            maximumLength: 16
                            color: panel.tints[lane.index]
                            font.pixelSize: 15; font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            selectByMouse: true
                            selectionColor: "#505a80"
                            background: Rectangle { radius: 4; color: "#141729"; border.color: field.activeFocus ? panel.ink : "#141729" }
                            onActiveFocusChanged: if (activeFocus) { panel.current = lane.index; selectAll() }
                            // Confirm just the edited field. The next Enter belongs to the menu.
                            Keys.onPressed: event => {
                                if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return
                                event.accepted = true
                                if (!event.isAutoRepeat) panel.finish()
                            }
                            onAccepted: panel.finish()
                            onTextEdited: panel.activity()
                            onEditingFinished: {
                                panel.editName(lane.index,text)
                                text = before
                            }
                        }
                        Pad {
                            width: 32; height: Math.min(36,lane.height-6)
                            label: "▶"; objectName: "next"+lane.index
                            onActivate: panel.cycle(lane.index,1)
                        }
                    }
                }
            }
        }
        Text {
            width: parent.width
            y: parent.height-(panel.compact ? 78 : 95)
            height: panel.compact ? 34 : 51
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text: panel.notice || (panel.locked ? "Click a name to type it on screen." : "Edit a name for this race or use the arrows.")
            wrapMode: Text.Wrap
            color: panel.notice ? panel.amber : panel.dim
            font.pixelSize: 13
        }
        Row {
            anchors.bottom: parent.bottom
            width: parent.width; spacing: 8
            Pad {
                width: (panel.inside-16)/3; label: "Shuffle"; objectName: "shuffle"
                onActivate: { panel.finish(); panel.candidates = null; panel.notice = ""; panel.shuffle() }
            }
            Pad { width: (panel.inside-16)/3; label: panel.paused ? "Resume" : "Pause"; objectName: "pause"; onActivate: { panel.finish(); panel.pauseRace() } }
            Pad { width: (panel.inside-16)/3; label: "Done"; objectName: "done"; highlight: true; onActivate: panel.closeMenu() }
        }
    }
    Loader {
        id: other
        active: panel.page !== 0
        visible: active
        x: 18; y: panel.compact ? 46 : 57
        width: panel.inside; height: panel.height-y-14
        focus: true
        sourceComponent: panel.locked ? keyboardPage : poolPage
    }
    Component {
        id: keyboardPage
        Item {
            Text {
                width: parent.width
                text: panel.input || "Choose letters below"
                color: panel.input ? panel.tints[panel.current] : panel.dim
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 18; font.bold: true
            }
            Grid {
                id: grid
                y: 30
                columns: 10; spacing: 4
                Repeater {
                    model: "1234567890QWERTZUIOPASDFGHJKLÖYXCVBNMÄÜß".split("")
                    Pad {
                        required property string modelData
                        width: (panel.inside-36)/10
                        height: Math.floor((other.height-30-12-80)/4)
                        label: modelData
                        objectName: "key"+modelData
                        onActivate: if (panel.input.length<16) panel.input += modelData
                    }
                }
            }
            Row {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 39
                spacing: 6
                Pad { width: (panel.inside-12)/3; label: "Space"; onActivate: if (panel.input.length<16) panel.input += " " }
                Pad { width: (panel.inside-12)/3; label: "⌫"; onActivate: panel.input = panel.input.slice(0,-1) }
                Pad { width: (panel.inside-12)/3; label: "Clear"; onActivate: panel.input = "" }
            }
            Row {
                anchors.bottom: parent.bottom
                spacing: 6
                Pad { width: (panel.inside-6)/2; label: "Cancel"; onActivate: panel.page = 0 }
                Pad {
                    width: (panel.inside-6)/2; label: "Use name"; objectName: "useName"
                    usable: Race.validName(Race.clean(panel.input))
                    highlight: true
                    onActivate: panel.confirm()
                }
            }
        }
    }
    Component {
        id: poolPage
        Item {
            id: poolEditor
            readonly property var entries: Race.unique(list.text.split(/[,;\n]/))
            readonly property string problem: entries.length>64 ? "Use up to 64 names."
                : entries.some(n => !Race.validName(n)) ? "Each name can have up to 16 characters."
                : panel.mode === "pool" && entries.length<3 ? "Pool only needs three different names." : ""
            Row {
                spacing: 5
                Repeater {
                    model: ["Random","Pool + random","Pool only"]
                    Pad {
                        required property int index
                        required property string modelData
                        readonly property string modeId: ["random","mixed","pool"][index]
                        objectName: "mode"+index
                        width: (panel.inside-10)/3
                        label: modelData
                        highlight: modeId === panel.mode
                        onActivate: panel.mode = modeId
                    }
                }
            }
            Basic.ScrollView {
                id: box
                width: parent.width
                y: 43
                height: parent.height-122
                clip: true
                Basic.TextArea {
                    id: list
                    objectName: "poolText"
                    text: panel.poolDraft
                    onTextChanged: if (activeFocus) { panel.poolDraft = text; panel.activity() }
                    textFormat: TextEdit.PlainText
                    placeholderText: "One name per line or separated by commas"
                    color: panel.ink; placeholderTextColor: panel.dim
                    padding: 10; font.pixelSize: 15
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    background: Rectangle { color: "#101325"; radius: 5; border.color: list.activeFocus ? panel.amber : "#49506e" }
                }
            }
            Text {
                y: box.y+box.height
                width: parent.width; height: 42
                text: poolEditor.problem || poolEditor.entries.length + " / 64 names   ·   Save to draw a new lineup"
                wrapMode: Text.Wrap
                verticalAlignment: Text.AlignVCenter
                color: poolEditor.problem ? panel.amber : panel.dim
                font.pixelSize: 13
            }
            Row {
                anchors.bottom: parent.bottom
                spacing: 8
                Pad {
                    width: (panel.inside-8)/2
                    label: "Add current racers"
                    onActivate: panel.poolDraft = Race.unique(poolEditor.entries.concat(panel.names)).join(", ")
                }
                Pad {
                    width: (panel.inside-8)/2; label: "Save pool"; objectName: "savePool"
                    usable: !poolEditor.problem
                    highlight: true
                    onActivate: {
                        panel.save({mode:panel.mode, names:poolEditor.entries})
                        panel.poolDraft = panel.pool.names.join(", ")
                        panel.notice = "Pool saved for future races."
                        panel.page = 0
                        panel.finish()
                    }
                }
            }
        }
    }
}
