# Starry Night für VArch

Zuerst sind da nur ein paar Sterne. Dann gehen weit unten die ersten Fenster an. Nach und nach zeichnen sich Wohnhäuser und Hochhäuser vor dem Nachthimmel ab. Über den höchsten Dächern blinken rote Lichter. Gelegentlich zieht eine Sternschnuppe vorbei.

[![Einzelne Fenster bilden die Skyline unter einem Sternenhimmel.](../../previews/StarryNight.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

[Installation](../../README.md#starry-night-installieren) · [90 Sekunden in Echtzeit ansehen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

Die Szene ist eine eigene Umsetzung nach dem Vorbild von Starry Night aus After Dark. Qt Quick zeichnet sämtliche Lichter zur Laufzeit. Für die Wiedergabe brauchst Du weder Bilddateien noch ein Video oder eine Internetverbindung.

## Sieben Regler

In VArch öffnest Du **Appearance → Screensaver → StarryNight** und klickst auf das Zahnrad oder drückst **S**. **Save** speichert die Werte für Starry Night und für den Mix. **Cancel** verwirft den Entwurf. Mit **Defaults** und anschließend **Save** erhältst Du die bisherige Ansicht zurück.

Zwei Striche grenzen den bisherigen Bereich ein. Die Mitte nimmt 60 % des Reglerwegs ein. Links und rechts davon liegen die Extreme.

| Regler | Gesamtbereich | Zwischen den Strichen | Standard | Wirkung an den Anschlägen |
| --- | --- | --- | --- | --- |
| Meteor frequency | −200 bis 700 % | 0 bis 500 % | 100 % | Links schießen Sternschnuppen nach oben, rechts regnen sie vom Himmel. Bei 0 bleiben automatische Schauer und Einzelflüge aus. |
| Height variation | −60 bis 240 % | 0 bis 180 % | 100 % | Links werden Täler zu Gipfeln. Rechts ragen schmale Türme über tiefe Häuserschluchten. |
| Building density | −50 bis 200 % | 0 bis 150 % | 100 % | Links hängt die Stadt kopfüber am Himmel. Bei 0 verschwindet sie, ganz rechts stehen die Häuser dicht an dicht. |
| Average height | 0 bis 210 % | 40 bis 170 % | 100 % | Vom schmalen Häuserstreifen bis zu Türmen, die fast den ganzen Bildschirm ausfüllen. |
| Sky clarity | −75 bis 275 % | 0 bis 200 % | 100 % | Links leuchtet violetter Nebel über einem goldenen Horizont. Rechts zieht sich die Milchstraße durch den Himmel. |
| Lit windows | −35 bis 135 % | 0 bis 100 % | 69 % | Links leuchtet der Umriss der dunklen Stadt türkis. Rechts strahlen die Fenster in Neonfarben. |
| Reveal time | 0 bis 900 s | 5 bis 150 s | 60 s | Die ganze Stadt erscheint sofort oder baut sich eine Viertelstunde lang auf. Bei mehr als vier Minuten Aufbauzeit beginnt die nächste Nacht eine Minute nach dem Aufbau. |

**Zum Ausprobieren** ziehst Du **Building density** und **Meteor frequency** ganz nach links, **Sky clarity** ganz nach rechts und **Lit windows** auf 125 %. Dann steigen Sternschnuppen durch die Milchstraße zur hängenden Stadt auf.

## Eigene Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --settings
```

Der Schalter `--settings` öffnet die Regler mit einer bereits aufgebauten Stadt. Ohne diesen Schalter beginnt die Nacht mit wenigen Lichtpunkten. Mit `--fullscreen` startest Du im Vollbild.

- **S** öffnet oder schließt die Regler. Änderungen erscheinen direkt im Bild. **Defaults** setzt die Regler zurück, **Done** blendet sie aus.
- **M** oder **Meteor** löst je nach Einstellung eine Sternschnuppe oder einen Schauer aus. Das funktioniert auch bei 0 %.
- **R** oder **Replay** startet den Aufbau derselben Stadt mit der eingestellten Dauer. **N** erzeugt eine neue Stadt.
- **F11** wechselt zwischen Fenster und Vollbild. Die **Leertaste** pausiert die Szene, **Esc** schließt sie.

Diese Vorschau sperrt die Sitzung nicht. Die Regler gelten hier bis zum Schließen des Fensters. Die dauerhafte Auswahl triffst Du im VArch-Zahnrad.

## Ablauf

Mit den Standardwerten erscheinen in der ersten Minute die Sterne und Fenster einzeln und in zufälliger Reihenfolge. Danach funkeln Sterne weiter und in einzelnen Zimmern gehen die Lichter an oder aus. Die erste Sternschnuppe erscheint nach 24 bis 42 Sekunden. Zwischen den weiteren Flügen vergehen jeweils 45 bis 100 Sekunden. Alle fünf Minuten blendet die Stadt aus und eine neue Nacht beginnt.

## Einbettung und Ressourcen

`StarryNight.qml` stellt ein skalierbares Qt-Quick-Item bereit. Mit `playing` lässt sich die Szene anhalten. Der Startwert `seed` bestimmt die Anordnung der Häuser und Sterne. VArch liest die sieben Regler aus `settings.json` und übergibt die gespeicherten Werte über `saverSettings`. Fehlende oder ungültige Werte fallen einzeln auf die Vorgabe zurück. Nur das eigenständige Fenster `Preview.qml` verarbeitet Tastendrücke und lädt das Bedienfeld `PreviewSettings.qml`. Bei Änderungen an den Reglern müssen `Night.controls()` und `settings.json` übereinstimmen.

`Night.js` berechnet die Lichter einer Stadt einmal und mischt sie. Der Canvas bewahrt die bereits gesetzten Punkte. Bei 16∶9 zeichnet er mit 800 × 450 Pixeln, bei breiteren Bildschirmen mit bis zu 1200 × 450 Pixeln. Nach dem Aufbau ändert die Szene fünfmal pro Sekunde nur wenige Punkte. Für Sternschnuppen schaltet derselbe Timer auf 25 Schritte pro Sekunde. Auch beim stärksten Schauer verwendet die Szene nur 28 wiederverwendbare Leuchtspuren. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt der Timer.

Der kurze Grafiktest der Regler-Version auf Intel-Grafik bei 1920 × 1080 umfasste die Standardwerte, die hängende Stadt und 300 beschleunigte Stadtwechsel bei maximalen Effekten mit sofortigem Aufbau. Nach 60 bis 300 Wechseln lagen die Messpunkte des Testprozesses bei rund 117 bis 119 MiB residentem Speicher einschließlich Qt und Grafiktreiber. Ein mehrstündiger Betrieb in der gesperrten Sitzung wurde nicht getestet.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint StarryNight.qml Preview.qml PreviewSettings.qml tests/tst_StarryNight.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
