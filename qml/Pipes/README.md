# 3D Pipes für VArch

Zwei glänzende Rohre wachsen auf schwarzem Grund. Sie biegen ab, verschwinden hinter anderen Rohren und tauchen weiter vorn wieder auf. Sobald das Netz dicht genug ist, blendet es aus. Die nächste Runde beginnt mit einer neuen Perspektive und anderen Farben.

[Beispiel aus der laufenden Szene](../../previews/Pipes.jpg) · [Videovorschau](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4) · [Installation](../../README.md#3d-pipes-installieren)

## Sechs Regler

In VArch öffnest Du **Appearance → Screensaver → Pipes** und klickst auf das Zahnrad oder drückst **S**. Mit **Save as default** speicherst Du die Startwerte für Einzelwiedergabe und Mix. **Factory reset** setzt die Regler im Dialog zurück.

| Regler | Bereich | Standard | Wirkung |
| --- | --- | --- | --- |
| Starting pipes | 1–6 | 2 | So viele Rohre wachsen gleichzeitig. Eine Änderung startet den Aufbau neu. |
| Growth speed | 5–600 % | 100 % | Bei 100 % legt jedes Rohr pro Sekunde 5,2 Rasterabstände zurück. |
| Fill level | 2–90 % | 45 % | Eine neue Runde beginnt, sobald die Rohre diesen Anteil der Bildfläche bedecken oder der Platz ausgeht. Überlappungen zählen nur einmal. |
| Max pipe length | 3–300 Schritte | 107 | Jedes Rohr bekommt zufällig zwischen der Hälfte und dem ganzen Wert. In einer Sackgasse endet es früher. Das nächste Rohr beginnt in einer neuen Farbe. |
| Bend frequency | 0–100 % | 40 % | Bei 0 % biegt ein Rohr nur vor Hindernissen ab. Bei 100 % nimmt es jede mögliche Kurve. |
| Ball joints | 0–100 % | 23 % | Bei 0 % sind alle Kurven glatt, bei 100 % sitzt an jeder Ecke eine Kugel. |

Sobald das Netz fertig ist, bleibt es eine halbe Sekunde sichtbar und blendet in 0,42 Sekunden aus. Diese Zeiten sind bei jeder Wachstumsgeschwindigkeit gleich.

Für lange, gerade Leitungen probiere **1** Startrohr, **300** Schritte und **0 %** Kurven. Für ein buntes Gewirr nimm **6** Startrohre, **32** Schritte, **70 %** Kurven und **60 %** Kugeln. Mit **2 %** Füllgrad kannst Du die Perspektiven im schnellen Wechsel sehen.

## Live einstellen mit F1

**F1** öffnet die Regler. Wähle mit **↑/↓** eine Zeile und ändere mit **←/→** den Wert. Halte die Taste für größere Schritte gedrückt. Das Netz wächst weiter. Änderungen an Länge, Kurven und Gelenken wirken auf den weiteren Verlauf. **F1** oder **Enter** blendet das Menü aus.

Ohne Speichern gelten die Änderungen für diesen Lauf. **F2** im Menü merkt einen Schnappschuss der Werte als neuen Standard vor. Drückst Du **F2** bei gleichen Werten erneut, entfällt die Vormerkung. Bei anderen Werten ersetzt Du sie. **F3** lädt die Startwerte und lässt eine Vormerkung bestehen. **Esc** führt zur Passworteingabe. VArch speichert vorgemerkte Werte nach dem erfolgreichen Entsperren automatisch. Die Sitzung bleibt während der Bedienung gesperrt.

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --settings
```

**F1** oder **S** zeigt die Regler auch in der Vorschau. Hier funktioniert zusätzlich die Maus. **F2** speichert sofort im separaten Profil `$XDG_CONFIG_HOME/varch/screensavers/Pipes-preview.ini` (üblicherweise unter `~/.config`). **F3** lädt die gespeicherten Vorschauwerte.

**F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Szene und setzt sie wieder fort. **N** beginnt ein neues Netz. **Esc** schließt die Vorschau. Mit `qml6 Preview.qml -- --fullscreen` startest Du direkt im Vollbild. Die Vorschau sperrt die Sitzung nicht.

## QML-Szene

`Pipes.qml` stellt ein skalierbares Qt-Quick-Item ohne eigene Eingabehandler bereit. `Network.js` reserviert Punkte im Raum und plant die Wege. `Surface.js` berechnet die Perspektive, die Verdeckung und die Lichtreflexe. `PipeSettings.qml` stellt das F1-Menü bereit. `settings.json` beschreibt dieselben Regler für die Galerie. Alle fünf Dateien bleiben im selben Ordner. Das eigenständige Vorschaufenster verwendet zusätzlich `Preview.qml`. Getestet mit Qt 6.12.1. Die Szene benötigt weder Qt Quick 3D noch externe Grafiken oder Videos.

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
- `saverSettings` übernimmt die Startwerte im Format der Galerie. Ohne eigene Vorgabe folgen `pipeCount` und `speed` den Reglern.
- `pipeCount` wählt zwischen einem und sechs gleichzeitig wachsenden Rohren.
- `joints` bietet Bögen (`"elbows"`), Kugelgelenke (`"balls"`) oder beides (`"mixed"`).
- `speed` bestimmt die Strecke pro Rohr in Rasterabständen pro Sekunde.
- `seed` legt den Startwert für die Wege und die Perspektive fest. Ohne Vorgabe startet jede Vorschau zufällig.

## Ressourcen

Das Bild wird alle 50 Millisekunden aktualisiert. Die Kamera bleibt während einer Runde fest, damit die Szene nur die neuen Rohrstücke berechnen muss. Ein 32 × 32 Pixel großer Bildausschnitt wird immer wieder verwendet. Bereits gezeichnete Flächen bleiben im Canvas. Die Tiefenwerte liegen zeilenweise vor und werden mit jeder neuen Runde verworfen.

Die interne Auflösung ist auf rund 360.000 Pixel und höchstens 1280 Pixel pro Kante begrenzt. Bei 16∶9 zeichnet die Szene maximal 800 × 450 Pixel. Ab vier gleichzeitig wachsenden Rohren sinkt die interne Auflösung schrittweise bis auf rund 566 × 318 Pixel bei sechs Rohren. Qt skaliert das Ergebnis auf die Fenstergröße. Dadurch bleibt die Berechnung auch bei einem 4K-Bildschirm begrenzt.

## Tests

```bash
/usr/lib/qt6/bin/qmllint *.qml tests/*.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
