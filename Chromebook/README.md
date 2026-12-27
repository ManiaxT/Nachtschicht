# Nachtschicht auf dem Chromebook

Dieses separate Godot-Projekt startet unter Linux mit OpenGL 3 im Fenster (960 × 540, maximal 60 FPS). Es nutzt den eigenen Profilordner `Nachtschicht Chromebook`. Das Windows-Projekt behält Forward+ und seine eigenen Grafikeinstellungen.

## Start

Du brauchst Python 3 und Godot 4.5 für Linux. Im Stammverzeichnis des Repositories genügt folgender Aufruf, wenn `godot4` oder `godot` im Suchpfad liegt.

```bash
./Chromebook/start.py
```

Alternativ kannst du die ausführbare Datei lokal unter `Chromebook/godot` ablegen oder ihren Pfad explizit angeben.

```bash
GODOT=/pfad/zur/godot-datei ./Chromebook/start.py
```

Der Starter verknüpft unveränderte Spielskripte, Sounds und Fonts mit dem Hauptprojekt. Für OpenGL angepasste Skripte und Shader werden in `spiel/` erzeugt. Bearbeite gemeinsame Quellen unter `Nachtschicht/`. Die plattformspezifischen Anpassungen liegen in `start.py`, `spiel/chromebook.gd`, `spiel/materials_gl.gd`, `spiel/main.tscn` und `spiel/project.godot`.

## Leistung vergleichen

```bash
./Chromebook/start.py --audio-driver Dummy --script ../benchmark.gd -- messung 0 uncapped fixed
```

Die Karten-IDs sind 0 für Frostwacht, 1 für Nuketown und 2 für Hafen. Verwende als Namen ein einzelnes Wort. Der Test läuft im Grafikfenster ohne Profiländerungen und speichert Vergleichsbilder unter `/tmp/ns-messung-*.png`. Mit `fixed` werden nach sechs Aufwärmbildern je 240 Bilder für Menü, Editor und Kampf gemessen. `uncapped` hebt nur für diesen Durchlauf das Bildratenlimit auf. Für einen Vergleich die gleiche Karte, Fenstergröße und Stromversorgung verwenden.
