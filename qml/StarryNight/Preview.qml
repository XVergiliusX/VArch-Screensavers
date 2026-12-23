pragma ComponentBehavior: Bound
import QtQuick
import "Night.js" as Night

Window {
    id: preview
    title: "VArch · Starry Night"
    width: 1280
    height: 720
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed
    property bool editing: Qt.application.arguments.includes("--settings")
    property var values: Night.options({})

    function change(key: string, value: int) {
        const updated = Object.assign({}, values)
        updated[key] = value
        values = updated
        if (!refresh.running) refresh.start()
    }
    function applyValues() {
        refresh.stop()
        city.saverSettings = values
    }
    function replay() {
        applyValues()
        editing = false
        city.playing = true
        city.restart()
    }
    function shoot() {
        if (refresh.running) applyValues()
        city.playing = true
        // Let any pending change to the canvas finish first.
        launch.restart()
    }
    Timer { id: refresh; interval: 85; onTriggered: preview.applyValues() }
    Timer {
        id: launch
        interval: 100
        onTriggered: city.showMeteor(true)
    }
    Shortcut { sequence: "Esc"; onActivated: preview.close() }
    Shortcut { sequence: "Space"; onActivated: city.playing = !city.playing }
    Shortcut { sequence: "N"; onActivated: city.seed = Math.floor(Math.random() * 0x7fffffff) }
    Shortcut { sequence: "S"; onActivated: preview.editing = !preview.editing }
    Shortcut { sequence: "M"; onActivated: preview.shoot() }
    Shortcut { sequence: "R"; onActivated: preview.replay() }
    Shortcut {
        sequence: "F11"
        onActivated: {
            if (preview.visibility === Window.FullScreen) preview.showNormal()
            else preview.showFullScreen()
        }
    }

    StarryNight {
        id: city
        anchors.fill: parent
        showComplete: preview.editing
    }
    Loader {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 14
        width: Math.min(320, Math.max(100, preview.width - 28))
        height: Math.max(100, Math.min(574, preview.height - 28))
        active: preview.editing
        sourceComponent: PreviewSettings {
            values: preview.values
            onAdjusted: (key, value) => preview.change(key, value)
            onReset: {
                preview.values = Night.options({})
                preview.applyValues()
            }
            onReplay: preview.replay()
            onMeteor: preview.shoot()
            onDone: preview.editing = false
        }
    }
}
