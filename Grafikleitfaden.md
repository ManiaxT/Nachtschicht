# Nachtschicht · Grafikleitfaden für Codex und Gemini

**Geltungsbereich** — Nuketown, Godot 4.5, Forward+ und Chromebook/OpenGL. [Arbeitsfolge in Kapitel 5b](Umsetzungsplan.md#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik). Haus Mint und Haus Sonne verwenden dieselben Bauteilmaße und Materialregeln. [Beide Häuser im Vergleich](output/Haeuser/index.html).

## 1. Gestaltungsziel

Nevada, 1957. Die Siedlung wirkt, als hätten die Bewohner gerade das Haus verlassen. Eine Lampe brennt hinter dem Vorhang, der Fernseher flimmert, am Straßenrand liegt trockener Sand. Das Unheimliche entsteht durch die Stille zwischen diesen Alltagsspuren. Die Architektur bleibt glaubwürdig bewohnbar, die Wege für den Kampf bleiben übersichtlich.

| Bisheriger Spielstand · Nacht | Entwurf 3 · verbindliche Stilreferenz |
|---|---|
| [![Godot bei Nacht](output/Nuketown-High/14-Nacht.png)](output/Nuketown-High/14-Nacht.png) | [![Licht- und Materialstudie](referenzen/Nuketown-Nacht-Zielbild-03.png)](referenzen/Nuketown-Nacht-Zielbild-03.png) |

**Entwurf 3 ist die gemeinsame Stilreferenz für Codex und Gemini.** Die Häuser erhalten breite, leicht überlappende Fassadenbretter und schmale cremefarbene Abschlussleisten. Kanten fangen das Licht mit kleinen Fasen ein. Lack zeigt einzelne Kratzer, hinter den Scheiben des Busses bleiben Sitzreihen erkennbar. An Blumen und Möbeln tragen Silhouette und Material die Form. Die höchste Detaildichte liegt in Griff- und Augenhöhe.

Für die Nacht gelten das tiefe Wolkenblau, das kühle Mondlicht und die warmen Lichtinseln von Entwurf 3. Die Straße zwischen Bus und Lkw bleibt matt und bis zur Feuerwache lesbar. [Entwurf 1](referenzen/Nuketown-Nacht-Zielbild-01.png) und [Entwurf 2](referenzen/Nuketown-Nacht-Zielbild-02.png) dokumentieren die früheren Varianten.

Das rechte Bild ist eine KI-gestützte Konzeptstudie. Für Maße, Fahrzeugpositionen, Sichtlinien und Durchgänge gilt die Godot-Szene. Für Haus Mint und Haus Sonne gilt Variante B mit 23 cm sichtbarer Bretthöhe.

## 2. Gemeinsame Regeln für Gebäude und Dekoration

- **Maßstab.** Eine Godot-Einheit entspricht einem Meter. Türöffnung, Fensterbank und Spieleraugenhöhe dienen gemeinsam als Maßstab. Rahmenstärken, Blumenkästen, Möbel und Bücher im selben Bild aus Spielhöhe prüfen. Ein kleines Objekt muss auch ohne übergroße Kanten oder gesättigte Farben erkennbar sein.
- **Form.** Die Silhouette und wichtige Fugen erhalten Geometrie. Feine Poren, Fasern und Kratzer entstehen im Material. Licht soll sich an schmalen Fasen brechen. An jeder Ecke muss nachvollziehbar sein, welches Bauteil wo endet.
- **Farbe.** Haus Mint trägt ausgebleichtes Mintgrün, Haus Sonne warmes Senfgelb. Cremeweiße Leisten, gealtertes Holz und gedecktes Ziegelrot verbinden beide. Gesättigte Akzente für interaktive Objekte reservieren. Keine kräftigen Farbfilter über das gesamte Bild legen.
- **Alterung.** Wasserlaufspuren unter Fensterbänken, Staub am Sockel, blanke Stellen an Griffen und leichte Ausbleichung auf der Sonnenseite gezielt setzen. Eine gleichmäßige Schmutzschicht über alle Flächen vermeiden.
- **Material.** Kreidiger Anstrich, Holz, Papier, Stoff und Gummi reflektieren breit und schwach. Glas, Chrom und lackiertes Blech zeigen gezielte Glanzlichter. Nur freiliegendes Metall erhält einen hohen Metallanteil. Grundfarbe in sRGB, OpenGL-Normalen und ORM linear importieren. Bei ORM stehen Rot für Umgebungsverdeckung, Grün für Rauheit und Blau für Metallanteil.
- **Detaildichte.** Benachbarte Oberflächen aus gleicher Entfernung auf ähnlich scharfe Maserung, Kanten und Beschriftung prüfen. Texturauflösung nach sichtbarer Fläche verteilen. Wiederholungen durch versetzte Texturausschnitte und wenige abgestimmte Varianten aufbrechen. Die Größenordnung der Maserung bleibt erhalten.

### Beispiele für die Nahansicht

| Element | Erkennungsmerkmale | Häufiger Fehler |
|---|---|---|
| Fassade | Horizontale Bretter mit leichter Überdeckung, schmaler Schattenkante, vertikaler Eckleiste und sauberer Laibung | Bretterreihen springen an der Ecke oder laufen durch den Fensterrahmen |
| Blumen | Gestaffelte Blätter, einzelne Blütenstände, matte Erde und ein sichtbarer Topfrand | Identische sternförmige Blüten, schwebende Stiele, Blätter durch Glas |
| Bücher | Unterschiedliche Rückenbreiten, matter Einband, leicht abgesetzter Papierblock, wenige zeittypische Drucke | Gleich große bunte Klötze oder unlesbar flimmernde Schrift |
| Fernseher | Holzgehäuse, gewölbtes Glas, abgesetzter Rahmen, Drehknöpfe, Lüftung und schwaches Bildleuchten | Selbstleuchtender weißer Kasten, Antenne durch Wand oder Regal |
| Möbel und Vorhänge | Tragende Beine, sichtbare Auflagepunkte, Polsternähte und weich fallender Stoff | Zu dicke Rundungen, schwebende Füße, sich durchdringende Sitzflächen |

## 3. Aufwand und Grafikprofile

Die folgenden Werte sind Startwerte für neue Modelle auf High. Bei Abweichungen die sichtbare Verbesserung und die gemessenen Kosten dokumentieren. Gemeinsam genutzte Atlanten verteilen die Auflösung über mehrere Objekte.

| Bauteil | Textur auf High | Dreiecke pro Modell in der Nahansicht |
|---|---|---|
| Fassadenmodul | 1K kachelbar, 2K nur bei sichtbarem Gewinn | nach Silhouette und Öffnungen |
| Fenster oder Tür | 1K | 500–2.000 |
| Buch | 512–1K als gemeinsamer Atlas | 50–150 |
| Blumentopf mit Pflanze | 1K als gemeinsamer Atlas | 300–1.500 |
| Fernseher | 1K | 1.500–3.000 |
| Möbelstück | 1K–2K | 1.000–4.000 |
| Kleine Dekoration | 512–1K, möglichst geteilt | 100–800 |

Für Fahrzeuge und Figuren gelten vorerst die Budgets in Paket 3. Größere Blender-Arbeiten bleiben dem Hauptrechner vorbehalten.

**High** nutzt derzeit zehn 1K-Sets, Mipmaps, SSIL, SSR und drei Reflexionssonden. **Chromebook** nutzt die gleichen Motive mit 512-Pixel-Texturen und reduzierten Effekten. Auf beiden Profilen bleiben Proportionen, Bretthöhen, Farben und interaktive Silhouetten gleich. Bei Bedarf zuerst entfernte Kleinteile vereinfachen, gleiche Objekte instanzieren und Texturen zusammenfassen. Das Ziel von 60 FPS bei 960 × 540 auf dem Chromebook im Kampf separat messen. Softwaregerenderte Standbilder belegen keine Bildrate.

## 4. Licht und Lesbarkeit

**Geplanter Tagesverlauf.** Ein vollständiger Lichtzyklus dauert 40 Minuten aktiver Spielzeit. Auch innerhalb einer langen Welle wandern die Schatten. Die Straßenlaternen, Veranden und Innenräume werden in der Dämmerung nach und nach heller. Beim Übergang von der Nacht zum Morgen bleiben Himmel, Schatten und Belichtung durchgehend in Bewegung. Die [Zeitpunkte und Prüfschritte](Umsetzungsplan.md#spieluhr-für-nuketown) stehen im Umsetzungsplan.

- **Morgen und Tag.** Zeichnung in cremeweißen Leisten und Wolken erhalten. Dachüberstände werfen Schatten. Unter der Veranda bleiben Türen und Durchgänge sichtbar.
- **Nachmittag und Abend.** Staub fängt das Gegenlicht. Die Fernsicht darf abnehmen, Gegner im Wendeplatz müssen klar erkennbar bleiben.
- **Nacht.** Kühles Mondlicht trennt Asphalt, Reifen und Fahrzeugunterseiten. Warme Lichtinseln an Fenstern, Veranden und der Feuerwache führen den Blick. Nicht alle Räume gleichzeitig beleuchten. Sterne klein halten und Blendung auf Leuchten begrenzen. Der trockene Straßenbelag bleibt matt.
- **Spieltest.** Aus Augenhöhe zwischen Bus und Lkw bis zum Tor schauen. Einen Gegner vor der dunklen Garage, im Gegenlicht und unter der Veranda prüfen. Kauftexte und Markierungen müssen auf beiden Profilen lesbar bleiben.

## 5. Erster Vergleich an Haus Mint

**Auswahl – Variante B mit 23 cm.** Die [erste Galerie](output/Haus-Mint/Umbau/index.html) zeigt die überarbeiteten Rahmen, Laibungen, Eckleisten und Dachanschlüsse auf Hoch und Niedrig. Die [ursprünglichen Vergleichsbilder](output/Haus-Mint/index.html) dokumentieren den Zustand vor dem Umbau.

Für einen erneuten Vergleich nur die sichtbare Höhe einer Brettreihe ändern. Die Überdeckung liegt hinter dem jeweils nächsten Brett. Die Materialkachel kann mehrere Reihen enthalten. Für die vertikale Wiederholung die Zahl vollständiger Reihen pro Kachel mit der gewünschten sichtbaren Höhe multiplizieren. Die horizontale Maserung und alle anderen Materialien unverändert lassen. Die Änderung auf Haus Mint begrenzen.

| Variante | Sichtbare Höhe | Bildname |
|---|---:|---|
| A | 18 cm | `Mint-A-18cm.png` |
| B | 23 cm | `Mint-B-23cm.png` |
| C | 28 cm | `Mint-C-28cm.png` |

1. [Kamera 02-Fassade](tests/town_high.gd) wiederverwenden. Auge bei `town.at(-1,13.,11.3,3.6)`, Blickziel bei `town.at(-1,18.,8.,3.8)`, Sichtfeld 62°, Seed 9214. [Bisherige Ansicht](output/Nuketown-High/02-Fassade.png).
2. Für alle drei Aufnahmen dasselbe Profil, 960 × 540, identische Belichtung, festen Modus „Tag“ mit Mittagslicht, gleiche Aufwärmzeit und kein HUD verwenden. Bewegliche Effekte identisch halten. Zwischen den Aufnahmen Kamera und Bildausschnitt sperren.
3. Je Variante ein unverändertes PNG nebeneinander vorlegen. Verhältnis zu Fenstern, Lesbarkeit der Fugen, Größe der Maserung und Miniatureindruck beurteilen. Variante B wurde ausgewählt.
4. Bei jeder Änderung die Fassade aus Spielhöhe und schräg an der Ecke prüfen. Die Maße gelten auch für Haus Sonne. Garagen und Feuerwache folgen separat.

### Gemeinsame Bauteile von Haus Mint und Haus Sonne

- Die [Gebäudehülle](Nachtschicht/house_exterior.gd) wird einmal in lokalen Hauskoordinaten beschrieben. Fenster, Giebel, Sockel und Dachmaße bleiben identisch. Haus 61 erhält petrolfarbene Akzente, Haus 62 rotbraune. Die [Aufnahmen](output/Haeuser/index.html) zeigen jedes Haus aus sieben Blickwinkeln.
- Die Türflügel liegen offen an der Innenwand. Der Eingang bleibt frei, die Gartenseite trägt die Wandleuchte auf dem Ziegelpfeiler gegenüber der Waffentafel. Die Sockelleisten enden an Zargen, Pflanzkästen, Garagenwänden und Treppenabsatz.
- Die Verandastützen stehen auf gemauerten Füßen. Die sichtbaren Schäfte beginnen bei 64 cm und enden bei 2,90 m. Das Dach liegt auf den Kapitellen bei 3,04 m. Der freie Durchgang und die bisherigen Kollisionen bleiben erhalten.

### Bepflanzung und Wohnzimmer

- Die [Blumen](Nachtschicht/house_plants.gd) sitzen in sichtbar eingefasster Erde. Die schmalen Fensterkästen erhalten eine Reihe, die gemauerten Beete zwei versetzte Reihen. Am niedrigen Fenster bleibt Platz für die vorspringende Bank. Blattfalten und gedämpfte Rot-, Creme- und Ockertöne verbinden die beiden Häuser.
- Die [Wohnzimmer](Nachtschicht/interiors.gd) verwenden dieselben Möbelmaße und Materialien. Mint kombiniert Petrol mit Ocker, Sonne Rostrot mit Dunkelblau. Das Rautenmuster der Kissen wiederholt sich im Teppich. Die Beine reichen bis zur Oberkante des Bodens bei 3,9 cm.
- Bücher erhalten getrennte Deckel, einen hellen Seitenblock und vereinfachte Rückenprägungen. Bei schrägen Bänden bestimmt die gedrehte Unterkante den Auflagepunkt. Metallleisten, Standfüße und Einbände dürfen bei schräger Sicht keine benachbarten Flächen durchstoßen.
- Beide Fernseher verwenden dieselbe [gewölbte Bildröhre](Nachtschicht/house_crt.gd). Das [Testbild](Nachtschicht/house_crt.gdshader) folgt der Glasoberfläche. Mint zeigt Farbbalken, Sonne Graustufen. Die [Vergleichsgalerie](output/Einrichtung/index.html) zeigt die Geräte frontal und schräg im Raum.

## 6. Prüfung und Übergabe

Codex betreut Material, Licht, Modelle und Vergleichsansichten. Gemini betreut primär Gameplay und Debugging. Beide verwenden diesen Leitfaden für sichtbare Änderungen. Änderungen an gemeinsam genutzten Dateien vor dem Bearbeiten prüfen und Überschneidungen dokumentieren.

- [ ] Außen- und Innenecken, Dachfirst, Traufe, Sockel, Fenster und Türen von beiden Seiten prüfen. Keine offenen Nähte, fehlenden Flächen oder flackernden Überlagerungen.
- [ ] Bei einer langsamen Kamerafahrt auf Z-Fighting und springende Detailstufen achten. Bewusste konstruktive Überdeckungen getrennt von Fehlern behandeln.
- [ ] Bücher, Blumen, Lampen, Fernseher und Möbel aus mindestens zwei Winkeln prüfen. Auflagepunkte und Kontaktschatten kontrollieren. Keine Objekte schweben, versinken oder ragen durch Wände.
- [ ] Für automatisierte Prüfungen verdächtige Überschneidungen, fehlenden Bodenkontakt und offene Anschlüsse mit Objektname und Position melden. Treffer anschließend im Bild bewerten. Der [Fassadentest](tests/house_exterior.gd) deckt acht Wandseiten, die Öffnungen, Dachmaße und die freien Eingänge beider Häuser ab. Der [Einrichtungstest](tests/house_props.gd) prüft Bücher, Polster, Standfüße von Sofa und Fernseher, die Wölbung der Bildröhre sowie die Pflanzen vor Wand und Fensterbank. Weitere lose Objekte bleiben offen.
- [ ] Kollisionen, Laufwege, Treppen, Fensterabsprünge, Kaufpunkte und Navigation erhalten. Bei betroffenen Wegen die Kartentests wiederholen.
- [ ] Vergleichsbilder pro Profil, Kameraname, Tageszeit, Testgerät und offene Abweichungen festhalten. Quellen und Lizenzen neuer Assets dokumentieren. Umsetzung, Sichtprüfung und Leistungsprüfung getrennt protokollieren.

[Materialarchiv und Testbefehle](tools/Nuketown-Grafik.md) · [Umsetzungsplan](Umsetzungsplan.md)
