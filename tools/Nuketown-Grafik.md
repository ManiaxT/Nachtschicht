# Nuketown · Material- und Lichtprüfung

[Materialarchiv öffnen](nuketown.html) · [Quellverzeichnis](town_assets.json) · [Lizenz bei Poly Haven](https://polyhaven.com/license)

Das lokale Archiv zeigt die unbearbeiteten Ausgangstexturen. Kanal und Kachelung lassen sich ohne Godot wechseln. Die Färbung von Haus Mint, Haus Sonne und Feuerwache entsteht erst im Shader.

## Materialquellen

Alle zehn Sets stammen aus der CC0-Bibliothek von Poly Haven. Die 1K-JPEGs liegen unter `Nachtschicht/town_pbr/`. Jedes Set enthält Grundfarbe in sRGB, eine OpenGL-Normalenkarte und lineare ORM-Daten. Poly Haven bezeichnet diese Kanalfolge als ARM. Rot enthält Umgebungsverdeckung, Grün Rauheit und Blau Metallanteil. Nur die Stahlflächen lesen den Metallanteil aus.

| Einsatz | Quelle | Wiederholung |
|---|---|---|
| Wendeplatz, Zufahrt | [Asphalt 02](https://polyhaven.com/a/asphalt_02) | 3,60 m |
| Gestrichene Fassaden | [Weathered Plank Siding](https://polyhaven.com/a/weathered_plank_siding) | 1,75 m |
| Ziegel | [Brick Wall 005](https://polyhaven.com/a/brick_wall_005) | 1,65 m |
| Dächer | [Grey Roof 01](https://polyhaven.com/a/grey_roof_01) | 7,60 m |
| Putz | [Grey Plaster](https://polyhaven.com/a/grey_plaster) | 1,25 m |
| Wüstenboden | [Dry Ground 01](https://polyhaven.com/a/dry_ground_01) | 4 m |
| Eichenboden | [Oak Wood Planks](https://polyhaven.com/a/oak_wood_planks) | 1,60 m |
| Beton | [Brushed Concrete](https://polyhaven.com/a/brushed_concrete) | 2,50 m |
| Tore | [Metal Plate](https://polyhaven.com/a/metal_plate) | 0,62 m |
| Zäune und Balken | [Weathered Brown Planks](https://polyhaven.com/a/weathered_brown_planks) | 1,80 m |

Im Repository-Stamm prüft `python3 tools/fetch_assets.py --verify` alle lokalen Dateien gegen die hinterlegten Größen und Prüfsummen. Ohne Schalter stellt das Skript fehlende oder beschädigte Dateien wieder her. `--refresh` aktualisiert die Referenzdaten über die Poly-Haven-API. Im Spiel erfolgt kein Download.

## Profile

- Godot importiert die 1K-Maps für Windows mit S3TC und Mipmaps. Bei hoher Detailstufe nutzt Forward+ zusätzlich SSIL, SSR, drei einmalig erfasste Reflexionssonden, vier Straßenleuchten und Staub. Nach einem Tageszeitwechsel werden die Sonden neu aufgebaut.
- Der Chromebook-Starter verlinkt das Quellverzeichnis. Beim Laden der Karte reduziert Godot die Bilder auf 512 × 512 und erzeugt Mipmaps. Beide Grills haben je sechs statt vierzehn Rauchpartikel. Die zusätzlichen Lichtquellen, Sonden und Staub bleiben aus.
- `town_surface.gdshader` nutzt die Achsen der gedrehten Bauteile und Abstände in Metern. `suburb.gdshader` erhält Fahrbahnmarkierungen, Reifenspuren und Ölflecken. Bei fehlenden Sets bleibt die prozedurale Darstellung verfügbar.
- Normale Headless-Tests überspringen das Dekodieren der Bilder. Der Materialtest aktiviert es ausdrücklich.

## Tests ohne Fenster

Aus dem Repository-Stamm mit Godot 4.5 im Suchpfad ausführen. Für den Chromebook-Starter kann alternativ die Umgebungsvariable `GODOT` auf die lokale ausführbare Datei zeigen.

```sh
godot --headless --path Nachtschicht --script ../tests/town_pbr.gd
python3 Chromebook/start.py --headless --script ../../tests/town_pbr.gd
python3 Chromebook/start.py --headless --script ../../tests/town_views.gd -- /tmp 3
```

Der erste Test prüft die Texturzuordnung, Shader-Parameter, drei Tageszeiten und das Zurückschalten der Detailstufe. Der Kameratest prüft ohne Fenster nur Aufbau und Transformationen.

## Sichtprüfung am Hauptrechner

Im Editor zunächst die Texturen importieren. Für die Bildaufnahme auf einem System mit Grafikzugang den folgenden Befehl für 1 (Tag), 2 (Abend) und 3 (Nacht) ausführen. Der Zielordner muss absolut sein.

```powershell
1..3 | ForEach-Object {
    godot --path Nachtschicht --resolution 1280x720 --script ../tests/town_views.gd -- "$PWD/output/Nuketown" $_
}
```

Mit einem zusätzlichen Argument `legacy` nach der Tageszeit verwendet derselbe Kameralauf die prozeduralen Materialien bei gleicher Beleuchtung. Die Aufnahmen erhalten getrennte Dateinamen.

Asphalt in flachem Blickwinkel auf Flimmern prüfen. Am Bus und den Häusern die Helligkeit des Chroms, die Ausrichtung der Ziegel, Fassaden und Dachreihen sowie die Lesbarkeit der Silhouetten vergleichen. Danach die Bildrate im Kampf auf echter Hardware messen. Die Kameras liefern keine FPS-Abnahme.

## High-Galerie

[15 Aufnahmen mit Materialdetails und Tagesvergleich](../output/Nuketown-High/index.html)

Für eine Wiederholung eine separate Kopie des Hauptprojekts mit importierten Texturen vorbereiten und `ForwardPlus-Hoch.cfg` dort als `override.cfg` ablegen. Der Aufnahmetest benötigt einen Vulkan-fähigen Display-Treiber. Er zeichnet direkt in ein SubViewport mit 960 × 540 Pixeln. Der reine Headless-Treiber verarbeitet keine Bilder.

```sh
godot --path tmp/town-import --rendering-method forward_plus --rendering-driver vulkan --disable-render-loop --script ../../tests/town_high.gd -- "$PWD/output/Nuketown-High"
godot --headless --path Nachtschicht --script ../tests/town_daylight.gd
```

Der Tagesvergleich zeigt den Wendeplatz in Welle 1, 10, 20 und 25 nach dem jeweiligen Lichtübergang. Das kurzzeitige Leuchten am Horizont ist für diese Vergleichsaufnahmen ausgeschaltet. Die Aufnahmen stammen aus einer isolierten Godot-Szene ohne laufenden Kampf und ohne HUD.

## Haus Mint

Für neue Varianten die [ursprünglichen Aufnahmen](../output/Haus-Mint/index.html) im Archiv belassen. Dieselbe Projektkopie mit dem Hoch-Profil verwenden. Jede Variante in einem eigenen Prozess starten, damit TAA und Reflexionen dieselbe Ausgangslage haben. Der Test fixiert die Kamera `02-Fassade`, Mittag, Seed 9214 und einen Aufwärmframe. Staub, Rauch und Lampenflackern sind während der Aufnahme aus.

```sh
for shot in Mint-A-18cm Mint-B-23cm Mint-C-28cm; do
    godot --path tmp/town-import --rendering-method forward_plus --rendering-driver vulkan --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Haus-Mint/Varianten" "$shot"
done
```

Die Texturkachel enthält 14 Reihen. Bei der ursprünglichen Kachelhöhe von 1,75 m waren im Mittel 12,5 cm pro Reihe sichtbar. Für A, B und C beträgt die Kachelhöhe 2,52 m, 3,22 m bzw. 3,92 m. Die Breite bleibt bei 1,75 m. Beide Häuser verwenden `HOUSE_BOARD_CM = 23`. Nur für die ursprüngliche Versuchsreihe kann `mint_board_height_cm` unabhängig gesetzt werden. Ein Wert von 0 aktiviert die ursprüngliche Materialteilung mit der Garage.

### Erste Sichtprüfung an Haus Mint

[Vorher und nachher sowie sieben Kameras auf Hoch und Niedrig](../output/Haus-Mint/Umbau/index.html). Die Aufnahmen stammen aus Godot 4.5 auf dem Chromebook mit Mesa llvmpipe bei festem Mittag. Vor dem Rendern die Hoch-Kopie einschließlich der neuen `house_exterior.gd` aktualisieren und die Chromebook-Fassung mit dem Starter synchronisieren.

```sh
godot --headless --path Nachtschicht --script ../tests/house_exterior.gd
godot --headless --path Nachtschicht --script ../tests/town_pbr.gd
python3 Chromebook/start.py --headless --script ../../tests/house_exterior.gd
python3 Chromebook/start.py --headless --script ../../tests/town_pbr.gd
godot --path tmp/town-import --rendering-method forward_plus --rendering-driver vulkan --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Haus-Mint/Umbau" --mint-review
godot --path Chromebook/spiel --rendering-method gl_compatibility --rendering-driver opengl3 --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Haus-Mint/Umbau/Niedrig" --mint-review
```

Der Geometrietest misst die Wandfelder vor dem Zusammenfassen der Meshes. Fenster, Treppenausgang und Türen zählen als vorgesehene Öffnungen. Die Standbilder zeigen an der sonnigen Seite auf Niedrig sehr helle Leisten. Eine Prüfung in Bewegung und eine Messung der Bildrate stehen aus.


## Vergleich beider Häuser

[Galerie mit Eingängen, Veranden, Sockeln, Fenstern und Dachkanten](../output/Haeuser/index.html). Der Aufnahmetest verwendet dieselben lokalen Kamerapositionen an beiden Häusern. Die Sonne trifft die gedrehten Fassaden aus unterschiedlichen Richtungen. Die Aufnahmen zeigen das Spiel mit festem Mittagslicht ohne Kampf oder HUD. Die im Abschnitt zu Haus Mint beschriebene Projektkopie vor dem Rendern synchronisieren.

```sh
godot --path tmp/town-import --rendering-method forward_plus --rendering-driver vulkan --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Haeuser" --houses
godot --path Chromebook/spiel --rendering-method gl_compatibility --rendering-driver opengl3 --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Haeuser/Niedrig" --houses
```

Hinter `--houses` lassen sich einzelne Aufnahmen wie `Sonne-Eingang` oder `Mint-Garten` angeben. Auf dem Chromebook nacheinander rendern. Der [Geometrietest](../tests/house_exterior.gd) prüft zusätzlich die freien Bereiche der Türöffnungen und Veranden gegen die sichtbaren Dreiecke beider Varianten.

### Blumen und Wohnzimmer

[Vergleich mit neun Kamerapositionen pro Haus](../output/Einrichtung/index.html). Die Aufnahmen verwenden Seed 9214, Mittag, 960 × 540 und dieselben lokalen Kamerapositionen für beide Häuser. Das Hauptprojekt und die Chromebook-Fassung nacheinander prüfen. Die Projektkopie für Hoch wie oben aktualisieren und die neuen Dateien `house_plants.gd`, `house_crt.gd`, `house_crt.gdshader` und `house_finish_gl.gdshader` mitkopieren. Der Chromebook-Starter synchronisiert die Quellen für Niedrig.

```sh
godot --headless --path Nachtschicht --script ../tests/house_props.gd
python3 Chromebook/start.py --headless --script ../../tests/house_props.gd
godot --path tmp/town-import --rendering-method forward_plus --rendering-driver vulkan --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Einrichtung" --props
godot --path Chromebook/spiel --rendering-method gl_compatibility --rendering-driver opengl3 --disable-render-loop --fixed-fps 60 --script ../../tests/town_high.gd -- "$PWD/output/Einrichtung/Niedrig" --props
```

Hinter `--props` können einzelne Namen wie `Mint-Fernseher` oder `Sonne-Seitenbeet` stehen. Der Test wertet die erzeugten Eckpunkte und ihre umschließenden Quader aus. Er prüft die Lage der Bücher in den Fächern, Auflage und Überschneidungen der Polster, die Füße von Sofa und Fernseher, die Bildröhre und den Abstand der Pflanzen zu Wand und Fensterbank. Kleine Zierauflagen werden getrennt von den tragenden Teilen behandelt. Flimmern, die Beleuchtung bei Bewegung und die Bildrate erfordern eine Prüfung im Spiel.

Im Compatibility-Renderer verwendet das gemeinsame Mesh der Einrichtung einen [eigenen Shader](../Nachtschicht/house_finish_gl.gdshader). Er erhält die Oberflächentypen von Holz, Stoff, Messing und Emaille und spart die Berechnungen für Waffenlacke und anisotrope Texturfilterung. Die Geometrie ist auf beiden Profilen identisch. Das Testbild wird für OpenGL in sRGB und für Forward+ im linearen Farbraum ausgegeben. Die Unterschiede in der Raumbeleuchtung sind besonders am Beistelltisch gut sichtbar.

### Licht auf dem Chromebook

Die Kamera bleibt fest. `town_daylight.gd` skaliert auf der gesamten Nuketown-Karte im Compatibility-Renderer das direkte Sonnenlicht tagsüber auf 53 Prozent. Im Verlauf der Dämmerung wird die Korrektur weich zurückgenommen. Die Umgebungshelligkeit, die Nacht und das Hoch-Profil bleiben unverändert. In der Straßenansicht von Haus Sonne sank bei Mittag der Anteil fast weißer Pixel (alle drei 8-Bit-Kanäle mindestens 250) von 4,5 auf 0,8 Prozent. Die Messung gilt für diese einzelne Aufnahme. Weiße Metallteile und helle Pflasterflächen in direkter Sonne im Spiel erneut beurteilen.
