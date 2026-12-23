pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic as Basic
import "Night.js" as Night

Rectangle {
    id: panel
    required property var values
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
            spacing: panel.compact ? 5 : 9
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
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 77
                    text: "Defaults"
                    onClicked: panel.reset()
                }
            }
            Rectangle { width: parent.width; height: 1; color: panel.slate }
            Repeater {
                model: Night.controls()
                Item {
                    id: row
                    required property var modelData
                    readonly property string key: modelData.key
                    width: form.width
                    height: panel.compact ? 42 : 48
                    Text {
                        id: title
                        text: row.modelData.label.split(" (")[0]
                        color: panel.ink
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
                        Keys.onLeftPressed: setStep(panel.values[row.key] - spec.step)
                        Keys.onRightPressed: setStep(panel.values[row.key] + spec.step)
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
                                color: "#82aee7"
                                radius: 2
                            }
                        }
                        handle: Rectangle {
                            x: slider.visualPosition * (slider.width - width)
                            y: (slider.height - height)/2
                            implicitWidth: 15
                            implicitHeight: 15
                            radius: 8
                            color: slider.pressed ? panel.gold : panel.ink
                            border.width: 2
                            border.color: slider.activeFocus ? panel.gold : "#a8c9f0"
                        }
                    }
                }
            }
            Rectangle { width: parent.width; height: 1; color: panel.slate }
            Row {
                width: parent.width
                spacing: 8
                Action { width: (form.width-16)/3; text: "Meteor"; onClicked: panel.meteor() }
                Action { width: (form.width-16)/3; text: "Replay"; onClicked: panel.replay() }
                Action { width: (form.width-16)/3; text: "Done"; highlight: true; onClicked: panel.done() }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "S  Settings     N  New city     F11  Full screen"
                color: "#a6bad6"
                font.pixelSize: 12
            }
        }
    }
}
