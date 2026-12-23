# VArch Screensavers

Eine Sammlung von Bildschirmschonern für VArch. Jede Szene läuft live in Qt Quick. Du kannst sie einzeln installieren und im Fenster oder im Vollbild ausprobieren.

[Flying Floppies](#flying-floppies) · [Starry Night](#starry-night) · [Rat Race](#rat-race) · [3D Pipes](#3d-pipes) · [Maze](#maze)

Für die Vorschau brauchst Du Qt Quick und `qml6`. Die Installationsbefehle prüfen das jeweilige QML-Paket und legen es in Deinem Benutzerkonto ab. Die Videos sind optional. Welche Szenen Du in der VArch-Galerie auswählen kannst, hängt von Deiner VArch-Version ab.

## Flying Floppies

Bunte 3½-Zoll-Disketten fliegen mit mechanischen Flügeln über den Bildschirm. Die großen ziehen an den kleinen vorbei. Hin und wieder taucht eine goldene Diskette auf. Und wer lange genug zuschaut, entdeckt vielleicht noch eine 5¼-Zoll-Diskette.

[![Bunte Disketten mit silbernen Flügeln auf schwarzem Grund.](previews/FlyingFloppies.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/FlyingFloppies.tar.gz) · [Quellcode](qml/FlyingFloppies/) · [Optionale Videovorschau · 45 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/FlyingFloppies.mp4)

### Flying Floppies installieren

Öffne in VArch **Appearance → Screensaver**, wähle **FlyingFloppies** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/FlyingFloppies.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Flying Floppies als aktiven Bildschirmschoner.

Für den manuellen Download hat `FlyingFloppies.tar.gz` die SHA-256-Prüfsumme `5e70059712b35dd24066f047843781d926fb6610a9562642d2f887f6bb327978`.

### Flying Floppies starten

```bash
qml6 ~/.local/share/varch/screensavers/FlyingFloppies/Preview.qml -- --fullscreen
```

**F11** wechselt zwischen Vollbild und Fenster. **N** mischt die Flugbahnen neu. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

[FlyingFloppies.qml](qml/FlyingFloppies/FlyingFloppies.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/FlyingFloppies/README.md)

## Starry Night

Auf schwarzem Grund leuchten die ersten Sterne und Fenster auf. In etwa einer Minute entsteht eine ganze Skyline. Ab und zu zieht eine Sternschnuppe vorbei. Alle fünf Minuten beginnt eine neue Nacht mit einer anderen Stadt.

[![Sterne über einer nächtlichen Skyline aus einzelnen Fensterlichtern.](previews/StarryNight.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/StarryNight.tar.gz) · [Quellcode](qml/StarryNight/) · [Optionale Videovorschau · 90 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/StarryNight.mp4)

### Starry Night installieren

Öffne in VArch **Appearance → Screensaver**, wähle **StarryNight** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/StarryNight.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Starry Night als aktiven Bildschirmschoner.

Für den manuellen Download hat `StarryNight.tar.gz` die SHA-256-Prüfsumme `8796fe48279f012b528cae7a74fc78b060c22bea6474ee1a08bc52863b88a9b3`.

**Schon die alte Version installiert?** Verschiebe den bisherigen Ordner `~/.local/share/varch/screensavers/StarryNight` vor dem Installieren als Sicherung aus dem Ordner `screensavers` heraus. Scheitert der Download, verschiebe die Sicherung zurück.

### Starry Night einstellen

Wähle in **Appearance → Screensaver** die Karte **StarryNight**. Öffne das Zahnrad oder drücke **S**. Sieben Regler bestimmen die Häufigkeit der Sternschnuppen, die Höhenunterschiede der Gebäude, die Gebäudedichte, die mittlere Höhe, die Klarheit des Himmels, den Anteil beleuchteter Fenster und die Aufbauzeit. **Save as default** speichert die Startwerte auch für den Mix. **Factory reset** stellt im Dialog die ursprüngliche Nacht wieder her.

Zwischen den zwei Strichen liegt der bisherige Bereich. Zieh **Building density** ganz nach links, um die Stadt an den Himmel zu hängen. Mit **Meteor frequency** ganz links steigen die Sternschnuppen zu ihr auf. [Alle sieben Regler und ihre Extreme](qml/StarryNight/README.md#sieben-regler)

**F1** öffnet die Regler direkt über der laufenden Stadt. Mit **↑/↓** wählst Du einen Regler und mit **←/→** änderst Du den Wert. Halte die Taste für größere Sprünge gedrückt. Ein weiteres **F1** blendet das Menü aus. Die Änderungen gelten zunächst für diesen Lauf. **F2** merkt sich die momentane Einstellung als neuen Standard. VArch übernimmt sie nach dem Entsperren automatisch. **F3** holt die Startwerte in die laufende Ansicht zurück. **Esc** führt in der gesperrten Sitzung zur Passworteingabe.

Für **F1** in der gesperrten Sitzung brauchst Du eine VArch-Version mit der interaktiven Steuerung von Maze. Für **F2** und **F3** brauchst Du zusätzlich die Unterstützung für das Speichern von Startwerten. Ältere Galerien zeigen die Regler unter Umständen ohne Striche an. Die eigenständige Vorschau unterstützt **F1** und die Markierungen direkt aus dem Paket.

### Starry Night starten

```bash
qml6 ~/.local/share/varch/screensavers/StarryNight/Preview.qml -- --fullscreen
```

**F1** oder **S** öffnet die Regler im Vorschaufenster. Hier kannst Du auch die Maus verwenden. Mit **M** löst Du einen Einzelflug oder einen Schauer aus, mit **R** siehst Du den Aufbau von Anfang an. **N** erzeugt eine neue Stadt. **F11** wechselt zwischen Vollbild und Fenster, die **Leertaste** pausiert die Szene und **Esc** schließt sie. Die Vorschau hat eigene Startwerte. **F2** speichert sie sofort für das nächste Vorschaufenster. Die Sitzung bleibt entsperrt.

[StarryNight.qml](qml/StarryNight/StarryNight.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/StarryNight/README.md)

## Rat Race

Drei Ratten auf einer braunen Rennbahn. Wer vorne liegt, bekommt einen goldenen Ring um sein Porträt. Manchmal schläft die Spitzenreiterin mitten in der Kurve ein. Bei jedem Start werden die Namen neu ausgelost.

[![Die führende Ratte schläft in der Kurve, während die beiden anderen weiterlaufen.](previews/RatRace.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/RatRace.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/RatRace.tar.gz) · [Quellcode](qml/RatRace/) · [Optionale Videovorschau · 1 min](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/RatRace.mp4)

### Rat Race installieren

Öffne in VArch **Appearance → Screensaver**, wähle **RatRace** und klicke auf **Install scene**. Alternativ kannst Du die Szene mit diesem Befehl installieren.

```bash
~/.local/bin/varch-saver install 'https://github.com/XVergiliusX/VArch-Screensavers/blob/main/packages/RatRace.tar.gz'
```

Der Befehl prüft das Paket und registriert die QML-Szene in Deinem Benutzerkonto. Öffne die Galerie danach erneut. Mit **Apply** wählst Du Rat Race als aktiven Bildschirmschoner.

Für den manuellen Download hat `RatRace.tar.gz` die SHA-256-Prüfsumme `09bd112e095b749ec4ae933fc2eb4c8907bc095018b8fbeaada822ceb9cf29c9`.

### Rat Race starten

```bash
qml6 ~/.local/share/varch/screensavers/RatRace/Preview.qml -- --fullscreen
```

**F11** wechselt zwischen Vollbild und Fenster. **N** startet ein neues Rennen. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

[RatRace.qml](qml/RatRace/RatRace.qml) ist der Einstieg für VArch. [Ablauf, Ressourcen und Tests](qml/RatRace/README.md)

## 3D Pipes

Zwei glänzende Rohre wachsen auf schwarzem Grund. Sie biegen ab, kreuzen sich in unterschiedlichen Tiefen und verschwinden hintereinander. Nach jeder Runde entsteht ein neues Netz.

[![Bunte Rohre mit runden Bögen und Kugelgelenken auf Schwarz.](previews/Pipes.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/Pipes.tar.gz) · [Quellcode](qml/Pipes/) · [Optionale Videovorschau · 1 min](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Pipes.mp4)

### 3D Pipes installieren

Kopiere den gesamten Block ins Terminal. Die Erstinstallation lässt einen vorhandenen Ordner `Pipes` unangetastet.

```bash
(
  set -e
  ziel="$HOME/.local/share/varch/screensavers"
  paket=$(mktemp)
  trap 'rm -f -- "$paket"' EXIT
  curl -fsSL 'https://raw.githubusercontent.com/XVergiliusX/VArch-Screensavers/main/packages/Pipes.tar.gz' -o "$paket"
  echo "00cfbce829fd174134f370763f34d63968c2a8e25c7359f81e7f5262449489e8  $paket" | sha256sum -c -
  mkdir -p "$ziel"
  mkdir "$ziel/Pipes"
  tar -xzf "$paket" --strip-components=1 -C "$ziel/Pipes"
)
```

### 3D Pipes starten

```bash
qml6 ~/.local/share/varch/screensavers/Pipes/Preview.qml -- --fullscreen
```

**F11** wechselt zwischen Vollbild und Fenster. **N** beginnt ein neues Netz. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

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

**Schon die alte Version installiert?** VArch behält ein geprüftes Paket beim erneuten Installieren bei. Verschiebe deshalb zuerst den Ordner `~/.local/share/varch/screensavers/Maze` als Sicherung aus dem Ordner `screensavers` heraus. Führe dann den Installationsbefehl oben aus. Falls der Download scheitert, verschiebe die Sicherung zurück. Der Name `Maze` bleibt gleich, auch in Deiner Mix-Auswahl.

SHA-256 von `packages/Maze.tar.gz` ist `a60de3ff89b058526b88c9720f31e830f83b2f5b2e8ba7ed3b8d40b0a955490f`.

### Maze spielen

```bash
qml6 ~/.local/share/varch/screensavers/Maze/Preview.qml
```

Übernimm mit **F1** die Kamera. Mit **W/S** gehst Du vor und zurück, mit **A/D** drehst Du Dich. Die Pfeiltasten gehen auch. Findest Du die geheime Tür, geh mit **W** hindurch. Dahinter wartet ein neues Labyrinth. Ein weiteres **F1** setzt die automatische Fahrt fort.

In der eigenständigen Vorschau wechselt **F11** ins Vollbild und zurück. Die **Leertaste** pausiert die Szene. **Esc** schließt das Fenster. Die Vorschau sperrt die Sitzung nicht.

Der Spielmodus auf dem Sperrbildschirm benötigt eine VArch-Version mit interaktiven Schonern. Dort zeigt **Esc** die Passworteingabe an. Ältere VArch-Versionen spielen weiter die automatische Fahrt ab.

[Maze.qml](qml/Maze/Maze.qml) ist der Einstieg für VArch. [Aufbau und Tests](qml/Maze/README.md)
