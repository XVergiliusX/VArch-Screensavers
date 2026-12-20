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

Für den manuellen Download hat `StarryNight.tar.gz` die SHA-256-Prüfsumme `58049a6cf7e7af6f5e351a6735fdeddc462b583bf496caf9bc5c960bc760a642`.

### Starry Night starten

```bash
qml6 ~/.local/share/varch/screensavers/StarryNight/Preview.qml -- --fullscreen
```

**F11** wechselt zwischen Vollbild und Fenster. **N** erzeugt eine neue Stadt. Die **Leertaste** pausiert die Szene oder setzt sie fort. **Esc** schließt die Vorschau. Die Vorschau sperrt die Sitzung nicht.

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

Fahr durch ein Ziegellabyrinth im Stil der 90er. Zwischen gerahmten Fraktalen huscht eine Maus durch den Gang. Nach jeder Runde ändern sich die Wege.

[![Die Maus kreuzt den Gang vor einem gerahmten Fraktal.](previews/Maze.jpg)](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Maze.mp4)

[QML-Paket herunterladen](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/packages/Maze.tar.gz) · [Quellcode](qml/Maze/) · [Optionale Videovorschau · 34 s](https://github.com/XVergiliusX/VArch-Screensavers/raw/main/previews/Maze.mp4)

### Maze installieren

Kopiere den gesamten Block ins Terminal. Er lädt die QML-Szene mit ihren Texturen, prüft die Datei und installiert sie in Deinem Benutzerkonto. Du brauchst weder Root-Rechte noch das Video.

```bash
(
  set -e
  ziel="$HOME/.local/share/varch/screensavers"
  paket=$(mktemp)
  trap 'rm -f -- "$paket"' EXIT
  curl -fsSL 'https://raw.githubusercontent.com/XVergiliusX/VArch-Screensavers/main/packages/Maze.tar.gz' -o "$paket"
  echo "5b9d7ef4a292fcbc88c20e77e598277b1a10363ab10676acdbf850d84a922b65  $paket" | sha256sum -c -
  mkdir -p "$ziel"
  mkdir "$ziel/Maze"
  tar -xzf "$paket" --strip-components=1 -C "$ziel/Maze"
)
```

Der Befehl für die Erstinstallation lässt einen vorhandenen Ordner `Maze` unangetastet.

### Live starten

```bash
qml6 ~/.local/share/varch/screensavers/Maze/Preview.qml
```

**F11** wechselt ins Vollbild und zurück. Die **Leertaste** pausiert die Fahrt oder setzt sie fort. **Esc** schließt das Fenster.

Die Vorschau sperrt die Sitzung nicht.

### Für die VArch-Integration

Der Einstieg ist [Maze.qml](qml/Maze/Maze.qml). Das skalierbare Item enthält keine Eingabehandler. Die umgebende Oberfläche steuert die Wiedergabe über `playing`. [Aufbau und Tests](qml/Maze/README.md)
