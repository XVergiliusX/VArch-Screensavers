# VArch Screensavers

Eine Sammlung von Bildschirmschonern für VArch. Jede Szene läuft live in Qt Quick. Du kannst sie einzeln installieren und im Fenster oder im Vollbild ausprobieren.

[3D Pipes](#3d-pipes) · [Maze](#maze)

Für die Vorschau brauchst Du Qt Quick und `qml6`. Die Installationsbefehle prüfen das jeweilige QML-Paket und legen es in Deinem Benutzerkonto ab. Die Videos sind optional. Welche Szenen Du in der VArch-Galerie auswählen kannst, hängt von Deiner VArch-Version ab.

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
