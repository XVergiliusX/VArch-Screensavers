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

Ohne `-- --fullscreen` startet die Vorschau im Fenster. Mit `qml6 Preview.qml -- --settings` öffnest Du gleich das Menü. **F11** wechselt zwischen Fenster und Vollbild. **Esc** schließt zuerst das Menü, danach die Vorschau. Im Vollbild beendet eine Mausbewegung außerhalb des Menüs die Vorschau. Die Vorschau sperrt die Sitzung nicht.

## Namenspool

In VArch öffnest Du **Appearance → Screensaver → RatRace → Zahnrad** und speicherst mit **Save as default**. In der eigenständigen Vorschau erreichst Du den Pool über **F1 → Name pool → Save pool**. Trenne die Namen mit Komma, Semikolon oder Zeilenumbruch. Der Pool fasst 64 verschiedene Namen mit je bis zu 16 Zeichen. Groß- und Kleinschreibung spielen beim Zählen keine Rolle.

| Auswahl | Pro Rennen |
| --- | --- |
| Random | Drei generierte Namen. Der Pool bleibt gespeichert. |
| Pool + random | Ein oder zwei eigene Namen und der Rest per Zufall. Bei leerem Pool werden alle drei generiert. |
| Pool only | Drei verschiedene Namen aus Deinem Pool. Dafür brauchst Du mindestens drei Einträge. |

Die Namen sind auf dem gesperrten Bildschirm sichtbar. VArch speichert den Pool pro Benutzer in `~/.config/varch/screensaver.json`. Die eigenständige Vorschau hat ihren eigenen Testpool in `~/.config/varch/screensavers/RatRace-preview.ini`. **Add current racers** übernimmt dort die drei aktuellen Namen in den Entwurf.

## Während des Rennens

**F1** öffnet die drei Namensfelder. Mit **↑/↓** wählst Du eine Ratte und mit **←/→** blätterst Du durch die freien Namen. Die anderen beiden Ratten behalten ihre Namen. Sind bei **Pool only** alle drei Namen vergeben, bleibt die Auswahl stehen. Mit einem vierten Namen kannst Du wieder blättern.

Klickst Du auf einen Namen, kannst Du ihn in der Vorschau direkt bearbeiten. Im gesperrten VArch erscheint dafür eine Bildschirmtastatur mit **Use name**. Die physische Tastatur bleibt bei der Sitzungssperre. Bei einem bereits vergebenen Namen erscheint ein Hinweis. **Shuffle** lost alle drei Namen neu aus. Umbenennen gilt für dieses Rennen und lässt die Ratten an ihrer Position.

**Leertaste** pausiert das Rennen oder setzt es fort. Beim Tippen in der Vorschau fügt sie ein Leerzeichen ein. **N** beginnt außerhalb des Menüs in der Vorschau eine neue Runde.

**Enter** bestätigt beim Bearbeiten einen einzelnen Namen. In der Übersicht bestätigt **Enter** die Auswahl und schließt das Menü. Auch **F1**, **Done** oder 60 Sekunden ohne Bedienung schließen das Menü. Im mehrzeiligen Namenspool der Vorschau fügt Enter einen Zeilenumbruch ein.

Außerhalb des F1-Menüs öffnen **Enter** oder eine Pfeiltaste die Passworteingabe. Die eigenständige Vorschau schließt sich stattdessen. Im gesperrten VArch zeigt auch die nächste Mausbewegung außerhalb des Menüs die Passworteingabe. **Esc** zeigt sie sofort. Die Sitzung bleibt gesperrt. Die Funktionen brauchen eine VArch-Version mit Unterstützung für Mausmenüs, Namenspools und die Bestätigung per Enter.

## Ablauf

`Race.js` setzt für jede Ratte einen Namen aus zwei Teilen zusammen. Nach einem kurzen Countdown entscheidet der Zufall alle paar Sekunden über Tempo, Richtung und Pausen. Für die Führung zählt der zurückgelegte Anteil der jeweiligen Bahn. Die Siegerin behält den goldenen Ring bis zum nächsten Start. Nach dem ersten Zieleinlauf kehren die übrigen Ratten seltener um. Sobald alle drei im Ziel sind, bleibt das Ergebnis sechs Sekunden stehen. Dann startet die nächste Runde.

Die Laufzeit ist offen. Bei 1.000 simulierten Rennen lag der erste Zieleinlauf im Median bei 4 Minuten und 41 Sekunden. Bis zur nächsten Runde dauerte es im Median 7 Minuten und 7 Sekunden.

## Einbettung und Ressourcen

`RatRace.qml` ist ein Qt-Quick-Item. `playing` und `seed` steuern Wiedergabe und Zufallsstart. Die Namensauswahl über `saverSettings.roster` hat einen eigenen Zufallszustand. `RaceMenu.qml` wird nur bei aktivem `gameMode` geladen. Die Sperre behält den Tastaturfokus und übergibt Richtungen, den Pausenbefehl und im Menü die Klickposition. `Preview.qml` enthält das eigenständige Fenster mit den Tastenkürzeln.

Die Bahn ist eine feste Grafik mit 800 × 450 Pixeln. Der Leuchtrand ist eine kleine, fertige Grafik, die beim Führungswechsel zum nächsten Porträt wandert. Alle drei Ratten verwenden dieselbe Bilddatei mit ihren Bewegungsphasen. Ein Timer aktualisiert die Szene alle 80 Millisekunden. Bei Pause, ausgeblendetem Item oder minimiertem Fenster stoppt er. Die Szene speichert keine früheren Runden. Sie läuft offline mit Qt Quick und benötigt weder Video noch Qt Quick 3D.

Im Kurztest mit 1920 × 1080 auf Intel-Grafik mit OpenGL benötigte der gesamte Qt-Testprozess im Rennen rund 1,6 % eines CPU-Kerns und anfangs 119 MiB RSS. Nach 25 und nach 100 Öffnungen des F1-Menüs lag er jeweils bei rund 128 MiB. Während der zweisekündigen Pause blieb der Rennstand stehen. Die Messung lief ohne sichtbares Fenster. Ein mehrstündiger Lauf in einer gesperrten Sitzung wurde nicht getestet.

## Tests

Getestet mit Qt 6.12.1.

```bash
/usr/lib/qt6/bin/qmllint RatRace.qml RaceMenu.qml Preview.qml tests/tst_RatRace.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
