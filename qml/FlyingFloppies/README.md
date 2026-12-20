# Flying Floppies für VArch

Bunte 3½-Zoll-Disketten fliegen auf mechanischen Flügeln schräg durch die Nacht. Die größeren ziehen schneller vorbei, und jedes Flügelpaar schlägt in seinem eigenen Takt. Wer genau hinsieht, entdeckt kleine Aufkleber auf den Etiketten.

[![Bunte Disketten mit beweglichen Metallflügeln vor schwarzem Hintergrund.](../../previews/FlyingFloppies.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

[Installation](../../README.md#flying-floppies-installieren) · [45 Sekunden in Echtzeit ansehen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --fullscreen
```

Ohne `-- --fullscreen` startet die Vorschau im Fenster. **Esc** schließt sie, **F11** wechselt zwischen Fenster und Vollbild. Mit der **Leertaste** pausierst Du die Szene. **N** mischt die Flugbahnen neu und startet die Wartezeiten für die seltenen Disketten von vorn. Die Vorschau sperrt die Sitzung nicht.

## Ablauf

Sieben Gehäusefarben sind von Anfang an dabei. Gelegentlich fliegt eine goldene Diskette mit glänzenden Flügeln durchs Bild. Noch seltener kommt eine große 5¼-Zoll-Diskette vorbei. Beide Varianten fliegen wie die anderen vom Bildrand herein.

## Einbettung und Ressourcen

`FlyingFloppies.qml` stellt ein Qt-Quick-Item ohne eigene Eingabehandler bereit. Mit `playing` lässt sich die Wiedergabe pausieren. Der Startwert `seed` bestimmt die erste Anordnung. Nur das eigenständige Fenster `Preview.qml` verarbeitet Tastendrücke.

`Flight.js` verteilt die Disketten auf parallele Flugbahnen. Bei 16∶9 sind es 15 Disketten einschließlich der gerade außerhalb des Bildes fliegenden Exemplare. Nach jedem Durchflug werden dieselben Objekte wiederverwendet. Alle Disketten teilen sich zwei Pixelgrafiken. `disks.png` enthält die Gehäuse und `wings.png` jeweils 16 Bewegungsphasen für silberne und goldene Flügel.

Ein gemeinsamer Timer aktualisiert die Szene alle 60 Millisekunden. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt er. Die Szene funktioniert offline mit Qt Quick. Die Videovorschau ist separat.

Im Full-HD-Test auf Intel-Grafik mit OpenGL benötigte der Testprozess in 70 Sekunden mit zehn erzwungenen Neustarts im Mittel rund 3,4 % eines CPU-Kerns und 97 MiB RSS. Das waren etwa 8 MiB mehr als bei einer leeren Qt-Szene. Die Flugbahnen wurden zusätzlich für je zwei Stunden bei fünf Seitenverhältnissen simuliert. Ein mehrstündiger Grafiktest in der gesperrten Sitzung steht aus.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint FlyingFloppies.qml Preview.qml tests/tst_FlyingFloppies.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
