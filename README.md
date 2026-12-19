# Nachtschicht

Ein Zombie-Roguelite in der Ego-Perspektive für einen Spieler. Kämpfe dich durch die verschneite Festung **Frostwacht**, die 50er-Jahre-Vorstadt **Nuketown** oder den **Hafen**, öffne neue Wege, verbessere deine Waffen im Gunsmith und an der Resonanzschmiede und überlebe mit jeder Runde eine größere Horde.

**[Windows-Version herunterladen](https://github.com/ManiaxT/Nachtschicht/releases/latest)** · [Spielanleitung](output/Windows/Spielanleitung.txt) · [Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md) · [Ursprünglicher Rahmenplan](Rahmenplan-Nachtschicht.md)

Lade im Release die Datei `Nachtschicht-Windows.zip` herunter, entpacke den gesamten Inhalt und starte `Nachtschicht.exe`. Die Datei `Nachtschicht.pck` muss im selben Ordner bleiben. Godot wird nur zum Bearbeiten des Projekts benötigt.

![Burghof von Frostwacht bei Mondlicht](output/Frostwacht.png)

[Brunnen](output/Brunnen.png) · [Gruft](output/Gruft.png) · [Bastei](output/Bastei.png) · [Ostweg](output/Ostweg.png) · [Sternwarte](output/Sternwarte.png) · [Hafen bei Sonnenuntergang](output/Hafen-Tag.png) · [Hafen bei Nacht](output/Hafen-Nacht.png)

## Neue Features & Bedienung

### Kompaktes HUD & Fähigkeiten
Das In-Game-HUD nutzt feine Verlaufs-Scrims mit karten-spezifischen 1-px-Akzenten (50er-Atom-Retro auf Nuketown, Messing & Aurora auf Frostwacht, Marine-Radar im Hafen). Die obere rechte Missionsbox wurde entfernt, um das Sichtfeld frei zu halten.

![Kompaktes HUD mit Fähigkeits-Ladebalken im Hafen](output/HUD-Faehigkeiten.png)

- **Bewegung:** Halte `Umschalt` für unbegrenzten Sprint. Tippe `C` oder `Strg` für einen **Slide** (1,15 s Cooldown). Mit der `Leertaste` springst du auch aus dem Rutschen ab; für **Bunny-Hops** bei der Landung erneut drücken (Bonus bis 7,5 %).
- **Fähigkeiten als Ladebalken:** `Q` macht einen **Dash** (~5 m in Laufrichtung), `G` löst eine **Schockwelle** gegen nahe Zombies aus. Unten links sitzen **drei schlanke Ladebalken** (Dash, Schockwelle, Rutsch) ohne Tastenbeschriftung: Während der Aufladung füllen sie sich mit heller Führungskante; sobald sie voll sind, **leuchten sie mit Glow** und blitzen kurz auf. Der Getränkeautomat **„Taktgeber“** verkürzt die Cooldowns von Dash und Schockwelle um 30 %.
- **Kampf & Interaktion:** `F` für schnellen Messerhieb, `3` zieht das [Messer](output/Messer.png) (Links: Hieb, Rechts: Stich). `X` oder Mausrad wechseln die Waffe. `E` kauft direkt, `T` wählt das Element an der Schmiede, `Tab` öffnet die Übersichtskarte. Unter [Steuerung & Maus](output/Steuerung.png) lassen sich alle Tasten, Empfindlichkeit und Zielfaktor anpassen.
- **Grafik:** Unter `Esc` kannst du zwischen „Hoch“ und „Leistung“ wechseln (Schatten, Schnee, Rauchfahnen, Reflexionen).

### Level-Up-Karten im Stil jeder Karte
Nach jeder abgeschlossenen Runde wählst du mit `1`, `2` oder `3` eine Verbesserung, woraufhin sofort die nächste Welle startet. Die Karten passen ihr Design, ihre Embleme und den Hintergrund exakt an die jeweilige Map an und zeigen Kategorie, Vektor-Icon und 5-Stufen-Fortschritt (`STUFE X → Y / 5`).

| Nuketown (Atom-Retro) | Frostwacht (Messing & Aurora) | Hafen (Marine-Radar) |
|---|---|---|
| ![Level-Up Nuketown](output/Level-Up-Nuketown.png) | ![Level-Up Frostwacht](output/Level-Up-Frostwacht.png) | ![Level-Up Hafen](output/Level-Up-Hafen.png) |

### Waffen-Editor (Gunsmith) & Waffen-Levelsystem
Über das Hauptmenü öffnest du den **Waffen-Editor** mit interaktiver 3D-Vorschau (Ziehen zum Drehen, Mausrad zum Zoomen) für alle 32 Waffen in 7 Klassen (Pistolen, SMGs, Schrotflinten, Sturmgewehre, Präzision, MGs, Spezial). Jede Waffe startet nackt auf Level 1 mit Kimme & Korn; durch Abschüsse sammelst du dauerhaft **Waffen-EP** (bis Level 10) und schaltest **Visiere, Mündungen, Unterläufe/Griffe, Magazine und Schäfte** frei. Live-Balken zeigen die Wertänderungen bereits beim Hovern.

![Waffen-Editor mit 3D-Vorschau](output/Waffen-Editor.png)

### Eigene Musik (MP3-Player)
Du kannst im Hauptmenü und im Spiel deine **eigenen `.mp3`-Dateien** abspielen — einfach neben `Nachtschicht.exe` in `music/` ablegen (Ordner und `LIESMICH.txt` werden automatisch angelegt):

- `music/menu/` → Musik im Hauptmenü, Waffen-Editor, Hilfe & Endbildschirm
- `music/game/` → Standard-Musik im Spiel (alle Karten)
- `music/nuketown/`, `music/frostwacht/`, `music/hafen/` → optional eigene Playlist nur für die jeweilige Karte (fällt auf `music/game/` zurück, wenn leer)
- Alternativ funktionieren auch Einzeldateien direkt in `music/` (`menu.mp3`, `game.mp3`/`ingame.mp3`, `nuketown.mp3`, `frostwacht.mp3`, `hafen.mp3`).

Mehrere Tracks pro Ordner werden zufällig gemischt und per Crossfade abgespielt; in Pause, Draft und Einstellungen regelt die Musik automatisch leiser. Im **Hauptmenü** (unten rechts) und im **Pause-Menü** gibt es separate Lautstärke für **SFX** und **Musik**, **„Ordner“**, **„Neu laden“** und **„Weiter ›“**.

![Hauptmenü auf Nuketown mit MP3-Musikleiste](output/Nuketown-Menue.png)

## Karten

Im Hauptmenü wechselt „Karte“ zwischen **Frostwacht**, **Nuketown** und **Hafen**. Alle drei unterstützen **Endlos** und **Funkspur**. Rekorde werden je Karte, Schwierigkeit und Modus geführt; Waffen-EP und Aufsätze gelten kartenübergreifend.

In **Frostwacht** kannst du vom Burghof durch Zwinger, Ossuarium und Gruft zurück zum Start laufen. Die Schmiede ist von Beginn an offen. Die Rampe unter dem Stern führt zum Torhaus mit dem Hauptschalter. Der Strom versorgt sechs Getränkeautomaten und öffnet zwei Abkürzungen (Galerie ↔ Ostturm, Gruft ↔ Eiskeller). Funkempfänger stehen im Westturm, Ostturm und Ossuarium; der Sender steht in der Sternwarte. Die [Karte der Festung](output/Windows/Frostwacht.png) zeigt die Startverbindungen.

Frostwacht und Hafen verbinden 16 Bereiche über 25 Wege. In Frostwacht führt ein langer Außenweg vom Westturm zum Zwinger; im Hafen führt der südliche Bogen von Sektor 11 direkt zu Sektor 16.

![Nuketown mit Blick auf den Wendeplatz](output/Nuketown.png)

**Nuketown** ist eine inoffizielle 1950er-Adaption für die Zombierunden von Nachtschicht — mit überarbeiteten Häusern (Dachrinnen, Fallrohren, Schornstein-Aufsätzen, Außen-Fensterbänken, schmiedeeisernen Veranden, Jalousie-Fenstern), detaillierten Innenräumen (Einbauküche mit Backofen/Spüle/Toaster, Walnuss-Raumteiler, Messing-Sputnik-Kronleuchter, Atom-Wandbild, TV-Deko), klassischen 50er-Fahrzeugen mit Weißwandreifen, Chrom-Radkappen und Heckflossen, plastischen Schaufensterpuppen, rotem Kugelgrill, Hydrant und lebendiger Nevada-Außenkulisse (12 Pastell-Bungalows mit Einfahrten & Autos, südlicher Sicherheits-Checkpoint, Wasserturm „SITE B“, Beobachtungsturm, Bunker, Laubbäume, Joshua-Trees, Sandstein-Felsen und Tafelberge).

![Nuketown Übersicht mit Wasserturm, Beobachtungsturm und Nachbarschaft](output/Nuketown-Uebersicht.png)

[Draufsicht](output/Nuketown-Draufsicht.png) · [Garten & Außentreppe](output/Nuketown-Garten.png) · [Wohnzimmer (Sonne)](output/Nuketown-Wohnzimmer.png) · [Wohnzimmer (Mint)](output/Nuketown-Mint.png) · [Küche](output/Nuketown-Kueche.png) · [Obergeschoss & Wandkauf](output/Nuketown-Fenster.png) · [LKW & Bus](output/Nuketown-Laster.png) · [Umzugswagen](output/Nuketown-Umzugswagen.png) · [Lageplan](output/Windows/Nuketown.png)

Vom Südtor geht es zwischen den Fahrzeugen hindurch oder durch die Gärten. Beide Häuser haben Innen- und Außentreppen sowie je vier springbare Fenster. Der rote Laster hat hinten und beidseitig offene Ladekanten; der Schulbus ist durch die Heck- und Seitentür begehbar. Die Westgarage (Strom) kostet 600 Punkte, Ostgarage (Schmiede) und Feuerwache (Mystery Box) je 950 Punkte. Funkempfänger stehen in beiden Häusern und der Feuerwache; der Sender links vor der Feuerwache.

Pro Partie gibt es acht Wandkäufe (`Riff MP` im Startbereich 10, `Brandung` in Nuketown in 07, sonst in 13; sechs weitere rotieren). Die sechs Getränkeautomaten stehen in eigenen Bereichen ohne Waffenwand.

## Resonanzschmiede & Pack-a-Punch-Camos (Dark Matter)

Schalte den Strom ein und suche auf der Karte (`Tab`) nach „Schmiede“. Mit `T` wählst du **Frost, Feuer, Blitz, Druck oder Metall**. `E` kauft die angezeigte Stufe für deine aktive Waffe und übernimmt das Element — inklusive animierter **Dark-Matter-/Cosmic-Nebula-Tarnung** (ruhige, langsam strömende Galaxie-Adern mit tiefschwarzem Void, mattem Magazin, Griff, Mündung und Visier), neuem Namen, Mündungsfeuer und Treffereffekten.

Jede der 20 Stufen erhöht Grundschaden um 20 %, Feuerrate um 4 % sowie Magazin und Reserve um 10 % (und füllt die Munition auf). Ab Stufe 20 kannst du für 2.500 Punkte das Element wechseln (Re-Infusion). Die erste Stufe kostet 2.500 Punkte, die letzte 57.600.

![Resonanzschmiede in Frostwacht](output/Schmiede.png)

| Frost (Frostanker XX) | Feuer (Glutanker XX) | Blitz (Sturmanker XX) |
|---|---|---|
| ![Frostanker Dark-Matter-Camo](output/Frostanker.png) | ![Glutanker Dark-Matter-Camo](output/Glutanker.png) | ![Sturmanker Dark-Matter-Camo](output/Sturmanker.png) |

| Druck (Schallanker XX) | Metall (Stahlanker XX) |
|---|---|
| ![Schallanker Dark-Matter-Camo](output/Schallanker.png) | ![Stahlanker Dark-Matter-Camo](output/Stahlanker.png) |

## Waffen und Mystery Box

Die [Mystery Box](output/Mystery-Box.png) steht in Nuketown in der Feuerwache (08), in Frostwacht und im Hafen in Raum 14. Eine Ziehung kostet 950 Punkte (auch ohne Strom). `E` öffnet die Truhe; die gezogene Waffe schwebt 12 Sekunden darüber und kann mit `E` übernommen werden. Sie zieht aus den Langwaffen, die in dieser Partie an keiner Wand hängen und die du noch nicht trägst.

[Wandkauf](output/Wandkauf.png) · [Getränkeautomat](output/Getraenkeautomat.png) · [Schrotflinte](output/Schrotflinte.png) · [Sturmgewehr](output/Sturmgewehr.png) · [Zielfernrohr](output/Zielfernrohr.png) · [Einstieg](output/Einstieg.png)

## Spiel bearbeiten

In Godot 4.5.1 die Datei [Nachtschicht/project.godot](Nachtschicht/project.godot) importieren und `F5` drücken. Das Projekt verwendet GDScript und Forward+. Alle Szenen werden zur Laufzeit aus `main.tscn` aufgebaut.

| Datei | Aufgabe |
|---|---|
| game.gd | Eingaben, Kampf, Rundenwechsel, Waffen-EP, Musik-Sync, Profil und Integrationstest |
| controls.gd | Konfigurierbare Tastatur- und Maustasten, Empfindlichkeit und Zielfaktor |
| rules.gd | Waffenwerte, Schmiedestufen, Karten, Elemente, Runden und Bosse |
| arsenal.gd, weapon_parts.gd | 32 Waffen-Spezifikationen, Aufsatz-Slots, XP-Fortschritt und 3D-Anbauteile |
| forge.gd, element_effects.gd | Resonanzschmiede, Re-Infusion und Elementeffekte im Kampf |
| town.gd, interiors.gd, test_vehicles.gd | Nuketown, Innenräume, Fahrzeuge, Puppen, Außenkulisse und Lageplan |
| siding.gdshader, suburb.gdshader | Nuketown-Fassaden, Jalousie-Fenster, Dachschindeln, Rasen und Mojave-Wüste |
| yard.gd | Hafen, Tore, Stationen, Beleuchtung und gemeinsame Kartentechnik |
| crossings.gd | Versetzte Bereiche, geschwungene Brücken, Höhen und Weggabelungen |
| courts.gd | Raumumrisse, Böden, Mauern und Nischen für Waffen und Automaten |
| dispenser.gd, cabinet.gdshader | Sechs Getränkeautomaten mit Glasfront, Beleuchtung und Flaschenausgabe |
| mystery.gd, aurora.gdshader | Truhe, Zufallsauswahl, Waffenanzeige und Abholzeit |
| frost.gd | Bergfestung, Ebenen, Rampen, Tore, Schneefall und Sternwarte |
| routes.gd | Wegfindung für alle drei Karten mit A* und Hindernissen aus den Kollisionsformen |
| alpine.gd, fir.gdshader, ridge.gdshader | Verschneite Tannen, Bergketten und Dunst über dem Tal |
| masonry.gdshader, polar.gdshader | Mauerwerk, Messingeinlagen im Pflaster, Schneedecke und Polarlicht |
| glass.gdshader, standard.gdshader, pennon.gdshader, fire.gdshader | Bleiglas, bewegte Banner, Turmfahnen und flackerndes Feuer |
| dockworks.gd | Hafenkräne, Industrieanlagen, Frachtcontainer und Beschläge |
| actors.gd | Modelle von Waffen und Gegnern, Trefferreaktionen und Bewegung |
| workshop.gd, finish.gdshader | Wiederverwendbare 3D-Modelle, PBR-Oberflächen und Dark-Matter-PaP-Shader |
| firearms.gd, guns_compact.gd, guns_heavy.gd, lens.gdshader, muzzle.gdshader | 32 detaillierte Waffenmodelle, Zieloptiken, bewegliche Teile und Mündungsfeuer |
| armory.gd, drafts.gd, print.gdshader | Technische Seitenansichten, Wandkäufe und Munitionskisten |
| blade.gd | Messer, Handschuh und Schlaganimationen |
| sculpt.gd | Gemeinsame Geometrie für Körperteile und Waffen |
| shipyard.gdshader, sky.gdshader, vapor.gdshader | Verwitterte Oberflächen, Pfützen, Wolken und Rauchfahnen |
| arrivals.gd, hatch.gdshader | Bodenluken, Sicherheitsabstände, Warnung und Einstiegsanimation |
| sound.gd | Synthetische Soundeffekte, räumliche Warnsignale und eigener MP3-Musik-Player |
| hud.gd | Hauptmenü, kompaktes Karten-HUD, leuchtende Fähigkeitsbalken, Level-Up-Karten, Editor und Übersichtskarte |

## Lokale Prüfung mit PowerShell

Die folgenden Befehle setzen eine lokale Godot-Installation unter `tmp/godot` voraus:

```powershell
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht -- --verify
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht --export-release "Windows Desktop" "../output/Windows/Nachtschicht.exe"
```

Der Schalter `--verify` führt die vollständige automatische Prüfung ohne Profiländerungen aus. Ohne den Schalter startet das Hauptmenü. Die 1.000 Runden beziehen sich auf die Berechnung der Wellen.

Der Ordner `Spiel` enthält die unabhängige C++-Referenz zur ursprünglichen Rundenplanung. Die Windows-Fassung nutzt ausschließlich die Godot-Skripte.
