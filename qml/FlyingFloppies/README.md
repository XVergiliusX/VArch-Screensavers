# Flying Floppies für VArch

Bunte 3½-Zoll-Disketten fliegen auf mechanischen Flügeln schräg durch die Nacht. Jede fliegt in ihrem eigenen Tempo. Gelegentlich rauscht eine mit besonders schnellem Flügelschlag durch den Vordergrund. Wer genau hinsieht, entdeckt kleine Aufkleber auf den Etiketten.

[![Bunte Disketten mit beweglichen Metallflügeln vor schwarzem Hintergrund.](../../previews/FlyingFloppies.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

[Installation](../../README.md#flying-floppies-installieren) · [45 Sekunden in Echtzeit ansehen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

## Drei Regler

In VArch findest Du sie unter **Appearance → Screensaver → FlyingFloppies** am Zahnrad. **Save as default** legt die Startwerte für Einzelwiedergabe und Mix fest.

| Regler | Bereich | Standard | Wirkung |
| --- | --- | --- | --- |
| Flight speed | 10–300 % | 100 % | Grundtempo des Schwarms. Die größeren Disketten sind meist etwas schneller. |
| Speed variation | 0–80 % | 35 % | Bei jedem neuen Flug bekommt die Diskette einen zufälligen Zu- oder Abschlag. Bei 0 % bleibt das Tempo ihrer Flugbahn erhalten. |
| Fast flybys | 0–500 % | 100 % | Häufigkeit der schnellen Durchflüge. Bei 0 % kommt keine weitere schnelle Diskette. Eine bereits gestartete fliegt zu Ende. |

Bei den Standardwerten startet der erste schnelle Durchflug nach etwa 9 bis 18 Sekunden. Eine einzelne Diskette fliegt in rund drei Sekunden durch den Vordergrund. Danach vergehen 25 bis 65 Sekunden bis zum nächsten Start. Bei 500 % verkürzt sich diese Pause auf 5 bis 13 Sekunden.

**F1** öffnet die Regler während des Flugs. **↑/↓** wählt einen Regler, **←/→** ändert den Wert. Halte die Taste für größere Schritte gedrückt. **F1** oder **Enter** blendet das Menü aus. Ohne Speichern gelten Änderungen für diesen Lauf.

Mit **F2** im Menü merkst Du die aktuellen Werte als neuen Standard vor. Dieselben Werte erneut mit **F2** zu bestätigen hebt die Vormerkung auf. Bei geänderten Werten ersetzt **F2** die Vormerkung. **F3** holt die Startwerte zurück und lässt eine Vormerkung bestehen. **Esc** führt zur Passworteingabe. VArch speichert vorgemerkte Werte nach dem erfolgreichen Entsperren automatisch.

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --fullscreen
```

**F1** oder **S** öffnet die Regler auch in der Vorschau. Dort kannst Du sie zusätzlich mit der Maus bedienen. **F2** speichert sofort unter `$XDG_CONFIG_HOME/varch/screensavers/FlyingFloppies-preview.ini` (üblicherweise unter `~/.config`). **F3** holt die Vorschauwerte zurück.

Ohne `-- --fullscreen` startet die Vorschau im Fenster. **Esc** schließt sie, **F11** wechselt zwischen Fenster und Vollbild. Mit der **Leertaste** pausierst Du die Szene. **N** mischt die Flugbahnen neu und startet die Wartezeiten für die seltenen Disketten von vorn. Die Vorschau sperrt die Sitzung nicht.

## Ablauf

Sieben Gehäusefarben sind von Anfang an dabei. Gelegentlich fliegt eine goldene Diskette mit glänzenden Flügeln durchs Bild. Noch seltener kommt eine große 5¼-Zoll-Diskette vorbei. Beide Varianten fliegen wie die anderen vom Bildrand herein.

## Einbettung und Ressourcen

`FlyingFloppies.qml` stellt ein Qt-Quick-Item ohne eigene Eingabehandler bereit. Mit `playing` lässt sich die Wiedergabe pausieren. Der Startwert `seed` bestimmt die erste Anordnung. Nur das eigenständige Fenster `Preview.qml` verarbeitet Tastendrücke.

`Flight.js` verteilt die Disketten auf parallele Flugbahnen. Bei 16∶9 sind es 15 Disketten einschließlich der gerade außerhalb des Bildes fliegenden Exemplare. Auf derselben Bahn halten sie Abstand. Für schnelle Durchflüge gibt es eine zusätzliche Diskette, die zwischen den Flügen unsichtbar bleibt. Die Szene verwendet alle Objekte wieder. Alle Disketten teilen sich zwei Pixelgrafiken. `disks.png` enthält die Gehäuse und `wings.png` jeweils 16 Bewegungsphasen für silberne und goldene Flügel.

Ein gemeinsamer Timer aktualisiert die Szene alle 60 Millisekunden. Bei mehr als 150 % Flugtempo oder während eines schnellen Durchflugs beträgt das Intervall 30 Millisekunden. Das F1-Menü in `FlightSettings.qml` wird nur bei Bedarf geladen. `settings.json` beschreibt die Regler für die Galerie. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt er. Die Szene funktioniert offline mit Qt Quick. Die Videovorschau ist separat.

In den Full-HD-Kurztests auf Intel-Grafik mit OpenGL benötigte die Szene bei Standardwerten rund 3 bis 4 % eines CPU-Kerns und bei maximalen Reglerwerten rund 6 %. Bei 60 bis 300 beschleunigten Neustarts mit regelmäßigem Öffnen des Menüs belegte der Testprozess einschließlich Qt und Grafiktreiber rund 117 bis 121 MiB. Bei fünf Bildformaten wurden je drei Einstellungen über zwei Stunden Flugzeit simuliert. Ein mehrstündiger Grafiktest in der gesperrten Sitzung steht aus.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint *.qml tests/*.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
