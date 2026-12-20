# Rat Race für VArch

Drei Ratten, eine Runde und jede Menge Ablenkung. Kaum steht die Ampel auf Grün, flitzen die drei los. Dann bleibt eine stehen, eine andere läuft zurück und die dritte macht ein Nickerchen. In der Mitte des Rasens leuchtet ein goldener Ring um das Porträt der führenden Ratte. Selbst wenn sie gerade schläft, behält sie den Ring, bis jemand sie überholt.

[![Drei Ratten auf einer braunen Bahn um einen grünen Rasen. Die führende Ratte schläft in der oberen linken Kurve.](../../previews/RatRace.jpg)](../../previews/RatRace.jpg)

Die Szene ist eine eigene Umsetzung in Anlehnung an Rat Race aus After Dark. Die Bahn, die Buchstaben und die Figuren sind eigens gezeichnete Pixelgrafiken.

[Installation](../../README.md#rat-race-installieren) · [Videovorschau · 1 min](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/RatRace.mp4)

## Vorschau

Im Ordner mit dieser Datei starten.

```bash
qml6 Preview.qml -- --fullscreen
```

Ohne `-- --fullscreen` startet die Vorschau im Fenster. **Esc** schließt sie, **F11** wechselt zwischen Fenster und Vollbild. Mit der **Leertaste** pausierst Du das Rennen. **N** lost neue Namen aus und startet eine neue Runde. Die Vorschau sperrt die Sitzung nicht.

## Ablauf

`Race.js` setzt für jede Ratte einen Namen aus zwei Teilen zusammen. Nach einem kurzen Countdown entscheidet der Zufall alle paar Sekunden über Tempo, Richtung und Pausen. Für die Führung zählt der zurückgelegte Anteil der jeweiligen Bahn. Die Siegerin behält den goldenen Ring bis zum nächsten Start. Nach dem ersten Zieleinlauf kehren die übrigen Ratten seltener um. Sobald alle drei im Ziel sind, bleibt das Ergebnis sechs Sekunden stehen. Dann startet die nächste Runde.

Die Laufzeit ist offen. Bei 1.000 simulierten Rennen lag der erste Zieleinlauf im Median bei 4 Minuten und 41 Sekunden. Bis zur nächsten Runde dauerte es im Median 7 Minuten und 7 Sekunden.

## Einbettung und Ressourcen

`RatRace.qml` ist ein Qt-Quick-Item ohne eigene Eingabehandler. Die Einstellungen `playing` und `seed` steuern die Wiedergabe und den Zufallsstart. `Preview.qml` enthält das eigenständige Fenster mit den Tastenkürzeln.

Die Bahn ist eine feste Grafik mit 800 × 450 Pixeln. Der Leuchtrand ist eine kleine, fertige Grafik, die beim Führungswechsel zum nächsten Porträt wandert. Alle drei Ratten verwenden dieselbe Bilddatei mit ihren Bewegungsphasen. Ein Timer aktualisiert die Szene alle 80 Millisekunden. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt er. Die Szene speichert keine früheren Runden. Sie läuft offline mit Qt Quick und benötigt weder Video noch Qt Quick 3D.

Bei 1920 × 1080 auf Intel-Grafik mit OpenGL benötigte der Testprozess im Mittel rund 2 % eines CPU-Kerns. Der Speicher lag bei rund 106 MiB RSS, etwa 17 MiB mehr als im Vergleich mit einer leeren Qt-Szene. Die Messung lief ohne sichtbares Fenster 80 Sekunden mit zwölf erzwungenen Neustarts. Während der anschließenden fünf Sekunden Pause wurde kein weiteres Bild gerendert. Ein mehrstündiger Lauf in einer gesperrten Sitzung wurde nicht getestet.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint RatRace.qml Preview.qml tests/tst_RatRace.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
