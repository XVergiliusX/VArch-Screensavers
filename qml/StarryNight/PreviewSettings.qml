pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic
import "Night.js" as Night

Rectangle {
    id: panel
    required property var values
    property bool keyboardOnly: false
    property bool saved: false
    property var pendingDefaults: undefined
    signal saveDefault()
    signal restore()
    readonly property var fields: Night.controls()
    property int current: 0
    property string held: ""
    property int repeats: 0
    focus: !keyboardOnly
    function select(index: int) {
        current = index
        const row = rows.itemAt(index)
        if (!row) return
        if (row.y < scroll.contentY) scroll.contentY = row.y
        else if (row.y+row.height > scroll.contentY+scroll.height)
            scroll.contentY = row.y+row.height-scroll.height
    }
    function nudge() {
        const field = fields[current]
        const steps = (field.max-field.min)/field.step
        const distance = repeats < 4 ? 1 : Math.max(1,Math.ceil(steps/(repeats < 10 ? 90 : 30)))
        const delta = (held === "left" ? -1 : 1)*distance*field.step
        const next = Math.max(field.min,Math.min(field.max,values[field.key]+delta))
        if (next !== values[field.key]) adjusted(field.key, next)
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
    // The standalone window uses the same four actions as the locked scene.
    function arrow(key: int): string {
        switch (key) {
        case Qt.Key_Up: return "forward"
        case Qt.Key_Down: return "back"
        case Qt.Key_Left: return "left"
        case Qt.Key_Right: return "right"
        default: return ""
        }
    }
    Keys.onPressed: event => {
        const action = arrow(event.key)
        if (!action || keyboardOnly) return
        if (!event.isAutoRepeat) control(action,true)
        event.accepted = true
    }
    Keys.onReleased: event => {
        const action = arrow(event.key)
        if (!action || keyboardOnly) return
        if (!event.isAutoRepeat) control(action,false)
        event.accepted = true
    }
    onActiveFocusChanged: if (!activeFocus) held = ""
    signal adjusted(string key, int value)
    signal reset()
    signal meteor()
    signal replay()
    signal done()
    readonly property color ink: "#eef4ff"
    readonly property color gold: "#ffcd86"
    readonly property color slate: "#25354e"
    readonly property bool compact: height < 554
    color: "#0d1422"
    border.color: "#35445d"
    radius: 14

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
                height: panel.compact ? 36 : 45
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Starry Night"
                    color: panel.ink
                    font.pixelSize: 21
                    font.weight: Font.DemiBold
                }
                Action {
                    visible: !panel.keyboardOnly
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 109
                    text: "Factory reset"
                    onClicked: panel.reset()
                }
                Text {
                    visible: panel.keyboardOnly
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
                    readonly property string key: modelData.key
                    width: form.width
                    height: panel.compact ? 42 : 48
                    Text {
                        id: title
                        text: row.modelData.label.split(" (")[0]
                        color: row.selected ? panel.gold : panel.ink
                        font.weight: row.selected ? Font.DemiBold : Font.Normal
                        font.pixelSize: 14
                    }
                    Text {
                        anchors.right: parent.right
                        text: panel.values[row.key] + (row.key === "revealTime" ? " s" : "%")
                        color: panel.gold
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }
                    Basic.Slider {
                        id: slider
                        focusPolicy: Qt.NoFocus
                        onPressedChanged: if (pressed) {
                            panel.held = ""
                            panel.select(row.index)
                        }
                        Accessible.name: title.text
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 28
                        leftPadding: 0
                        rightPadding: 0
                        // Reserve the middle 60% of travel for the interval between the two marks.
                        readonly property var spec: row.modelData
                        readonly property var stops: spec.marks ? [spec.min, ...spec.marks, spec.max] : []
                        readonly property var ticks: [0, 0.2, 0.8, 1]
                        function convert(v: real, a: var, b: var): real {
                            const i = v <= a[1] ? 0 : v <= a[2] ? 1 : 2
                            return b[i] + (v-a[i]) / (a[i+1]-a[i]) * (b[i+1]-b[i])
                        }
                        function setStep(raw: real) {
                            const steps = Math.round((raw-spec.min)/spec.step)
                            const next = Math.max(spec.min,Math.min(spec.max,spec.min + steps*spec.step))
                            panel.adjusted(row.key, Math.round(next))
                        }
                        from: 0
                        to: spec.marks ? 1 : Math.round((spec.max-spec.min)/spec.step)
                        stepSize: spec.marks ? 0 : 1
                        snapMode: Basic.Slider.SnapAlways
                        value: spec.marks ? convert(panel.values[row.key], stops, ticks) : Math.round((panel.values[row.key]-spec.min)/spec.step)
                        onMoved: {
                            if (!spec.marks) {
                                setStep(spec.min + value*spec.step)
                                return
                            }
                            // A single pixel beyond the upper mark can span several steps.
                            const travel = Math.max(1,availableWidth-handle.width)
                            for (let i=1; i<=2; ++i) {
                                if (Math.abs(value-ticks[i])*travel <= 1.5) {
                                    setStep(stops[i])
                                    return
                                }
                            }
                            setStep(convert(value,ticks,stops))
                        }
                        Repeater {
                            model: slider.spec.marks ? 2 : 0
                            Rectangle {
                                required property int index
                                width: 2
                                height: 19
                                x: Math.round(slider.leftPadding + slider.handle.width/2
                                    + (slider.availableWidth-slider.handle.width)*slider.ticks[index+1] - width/2)
                                y: Math.round((slider.height-height)/2)
                                color: panel.ink
                                radius: 1
                            }
                        }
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
            Rectangle { width: parent.width; height: 1; color: panel.slate }
            Row {
                visible: !panel.keyboardOnly
                width: parent.width
                spacing: 8
                Action { width: (form.width-8)/2; text: "F3  Revert"; onClicked: panel.restore() }
                Action {
                    width: (form.width-8)/2
                    text: panel.saved ? "✓  Saved" : "F2  Save as default"
                    highlight: true
                    onClicked: panel.saveDefault()
                }
            }
            Row {
                visible: !panel.keyboardOnly
                width: parent.width
                spacing: 8
                Action { width: (form.width-16)/3; text: "Meteor"; onClicked: panel.meteor() }
                Action { width: (form.width-16)/3; text: "Replay"; onClicked: panel.replay() }
                Action { width: (form.width-16)/3; text: "Done"; onClicked: panel.done() }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: {
                    const keys = "↑ ↓  Select      ← →  Adjust      F1  Hide"
                    if (!panel.keyboardOnly) return keys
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
