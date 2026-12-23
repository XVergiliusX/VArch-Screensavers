import QtQuick

Window {
    id: preview
    title: "VArch · Maze"
    width: 960
    height: 540
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed
    onActiveChanged: if (!active) maze.clearControls()

    function direction(key: int): string {
        switch (key) {
        case Qt.Key_W: case Qt.Key_Up: return "forward"
        case Qt.Key_S: case Qt.Key_Down: return "back"
        case Qt.Key_A: case Qt.Key_Left: return "left"
        case Qt.Key_D: case Qt.Key_Right: return "right"
        default: return ""
        }
    }

    Maze {
        id: maze
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: preview.close()
        Keys.onPressed: event => {
            if (event.isAutoRepeat) return
            if (event.key === Qt.Key_F1) {
                playing = true
                gameMode = !gameMode
            } else if (event.key === Qt.Key_F11) {
                if (preview.visibility === Window.FullScreen) preview.showNormal()
                else preview.showFullScreen()
            } else if (event.key === Qt.Key_Space) {
                playing = !playing
            } else if (gameMode && preview.direction(event.key)) {
                gameAction(preview.direction(event.key), true)
            } else return
            event.accepted = true
        }
        Keys.onReleased: event => {
            if (gameMode && !event.isAutoRepeat && preview.direction(event.key)) {
                gameAction(preview.direction(event.key), false)
                event.accepted = true
            }
        }
    }
}
