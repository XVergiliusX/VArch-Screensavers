# Maze für VArch

Eine automatische Fahrt durch ein Ziegellabyrinth im Stil der 1990er. Nach jeder Runde ändern sich Ganglängen und Seitenwege. Die erste Kreuzung bleibt gleich, damit der Wechsel während der Fahrt unsichtbar bleibt. Alle Texturen und Figuren sind eigene Grafiken. Die Windows-Datei wird weder mitgeliefert noch benötigt.

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml
```

**F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Fahrt oder setzt sie fort. **Esc** schließt die Vorschau. Für einen direkten Vollbildstart eignet sich `qml6 Preview.qml -- --fullscreen`. Die Vorschau sperrt die Sitzung nicht.

## Die geheime Tür

**F1** hält die automatische Fahrt an und übergibt Dir die Kamera an der aktuellen Stelle. Die Kamera richtet sich zur nächsten Gangachse aus. Ein Tastendruck bewegt Dich um ein Feld oder dreht Dich um 90 Grad. Zum Weitergehen kannst Du die Taste gedrückt halten.

| Taste | Aktion |
| --- | --- |
| **W** oder **↑** | Vorwärts gehen und die geheime Tür durchschreiten |
| **S** oder **↓** | Rückwärts gehen |
| **A** oder **←** | Nach links drehen |
| **D** oder **→** | Nach rechts drehen |
| **F1** | Zwischen Spiel und automatischer Fahrt wechseln |

In jedem Labyrinth liegt eine Tür abseits der automatischen Route. Sie ist nur im Spiel sichtbar. Nach dem Durchgang beginnt ein neues Labyrinth im Spielmodus. Beim Zurückschalten geht die Fahrt an der pausierten Stelle des aktuellen Labyrinths weiter. Im Stillstand ruht die Kamera.

In VArch öffnet **S** die Tastenübersicht über die Galerie. Im gesperrten Bildschirmschoner mit Spielunterstützung zeigen **Esc** oder ein Klick die Passworteingabe. Die Sitzung bleibt während des Spiels gesperrt.

## QML-Szene

`Maze.qml` stellt ein skalierbares Qt-Quick-Item ohne eigene Eingabehandler bereit. Es nutzt `Maze.js` für die Wege und die Perspektive sowie die Grafiken unter `textures/`. Die Tastenhilfe für VArch steht in `settings.json`. Die Dateien bleiben zusammen. Getestet mit Qt 6.12.1 unter VArch. Qt Quick 3D und zusätzliche Shader sind nicht erforderlich.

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

Für interaktive Wiedergabe setzt der umgebende Bildschirm `gameMode` und ruft `gameAction(action, down)` bei Druck und Loslassen auf. Die vier Befehle heißen `forward`, `back`, `left` und `right`. Das Vorschaufenster verarbeitet die Tasten selbst. Die VArch-Galerie bleibt bei der automatischen Vorschau.

## Videovorschau

Die optionale [MP4-Vorschau](../../previews/Maze.mp4) zeigt eine feste 34-Sekunden-Runde. Die [Installation](../../README.md#maze-installieren) lädt nur die live berechnete QML-Szene mit ihren Texturen und dem Vorschaufenster.

## Tests

```bash
/usr/lib/qt6/bin/qmllint Maze.qml Preview.qml tests/tst_Maze.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
