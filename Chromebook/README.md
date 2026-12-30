# Nachtschicht auf dem Chromebook

Dieses separate Godot-Projekt startet unter Linux mit OpenGL 3 im Fenster (anfangs 960 × 540, maximal 60 FPS). Es nutzt den eigenen Profilordner `Nachtschicht Chromebook`. Das Windows-Projekt behält Forward+ und seine eigenen Grafikeinstellungen.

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

## Auflösung wählen

Unter **Einstellungen** lassen sich oben die Fenstergröße und die 3D-Auflösung getrennt von den Grafikdetails ändern. Links und rechts auf der Schaltfläche wechselst du zwischen den Werten. Die Auswahl wird im Profil gespeichert. Zur Auswahl stehen Fenstergrößen, die auf die aktuelle Arbeitsfläche passen. Ein Wechsel der Fenstergröße beendet den Vollbildmodus.

**Auto** begrenzt die 3D-Ansicht im 960 × 540-Fenster auf 85 % (816 × 459). Bei 1280 × 720 verwendet Auto 960 × 540. Manuell stehen 50 %, 67 %, 75 %, 85 % und 100 % zur Wahl. 100 % entspricht der aktuellen Fenster- oder Vollbildauflösung. Das Menü zeigt die zugehörigen Pixelmaße an. Die Schrift und das HUD bleiben bei jeder Einstellung in der Fensterauflösung.

## Grafikprofil

OpenGL nutzt bis zu drei lokale Lichter pro Objekt, einfachere Rundungen und ein gröberes Bergpanorama. Auf Frostwacht V2 verdecken massive Steinwände dahinterliegende Objekte. Kleine Beschläge werden nach Entfernung gruppiert. Kollisionen, Wegfindung und bewegliche Tore bleiben unverändert. Die Einstellungen gelten nur für das Chromebook-Projekt.

## Leistung vergleichen

```bash
./Chromebook/start.py --audio-driver Dummy --script ../benchmark.gd -- messung 0 uncapped fixed
```

Die Karten-IDs sind 0 für Frostwacht, 1 für Nuketown, 2 für Hafen und 3 für Frostwacht V2 (Solo-Rohbau). Verwende als Namen ein einzelnes Wort. Der Test läuft im Grafikfenster ohne Profiländerungen und speichert Vergleichsbilder unter `/tmp/ns-messung-*.png`. Mit `fixed` werden nach sechs Aufwärmbildern je 240 Bilder für Menü, Editor und Kampf gemessen. `uncapped` hebt nur für diesen Durchlauf das Bildratenlimit auf. Für einen Vergleich die gleiche Karte, Fenstergröße und Stromversorgung verwenden.

## Frostwacht V2 prüfen

Mit `./Chromebook/start.py -- --frost-v2` ist die Testkarte beim Start im Menü vorausgewählt.

Vom Projektstamm aus lassen sich die Laufproben und die Bilder der Testkarte wiederholen. Die Aufnahmen landen im angegebenen Verzeichnis. Gleichnamige Bilder werden ersetzt. Der dritte Aufruf misst zusätzlich mit `arena` die zehnte Welle im Königssaal.

```bash
./Chromebook/start.py --headless --script ../../tests/frost_v2.gd -- --verify
./Chromebook/start.py --resolution 1280x720 --audio-driver Dummy --script ../../tests/frost_v2_views.gd -- "$PWD/tmp/Frostwacht-V2"
./Chromebook/start.py --audio-driver Dummy --script ../benchmark.gd -- v2 3 fixed arena
```

### Messung am Brückenkopf

Zwei Durchläufe mit `3 fixed arena` auf dem Chromebook mit Intel ADL GT2, virgl, Godot 4.5 und 960 × 540 Pixeln. Jeder Wert ist der Mittelwert über 240 Bilder. Das Ziel liegt bei 60 FPS.

| Szene | Vor der Optimierung | Nachher, Lauf 1 | Nachher, Lauf 2 |
|---|---:|---:|---:|
| Menü | 49,7 | 44,5 | 54,1 |
| Waffen-Editor | 46,5 | 57,5 | 60,0 |
| Zugbrücke, acht Gegner | 41,0 | 57,7 | 58,3 |
| Königssaal, Bosswelle | 51,5 | 58,7 | 60,1 |

Beim Brückenkampf sanken die Zeichenaufrufe von 596 auf 424 und die gerenderten Primitive von 944.390 auf 316.912. Die Messung im Menü schwankt besonders stark. Die Kurztests decken keine hohen Endloswellen ab.
