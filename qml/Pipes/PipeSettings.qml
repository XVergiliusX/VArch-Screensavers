pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic

Rectangle {
    id: panel
    required property var values
    required property var fields
    required property bool standalone
    property bool saved: false
    property var pendingDefaults: undefined
    signal adjusted(string key, int value)
    signal saveDefault()
    signal restore()
    signal reset()
    signal done()
    property int current: 0
    property string held: ""
    property int repeats: 0
    readonly property color ink: "#eef4ff"
    readonly property color gold: "#ffcd86"
    readonly property color slate: "#293b56"
    required property bool compact
    implicitHeight: Math.ceil(form.height) + 24
    color: "#0d1422"
    border.color: "#35445d"
    radius: 14

    function select(index: int) {
        current = index
        const row = rows.itemAt(index)
        if (!row) return
        const y = row.y
        if (y < scroll.contentY) scroll.contentY = y
        else if (y + row.height > scroll.contentY + scroll.height)
            scroll.contentY = y + row.height - scroll.height
    }
    function nudge() {
        const f = fields[current]
        const steps = (f.max - f.min) / f.step
        const jump = repeats < 4 ? 1 : Math.ceil(steps / (repeats < 10 ? 90 : 30))
        const delta = (held === "left" ? -1 : 1) * jump * f.step
        const next = Math.max(f.min, Math.min(f.max, values[f.key] + delta))
        if (next !== values[f.key]) adjusted(f.key, next)
        else held = ""
    }
    function control(action: string, down: bool) {
        if (!down) {
            if (held === action) held = ""
            return
        }
        held = ""
        if (action === "forward" || action === "back") {
            select((current + (action === "back" ? 1 : -1) + fields.length) % fields.length)
        } else if (action === "left" || action === "right") {
            held = action
            repeats = 0
            nudge()
        }
    }
    Timer {
        interval: panel.repeats ? 100 : 350
        repeat: true
        running: panel.held !== "" && panel.visible
        onTriggered: { panel.repeats++; panel.nudge() }
    }

    component Action: Basic.Button {
        id: button
        property bool highlight: false
        height: 32
        focusPolicy: Qt.NoFocus
        contentItem: Text {
            text: button.text
            color: button.highlight ? "#241606" : panel.ink
            font.pixelSize: 13
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }
        background: Rectangle {
            radius: 6
            color: button.highlight ? panel.gold : button.hovered ? "#334764" : panel.slate
            opacity: button.down ? 0.68 : 1
        }
    }

    Flickable {
        id: scroll
        anchors.fill: parent
        anchors.margins: 12
        clip: true
        contentWidth: width
        contentHeight: form.height
        boundsBehavior: Flickable.StopAtBounds
        Basic.ScrollBar.vertical: Basic.ScrollBar {
            enabled: scroll.contentHeight > scroll.height
            policy: enabled ? Basic.ScrollBar.AsNeeded : Basic.ScrollBar.AlwaysOff
        }
        Column {
            id: form
            anchors.horizontalCenter: parent.horizontalCenter
            width: scroll.width - 16
            spacing: panel.compact ? 3 : 6
            Item {
                width: parent.width
                height: panel.compact ? 34 : 40
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "3D Pipes"
                    color: panel.ink
                    font.pixelSize: 21
                    font.weight: Font.DemiBold
                }
                Action {
                    visible: panel.standalone
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 110
                    text: "Factory reset"
                    onClicked: panel.reset()
                }
                Text {
                    visible: !panel.standalone
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.pendingDefaults ? "Save pending" : "F1  ·  Hide"
                    font.pixelSize: 14
                    color: panel.gold
                }
            }
            Rectangle { width: parent.width; height: 1; color: panel.slate }
            Repeater {
                id: rows
                model: panel.fields
                Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: panel.current === index
                    width: form.width
                    height: panel.compact ? 40 : 45
                    Text {
                        id: title
                        text: row.modelData.label.replace(" (%)", "")
                        color: row.selected ? panel.gold : panel.ink
                        font.weight: row.selected ? Font.DemiBold : Font.Normal
                        font.pixelSize: 14
                    }
                    Text {
                        anchors.right: parent.right
                        text: panel.values[row.modelData.key] + (row.modelData.label.endsWith("(%)") ? "%" : "")
                        color: panel.gold
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }
                    Basic.Slider {
                        id: slider
                        focusPolicy: Qt.NoFocus
                        Accessible.name: title.text
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 24
                        leftPadding: 0
                        rightPadding: 0
                        from: row.modelData.min
                        to: row.modelData.max
                        stepSize: row.modelData.step
                        snapMode: Basic.Slider.SnapAlways
                        value: panel.values[row.modelData.key]
                        onPressedChanged: if (pressed) {
                            panel.held = ""
                            panel.select(row.index)
                        }
                        onMoved: panel.adjusted(row.modelData.key, Math.round(value))
                        background: Rectangle {
                            y: (slider.height - height)/2
                            width: slider.width
                            height: 4
                            color: panel.slate
                            radius: 2
                            Rectangle {
                                width: parent.width * slider.visualPosition
                                height: parent.height
                                color: row.selected ? panel.gold : "#82aee7"
                                radius: 2
                            }
                        }
                        handle: Rectangle {
                            x: slider.visualPosition * (slider.width - width)
                            y: (slider.height - height)/2
                            implicitWidth: 15
                            implicitHeight: 15
                            radius: 8
                            color: row.selected ? panel.gold : panel.ink
                            border.width: 2
                            border.color: row.selected ? "#ffe9ca" : "#a8c9f0"
                        }
                    }
                }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: [
                    "Changing the count starts a fresh network.",
                    "The pause and fade stay the same.",
                    "Start over once this much of the screen fills.",
                    "Shorter pipes change colour more often.",
                    "At 0%, pipes turn only when blocked.",
                    "From smooth elbows to all ball joints."
                ][panel.current]
                color: panel.ink
                font.pixelSize: 12
                wrapMode: Text.Wrap
            }
            Rectangle { width: parent.width; height: 1; color: panel.slate }
            Row {
                visible: panel.standalone
                width: parent.width
                spacing: 6
                Action { width: 79; text: "F3  Revert"; onClicked: panel.restore() }
                Action {
                    width: form.width - 147
                    text: panel.saved ? "✓  Saved" : "F2  Save as default"
                    highlight: true
                    onClicked: panel.saveDefault()
                }
                Action { width: 56; text: "Done"; onClicked: panel.done() }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: {
                    const keys = "↑ ↓  Select      ← →  Adjust      F1  Hide"
                    if (panel.standalone) return keys
                    if (panel.pendingDefaults === undefined)
                        return keys + "\nThis session only    ·    Esc  Unlock prompt"
                    const same = panel.pendingDefaults === JSON.stringify(panel.values)
                    return keys + "\nF2  " + (same ? "Cancel save" : "Save as default") + "      F3  Revert"
                        + (panel.pendingDefaults ? "\nWill be saved when you unlock" : "\nEsc  Unlock prompt")
                }
                lineHeight: 1.3
                color: "#a6bad6"
                font.pixelSize: 12
            }
        }
    }
}
