pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import "Flight.js" as Flight

Window {
    id: preview
    title: "VArch · Flying Floppies"
    width: 1280
    height: 720
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed

    Settings {
        id: profile
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
                  + "/varch/screensavers/FlyingFloppies-preview.ini"
    }
    Component.onCompleted: {
        try {
            flock.saverSettings = Flight.options(JSON.parse(profile.value("values", "{}")))
        } catch (e) {
            flock.saverSettings = Flight.options({})
        }
    }

    FlyingFloppies {
        id: flock
        anchors.fill: parent
        focus: true
        standalone: true
        gameMode: Qt.application.arguments.includes("--settings")
        onSavePreview: {
            profile.setValue("values", JSON.stringify(config))
            profile.sync()
            saverSettings = config
            saved = true
        }
        function direction(key: int): string {
            switch (key) {
            case Qt.Key_Up: return "forward"
            case Qt.Key_Down: return "back"
            case Qt.Key_Left: return "left"
            case Qt.Key_Right: return "right"
            default: return ""
            }
        }
        onActiveFocusChanged: if (!activeFocus) gameAction("cancel", true)
        Keys.onEscapePressed: preview.close()
        Keys.onPressed: event => {
            event.accepted = true
            if (event.isAutoRepeat) return
            const action = direction(event.key)
            if (event.key === Qt.Key_F11) {
                if (preview.visibility === Window.FullScreen) preview.showNormal()
                else preview.showFullScreen()
            } else if (event.key === Qt.Key_Space) playing = !playing
            else if (event.key === Qt.Key_N) seed = Math.floor(Math.random() * 0x7fffffff)
            else if (event.key === Qt.Key_F1 || event.key === Qt.Key_S) gameMode = !gameMode
            else if (gameMode && action) gameAction(action, true)
            else if (gameMode && event.key === Qt.Key_F2) savePreview()
            else if (gameMode && event.key === Qt.Key_F3) gameAction("restore", true)
            else if (gameMode && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) gameMode = false
            else event.accepted = false
        }
        Keys.onReleased: event => {
            const action = direction(event.key)
            if (!action || !gameMode) return
            if (!event.isAutoRepeat) gameAction(action, false)
            event.accepted = true
        }
    }
}
