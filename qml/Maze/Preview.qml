import QtQuick

Window {
    id: preview
    title: "VArch · Maze"
    width: 960
    height: 540
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed

    Maze {
        id: maze
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: preview.close()
        Keys.onSpacePressed: playing = !playing
        Keys.onPressed: event => {
            if (event.key === Qt.Key_F11) {
                event.accepted = true
                if (preview.visibility === Window.FullScreen) preview.showNormal()
                else preview.showFullScreen()
            }
        }
    }
}
