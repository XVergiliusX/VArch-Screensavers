# Starry Night für VArch

Zuerst sind da nur ein paar Sterne. Dann gehen weit unten die ersten Fenster an. Nach und nach zeichnen sich Wohnhäuser und Hochhäuser vor dem Nachthimmel ab. Über den höchsten Dächern blinken rote Lichter. Gelegentlich zieht eine Sternschnuppe vorbei.

[![Einzelne Fenster bilden die Skyline unter einem Sternenhimmel.](../../previews/StarryNight.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

[Installation](../../README.md#starry-night-installieren) · [90 Sekunden in Echtzeit ansehen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

Die Szene ist eine eigene Umsetzung nach dem Vorbild von Starry Night aus After Dark. Qt Quick zeichnet sämtliche Lichter zur Laufzeit. Für die Wiedergabe brauchst Du weder Bilddateien noch ein Video oder eine Internetverbindung.

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --fullscreen
```

Ohne `-- --fullscreen` startet die Vorschau im Fenster. **Esc** schließt sie, **F11** wechselt zwischen Fenster und Vollbild. Mit der **Leertaste** pausierst Du die Szene. **N** erzeugt eine neue Stadt. Die Vorschau sperrt die Sitzung nicht.

## Ablauf

In der ersten Minute erscheinen die Sterne und Fenster einzeln und in zufälliger Reihenfolge. Danach funkeln Sterne weiter und in einzelnen Zimmern gehen die Lichter an oder aus. Die erste Sternschnuppe erscheint nach 24 bis 42 Sekunden. Zwischen den weiteren Flügen vergehen jeweils 45 bis 100 Sekunden. Alle fünf Minuten blendet die Stadt aus und eine neue Nacht beginnt.

## Einbettung und Ressourcen

`StarryNight.qml` stellt ein skalierbares Qt-Quick-Item bereit. Mit `playing` lässt sich die Szene anhalten. Der Startwert `seed` bestimmt die Anordnung der Häuser und Sterne. Nur das eigenständige Fenster `Preview.qml` verarbeitet Tastendrücke.

`Night.js` berechnet die Lichter einer Stadt einmal und mischt sie. Der Canvas bewahrt die bereits gesetzten Punkte. Bei 16∶9 zeichnet er mit 800 × 450 Pixeln, bei breiteren Bildschirmen mit bis zu 1200 × 450 Pixeln. Nach dem Aufbau ändert die Szene fünfmal pro Sekunde nur wenige Punkte. Für eine Sternschnuppe bewegt Qt eine Sekunde lang eine separate Leuchtspur mit 25 Bildern pro Sekunde. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt der Timer.

Im Grafiktest bei 1920 × 1080 auf Intel-Grafik mit OpenGL benötigte der Testprozess in 70 Sekunden mit zehn erzwungenen Neustarts im Mittel rund 1,8 % eines CPU-Kerns. Der Speicher lag bei rund 102 MiB RSS, etwa 13 MiB über einer leeren Qt-Szene. Ein separater Test mit 300 beschleunigten Stadtwechseln zeigte keinen fortlaufenden Speicheranstieg. Ein mehrstündiger Betrieb in der gesperrten Sitzung wurde nicht getestet.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint StarryNight.qml Preview.qml tests/tst_StarryNight.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
