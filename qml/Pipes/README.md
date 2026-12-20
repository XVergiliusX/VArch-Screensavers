# 3D Pipes für VArch

Zwei glänzende Rohre wachsen auf schwarzem Grund. Sie biegen ab, verschwinden hinter anderen Rohren und tauchen weiter vorn wieder auf. Sobald das Netz dicht genug ist, blendet es aus. Die nächste Runde beginnt mit einer neuen Perspektive und anderen Farben.

[Beispiel aus der laufenden Szene](../../previews/Pipes.jpg) · [Videovorschau](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4) · [Installation](../../README.md#3d-pipes-installieren)

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml
```

**F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Szene und setzt sie wieder fort. **N** beginnt ein neues Netz. **Esc** schließt die Vorschau. Mit `qml6 Preview.qml -- --fullscreen` startest Du direkt im Vollbild. Die Vorschau sperrt die Sitzung nicht.

## QML-Szene

`Pipes.qml` stellt ein skalierbares Qt-Quick-Item ohne eigene Eingabehandler bereit. `Network.js` reserviert Punkte im Raum und plant die Wege. `Surface.js` berechnet die Perspektive, die Verdeckung und die Lichtreflexe. Alle drei Dateien bleiben im selben Ordner. Nur das eigenständige Vorschaufenster braucht zusätzlich `Preview.qml`. Getestet mit Qt 6.12.1. Die Szene benötigt weder Qt Quick 3D noch externe Grafiken oder Videos.

```qml
import QtQuick

Item {
    property bool playing: true

    Pipes {
        anchors.fill: parent
        playing: parent.playing
        pipeCount: 2
        joints: "mixed"
        speed: 5.2
    }
}
```

- `playing: false`, ein ausgeblendetes Item oder ein minimiertes Fenster stoppt das Wachstum.
- `pipeCount` wählt zwischen einem und sechs gleichzeitig wachsenden Rohren.
- `joints` bietet Bögen (`"elbows"`), Kugelgelenke (`"balls"`) oder beides (`"mixed"`).
- `speed` bestimmt die Strecke pro Rohr in Rasterabständen pro Sekunde.
- `seed` legt den Startwert für die Wege und die Perspektive fest. Ohne Vorgabe startet jede Vorschau zufällig.

## Ressourcen

Das Bild wird alle 50 Millisekunden aktualisiert. Die Kamera bleibt während einer Runde fest, damit die Szene nur die neuen Rohrstücke berechnen muss. Ein 64 × 64 Pixel großer Bildausschnitt wird immer wieder verwendet. Bereits gezeichnete Flächen bleiben im Canvas. Die Tiefenwerte liegen zeilenweise vor und werden mit jeder neuen Runde verworfen.

Die interne Auflösung ist auf rund 360.000 Pixel und höchstens 1280 Pixel pro Kante begrenzt. Bei 16∶9 zeichnet die Szene maximal 800 × 450 Pixel. Qt skaliert das Ergebnis auf die Fenstergröße. Dadurch bleibt die Berechnung auch bei einem 4K-Bildschirm begrenzt.

## Tests

```bash
/usr/lib/qt6/bin/qmllint Pipes.qml Preview.qml tests/tst_Pipes.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
