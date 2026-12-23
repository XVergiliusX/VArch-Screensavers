# Starry Night für VArch

Zuerst sind da nur ein paar Sterne. Dann gehen weit unten die ersten Fenster an. Nach und nach zeichnen sich Wohnhäuser und Hochhäuser vor dem Nachthimmel ab. Über den höchsten Dächern blinken rote Lichter. Gelegentlich zieht eine Sternschnuppe vorbei.

[![Einzelne Fenster bilden die Skyline unter einem Sternenhimmel.](../../previews/StarryNight.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

[Installation](../../README.md#starry-night-installieren) · [90 Sekunden in Echtzeit ansehen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

Die Szene ist eine eigene Umsetzung nach dem Vorbild von Starry Night aus After Dark. Qt Quick zeichnet sämtliche Lichter zur Laufzeit. Für die Wiedergabe brauchst Du weder Bilddateien noch ein Video oder eine Internetverbindung.

## Sieben Regler

In VArch öffnest Du **Appearance → Screensaver → StarryNight** und klickst auf das Zahnrad oder drückst **S**. **Save as default** legt die Startwerte für Starry Night fest. Sie gelten auch im Mix. **Cancel** verwirft den Entwurf. Mit **Factory reset** und anschließend **Save as default** erhältst Du die ursprüngliche Nacht zurück.

Zwei Striche grenzen den bisherigen Bereich ein. Die Mitte nimmt 60 % des Reglerwegs ein. Links und rechts davon liegen die Extreme.

| Regler | Gesamtbereich | Zwischen den Strichen | Standard | Wirkung an den Anschlägen |
| --- | --- | --- | --- | --- |
| Meteor frequency | −200 bis 700 % | 0 bis 500 % | 100 % | Unter 0 steigen Sternschnuppen auf, über 0 fallen sie. Je weiter von null entfernt, desto kürzer ist die Pause zwischen zwei Flügen. Bei 0 bleiben automatische Flüge aus. |
| Height variation | −60 bis 240 % | 0 bis 180 % | 100 % | Links werden Täler zu Gipfeln. Rechts ragen schmale Türme über tiefe Häuserschluchten. |
| Building density | −50 bis 200 % | 0 bis 150 % | 100 % | Links hängt die Stadt kopfüber am Himmel. Bei 0 verschwindet sie, ganz rechts stehen die Häuser dicht an dicht. |
| Average height | 0 bis 210 % | 40 bis 170 % | 100 % | Vom schmalen Häuserstreifen bis zu Türmen, die fast den ganzen Bildschirm ausfüllen. |
| Sky clarity | −75 bis 275 % | 0 bis 200 % | 100 % | Links leuchtet violetter Nebel über einem goldenen Horizont. Rechts zieht sich die Milchstraße durch den Himmel. |
| Lit windows | −35 bis 135 % | 0 bis 100 % | 69 % | Links leuchtet der Umriss der dunklen Stadt türkis. Rechts strahlen die Fenster in Neonfarben. |
| Reveal time | 0 bis 900 s | 5 bis 150 s | 60 s | Die Dauer des Aufbaus bestimmt den Stadtwechsel. Bei 0 erscheint die Stadt sofort und wechselt alle zehn Sekunden. |

**Zum Ausprobieren** ziehst Du **Building density** und **Meteor frequency** ganz nach links, **Sky clarity** ganz nach rechts und **Lit windows** auf 125 %. Dann steigen Sternschnuppen durch die Milchstraße zur hängenden Stadt auf.

## Live einstellen mit F1

Drücke **F1**, während Starry Night läuft. Der goldene Regler ist ausgewählt. **↑/↓** wechselt zwischen den sieben Reglern, **←/→** verändert den Wert. Halte eine Richtung gedrückt, um den Bereich schneller zu durchlaufen. **F1** blendet die Regler wieder aus. Die Werte bleiben für diesen Lauf erhalten. Wenn Du **Reveal time** geändert hast, beginnt der Aufbau beim Ausblenden von vorn.

Auf dem Sperrbildschirm brauchst Du die VArch-Steuerung, die auch das interaktive Maze verwendet. Hier funktionieren zusätzlich **W/S** und **A/D**. Die Sitzung bleibt gesperrt. **Esc** oder ein Mausklick öffnet die Passworteingabe.

Mit der erweiterten VArch-Steuerung kannst Du die Startwerte direkt im F1-Menü ändern.

- **F2** merkt sich die momentane Reglerstellung. Weiterprobieren ist ausdrücklich erlaubt. Sobald Du die Sitzung erfolgreich entsperrst, übernimmt VArch die vorgemerkten Werte automatisch.
- Ein weiteres **F2** bei veränderten Werten ersetzt die Vormerkung. Bei identischen Werten hebt es sie auf.
- **F3** kehrt zu den Werten vom Start zurück. Eine Vormerkung bleibt dabei erhalten.

Ohne Vormerkung beginnt der nächste Lauf mit Deinen bisherigen Einstellungen. Gespeichert werden die sieben Reglerwerte. Die Anordnung der Häuser und Sterne entsteht bei jedem Start neu.

## Eigene Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --settings
```

Der Schalter `--settings` öffnet die Regler mit einer bereits aufgebauten Stadt. Ohne diesen Schalter beginnt die Nacht mit wenigen Lichtpunkten. Mit `--fullscreen` startest Du im Vollbild.

- **F1** oder **S** öffnet oder schließt die Regler. Im Fenster kannst Du auch mit der Maus ziehen. Änderungen erscheinen direkt im Bild. **Done** blendet die Regler aus.
- **F2** oder **Save as default** speichert die Werte sofort für weitere Vorschaufenster. **F3** oder **Revert** stellt die gespeicherten Werte wieder her. **Factory reset** lädt die Werkswerte zum Ausprobieren. Mit **F2** kannst Du sie übernehmen.
- **M** oder **Meteor** löst eine einzelne Sternschnuppe aus, auch bei 0 %. Ein laufender Flug endet ungestört.
- **R** oder **Replay** startet den Aufbau derselben Stadt mit der eingestellten Dauer. **N** erzeugt eine neue Stadt.
- **F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Szene, **Esc** schließt sie.

Diese Vorschau sperrt die Sitzung nicht. Sie funktioniert auch ohne VArch und hat deshalb eigene Startwerte unter `$XDG_CONFIG_HOME/varch/screensavers/StarryNight-preview.ini`, üblicherweise in `~/.config/varch/screensavers/`. Deine VArch-Einstellungen bleiben beim Ausprobieren im Fenster erhalten.

## Ablauf

Mit den Standardwerten erscheinen in der ersten Minute die Sterne und Fenster in zufälliger Reihenfolge. Die Sterne und die Lichtpunkte der Milchstraße blenden über 0,6 Sekunden weich ein. Zimmerlichter gehen direkt an. Bei einer Aufbauzeit von null Sekunden erscheint das Bild sofort.

Die fertige Stadt bleibt eine Sekunde sichtbar und blendet eine Sekunde lang aus. Dann baut sich eine neue Stadt auf. Bei drei Sekunden Aufbauzeit beginnt also alle fünf Sekunden eine neue Nacht. Solange das F1-Menü offen ist, bleibt die vollständige Stadt zum Einstellen sichtbar.

Bei 100 % erscheint die erste Sternschnuppe nach 24 bis 42 Sekunden. Zwischen den weiteren Flügen vergehen jeweils 45 bis 100 Sekunden. An beiden Anschlägen des Reglers bleiben 0,2 Sekunden Pause. Jede Sternschnuppe fliegt einzeln. Ein Stadtwechsel unterbricht weder einen Flug noch die Wartezeit bis zur nächsten Sternschnuppe.

## Einbettung und Ressourcen

`StarryNight.qml` stellt ein skalierbares Qt-Quick-Item bereit. Mit `playing` lässt sich die Szene anhalten. Der Startwert `seed` bestimmt die Anordnung der Häuser und Sterne. VArch liest die sieben Regler aus `settings.json` und übergibt die gespeicherten Werte über `saverSettings`. Fehlende oder ungültige Werte fallen einzeln auf die Vorgabe zurück. Die Vorschau und die eingebettete Szene laden `PreviewSettings.qml` erst beim Öffnen der Regler. In der gesperrten Sitzung behält VArch den Tastaturfokus. Es schaltet `gameMode` um und übergibt über `gameAction` vier Richtungen und den Befehl `restore`. Die Szene hält geänderte Werte getrennt von `saverSettings` im Arbeitsspeicher. Bei Änderungen an den Reglern müssen `Night.controls()` und `settings.json` übereinstimmen.

`Night.js` berechnet die Lichter einer Stadt einmal und mischt sie. Der Canvas bewahrt die bereits gesetzten Punkte. Bei 16∶9 zeichnet er mit 800 × 450 Pixeln, bei breiteren Bildschirmen mit bis zu 1200 × 450 Pixeln. Alle 200 Millisekunden beginnt eine neue Gruppe von Sternen aufzuleuchten. Drei wiederverwendete Ebenen blenden die Gruppen überlappend ein. Sobald die Sterne ihre volle Helligkeit erreichen, übernimmt der Canvas sie in den Himmel. Für Sternschnuppen und das Ausblenden schaltet der Timer auf 25 Schritte pro Sekunde. Eine einzelne Leuchtspur wird für jeden Flug wiederverwendet. Bei Pause, ausgeblendetem Item oder minimiertem Fenster halten auch die Überblendungen an.

Der kurze Grafiktest auf Intel-Grafik bei 1920 × 1080 umfasste die Standardwerte, die hängende Stadt und 300 beschleunigte Stadtwechsel bei maximalen Effekten und drei Sekunden Aufbauzeit. Nach 60 bis 300 Wechseln lagen die Messpunkte des Testprozesses bei rund 125 bis 127 MiB residentem Speicher einschließlich Qt und Grafiktreiber. In der Pause wurde kein weiteres Bild gerendert. Ein mehrstündiger Betrieb in der gesperrten Sitzung wurde nicht getestet.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint StarryNight.qml Preview.qml PreviewSettings.qml tests/tst_StarryNight.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
