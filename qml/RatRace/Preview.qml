pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import "Race.js" as Race

Window {
    id: preview
    title: "VArch · Rat Race"
    width: 1280
    height: 720
    color: "black"
    visible: true
    visibility: Qt.application.arguments.includes("--fullscreen") ? Window.FullScreen : Window.Windowed

    Settings {
        id: profile
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
                  + "/varch/screensavers/RatRace-preview.ini"
    }
    Component.onCompleted: {
        try {
            track.saverSettings = {roster: Race.roster(JSON.parse(profile.value("roster","{}")))}
        } catch (e) { track.saverSettings = ({}) }
        track.gameMode = Qt.application.arguments.includes("--settings")
    }

    RatRace {
        id: track
        anchors.fill: parent
        standalone: true
        onActivity: if (gameMode) idle.restart()
        Timer {
            id: idle
            interval: 60000
            running: track.gameMode
            onTriggered: track.toggleMenu()
        }
        HoverHandler {
            property point last: Qt.point(-1,-1)
            onPointChanged: {
                const moved = last.x >= 0 && (point.position.x !== last.x || point.position.y !== last.y)
                last = point.position
                if (!moved) return
                if (track.gameMode) idle.restart()
                else if (preview.visibility === Window.FullScreen) preview.close()
            }
        }
        onSavePool: data => {
            profile.setValue("roster",JSON.stringify(data))
            profile.sync()
            track.saverSettings = {roster: data}
        }
        focus: true
        Keys.onPressed: event => {
            const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter
            const arrow = event.key === Qt.Key_Left || event.key === Qt.Key_Right
                       || event.key === Qt.Key_Up || event.key === Qt.Key_Down
            if (event.modifiers !== Qt.NoModifier
                    && !((enter || arrow) && event.modifiers === Qt.KeypadModifier)) return
            if (enter || (arrow && !track.gameMode)) {
                event.accepted = true
                if (event.isAutoRepeat) return
                if (!track.gameMode) preview.close()
                else if (track.gameConfirm() === "close") track.toggleMenu()
                return
            }
            switch (event.key) {
            case Qt.Key_Space:
                if (!event.isAutoRepeat) track.togglePause()
                break
            case Qt.Key_N:
                if (!event.isAutoRepeat && !track.gameMode) track.seed = Math.floor(Math.random()*0x7fffffff)
                break
            case Qt.Key_Up: track.gameAction("forward",true); break
            case Qt.Key_Down: track.gameAction("back",true); break
            case Qt.Key_Left: track.gameAction("left",true); break
            case Qt.Key_Right: track.gameAction("right",true); break
            default: return
            }
            event.accepted = true
        }
    }
    Shortcut {
        sequence: "F1"
        autoRepeat: false
        onActivated: track.toggleMenu()
    }
    Shortcut {
        sequence: "Esc"
        autoRepeat: false
        onActivated: {
            if (track.gameMode) track.toggleMenu()
            else preview.close()
        }
    }
    Shortcut {
        sequence: "F11"
        autoRepeat: false
        onActivated: {
            if (preview.visibility === Window.FullScreen) preview.showNormal()
            else preview.showFullScreen()
        }
    }
}
