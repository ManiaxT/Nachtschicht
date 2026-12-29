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

### Küche und Obergeschoss

Die [Galerie](../output/Kueche-OG/index.html) enthält neun Perspektiven für jedes Haus und jedes Profil bei Mittag. Für die Aufnahmebefehle aus dem Abschnitt „Blumen und Wohnzimmer“ den Ordner `Einrichtung` durch `Kueche-OG` und die Option `--props` durch `--kitchen` ersetzen. Die Kopie für Hoch benötigt auch `house_objects.gd`. Für Einzelaufnahmen den Namen hinter der Option ergänzen, etwa `--kitchen Mint-Herd`.

Der [Blender-Generator](build_house_objects.py) erzeugt aus Profilen geschlossene Körper. Die Dreiecke stehen im [Godot-Quelltext](../Nachtschicht/house_objects.gd) und werden beim Aufbau in das gemeinsame Möbelmodell integriert. Zum Spielen ist Blender entbehrlich. Bei Modelländerungen aus dem Repository mit Blender 4.5 ausführen.

```sh
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_house_objects.py
godot --headless --path Nachtschicht --script ../tests/house_kitchen.gd
```

Kessel samt Griff und Ausguss 372 Dreiecke, Lampenfuß 188. Das gemeinsame Limit im Test liegt bei 600. Die folgende Zählung umfasst je Haus die von `kitchen()` und `upstairs()` erzeugten Dreiecke einschließlich Zubehör. Gebäudehülle und separat aufgesetzte Bilder sind ausgenommen.

| Haus | Küche vorher | Küche jetzt | Obergeschoss vorher | Obergeschoss jetzt |
|---|---:|---:|---:|---:|
| Mint | 25 220 | 23 764 | 17 632 | 14 284 |
| Sonne | 25 220 | 23 764 | 13 852 | 12 828 |

Der Test kontrolliert die Ausrichtung der Blender-Flächen und die Abstände ausgewählter Geräte anhand ihrer umschließenden Quader. Er prüft die Auflage des Mixers, des Bretts, des Kochfelds und der Lautsprecher sowie die Höhe der Anlagen über dem Sideboard. Kleine Beschläge, Kontaktstellen bei Bewegung und Bildrate separat im Spiel beurteilen.

### Küchenvergleich A, B und C

[Galerie mit sechs Perspektiven je Haus](../output/Kuechen-ABC/index.html). Alle drei Modelle nutzen die bereits ausgewählte Materialvariante C. Die Buchstaben in diesem Vergleich bezeichnen allein die Modellierung und die Kantenglättung.

| Modell | Änderungen | Dreiecke pro Küche |
|---|---|---:|
| A | Bisherige Geometrie, Standardprofil | 23.764 |
| B | Flächengewichtete Normalen, feinere Rundungen, durchgehender Wasserhahn, vereinfachte verdeckte Tellerflächen | 25.252 |
| C | Zusätzlich gebogene Möbelgriffe und Kesselbügel, Fasen an Drehknöpfen, Spülrand, Schneidebrett und Kochfeld, Kantenglättung | 27.144 |

Beide Küchen verwenden standardmäßig C auf Hoch und Niedrig. Für Vergleiche lassen sich A und B mit `python3 Chromebook/start.py -- --kitchen-a` oder `python3 Chromebook/start.py -- --kitchen-b` auswählen. Für Hoch entsprechend `godot --path Nachtschicht -- --kitchen-a` oder `--kitchen-b`. Das Spiel erstellt nur das gewählte Küchenmodell. Der Vergleich hält alle drei Modelle im Speicher und tauscht sie vor der Aufnahme in beiden Häusern aus.

Bei C glättet auf Niedrig ein [Kontrastfilter](../Nachtschicht/kitchen_aa.gdshader) die 3D-Ansicht vor dem HUD. Godot 4.5 hat FXAA im Compatibility-Renderer abgelehnt. Der 2×-MSAA-Versuch im Software-Renderer wurde beim ersten Aufwärmbild abgebrochen. Auf Hoch ergänzt FXAA das vorhandene TAA. Die Kantenglättung betrifft das gesamte Bild. Das zusätzliche Modellieren beschränkt sich auf die Küchen.

Im [Aufnahmeskript](../tests/kitchen_compare.gd) gelten Seed 9214, Mittag, 960 × 540 und dieselben lokalen Kamerapositionen. Die Reihenfolge wechselt pro Blickwinkel zwischen ABC, BCA und CAB. Nach einem Aufwärmbild samt Bildauslese folgt ein gemessener Frame inklusive synchroner Bildauslese. Die Zeit für den PNG-Export ist ausgeschlossen. Die Messung umfasst die gesamte sichtbare Szene und bei C die Glättung. Einzelwerte und Mediane sind Vergleichswerte des Software-Renderers auf zwei CPU-Kernen. Sie erlauben keine direkte Prognose der Spielbildrate oder der isolierten Geometriekosten. Die separat erzeugten Bodenfliesen und Teile der Arbeitsplatte sind in der Dreieckszahl nicht enthalten.

Projektkopie für Hoch und Chromebook-Quellen synchronisieren, dann nacheinander ausführen.

```sh
godot --headless --path Nachtschicht --script ../tests/kitchen_detail.gd
godot --path Chromebook/spiel --rendering-method gl_compatibility --disable-render-loop --fixed-fps 60 --script ../../tests/kitchen_compare.gd -- "$PWD/output/Kuechen-ABC/Niedrig"
godot --path tmp/town-import --rendering-method forward_plus --disable-render-loop --fixed-fps 60 --script ../../tests/kitchen_compare.gd -- "$PWD/output/Kuechen-ABC/Hoch"
python3 tools/kitchen_compare.py
```

### Fassaden, Garagen und Feuerwache (Variante C)

Die [Vorher/Nachher-Galerie](../output/Fassaden-C/index.html) zeigt acht unveränderte Perspektiven auf Hoch und Niedrig (Häuser, Garagen, Rücktreppe, Feuerwache und Nachtlesbarkeit) sowie die überarbeitete Ansicht `Sonne-Garage`. Der [Blender-Generator](build_building_objects.py) erzeugt neun geschlossene Beschlag- und Leuchtenteile (Schwanenhals-Außenleuchte, Messing-Alarmglocke, Dach-Drehlicht und Garagen-Wandlaterne; zusammen 1.392 Dreiecke) in [building_objects.gd](../Nachtschicht/building_objects.gd).

```sh
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_building_objects.py
godot --headless --path Nachtschicht --script ../tests/building_exterior.gd
python3 Chromebook/start.py --headless --script ../../tests/building_exterior.gd
python3 Chromebook/start.py --disable-render-loop --fixed-fps 60 --script ../../tests/facade_views.gd -- "$PWD/output/Fassaden-C/Nachher/Niedrig"
bash ../.tools/virtual-screen/run.sh --path "$PWD/tmp/town-import" --disable-render-loop --fixed-fps 60 --script "$PWD/tests/facade_views.gd" -- "$PWD/output/Fassaden-C/Nachher/Hoch"
python3 tools/facade_views.py
```

### Pflanzen und Gärten (Variante C)

Die [Vorher/Nachher-Galerie](../output/Pflanzen-C/index.html) zeigt sieben Perspektiven auf Hoch und Niedrig (Eingangsbeet, sonniges Seitenbeet, Blumenkasten, Zimmerpflanze, Hecke, Garten/Rasen und Wüstenflora). Der [Blender-Generator](build_plant_objects.py) erzeugt acht geschlossene Pflanzenkörper (Blütenkelch, Büschelblüte, Pollenkissen, Kelchblätter, Knospe, geschwungenes Blatt, Keramiktopf und Erdhügel; zusammen 1.246 Dreiecke) in [plant_objects.gd](../Nachtschicht/plant_objects.gd).

Ergänzend ersetzt der [Außenpflanzen-Generator](build_flora_objects.py) ([flora_objects.gd](../Nachtschicht/flora_objects.gd), [flora_mesh.gd](../Nachtschicht/flora_mesh.gd)) die bisherigen Low-Poly-Außenmodelle durch vorgebackene Blender-4.5-Hero-Meshes mit flächengewichteten bzw. kronenweichen Normalen, Vertex-AO und Variante-C-Profilen (zusammen 37.058 Hero-Dreiecke + 214 Komponentendreiecke): Vorortbaum (8.684 statt 10.748 Dreiecke), Saguaro A/B (4.306 / 4.412), Kugelkaktus-Gruppe (2.666), Mojave-Agave (1.224), Kreosotbusch (4.342), Joshua-Baum A/B (5.216 / 6.208) sowie Buchsbaum-Zweige, Yucca-Schwerter und Beetsaum-Steine. [Vorher/Nachher-Galerie der Außenpflanzen](../output/Flora-C/index.html).

```sh
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_plant_objects.py
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_flora_objects.py
godot --headless --path Nachtschicht --script ../tests/plant_materials.gd
godot --headless --path Nachtschicht --script ../tests/house_props.gd
python3 Chromebook/start.py --headless --script ../../tests/plant_materials.gd
python3 Chromebook/start.py --disable-render-loop --fixed-fps 60 --script ../../tests/flora_views.gd -- "$PWD/output/Flora-C/Nachher/Niedrig"
bash ../.tools/virtual-screen/run.sh --path "$PWD/tmp/town-import" --disable-render-loop --fixed-fps 60 --script "$PWD/tests/flora_views.gd" -- "$PWD/output/Flora-C/Nachher/Hoch"
python3 tools/flora_views.py
```

### Straße und Fahrzeuge (Variante C)

Die [Vorher/Nachher-Galerie](../output/Strasse-C/index.html) zeigt acht Perspektiven (7× Mittag, 1× Nacht) auf Hoch und Niedrig: Ortsschild, kantige 1950er-Rechteck-Straßenlaterne & Transformator, Briefkasten & Limousine, verzinkte Mülltonne & Holzzaun, Bordstein & Gully, Wendeplatz mit Bus/Lkw, Cabrio sowie Nachtlesbarkeit. Der [Blender-Generator](build_street_objects.py) erzeugt sechs geschlossene Straßenbauteile (`COBRA_ARM`, `COBRA_HOOD`, `COBRA_LENS`, `CERAMIC_BELL`, `MARQUEE_SOCKET`, `MARQUEE_BULB`; zusammen 844 Dreiecke) in [street_objects.gd](../Nachtschicht/street_objects.gd). Straßenlaternen, Fahrzeuge, Briefkästen und Bordsteine/Gullys bleiben ohne Normalen-Weichzeichnung (`Detail.smooth`), damit die charakteristischen kantigen 1950er-Blech- und Fasenprofile erhalten bleiben.

```sh
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_street_objects.py
godot --headless --path Nachtschicht --script ../tests/street_materials.gd
python3 Chromebook/start.py --headless --script ../../tests/street_materials.gd
python3 Chromebook/start.py --disable-render-loop --fixed-fps 60 --script ../../tests/street_views.gd -- "$PWD/output/Strasse-C/Nachher/Niedrig"
bash ../.tools/virtual-screen/run.sh --path "$PWD/tmp/town-import" --disable-render-loop --fixed-fps 60 --script "$PWD/tests/street_views.gd" -- "$PWD/output/Strasse-C/Nachher/Hoch"
python3 tools/street_views.py
```

### Gelände, Wüstenfelsen und Ferne (Variante C)

Die [Vorher/Nachher-Galerie](../output/Gelaende-C/index.html) zeigt sieben Perspektiven (5× Mittag, 1× Abendrot, 1× Nacht / Entwurf-3-Abgleich) auf Hoch und Niedrig: Asphalt & Markierungen, Gehweg & Betonfugen, Mojave-Wüstensand, Sandsteinfelsen in der Nahansicht, 3-stufige Bergkette & Tageshimmel, Goldene Stunde sowie Nachtstimmung. Der [Blender-Generator](build_terrain_objects.py) erzeugt drei gebrochene Mojave-Sandsteinfelsen (`DESERT_ROCK_A/B/C`, zusammen `2.320` Dreiecke) in [terrain_objects.gd](../Nachtschicht/terrain_objects.gd) ([terrain_mesh.gd](../Nachtschicht/terrain_mesh.gd)) auf Variante-C-Profil `C.ROCK` (`exterior_material()`). [mesa.gdshader](../Nachtschicht/mesa.gdshader) und [fallout.gdshader](../Nachtschicht/fallout.gdshader) nutzen eine belichtungsabgestimmte sRGB-Tonwertkurve für konsistente Darstellung zwischen Forward+ und Chromebook/OpenGL.

```sh
blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_terrain_objects.py
godot --headless --path Nachtschicht --script ../tests/terrain_materials.gd
python3 Chromebook/start.py --headless --script ../../tests/terrain_materials.gd
python3 Chromebook/start.py --disable-render-loop --fixed-fps 60 --script ../../tests/terrain_views.gd -- "$PWD/output/Gelaende-C/Nachher/Niedrig"
bash ../.tools/virtual-screen/run.sh --path "$PWD/tmp/town-import" --disable-render-loop --fixed-fps 60 --script "$PWD/tests/terrain_views.gd" -- "$PWD/output/Gelaende-C/Nachher/Hoch"
python3 tools/terrain_views.py
```
