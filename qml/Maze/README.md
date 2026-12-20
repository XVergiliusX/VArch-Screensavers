# Maze für VArch

Eine automatische Fahrt durch ein Ziegellabyrinth im Stil der 1990er. Nach jeder Runde ändern sich Ganglängen und Seitenwege. Die erste Kreuzung bleibt gleich, damit der Wechsel während der Fahrt unsichtbar bleibt. Alle Texturen und Figuren sind eigene Grafiken. Die Windows-Datei wird weder mitgeliefert noch benötigt.

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml
```

**F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Fahrt oder setzt sie fort. **Esc** schließt die Vorschau. Für einen direkten Vollbildstart eignet sich `qml6 Preview.qml -- --fullscreen`. Die Vorschau sperrt die Sitzung nicht.

## QML-Szene

`Maze.qml` stellt ein skalierbares Qt-Quick-Item ohne eigene Eingabehandler bereit. Es nutzt `Maze.js` für die Wege und die Perspektive sowie die PNG-Dateien unter `textures/`. Die Dateien bleiben zusammen. Getestet mit Qt 6.12.1 unter VArch. Qt Quick 3D und zusätzliche Shader sind nicht erforderlich.

Beispiel für ein benachbartes QML-Dokument in einem Qt-Quick-Projekt

```qml
import QtQuick

Item {
    property bool playing: true
    Maze {
        anchors.fill: parent
        playing: parent.playing
        speed: 1.05
    }
}
```

Bei `playing: false` oder unsichtbarer Szene stoppt die Berechnung. `speed` misst die Geschwindigkeit in Gangbreiten pro Sekunde. Ein fester Startwert wie `seed: 2` macht die erste Runde reproduzierbar.

## Videovorschau

Die optionale [MP4-Vorschau](../../previews/Maze.mp4) zeigt eine feste 34-Sekunden-Runde. Die [Installation](../../README.md#maze-installieren) lädt nur die live berechnete QML-Szene mit ihren Texturen und dem Vorschaufenster.

## Tests

```bash
/usr/lib/qt6/bin/qmllint Maze.qml Preview.qml tests/tst_Maze.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
