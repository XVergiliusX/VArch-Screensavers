import QtQuick

Window {
    id: preview
    title: "VArch · Flying Floppies"
    width: 1280
    height: 720
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed

    FlyingFloppies {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: preview.close()
        Keys.onSpacePressed: playing = !playing
        Keys.onPressed: event => {
            if (event.key === Qt.Key_F11) {
                event.accepted = true
                if (preview.visibility === Window.FullScreen) preview.showNormal()
                else preview.showFullScreen()
            } else if (event.key === Qt.Key_N) {
                event.accepted = true
                seed = Math.floor(Math.random() * 0x7fffffff)
            }
        }
    }
}
