# Nachtschicht

Ein Zombie-Roguelite in der Ego-Perspektive für einen Spieler. Kämpfe dich durch die verschneite Festung Frostwacht, die Vorstadt Nuketown oder den Hafen, öffne neue Wege und überlebe mit jeder Runde eine größere Horde.

**[Windows-Version herunterladen](https://github.com/ManiaxT/Nachtschicht/releases/latest)** · [Spielanleitung](output/Windows/Spielanleitung.txt) · [Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md) · [Ursprünglicher Rahmenplan](Rahmenplan-Nachtschicht.md)

Lade im Release die Datei `Nachtschicht-Windows.zip` herunter, entpacke den gesamten Inhalt und starte `Nachtschicht.exe`. Die Datei `Nachtschicht.pck` muss im selben Ordner bleiben. Godot wird nur zum Bearbeiten des Projekts benötigt.

![Burghof von Frostwacht bei Mondlicht](output/Frostwacht.png)

[Brunnen](output/Brunnen.png) · [Gruft](output/Gruft.png) · [Hafen bei Sonnenuntergang](output/Hafen-Tag.png) · [Hafen bei Nacht](output/Hafen-Nacht.png)

Unter Esc kannst du zwischen „Hoch“ und „Leistung“ wechseln. Auf „Hoch“ werfen Gegner bewegliche Schatten. In Frostwacht fällt Schnee, im Hafen ziehen Rauchfahnen über die Kräne. „Leistung“ reduziert die Wettereffekte, Schatten und Reflexionen.

Halte Umschalt, um unbegrenzt zu sprinten. Tippe C oder Strg für einen Slide an. Nach 1,15 Sekunden kannst du erneut rutschen. Mit der Leertaste springst du auch aus dem Rutschen ab. Für Bunny-Hops drückst du die Leertaste bei der Landung erneut. Der Bonus endet bei 7,5 %.

Mit Q machst du einen Dash von etwa fünf Metern in Bewegungsrichtung. G stößt nahe Zombies mit einer Schockwelle zurück. Unter der Lebensanzeige siehst du die verbleibenden Sekunden, bis die Fähigkeiten wieder bereit sind. Der Getränkeautomat „Taktgeber“ verkürzt beide Zeiten um 30 %. X und das Mausrad wechseln die Waffe.

F löst einen schnellen Hieb aus, 3 zieht das Messer für Hiebe mit der linken und Stiche mit der rechten Maustaste. E kauft direkt, T wählt das Element an der Schmiede. Unter „Steuerung & Maus“ lassen sich die Tasten und die Empfindlichkeit anpassen.

## Karten

Im Hauptmenü wechselt die Schaltfläche „Karte“ zwischen Frostwacht, Nuketown und Hafen. Alle drei unterstützen Endlos und Funkspur. Die Kartenwahl wird gespeichert. Rekorde werden je Karte, Schwierigkeit und Spielmodus geführt. Bereits erreichte Freischaltungen bleiben auf allen Karten verfügbar.

In Frostwacht kannst du vom Burghof durch Zwinger, Ossuarium und Gruft zurück zum Start laufen. Auch die Schmiede ist von Beginn an offen. Die Rampe unter dem Stern führt zum Torhaus mit dem Hauptschalter. Der Strom versorgt sechs Getränkeautomaten und öffnet zwei Abkürzungen zwischen Galerie und Ostturm sowie zwischen Gruft und Eiskeller. Die Funkempfänger stehen im Westturm, im Ostturm und im Ossuarium. Der Sender steht in der Sternwarte. Die [Karte der Festung](output/Windows/Frostwacht.png) zeigt die Startverbindungen.

Frostwacht und Hafen verbinden 16 unterschiedlich geformte Bereiche über 25 Wege. In Frostwacht führt ein langer Außenweg vom Westturm zum Zwinger. Im Hafen führt der südliche Bogen von Sektor 11 direkt zu Sektor 16.

![Nuketown mit Blick auf den Wendeplatz](output/Nuketown.png)

**Nuketown** ist eine inoffizielle Adaption für die Zombierunden von Nachtschicht. Vom Südtor geht es zwischen den Fahrzeugen hindurch oder durch die Gärten. In beiden Häusern führen Innentreppen zu erhöhten Schusspositionen. Die Außentreppen bringen dich zurück auf den Rasen. Aus vier Fenstern pro Haus kannst du direkt nach draußen springen. Der rote Laster hat hinten und auf beiden Seiten offene Ladekanten, über die du mit einem normalen Sprung einsteigst. Der [Lageplan](output/Windows/Nuketown.png) zeigt die 16 Gebiete. Die Westgarage mit dem Stromschalter kostet 600 Punkte. Die Ostgarage mit der Schmiede und die Feuerwache mit der Mystery Box kosten jeweils 950 Punkte Eintritt. Die Funkempfänger stehen in den beiden Häusern und der Feuerwache. Den Sender findest du links vor der Feuerwache.

Pro Partie gibt es acht Wandkäufe. Die Riff MP hängt im Startbereich 10, die Brandung in Nuketown in Bereich 07 und sonst in Bereich 13. Die sechs weiteren Waffen wechseln mit dem Durchlauf. Die sechs Getränkeautomaten stehen in eigenen Bereichen ohne Waffenwand. Halte Tab gedrückt, um den eigenen Standort, offene Wege und das aktuelle Angebot zu sehen. Nach der Wahl einer Verbesserung beginnt sofort die nächste Welle.

## Resonanzschmiede

Schalte den Strom ein und suche auf dem Plan mit Tab nach „Schmiede“. Mit T wählst du Frost, Feuer, Blitz, Druck oder Metall. E kauft die angezeigte Stufe für deine aktuelle Waffe und übernimmt das gewählte Element. Der Name, die Oberfläche, das Mündungsfeuer und die Treffer ändern sich. Deine Elementkarten wirken unabhängig davon weiter.

Jede der 20 Stufen erhöht gleichzeitig den Grundschaden um 20 %, die Feuerrate um 4 % sowie Magazin und Reserve um 10 %. Kleine Magazine erhalten mindestens einen Schuss dazu. Der Kauf füllt die Munition auf. Die erste Stufe kostet 2.500 Punkte, die letzte 57.600. Die Schmiedestufen gelten für diese Waffe in der laufenden Partie. Waffen-EP und freigeschaltete Aufsätze bleiben dauerhaft erhalten.

![Resonanzschmiede in Frostwacht](output/Schmiede.png)

## Waffen und Mystery Box

Die [Mystery Box](output/Mystery-Box.png) steht in Nuketown in der Feuerwache (08), in Frostwacht und im Hafen in Raum 14. Eine Ziehung kostet 950 Punkte und funktioniert auch ohne Strom. Drücke E, um die Truhe zu öffnen. Die gezogene Waffe schwebt anschließend zwölf Sekunden über der Truhe. Nimm sie mit E an oder behalte deine Ausrüstung. Bei zwei belegten Plätzen ersetzt du die aktive Waffe samt Umbauten. Die Punkte verbrauchst du beim Öffnen, auch wenn du die Waffe liegen lässt.

Die Truhe zieht aus den Langwaffen, die in dieser Partie an keiner Wand angeboten werden und die du noch nicht trägst. Munition für diese Waffen bekommst du in den Räumen 08 und 09.

[Wandkauf](output/Wandkauf.png) · [Getränkeautomat](output/Getraenkeautomat.png) · [Schrotflinte](output/Schrotflinte.png) · [Zielfernrohr](output/Zielfernrohr.png)

## Spiel bearbeiten

In Godot 4.5.1 die Datei [Nachtschicht/project.godot](Nachtschicht/project.godot) importieren und F5 drücken. Das Projekt verwendet GDScript und Forward+. Alle Szenen werden zur Laufzeit aus dem Einstiegspunkt `main.tscn` aufgebaut. Für einen neuen Export das mitgelieferte Windows-Profil verwenden. Im Exportdialog beide benutzerdefinierten Vorlagen für Debug und Release leeren und die passenden Standardvorlagen von Godot installieren, falls die lokale Vorlage `tmp/release.exe` fehlt.

| Datei | Aufgabe |
|---|---|
| game.gd | Eingaben, Kampf, Rundenwechsel, Käufe, Profil und Integrationstest |
| controls.gd | Konfigurierbare Tastatur- und Maustasten, Empfindlichkeit und Zielfaktor |
| rules.gd | Waffenwerte, Schmiedestufen, Karten, Elemente, Runden und Bosse |
| forge.gd, element_effects.gd | Resonanzschmiede und Elementeffekte im Kampf |
| town.gd, interiors.gd, test_vehicles.gd | Nuketown, Häuser, Gartenwege, Fahrzeuge und Lageplan |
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
| workshop.gd, finish.gdshader | Wiederverwendbare 3D-Modelle und Oberflächen für Metall, Holz, Glas, Stoff und Emaille |
| firearms.gd, lens.gdshader, muzzle.gdshader | Waffen, Zieloptiken, bewegliche Teile und Mündungsfeuer |
| armory.gd, drafts.gd, print.gdshader | Technische Seitenansichten, Wandkäufe und Munitionskisten |
| blade.gd | Messer, Handschuh und Schlaganimationen |
| sculpt.gd | Gemeinsame Geometrie für Körperteile und Waffen |
| shipyard.gdshader, sky.gdshader, vapor.gdshader | Verwitterte Oberflächen, Pfützen, Wolken und Rauchfahnen |
| arrivals.gd, hatch.gdshader | Bodenluken, Sicherheitsabstände, Warnung und Einstiegsanimation |
| sound.gd | Synthetische Soundeffekte und räumliche Warnsignale |
| hud.gd | Hauptmenü, Anzeigen, Optionen und Übersichtskarte |

## Lokale Prüfung mit PowerShell

Die folgenden Befehle setzen eine lokale Godot-Installation unter `tmp/godot` voraus. Bei einer anderen Installation den Pfad zur Godot-Konsole anpassen.

```powershell
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht -- --verify
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht --export-release "Windows Desktop" "../output/Windows/Nachtschicht.exe"
```

Der Schalter `--verify` führt eine lokale Prüfung mit künstlich hergestellten Spielsituationen aus und schreibt keine Profilwerte. Ohne den Schalter startet das Hauptmenü. Die 1.000 Runden in diesem Test beziehen sich auf die Berechnung der Wellen. Das Verhalten im Langzeitspiel muss separat getestet werden.

Der Ordner `Spiel` enthält die unabhängige C++-Referenz zur ursprünglichen Rundenplanung. Die Windows-Fassung nutzt ausschließlich die Godot-Skripte. Die Gruppenregeln der C++-Referenz sind noch nicht als Netzwerkspiel umgesetzt.
