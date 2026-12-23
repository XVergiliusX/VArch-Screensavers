# VArch Screensavers

Eine Sammlung von Bildschirmschonern für VArch. Jede Szene läuft live in Qt Quick. Du kannst sie einzeln installieren und im Fenster oder im Vollbild ausprobieren.

[Flying Floppies](#flying-floppies) · [Starry Night](#starry-night) · [Rat Race](#rat-race) · [3D Pipes](#3d-pipes) · [Maze](#maze)

Für die Vorschau brauchst Du Qt Quick und `qml6`. Die Installationsbefehle prüfen das jeweilige QML-Paket und legen es in Deinem Benutzerkonto ab. Die Videos sind optional. Welche Szenen Du in der VArch-Galerie auswählen kannst, hängt von Deiner VArch-Version ab.

**Eine ältere Fassung ist schon installiert?** Ist ein geprüftes Paket vorhanden, überspringt VArch den Download. Verschiebe zum Aktualisieren nur den bisherigen Ordner der jeweiligen Szene aus `~/.local/share/varch/screensavers/` an einen sicheren Ort und installiere sie erneut. Falls der Download scheitert, verschiebe den Ordner zurück. Deine Einstellungen bleiben im Benutzerprofil.

## Flying Floppies

Bunte 3½-Zoll-Disketten fliegen mit mechanischen Flügeln über den Bildschirm. Manche lassen sich Zeit. Ab und zu schießt eine mit hektischem Flügelschlag an allen anderen vorbei. Hin und wieder taucht eine goldene Diskette auf. Und wer lange genug zuschaut, entdeckt vielleicht noch eine 5¼-Zoll-Diskette.

[![Bunte Disketten mit silbernen Flügeln auf schwarzem Grund.](previews/FlyingFloppies.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/FlyingFloppies.tar.gz) · [Quellcode](qml/FlyingFloppies/) · [Optionale Videovorschau · 45 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

### Flying Floppies installieren

Öffne in VArch **Appearance → Screensaver**, wähle **FlyingFloppies** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/FlyingFloppies.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Flying Floppies als aktiven Bildschirmschoner.

Für den manuellen Download hat `FlyingFloppies.tar.gz` die SHA-256-Prüfsumme `fa05d744b7f37c92f1f0c6bb2e1aaa08af4e3dc20f935d03746f05d9b4218f87`.

### Flying Floppies einstellen

In VArch öffnest Du das Zahnrad bei **FlyingFloppies**. **Flight speed** steuert das Grundtempo. **Speed variation** lässt einzelne Disketten schneller oder langsamer fliegen. **Fast flybys** bestimmt, wie oft eine besonders schnelle Diskette vorbeirast. Mit **Save as default** legst Du die Startwerte auch für den Mix fest.

**F1** öffnet die Regler im laufenden Bildschirmschoner. Mit **↑/↓** wählst Du eine Zeile, mit **←/→** änderst Du den Wert. **F2** merkt den aktuellen Stand zum Speichern nach dem Entsperren vor. **F3** holt Deine Startwerte zurück. **F1** oder **Enter** schließt das Menü. [Regler und Tastenkürzel](qml/FlyingFloppies/README.md#drei-regler)

### Flying Floppies starten

```bash
qml6 ~/.local/share/varch/screensavers/FlyingFloppies/Preview.qml -- --fullscreen
```

**F1** öffnet die Regler auch in der Vorschau. Dort kannst Du sie mit der Maus bedienen und mit **F2** separate Vorschauwerte speichern. **F11** wechselt zwischen Vollbild und Fenster. **N** mischt die Flugbahnen neu. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

[FlyingFloppies.qml](qml/FlyingFloppies/FlyingFloppies.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/FlyingFloppies/README.md)

## Starry Night

Auf schwarzem Grund werden die Sterne langsam heller. Darunter gehen die ersten Fensterlichter an. In etwa einer Minute entsteht eine ganze Skyline. Ab und zu zieht eine Sternschnuppe vorbei. Sobald die Skyline fertig ist, bleibt sie kurz sichtbar, blendet aus und eine neue Stadt entsteht.

[![Sterne über einer nächtlichen Skyline aus einzelnen Fensterlichtern.](previews/StarryNight.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/StarryNight.tar.gz) · [Quellcode](qml/StarryNight/) · [Optionale Videovorschau · 90 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

### Starry Night installieren

Öffne in VArch **Appearance → Screensaver**, wähle **StarryNight** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/StarryNight.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Starry Night als aktiven Bildschirmschoner.

Für den manuellen Download hat `StarryNight.tar.gz` die SHA-256-Prüfsumme `90327bc477d845bda67c2203af04fc20ab68042ddc21779c2b5fcb966677ab48`.

### Starry Night einstellen

Wähle in **Appearance → Screensaver** die Karte **StarryNight**. Öffne das Zahnrad oder drücke **S**. Sieben Regler bestimmen die Häufigkeit der Sternschnuppen, die Höhenunterschiede der Gebäude, die Gebäudedichte, die mittlere Höhe, die Klarheit des Himmels, den Anteil beleuchteter Fenster und die Aufbauzeit. **Save as default** speichert die Startwerte auch für den Mix. **Factory reset** stellt im Dialog die ursprüngliche Nacht wieder her.

Zwischen den zwei Strichen liegt der bisherige Bereich. Zieh **Building density** ganz nach links, um die Stadt an den Himmel zu hängen. Mit **Meteor frequency** ganz links steigen die Sternschnuppen zu ihr auf. Je weiter Du den Regler nach rechts über 0 % hinausziehst, desto kürzer sind die Pausen zwischen den einzelnen Sternschnuppen. [Alle sieben Regler und ihre Extreme](qml/StarryNight/README.md#sieben-regler)

**F1** öffnet die Regler direkt über der laufenden Stadt. Mit **↑/↓** wählst Du einen Regler und mit **←/→** änderst Du den Wert. Halte die Taste für größere Sprünge gedrückt. Ein weiteres **F1** blendet das Menü aus. Die Änderungen gelten zunächst für diesen Lauf. **F2** merkt sich die momentane Einstellung als neuen Standard. VArch übernimmt sie nach dem Entsperren automatisch. **F3** holt die Startwerte in die laufende Ansicht zurück. **Esc** führt in der gesperrten Sitzung zur Passworteingabe.

Für **F1** in der gesperrten Sitzung brauchst Du eine VArch-Version mit der interaktiven Steuerung von Maze. Für **F2** und **F3** brauchst Du zusätzlich die Unterstützung für das Speichern von Startwerten. Ältere Galerien zeigen die Regler unter Umständen ohne Striche an. Die eigenständige Vorschau unterstützt **F1** und die Markierungen direkt aus dem Paket.

### Starry Night starten

```bash
qml6 ~/.local/share/varch/screensavers/StarryNight/Preview.qml -- --fullscreen
```

**F1** oder **S** öffnet die Regler im Vorschaufenster. Hier kannst Du auch die Maus verwenden. Mit **M** löst Du eine einzelne Sternschnuppe aus, mit **R** siehst Du den Aufbau von Anfang an. **N** erzeugt eine neue Stadt. **F11** wechselt zwischen Vollbild und Fenster, die **Leertaste** pausiert die Szene und **Esc** schließt sie. Die Vorschau hat eigene Startwerte. **F2** speichert sie sofort für das nächste Vorschaufenster. Die Sitzung bleibt entsperrt.

[StarryNight.qml](qml/StarryNight/StarryNight.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/StarryNight/README.md)

## Rat Race

Drei Ratten auf einer braunen Rennbahn. Wer vorne liegt, bekommt einen goldenen Ring um sein Porträt. Manchmal schläft die Spitzenreiterin mitten in der Kurve ein. Die Namen kannst Du aus Deinem eigenen Pool ziehen lassen, mit Zufallsnamen mischen oder ganz dem Zufall überlassen.

[![Die führende Ratte schläft in der Kurve, während die beiden anderen weiterlaufen.](previews/RatRace.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/RatRace.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/RatRace.tar.gz) · [Quellcode](qml/RatRace/) · [Optionale Videovorschau · 1 min](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/RatRace.mp4)

### Rat Race installieren

Öffne in VArch **Appearance → Screensaver**, wähle **RatRace** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/RatRace.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Rat Race als aktiven Bildschirmschoner.

Für den manuellen Download hat `RatRace.tar.gz` die SHA-256-Prüfsumme `23ec3fb30345d0a52141eceea2c317d65f45d1850eddefa836310527cdf35793`.

### Rat Race starten

```bash
qml6 ~/.local/share/varch/screensavers/RatRace/Preview.qml -- --fullscreen
```

In VArch öffnest Du das Zahnrad bei **RatRace** und speicherst Deinen Namenspool mit **Save as default**. Die eigenständige Vorschau hat einen separaten Pool unter **F1 → Name pool → Save pool**.

**F1** öffnet die Namen der drei Ratten. Klicke einen Namen an, um ihn für das laufende Rennen zu ändern. Die **Leertaste** pausiert das Rennen oder setzt es fort. **Enter** bestätigt einen Namen oder schließt die Übersicht und zeigt wieder das Rennen. Auch **F1** oder 60 Sekunden ohne Bedienung schließen das Menü.

Außerhalb des Menüs zeigen Enter, die Pfeiltasten oder eine Mausbewegung in VArch die Passworteingabe. Enter und die Pfeiltasten beenden die eigenständige Vorschau. Im Vollbild reicht dafür auch eine Mausbewegung. Die Funktionen in VArch brauchen eine Version mit Unterstützung für Namenspools und Mausmenüs.

**F11** wechselt zwischen Vollbild und Fenster. **N** startet ein neues Rennen. **Esc** schließt zuerst das Menü und dann die Vorschau. Die Vorschau sperrt die Sitzung nicht.

[RatRace.qml](qml/RatRace/RatRace.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/RatRace/README.md)

## 3D Pipes

Zwei glänzende Rohre wachsen auf schwarzem Grund. Sie biegen ab, kreuzen sich in unterschiedlichen Tiefen und verschwinden hintereinander. Nach jeder Runde entsteht ein neues Netz.

[![Bunte Rohre mit runden Bögen und Kugelgelenken auf Schwarz.](previews/Pipes.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/Pipes.tar.gz) · [Quellcode](qml/Pipes/) · [Optionale Videovorschau · 1 min](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4)

### 3D Pipes installieren

Öffne in VArch **Appearance → Screensaver**, wähle **Pipes** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/Pipes.tar.gz'
```

Öffne die Galerie danach erneut und wähle **Pipes → Apply**. Für den manuellen Download hat `Pipes.tar.gz` die SHA-256-Prüfsumme `88a86c29ef55cc52ff6c566ff32999f63437dc13f6bc8af9013146677cb1312c`.

### 3D Pipes einstellen

Öffne das Zahnrad bei **Pipes**. Die sechs Regler bestimmen Startrohre, Geschwindigkeit, Füllgrad, maximale Rohrlänge, Kurvenhäufigkeit und Kugelgelenke. **Growth speed** steuert das Wachstum aller Rohre. Das fertige Netz bleibt bei jedem Tempo eine halbe Sekunde stehen und blendet dann kurz aus. **Fill level** legt fest, wie viel vom Bild bedeckt sein soll, bevor ein neues Netz beginnt. Mit **Save as default** speicherst Du die Startwerte auch für den Mix.

Mit **F1** öffnest Du die Regler im laufenden Bildschirmschoner. **↑/↓** wählt einen Regler, **←/→** ändert den Wert. **F2** merkt die Werte zum Speichern nach dem Entsperren vor. **F3** holt die Startwerte zurück. **F1** oder **Enter** schließt das Menü. [Alle sechs Regler und Beispiele](qml/Pipes/README.md#sechs-regler)

### 3D Pipes starten

```bash
qml6 ~/.local/share/varch/screensavers/Pipes/Preview.qml -- --fullscreen
```

**F1** öffnet die Regler. In der Vorschau kannst Du sie auch mit der Maus bedienen. **F2** speichert eigene Vorschauwerte. **F11** wechselt zwischen Vollbild und Fenster. **N** beginnt ein neues Netz. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

[Pipes.qml](qml/Pipes/Pipes.qml) ist der Einstieg für VArch. [Einstellungen und Tests](qml/Pipes/README.md)

## Maze

Fahr durch ein Ziegellabyrinth im Stil der 90er. Zwischen gerahmten Fraktalen huscht eine Maus durch den Gang. Nach jeder Runde ändern sich die Wege. Drück **F1**, um selbst den geheimen Ausgang zu suchen.

[![Die Maus kreuzt den Gang vor einem gerahmten Fraktal.](previews/Maze.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Maze.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/Maze.tar.gz) · [Quellcode](qml/Maze/) · [Optionale Videovorschau · 34 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Maze.mp4)

### Maze installieren

Öffne in VArch **Appearance → Screensaver**, wähle **Maze** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/Maze.tar.gz'
```

Nach der Installation die Galerie neu öffnen. Das Zahnrad bei Maze zeigt die Tasten an. **Apply** wählt den Schoner aus.

SHA-256 von `packages/Maze.tar.gz` ist `a60de3ff89b058526b88c9720f31e830f83b2f5b2e8ba7ed3b8d40b0a955490f`.

### Maze spielen

```bash
qml6 ~/.local/share/varch/screensavers/Maze/Preview.qml
```

Übernimm mit **F1** die Kamera. Mit **W/S** gehst Du vor und zurück, mit **A/D** drehst Du Dich. Die Pfeiltasten gehen auch. Findest Du die geheime Tür, geh mit **W** hindurch. Dahinter wartet ein neues Labyrinth. Ein weiteres **F1** setzt die automatische Fahrt fort.

In der eigenständigen Vorschau wechselt **F11** ins Vollbild und zurück. Die **Leertaste** pausiert die Szene. **Esc** schließt das Fenster. Die Vorschau sperrt die Sitzung nicht.

Der Spielmodus auf dem Sperrbildschirm benötigt eine VArch-Version mit interaktiven Schonern. Dort zeigt **Esc** die Passworteingabe an. Ältere VArch-Versionen spielen weiter die automatische Fahrt ab.

[Maze.qml](qml/Maze/Maze.qml) ist der Einstieg für VArch. [Aufbau und Tests](qml/Maze/README.md)
