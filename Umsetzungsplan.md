# Nachtschicht – Umsetzungsplan

Godot 4.5.x · Windows (Forward+) und Chromebook (OpenGL) · Solo und Koop für bis zu vier Spieler · Frostwacht, Nuketown und Hafen

Dieser Plan ersetzt die Reihenfolge im [früheren Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md). Abgehakte Punkte sind umgesetzt. Offene Punkte beschreiben den nächsten Ausbau oder eine noch ausstehende Prüfung.

Für alle sichtbaren Änderungen gilt der [gemeinsame Grafikleitfaden für Codex und Gemini](Grafikleitfaden.md).

## Aktueller Stand

**Aktueller Fokus:** Alle nächsten Arbeiten konzentrieren sich zunächst ausschließlich auf **Nuketown** (als am weitesten ausgearbeitete Vorzeige-Karte) sowie auf den **Kern-Gameplay-Loop** und die **Grafikqualität** (siehe [Kapitel 5b](#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik)). Der weitere Ausbau von Frostwacht V2, den übrigen Karten und dem Android-Port ruht bis dahin.

Die Phasen 1 bis 4 und die Kernfunktionen von Phase 6 sind spielbar. Die Codebasis wurde entschlackt (`tests/selftest.gd` aus `game.gd` ausgelagert; Waffen-Editor und Overlay-Screens in `hud_editor.gd` und `hud_screens.gd` getrennt). **[Frostwacht V2](#5a-frostwacht-v2)** bleibt als spielbarer Solo-Rohbau erhalten. Phase 5 ist teilweise umgesetzt. Der Android-Port ist offen.

Für Koop gilt **Protokoll 15**. Das Team teilt den Fortschritt im [TITAN-Bunker](README.md#titan-06-in-nuketown). Nach einer Wiederverbindung werden auch Sicherungen, Hochspannung und die laufende Exfil wiederhergestellt. Der frühere Spieltest auf zwei getrennten PCs bleibt dokumentiert. Für Protokoll 9 haben zwei lokale Godot-Instanzen den Kauf von Funkenschlag, den Nachladeschock und zwei Wiederverbindungen einschließlich Wellenwechsel und Abrechnung geprüft. Beide Spieler benötigen dieselbe Spielversion.

| Bereich | Bereits spielbar |
|---|---|
| Partien | Solo und privater Koop für bis zu vier Spieler über LAN oder Hamachi, Endlosmodus, Bosswellen und direkter Wellenwechsel nach der Kartenwahl |
| Karten | Frostwacht, Nuketown und Hafen mit freischaltbaren Wegen, Wandkäufen, Munitionsstationen, Mystery Box und sieben Perkautomaten |
| Bewegung und Kampf | Unbegrenzter Sprint, Slide mit Abklingzeit, Slide-Jump, begrenzter Sprungbonus, Dash, Schockwelle und Messer |
| Waffen | 32 Waffen, fünf Akimbo-Varianten, dreh- und zoombare Vorschau, sechs Aufsatzplätze, 100 Waffenlevel, Inspektion und klassenspezifischer Rückstoß |
| Fortschritt | Vier Seltenheiten für Augmente, fünf für Waffen mit Meisterwerk, fünf Elemente, 20 Schmiedestufen, 23 dauerhafte Verbesserungen, Aufträge, Erfolge, Tarnungen und Prestige I |
| Bedienung | Frei belegbare Tasten, Maus- und Zielempfindlichkeit, kompaktes HUD mit Perks und Fähigkeiten, Übersichtskarte und direkte Käufe |

### Prüfung dieses Quellstands

- [x] Godot 4.5 unter Linux ohne Grafikfenster. `--verify` und die zehn [Einzeltests](README.md#lokale-prüfung-mit-powershell) liefen erfolgreich. Die Prüfung umfasst alle drei Karten und die Berechnung von 1.000 Wellen.
- [x] Phase 4 und Phase 6 zusätzlich mit den OpenGL-Quellen des Chromebook-Projekts ohne Grafikfenster geprüft. Der Speichertest vergleicht auch die Statistik der Startwaffe nach dem Neuladen.

### Bisherige Prüfungen über mehrere Entwicklungsstände

Die folgenden Nachweise stammen aus verschiedenen Versionen. Für den aktuellen Quellstand stehen der Windows-Export und die visuelle Abnahme am Hauptrechner noch aus.

- [x] Windows-Version exportiert und die eingebauten Spieltests bestanden. Sie prüfen unter anderem alle drei Karten, die Berechnung von 1.000 Wellen, Nachladen, Inspektion, Bewegung und Fortschritt.
- [x] Vier lokale Koop-Instanzen auf Nuketown bis Welle 2 getestet, einschließlich Wiederbelebung, Abbruch und Abrechnung.
- [x] Der [Flächentest](tests/weapon_surfaces.py) hat 32 Waffen mit je fünf Aufsatzvorgaben aus sechs Richtungen geprüft. Keiner der 160 Fälle erreichte die Warnschwelle. Der Test erfasst die sichtbaren Flächen im Ruhezustand.
- [x] Bei 94 Kombinationen aus Langwaffe und Unterlauf die Position der Stützhand in der Ego- und Mitspieleransicht verglichen. Dazu die Pumpbewegung, den Messerwechsel mit Akimbo und die Landung bei 30, 60 und 120 Hz geprüft.
- [x] Den Hülsenauswurf nach links, rechts und unten, die Entnahme beim Nachladen, Bodenkontakt, Lebensdauer und Obergrenze getestet. Der automatische Test prüft alle 32 PCM-WAV-Waffen- und Hülsenklänge (inkl. getrennter `case_*`- und `hull_*`-Klänge) sowie die SFX-Zuordnung aller 32 Waffen (normal, Schalldämpfer und Pack-a-Punch) im Projekt und in der gepackten `.pck`.
- [x] Vergleichsbilder für M4, P90, Bizon, Pumpgun, KSG, AX-50 und M249 mit verschiedenen Unterläufen sowie für den schnellen Messerangriff angesehen.
- [x] Koop-Tests auf getrennten PCs mit einem Mitspieler durchgeführt.
- [x] Vollständige automatische Test-Suite (`--verify`, `phase2`, `phase2_combat`, `phase2_routes`, `phase2_fall`, `coop_actions`, `outfit`, `pings`, `phase3`, `phase4`, `phase6`, `coop.gd` 2-Spieler-Szenario, `casing_mix`) nach der Waffensound- und Phase-6-Überarbeitung bestanden.

## Reihenfolge der nächsten Arbeiten

| Priorität | Arbeitspaket | Wann ist es fertig? |
|---|---|---|
| 1 | [Nuketown & Gameplay-Loop: Paket 1 (Drops, Spezialwellen, Exfil, Juice)](#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik) | Power-Up-Drops, Hetzjagd-Wellen, Augment-Kill-Fix und Trefferfeedback laufen solo und im Koop sauber |
| 2 | [Nuketown interaktiv: Paket 2 (Strom, Falle, Box, Mannequins, Flow)](#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik) | Strom-Inszenierung, Feuerwache-Falle, wandernde Mystery Box, Mannequin-Event und glatte Train-Routen sind spielbar |
| 3 | [Nuketown-Grafik & Atmosphäre: Paket 3 (PBR, Dynamik, Innenräume)](#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik) | Dynamischer Tageszeit-Verlauf, überarbeitete Materialien, Innenraum-Details und 60 FPS auf dem Chromebook sind abgenommen |
| 4 | [Profile, Waffen-Editor & Windows-Freigabe prüfen](#8-qualität-und-veröffentlichung) | Fortschritt bleibt getrennt, UI ist bei 960 × 540 bis 21:9 lesbar und der Windows-Export läuft mit Schriften und Ton |
| 5 | *(Pausiert)* [Frostwacht V2 weiter ausbauen](#5a-frostwacht-v2) | Erst wieder aufnehmen, wenn Nuketown in Gameplay und Grafik rund ist |
| 6 | *(Später)* [Android mit Controller testen](#7-android-port-mit-controller) | Eine vollständige Partie inklusive Neustart ist ohne Touch möglich |

Die Nummern der folgenden Kapitel bleiben als Referenz für vorhandene Tests erhalten. [Weitere Spielideen](#9-weitere-spielideen) sind Vorschläge ohne feste Zusage.

## 1. Waffen, Hände und Animationen

### Erstes Arbeitspaket – eine Pistole vom Ziehen bis zum Nachladen

- [x] Die Startpistole in Ruhe, beim Zielen, Schießen und Nachladen aus Ego- und Mitspielersicht aufnehmen. Aufnahmen zum Vergleich aufbewahren.
- [x] In Godot bewegliche Finger an der Stützhand, Abzugsfinger und Daumen sowie die Bewegung der Stützhand am Handgelenk umsetzen.
- [x] Ein in Blender modelliertes und mit einem Skelett versehenes Armpaar als glTF in Godot erproben. Vor einer Umstellung Griffqualität, Aufwand und Bildrate mit dem bisherigen Modell vergleichen.
- [x] Kontaktpunkte für Griff, Abzug, Magazin und Verschluss festlegen. Hände beim Greifen an diesen Punkten ausrichten und beim Loslassen weich aus der Pose lösen.
- [x] Nachladen mit Restmunition und mit leerem Magazin umsetzen. Magazin entnehmen, neues einsetzen und bei leerer Waffe den Verschluss bedienen. Den Munitionsstand genau einmal zum passenden Zeitpunkt ändern.
- [x] Waffenwechsel, Messerangriff und Sprint in jeder Nachladephase testen. Festlegen, welche Aktionen abbrechen dürfen. Nach Abbruch müssen Magazin, Hände und Munitionsanzeige wieder zusammenpassen.

**Zwischenstand der Startpistole**

Der Magazinwechsel gilt für einzeln geführte Selbstladepistolen. Sprinten lässt den Wechsel weiterlaufen. Waffenwechsel und Messer unterbrechen ihn. Vor dem Einsetzen bleibt der alte Munitionsstand erhalten, ab 69 % der Animation gilt das neue Magazin. Bei leerer Pistole zieht die Stützhand den Schlitten zurück und lässt ihn kurz vor Ende des Vorgangs vorschnellen. Der Test `check_pistol_reload()` prüft zwölf Abbrüche sowie Läufe mit 30, 60 und 120 Hz.

Die Vergleichsbilder liegen lokal unter `tmp/Pistole-Vergleich`. Die Aufnahmen zeigen das Mitspielermodell aus einer festen Testkamera. Für den [Vergleich in Godot](tests/arm_comparison.gd) wurden zwei [Unterarme mit Skelett](tests/arms.glb) in [Blender 4.5](tests/build_arms.py) modelliert. Beide Varianten verwenden dieselben Handschuhe, Manschetten und Kontaktpunkte. Die vorhandenen Ärmel behalten Tarnstoff und Doppelnähte. Beim Griff gab es keinen sichtbaren Vorteil durch den Import.

Auf der RX 6700 XT bei 1280 × 720 ergaben zwei Durchläufe pro Variante ohne VSync 301 und 334 FPS für die bisherigen Ärmel sowie 551 und 527 FPS für die einfacheren Blender-Ärmel. Mit VSync liefen beide bei rund 75 FPS. Die Messung umfasst je 120 Bilder beim Nachladen in einer festen Szene. Sie isoliert weder den Einfluss des Materials noch den des Skeletts. Für den Import wären zusätzlich zwei Skelettinstanzen und die Pflege der Bindungen nötig. Die Spielversion behält die detailreicheren Ärmel. Das leichtere Modell steht für spätere Leistungstests bereit.

**Freigabe für weitere Waffen**
Die Finger schweben in den Vergleichsaufnahmen weder neben dem Griff noch ragen sie sichtbar durch die Waffe. Das Magazin wechselt nachvollziehbar zwischen Hand und Waffe. Zehn unterbrochene Nachladevorgänge erzeugen oder vernichten keine Munition. Bei Akimbo sitzt jede Hand an ihrer eigenen Pistole.

### Nachladezeiten und Bedienung

Die [Nachladeprofile](Nachtschicht/reload_plan.gd) legen Grundzeit, Einsetzzeitpunkt und Bewegungswinkel pro Modell fest. Waffen mit derselben Bauart teilen sich einen Bewegungsablauf. Die Zeiten gelten bei leerer Waffe mit Standardausrüstung ohne Boni.

| Klasse | Vorher | Jetzt |
|---|---:|---:|
| Selbstladepistolen | 1,35 s | 2,36–2,84 s |
| Revolver | 1,35 s | 3,45 s |
| Maschinenpistolen | 1,70 s | 2,64–3,44 s |
| Schrotflinten | 2,10 s | 2,92–4,44 s |
| Sturmgewehre | 1,95 s | 2,98–3,50 s |
| Präzisionsgewehre | 2,45 s | 3,68–4,32 s |
| Maschinengewehre | 3,80 s | 4,50–6,38 s |
| Spezialwaffen | 2,15 s | 3,34–4,69 s |

- Waffen mit Wechselmagazin haben zwei getrennte Magazinmodelle mit unterschiedlichen Markierungen. Leere Magazine fallen weg. Bei Restmunition verstaut die Figur das alte Magazin. Verbliebene Patronen bleiben erhalten.
- Nach dem Leerschießen muss die Figur durchladen. Das geschieht automatisch am Ende des Nachladens. Wird der Vorgang nach Einsetzen unterbrochen, holen die Nachlade- oder die Feuertaste die fehlende Bewegung nach. Dafür ist keine zusätzliche Reserve nötig. Mit Restmunition entfällt dieser Schritt. Beim Kar98 wird der Verschluss zum Einlegen der Patronen weiterhin geöffnet.
- Der Test `check_magazine_exchange()` prüft den Wechsel zwischen den Modellen, den Munitionsstand und die Wiederaufnahme nach einem Waffenwechsel.
- Pumpgun und KSG laden in einzelnen Schritten. Ein erneuter Druck auf die Feuertaste beendet den Vorgang, sobald Munition verfügbar ist. Bei vergrößerter Kapazität werden zusätzliche Patronen in den regulären Ladestufen mitgeführt.
- Akimbo hat zwei getrennte Magazine und Munitionsanzeigen. Die linke Maustaste steuert die linke Pistole, die rechte Maustaste die rechte. Während eine Hand nachlädt, kann die andere schießen. Der Messerwechsel nutzt weiterhin eine gemeinsame Wartezeit.
- Karten, Perks und Schmiedestufen verkürzen die Zeit zusammen um höchstens 40 %. Aufsätze wirken separat. Ein Wechsel mit Restmunition bleibt schneller.
- Der Test `check_reloads()` prüft alle 32 Modelle und fünf Akimbo-Varianten in der Standardversion und auf Schmiedestufe 20, einschließlich Restmunition, Abbruch und Mitspielermodell.

### Auf alle Waffen übertragen

- [x] Überlappende Flächen an Gehäusen, Schaftkappen, Visierbrücken, Schienen und Optiken korrigieren. Dazu gehören die Oberseite der MP7 und die Schaftübergänge von P90, AUG, RAM-7 und KSG.
- [x] Bei der P90 das Magazin seitlich aus der Visierbrücke führen. Bei M249 und PKM klappen Schiene, hinteres Visier und montierte Optik mit dem Deckel auf. Das Korn bleibt am Lauf.
- [x] Größen und Materialwirkung von Metall, Polymer und Holz pro Waffe weiter abstimmen. Bewegliche Teile mit allen Aufsätzen auf sichtbare Überschneidungen prüfen.
- [x] Für jede Waffenklasse einen passenden Nachladeablauf erstellen. Besonderheiten wie einzelne Schrotpatronen, Trommel, Repetieren und zwei Pistolen separat behandeln.
- [x] Die Stützhand greift je nach Handschutz, schrägem Griff oder Vertikalgriff unterschiedlich. Mit Zweibein liegt sie hinter der Halterung. Bei der Bizon bestimmt der Durchmesser des Magazins die Handposition.
- [x] Bei Pumpgun und KSG folgt die Hand dem beweglichen Vorderschaft auch aus Mitspielersicht. Die Bewegungsdauer der Mitspieler wird aus Waffe und Aufsätzen geschätzt.
- [x] Rückstoß und Rückkehr zum Ziel pro Waffenklasse abstimmen. Beim Zielen bleibt die Waffe an der Schussrichtung der Kamera ausgerichtet.
- [x] Schrittbewegungen, Sprint und seitliche Neigung beim Sliden auf die Waffenhaltung übertragen.
- [x] Die Waffe folgt beim Springen und Fallen der vertikalen Geschwindigkeit. Die Landung federt abhängig von der Fallgeschwindigkeit ab. Beim Zielen bleibt die Visierung zentriert. Die Schusswaffe wird beim Messerwechsel abgesenkt.
- [x] Waffeninspektion mit frei belegbarer Taste ergänzen. Schießen oder Zielen beendet die Inspektion sofort.
  - Standardbelegung ist `I` oder Steuerkreuz links. Die Inspektion dauert 3,25 Sekunden. Bei Akimbo liegt der Fokus nacheinander auf der rechten und linken Waffe.
  - `check_weapon_motion()` prüft die Inspektion und Bewegungsposen für 32 Waffen und fünf Akimbo-Varianten sowie die Rückstoßrückstellung pro Waffenklasse bei 30, 60 und 120 Hz.
- [x] [Hülsen](Nachtschicht/casings.gd) in der Spielwelt auswerfen und bis zu 16 Modelle wiederverwenden. Pumpguns werfen beim Repetieren aus, Revolver und Doppelflinten beim Öffnen. Die Aufprallklänge unterscheiden Metall, Holz, harte Böden und weiche Flächen. Bei gemeinsam genutzten Bodenflächen wie dem Gelände in Nuketown dient die Position als Näherung.
- [x] Die [Referenzmischung](tests/casing_mix.gd) für Holzböden, Pflaster, Metall und Schnee einzeln und Metall bei Dauerfeuer angehört. Holz klingt tiefer und kürzer, Metall weniger dominant. Der Vergleich enthält keinen simulierten Raumhall.

**Abnahme**
- [x] Alle 32 Standardmodelle und 94 Langwaffen-Griffkombinationen geprüft. 192 Proben mit beweglichen Teilen und unterschiedlichen Aufsätzen lagen unter der Warnschwelle. Pro Waffe wurde zusätzlich ein Bild aus dem Nachladeablauf gesichtet. Stichproben decken nicht jede Kombination und jeden Animationszeitpunkt ab.
- [x] Für jede der sieben Klassen bei 30, 60 und 120 Hz drei Schüsse, leeres Nachladen und eine halbe Sekunde Folgefeuer simuliert. Der Munitionsverbrauch blieb je Klasse gleich. Die Tests prüfen die Simulation unabhängig von der Bildrate beim Rendern.

## 2. Zombies und Trefferfeedback

- [x] Die 28 Ausgänge auf Nuketown dem Untergrund zuordnen. Auf Asphalt liegen drei Kanaldeckel, auf Grünflächen und Wegen bricht Erde auf. Häuser haben Holzklappen, Garagen und Feuerwache Wartungsgitter, der Schutzraum eine Stahlluke.
- [x] Vier Varianten der normalen Infizierten mit unterschiedlichem Körperbau, Kleidung und Ausrüstung einbauen. [Tagansicht](output/Infizierte-Tag.png) und [Nachtansicht](output/Infizierte-Nacht.png) zeigen zusätzlich den Läufer.
- [x] Aufsteigen, Gang, Sprint, Stillstand, einarmiges Ausholen, Kriechen und animierten Sturz überarbeiten. Die Schritte folgen dem Bewegungstempo.
- [x] Den unzugänglichen Hohlraum [über dem Treppenabsatz](output/Nuketown-Treppe.png) in beiden Häusern auf Nuketown mit sichtbaren, festen Wänden verschließen.
- [x] Die Silhouetten der fünf Spezialgegner und drei Bosse auf jeder Karte bei Nacht prüfen.
- [x] Treffer an Kopf, Rumpf, linkem und rechtem Arm sowie linkem und rechtem Bein unterscheiden und im Koop übertragen.
- [x] Bis zu sechs Körper gleichzeitig physikalisch simulieren. Sie kollidieren nur mit der Umgebung und verschwinden nach 3,8 Sekunden.
- [x] Einschusslöcher, Blutspuren und Partikel nach Oberfläche auswählen. Bis zu 60 Spuren bleiben maximal zwölf Sekunden sichtbar.
- [x] Gegner an Engstellen auf mehrere erreichbare Wege verteilen. Flankenläufe beginnen am tatsächlichen Standort. Spawnabstände und Sichtprüfungen bleiben erhalten.
- [x] [Zünder](output/Zuender.png) und [Echogeber](output/Echogeber.png) mit Warnkreis, Ausweichfenster und unterbrechbarem Angriff einbauen.

**Abnahme**
- [x] [Ausgänge und Animationen](tests/phase2.gd) geprüft. Alle 28 Ausgänge öffnen und schließen sich.
- [x] Im [Wegtest](tests/phase2_routes.gd) erreichten auf jeder Karte sechs von sechs Gegner das Ziel ohne Positionssprung. Bei einem Stau wechselte die Route zum freien Durchgang. War nur der volle Durchgang offen, blieb dieser nutzbar.
- [x] Der [Kampftest](tests/phase2_combat.gd) prüft Trefferzonen, Schwachstellen, Angriffsabbruch, Schaden, Ausweichen, Bodenkontakt und die Grenzen für Körper und Spuren.
- [x] Der [Falltest](tests/phase2_fall.gd) misst in 24 Fällen, wie weit sich der Oberkörper nach einem tödlichen Treffer auf ebenem Boden bewegt. Mit begrenzter Anfangsgeschwindigkeit betrug der größte horizontale Abstand bei normalen Infizierten 1,23 m, bei Läufern 1,40 m, beim Echogeber 1,99 m und bei kriechenden Gegnern 0,30 m.
- [x] Im [lokalen Koop-Test](tests/coop.gd) mit Host und Gast kam der Armtreffer beim Gast an. Für den Abschuss des Gasts erhielt der Host eine Unterstützung. Die erneut zugestellte Meldung brachte keine zweite Belohnung.

## 3. Koop und Verbindungsstabilität

- [x] Nachladefortschritt, eingesetztes Magazin, leere Waffe, Sprint und Inspektion an das Mitspielermodell übertragen.
- [x] Nachladen, Waffenwechsel, Messer und Schüsse für Mitspieler mit Startzeit, Waffe und Abbruch synchronisieren. Der Host prüft Treffer und berechnet Schaden und Abschüsse.
- [x] Unter **Koop → Mein Outfit** sechs Helme und fünf Anzüge anbieten. Helm, Jacke, Hose und Weste haben jeweils sechs Muster und 16 Farben. Die Ärmel in der Ego-Perspektive passen zur Kleidung. Teamfarben und Namensschilder bleiben unabhängig vom Outfit.
- [x] Gegner, Waffen, Automaten und Orte per mittlerer Maustaste oder Steuerkreuz rechts markieren. Pro Spieler bleibt ein Ping maximal sechs Sekunden sichtbar. Nach einer Sekunde kann der Spieler ihn ersetzen oder entfernen. Der Host prüft Ziel und Wiederholrate.
- [x] Über die frei belegbare Taste Tab eine kompakte Übersicht mit Abschüssen, Schaden, Wiederbelebungen und Verbindungsqualität zeigen.
- [x] Getrennte Gäste wieder in die laufende Sitzung aufnehmen. Der Gast behält sein Inventar und seine Punkte. Der Host stellt den Spielerplatz und die Spielwelt wieder her und liefert fehlende Transaktionen nach. Beim Beenden durch den Host die Runde sauber abrechnen.
- [x] Gegnerzahl, gleichzeitig aktive Zombies und Bossleben für ein bis vier Spieler abstimmen. Änderungen der Gruppengröße zur nächsten Welle berücksichtigen.

**Abnahme**

- [x] Zwei lokale Instanzen auf Nuketown mit Gasttreffer, Abschuss, Vorlage, Tür, Strom, Mystery Box und Abrechnung geprüft.
- [x] Mit drei und vier lokalen Instanzen jeweils bis zur zweiten Welle gespielt. Jede Instanz hat die Aktionen aller anderen geprüft, darunter Nachladeabbrüche durch Messerstich und Waffenwechsel sowie einhändiges Nachladen und Schüsse mit beiden Akimbo-Pistolen.
- [x] Der [Einzeltest für Koop-Aktionen](tests/coop_actions.gd) prüft unter anderem die Treffergrenzen pro Schrotkugel, abgelaufene Schüsse und mehrfache Meldungen für dasselbe Ziel.
- [x] Der [Ping-Test](tests/pings.gd) hat 59 Waffen- und Stationsziele auf drei Karten geprüft. Im [Koop-Test](tests/coop.gd) verschwand der Gegner-Ping des Gasts beim Abschuss auf beiden Instanzen. Vier lokale Instanzen erhielten jeweils alle vier gleichzeitig gesetzten Ortsmarkierungen.
- [x] Im [Outfit-Test](tests/outfit.gd) die Vorschau, Speichern und Laden im Testprofil, ungültige Werte, Abbruch, Standardausstattung und die Ärmel an Waffe und Messer geprüft. Vier lokale Instanzen haben unterschiedliche Outfits einschließlich einer Änderung durch einen Gast in der Lobby korrekt übernommen.
- [x] Im [Koop-Test](tests/coop.gd) den Gast zweimal getrennt. Beim ersten Wiedereinstieg waren Waffe, Munition, Perks, Tür, Strom, Mystery Box und Gegner korrekt. Der Gast erhielt die ausstehenden 100 Punkte einmal. Beim zweiten Wiedereinstieg nach dem Wellenwechsel blieben Geld und Inventar erhalten. Der Gast erhielt eine Karte.
- [x] Der [Phase-3-Test](tests/phase3.gd) prüft 24 Wellenpläne, Bossleben, Paketgröße, Tastenübernahme und das Freigeben getrennter Plätze. [Teamübersicht](output/Teamuebersicht.png) und [Steuerung](output/Steuerung.png) im Spiel geprüft.
- [x] Koop-Partien auf getrennten PCs mit einem Mitspieler geprüft.

## 4. Roguelike und langfristiger Fortschritt

- [x] Gewöhnliche, seltene, epische und legendäre Waffen mit 0, 8, 16 und 28 % zusätzlichem Schaden. Der Bonus wirkt mit Aufsätzen, allen 20 Schmiedestufen und permanenten Klassenboni.
- [x] [Augmente](Augmente.md) in vier Seltenheitsstufen. Jede Familie hat fünf Plätze für stapelbare Grundkarten und drei besondere Varianten mit jeweils eigener Wirkung. [Die Auswahl](output/Augmente-Varianten.png) zeigt den Effekt und die Belegung. Das Pausenmenü listet alle Karten seitenweise auf.
- [x] Elementkarten verstärken die Schockwelle und beschleunigen das Aufladen passender Schmiedeeffekte. Flächenschaden, Kontrolle und Abklingzeit gegen dieselbe Gruppe verglichen.
- [x] Alle fünf Runden einen weiteren [Zombie-Bonus](output/Gefahr.png) hinzufügen. Alle Stufen von Panzerhaut, Jagdtrieb, Blutrausch und Raserei bleiben bis zum Ende der Partie aktiv. Ab Runde 80 sind beide Tempoboni ausgereizt. Danach erhöhen sich Leben und Schaden abwechselnd.
- [x] Abschussheilung auf insgesamt 6 LP pro Sekunde begrenzen. Die Regeneration beginnt nach 4 Sekunden. Auf Normal verursachen Nahkampftreffer anfangs 22 LP Schaden, Boss-Schläge 32 LP. Das kürzere Ausholen folgt dem neuen Trefferzeitpunkt.
- [x] Startpunkte, Startleben, Reserve und Dash über Marken verbessern. Kosten, aktuelle Stufe und nächsten Bonus vor dem Kauf anzeigen.
- [x] Je zwei tägliche und wöchentliche [Aufgaben](output/Karriere.png), persönliche Bestwerte und Erfolge mit drei freischaltbaren Karrieretarnungen.
- [x] Pro Waffe sechs zusätzliche Tarnungen über Abschüsse, Kopftreffer, Schmiede- und Bossabschüsse freischalten. Gold erfordert alle sechs auf dieser Waffe, Diamant erfordert Gold auf allen Waffen ihrer Klasse. Mit Standard gibt es zwölf Einträge.
- [x] Ein getrenntes Testprofil mit unbegrenzten Marken und allen Tarnungen anbieten. Standardprofil und Testprofil verwenden `profil.cfg` und `profil_test.cfg`.
- [x] Einmaliges freiwilliges [Prestige I](output/Prestige.png) ab zehn gekauften Rängen. Vor der Bestätigung zeigt das Spiel den Verlust der Ränge und die erhaltenen Werte an. Die erste Übernahme sichert ältere Profile zusätzlich als `profil.cfg.vor-phase4`.

**Abnahme**

- [x] Der [Phase-4-Test](tests/phase4.gd) prüft ein neues Testprofil und ein Testprofil im alten Format mit 18 Rängen, Waffen-EP und Rekord. Er umfasst Sicherung, Käufe, Abrechnung, erneutes Laden, Tages- und Wochenwechsel sowie Prestige. Jede Aufgabe zahlt pro Zeitraum einmal aus.
- [x] Alle 32 Waffen in vier Qualitäten, 24 Kartenfamilien mit 72 besonderen Varianten und 12 Versorgungsangeboten, die vier Gefahren und 8.000 Übergänge mit verschiedenen Startwerten geprüft. Neuer Lauf setzt die temporären Boni zurück.
- [x] Bei zwei gleich platzierten Infizierten mit je einer epischen Elementkarte verursachte die Schockwelle bei Feuer 56 Schaden in zwei Sekunden, Blitz 45 sofort und Metall 25 sofort je Gegner. Frost erhöhte die Verlangsamung von 1,8 auf 2,60 Sekunden. Druck erhöhte den Rückstoß beim ersten Ziel von 16,66 auf 24,99. Mit Resonanz laden passende Infusionen insgesamt 50 % schneller.
- [x] Mit zwei lokalen Instanzen die Wellenwechsel bis Welle 11 beschleunigt geprüft. Beide Instanzen erhielten dieselben Gefahren und Gegnerwerte in Welle 5 und 10. Separate Tests prüften die Qualität aus der Mystery Box, das Gastinventar, die Zusatzeffekte und den Wiedereinstieg. Der Aktionstest lief auch mit vier lokalen Instanzen.
- [x] Windows-Export mit eingebauten Spieltests gestartet und neue Anzeigen bei 1280 × 720 im Godot-Projekt geprüft.

**Vergleich auf Nuketown** mit Startwert 104, normaler Schwierigkeit und einer ungeschmiedeten Glock ohne Aufsätze oder Boni. Die Schusszahlen beziehen sich auf Körpertreffer mit 38 bzw. 48,64 Schaden. Für die Überlebenszeit stand die Figur mit 100 LP still, ein normaler Infizierter startete drei Meter entfernt mit derselben Grundgeschwindigkeit. Die Marken sind eine getrennte Abrechnung für 100 Abschüsse, die angegebene Zahl überlebter Wellen und ein frisches Aufgabenkonto.

| Welle | Aktive Boni | Gegner-LP | Schüsse gewöhnlich / legendär | Überlebt | Marken |
|---|---|---:|---:|---:|---:|
| 1 | Keine | 120 | 4 / 3 | 4,62 s | 18 |
| 15 | Panzerhaut, Jagdtrieb, Blutrausch | 428,78 | 12 / 9 | 3,43 s | 46 |
| 40 | Alle vier auf Stufe 2 | 1.887,03 | 50 / 39 | 2,93 s | 116 |

Bei 60 Hz sank der gemessene Abstand zwischen zwei Treffern von 0,92 s in Welle 1 über 0,83 s und 0,77 s in den Wellen 20 und 40 auf 0,65 s in Welle 80. Der Kampftest prüft die benötigten Treffer, die Zeit bis zum ersten Angriff und den Schlagabstand.

**Kartenübergreifende Balance.** Der [Balancetest](tests/balance.gd) prüft 32 Waffen, alle drei Schwierigkeitsgrade, die Vergütung und acht Reihen mit je 1.000 Wellen.

- [x] Eigene Schadenswerte pro Modell. In den sechs regulären Klassen liegen die höchste und niedrigste theoretische Schadensrate innerhalb jeder Klasse höchstens 20 % auseinander. Der Vergleich gilt für gewöhnliche Grundwaffen, wenn alle Projektile ein Ziel treffen, ohne Nachladen. Die Spezialwaffen haben eigene Rollen.
- [x] Auf Leicht 125 Basispunkte je Abschuss zum Ausgleich der geringeren Gegnerzahl. Bis einschließlich Welle 10 sind das solo 34.125 Basispunkte auf Leicht und 34.000 auf Normal. Auf Schwer bringen die zusätzlichen Gegner 40.700 Basispunkte. Wer den Boss besiegt, erhält zusätzlich 400 Punkte.
- [x] Gegner verursachen auf Leicht 15 % weniger und auf Schwer 15 % mehr Schaden als auf Normal. Bei 100 LP ohne Heilung oder Boni reichen in Welle 1 sechs, fünf oder vier normale Treffer.
- [x] Ab Welle 26 steigt das Grundleben linear weiter. Panzerhaut wirkt anschließend wie bisher. In Welle 80 sinkt das Leben eines normalen Infizierten solo von 10.412,64 auf 5.693,64 LP.
- [ ] In längeren Solo- und Koop-Partien Munitionsbedarf, Zeitpunkt der ersten Schmiedestufe, starke Aufsatzkombinationen und Dauer der Bosskämpfe vergleichen.

## 5. Grafik, Umgebung und Klang

- [x] 32 WAV-Clips für Schüsse, Nachladen und Hülsen integrieren. Metall, Stein, Holz und weicher Boden haben getrennte Aufprallgeräusche für Patronen- und Schrotflintenhülsen.
- [x] [Separates Chromebook-Projekt](Chromebook/README.md) mit OpenGL, gebündelten Beschlägen, vereinfachten entfernten Tannen und begrenzter 3D-Auflösung bei großen Fenstern bereitstellen. Die Oberfläche bleibt in Fensterauflösung.

### Referenzmessung auf dem Chromebook

Frostwacht, Godot 4.5, OpenGL über virgl, Intel ADL GT2, Fenster 960 × 540. Der [Benchmark](Chromebook/benchmark.gd) lief mit deaktivierter Audioausgabe, ohne FPS-Limit und mit festem Startwert 9214. Pro Szene wurden nach sechs Aufwärmbildern 240 Bilder gemessen. Im Kampf waren am Ende neun Gegner aktiv.

| Szene | FPS vorher → nachher | Bildzeit im 95. Perzentil vorher → nachher |
|---|---|---|
| Hauptmenü | 64,4 → 88,1 | 27,8 → 16,7 ms |
| Waffen-Editor | 63,7 → 71,7 | 23,7 → 18,5 ms |
| Kampf | 67,9 → 83,6 | 27,3 → 18,6 ms |

Im normalen Betrieb gilt das Limit von 60 FPS. Ein kurzer Zusatztest mit 24 Gegnern bei 1280 × 720 ergab rund 60 FPS. Die Messungen decken weder den Kaltstart noch längere Partien ab.

### Offene Arbeiten

- [ ] Pro Karte einen 30-Minuten-Lauf mit großer Welle, mehreren Elementeffekten und Boss durchführen. Nach 5, 15 und 30 Minuten Bildzeiten, Speicherverbrauch und Ruckler beim ersten Einsatz eines Effekts erfassen. Chromebook und Windows getrennt auswerten.

- [ ] Je Karte feste Vergleichspositionen bei Tag und Nacht aufnehmen. Bildzeiten und Speicherverbrauch in einer ruhigen Szene und einer großen Welle erfassen.
- [ ] Physikalisch basierte Materialien mit Oberflächenstruktur, Rauheit und Gebrauchsspuren erstellen. Zuerst Waffen, Wandkäufe, Mystery Box und Perkautomaten bearbeiten.
- [ ] Innenräume, Fassaden und Requisiten pro Karte ausarbeiten. Deckungshöhen, Fenster, Sprungwege und Laufwege beibehalten.
- [ ] Bewegliche Vegetation, Wetter und ausgewählte zerstörbare Objekte ergänzen. Spielrelevante Zerstörung über den Host synchronisieren.
- [ ] Räumliche Geräusche, Hall in Innenräumen, Schritte und Einschläge je Untergrund abstimmen. Gegnergeräusche müssen im Kampf ortbar bleiben.
- [ ] Einstellungen für Schatten, Effekte, Sichtweite und Wetter anbieten. Entfernte Objekte vereinfachen und aufwendige Effekte begrenzen.

**Abnahme**
Identische Szenen vor und nach dem Umbau vergleichen. Auf derselben Hardware die durchschnittlichen und langsamsten Bildzeiten dokumentieren. Sichtbarkeit, Deckung und Kollisionsgrenzen auf allen Karten bei niedrigen und hohen Einstellungen kontrollieren.

## 5a. Frostwacht V2

> **Status: vorerst pausiert.** Weitere Arbeiten an Frostwacht V2 ruhen vorerst zugunsten von [Kapitel 5b (Fokus Nuketown, Gameplay-Loop & Grafik)](#5b-aktueller-fokus-nuketown-gameplay-loop-und-grafik). Der bestehende Solo-Rohbau bleibt unverändert spielbar.

**Spielbarer Solo-Rohbau.** Im Hauptmenü unter „Karte“ Frostwacht V2 wählen und „Solo starten“. Die bisherige Frostwacht bleibt mit ihren Rekorden separat erhalten. Die Koop-Lobby bietet weiterhin die bisherigen drei Karten an. [Aufnahmen der erweiterten Burg](output/Frostwacht-V2-Ausbau/README.md) · [Kartenaufbau](Nachtschicht/frost_v2.gd) · [Lauf- und Wegtests](tests/frost_v2.gd)

**Maßstab und Spielfluss.** Der Grundriss mit Zugbrücke umfasst 100 × 105 m. Im Meterraster sind mit offenem Fallgitter 5.857 m² über alle Ebenen erreichbar. Der erste Rohbau hatte rund 3.025 m² und Nuketown rund 3.407 m². Die Raster unterscheiden sich, deshalb sind die Flächen Näherungen. Der Untergrund liegt 4 m unter dem Hof, der Wehrgang 5 m darüber. Beide Flanken sind sofort offen. Zum oberen Hof sind es auf den geprüften Wegen vom Brunnen über die Schmiede 77 m, über die Kapelle mit Abstecher in die Sternwarte 79 m. Die Schleife durch die Katakomben zurück zum Brunnen misst 120 m. Das Fallgitter an der Haupttreppe kostet 1.200 Punkte oder öffnet sich kostenlos mit dem Strom im Bergfried.

**Nordflügel und Außenmauern.** Im Bergfried steht der Stromschalter links in der Vorhalle. Dahinter liegt der 32 × 28 m große Königssaal mit vier Seitentoren. Von Westen führt der Weg durch die Kaserne und über das Zeughaus zurück. Im Osten geht es durch den Lindenhof mit Brunnen und Arkaden zur Sternwarte. Die seitlichen Wehrgänge sind jetzt 10 m breit. Signalhof und Ostbastei haben jeweils einen eigenen Wandkauf. Die Königsgräber bieten einen weiteren Rundweg unter dem Brunnen. Die Erweiterungen gehören zu den bestehenden 16 Sektoren.

**Chromebook-Kurztest.** Godot 4.5, OpenGL über virgl auf Intel ADL GT2, 960 × 540, Audioausgabe deaktiviert, Limit 60 FPS. Der [Benchmark](Chromebook/benchmark.gd) lief mit `v2 3 fixed arena` über je 240 Bilder. Das Menü erreichte 59,7 FPS und der Waffen-Editor rund 60 FPS. Im Hof waren es 59,3 FPS mit neun Gegnern am Ende der Messung, im Königssaal in Welle 10 waren es 59,9 FPS mit 23 Gegnern einschließlich Boss. Das 95. Perzentil der Bildzeiten lag bei 16,9 bzw. 19,1 ms. Längere Partien und die volle Gegnerzahl stehen aus.

Der ursprüngliche Festungsplan zeigt die Zielgestaltung.

![Frostwacht V2 aus der Vogelperspektive mit Torhaus im Süden, Burghof, Bergfried und den beiden Seitenwegen](output/Frostwacht-V2-Festungsplan.png)

### Grundriss und Spielwege

Eine mittelalterliche Bergfestung dient im Winter als abgelegener militärischer Horchposten. Der geschlossene Mauerring folgt dem Felsgrat. Stallungen, Werkstätten und Wohnflügel teilen sich Mauern und Höfe. Der Brunnen, der Bergfried und die Kuppel der Sternwarte dienen auch aus der Ego-Perspektive als Orientierungspunkte.

| Bereich | Funktion und Anschlüsse |
|---|---|
| Torhaus und Zugangsbrücke | Südlicher Zugang mit zwei Wachtürmen, roter Warnleuchte und der Nummer 12 aus dem Menübild. Die Brücke überspannt die Schlucht. Vom Tor führen Treppen auf den Wehrgang. |
| Burghof | Start am Brunnen. Wagen, Kisten und niedrige Deckung unterbrechen Sichtlinien. Um den Brunnen bleibt Platz zum Ausweichen und Wiederbeleben. Von hier sind beide Flanken und die Haupttreppe erkennbar. |
| Stallungen | Westlicher Einstieg mit einem frühen Wandkauf. Durch die Stallgasse zur Schmiede oder über die Außentreppe auf die Mauer. |
| Schmiede | Offene Feuerstelle unter einem Holzdach. Hier steht die Resonanzschmiede (Pack-a-Punch). Ein zweiter Ausgang führt zur Rampe am Zeughaus. |
| Zeughaus | Waffen und Munition am oberen Westweg. Eine freischaltbare Seitentür verbindet das Gebäude mit dem Bergfried. |
| Bergfried | Zentraler Aufstieg über die breite Treppe und das innere Fallgitter. Stromversorgung im Turm, Bossarena im Königssaal hinter dem oberen Hof mit Deckung und Ausweichwegen zu beiden Flanken. |
| Kapelle | Östlicher Weg über den Kreuzgang. Säulen, Bänke und Seitenschiffe bilden enge Kampfbereiche. Seitenausgänge zur Gruft und zur Ostbastei. |
| Gruft und Katakomben | Abstieg unter der Kapelle. Verzweigungen zu Schmiede und Bergfried mit von innen zu öffnenden Abkürzungen. |
| Ostbastei | Offene Verteidigungsplattform mit Blick über den Hof. Treppen zum Kreuzgang und zum südlichen Wehrgang. |
| Sternwarte | Hoch gelegener Abschluss des Ostwegs mit Kupferkuppel und Funkantennen. Verbindung zum Bergfried und Ziel des optionalen Rätsels. |

**Drei begehbare Ebenen** verbinden die unterirdische Gruft, den Burghof mit seinen Gebäuden und den oberen Mauerring mit dem Bergfried. Die Wehrgänge schließen sich zu einem Rundweg mit mehreren Abgängen. Alle im Plan vorgesehenen Gebäude erhalten begehbare Innenräume.

- [x] Drei Schleifen im Solo-Rohbau angelegt. Westlich vom Brunnen über Stallungen, Schmiede und Zeughaus zurück über die Haupttreppe. Östlich über Kapelle, Ostbastei und Sternwarte zurück über den Bergfried. Unterirdisch von der Gruft zur Schmiede und durch die Stallgasse zurück in den Hof.
- [ ] Mit den Startpunkten und den Einnahmen der ersten Wellen prüfen, wann sich Westweg, Ostweg und direkter Aufstieg öffnen lassen. Beide Flanken sollen eigenständig zum Strom führen. Nach dem Einschalten lohnt sich der Rückweg zur Schmiede.
- [x] Acht Wandkäufe, zwei Munitionsstationen, Mystery Box, Resonanzschmiede und sieben Perkautomaten verteilt. 33 Bodenluken dienen als Gegnerzugänge.
- [ ] Käufe, Rettungen und Rückzüge auch bei vier Spielern ermöglichen. Fenster, Gitter und Grufteingänge als erkennbare Gegnerzugänge nutzen.
- [ ] **Easter-Egg-Vorschlag** – Nach dem Einschalten des Stroms in der Kapelle eine Symbolfolge entdecken, passende Siegel in den Katakomben aktivieren und das Teleskop in der Sternwarte ausrichten. Dadurch öffnet sich ein verborgener Raum im Bergfried. Das Rätsel muss solo lösbar und für den normalen Wellenverlauf optional sein.

### Technik und Abnahme

Die aktuelle [Frostwacht](Nachtschicht/frost.gd) besteht aus 16 Bereichen und nutzt mit dem Hafen gemeinsame [Übergänge](Nachtschicht/crossings.gd). Die [Wegfindung](Nachtschicht/routes.gd) kennt pro horizontaler Position nur eine begehbare Fläche. Der wichtigste frühe Test ist deshalb eine Treppe, die zwei direkt übereinanderliegende Wege verbindet.

- [x] Eigenständige Burg mit 16 Zonen, Start im Burghof, eigenem Rekord, Solo-Auswahl und Rückkehr aus der Lobby. Die [Wegfindung](Nachtschicht/fort_paths.gd) nutzt für V2 ein AStar3D-Raster mit mehreren Bodenhöhen pro Position. Die Haupttreppe liegt über der Gruft. Das Fallgitter sperrt nur den oberen Weg.
- [x] 14 Laufproben mit der Spielerfigur, Verfolgung von allen Luken zum Hof und zwischen Hof und Sektoren, Reichweite der Stationen, Torkauf, Stromfreigabe, Start der ersten Welle und Auftauchen des Tauchers in Welle 10 im Königssaal geprüft. Der Boss folgt den normalen Spawnregeln. Der Spieler kann den Saal jederzeit verlassen.
- [ ] Die Wegfindung bei großen Horden messen. Als Vergleich Godots `NavigationRegion3D` mit begehbaren Flächen pro Ebene und schaltbaren Verbindungen an Türen erproben. Bodenhöhe, Zielauswahl, Nahkampf, Flächeneffekte und Rettungen müssen die richtige Etage berücksichtigen.
- [ ] Kollisionen, Treppen, Rampen, Fenster und Mauerkronen mit Sprint, Slide, Sprung und Dash prüfen. Nach einem Sturz auf die letzte sichere Fläche zurücksetzen. Jede erreichbare Zone braucht bei jedem zulässigen Türzustand einen gültigen Gegnerweg.
- [x] Die Taktikkarte mit M zeigt Hof und Wehrgänge oder den Untergrund, Treppen und das geschlossene Fallgitter auf der richtigen Ebene.
- [ ] Auf- und Abstiege, Pings, Teammitglieder und Stationen oberhalb oder unterhalb des Spielers kennzeichnen.
- [ ] Türen, Fallgitter, Strom, Käufe und Rätselzustand über den Host synchronisieren. Stabile Kennungen für Karte, Stationen und Schalter vergeben. Bei inkompatiblen Änderungen die Koop-Protokollversion erhöhen. Auch beim Wiedereinstieg müssen alle geöffneten Wege und Rätselschritte stimmen.
- [ ] Solo und mit zwei bis vier Spielern beide Freischaltrichtungen, Bosswellen, getrennte Gruppen auf mehreren Etagen, Wiederbelebung und Wiedereinstieg testen. Eine große Horde durch alle drei Schleifen führen und stecken gebliebene Gegner erfassen.
- [ ] Vor der Ablösung der bisherigen Karte die Zuordnung alter Rekorde und gespeicherter Kartenauswahl festlegen. Bestehende Profile laden und die übrigen Karten auf Regressionen prüfen.

### Gestaltung und Leistung

- [ ] Ein modulares Burgset für Mauern, Zinnen, Türme, Bögen, Treppen und Gewölbe auswählen. Passende Fachwerk-, Kapellen- und Felsmodelle ergänzen. Fab, Poly Haven, ambientCG und Kenney als mögliche Quellen prüfen. Herkunft, Lizenz und erforderliche Namensnennung je Asset festhalten.
- [ ] Maßstab, Texeldichte und Materialfarben an einem Musterabschnitt mit Torhaus und Schmiede abstimmen. In Blender fehlende Übergänge und markante Einzelstücke modellieren. Bestehende Automaten und Waffenstationen in die Architektur integrieren.
- [ ] Verwitterten Stein, Holz und Metall mit PBR-Materialien, Schneeauflagen, vereisten Fugen und nassem Pflaster ausarbeiten. Kaltes Mondlicht und Polarlicht mit warmen Fackeln, Feuertonnen, roten Warnleuchten und zerrissenen Bannern kombinieren. Schneetreiben, Bodennebel und Funken nach Grafikprofil begrenzen.
- [ ] Wind auf dem Wehrgang, Feuer in der Schmiede, Hall in der Gruft und Schritte je Untergrund abstimmen. Gegner müssen auch hinter dem nächsten Tor ortbar bleiben.
- [x] Chromebook mit OpenGL geprüft. Wiederholte Bauteile gruppiert und [Kamerafahrt für Vergleichsbilder](tests/frost_v2_views.gd) angelegt.
- [ ] Entfernte Modelle vereinfachen und verdeckte Räume ausblenden. Am Hauptrechner auf der RX 6700 XT Beleuchtung, Schatten und Nebel mit Forward+ abstimmen.
- [ ] An Brunnen, Wehrgang, Gruft und Bossarena je eine feste Vergleichskamera setzen. Pro Gerät und Grafikprofil bei Tag und Nacht im leeren Hof und mit großer Welle Bildzeiten, Speicherverbrauch und Sichtbarkeit messen. Die Ergebnisse mit Phase 5 abgleichen.

### Aufwandsschätzung

Grobe Planungswerte für eine erfahrene Person mit passenden, bereits verfügbaren modularen 3D-Assets. Nach dem Navigationstest und dem Musterabschnitt neu schätzen. Umfangreiche Eigenmodellierung und der genaue Umfang des Rätsels können den Aufwand erhöhen.

| Arbeitspaket | Stunden |
|---|---:|
| Grundriss und spielbarer Rohbau | 8–16 |
| Architektur und Asset-Integration | 20–40 |
| Innenräume und Dekoration | 15–30 |
| Beleuchtung, Wetter und Atmosphäre | 8–16 |
| Navigation und Kollisionen | 16–32 |
| Spielmechaniken und Koop | 10–20 |
| Optimierung und Tests | 12–24 |
| **Gesamt** | **89–178** |

## 5b. Aktueller Fokus: Nuketown, Gameplay-Loop und Grafik

**Leitlinie.** Alle neuen Gameplay-Systeme, interaktiven Kartenmechaniken und Grafikverbesserungen werden vorerst ausschließlich auf **Nuketown** ([town.gd](Nachtschicht/town.gd), [nevada_details.gd](Nachtschicht/nevada_details.gd), [test_vehicles.gd](Nachtschicht/test_vehicles.gd), [interiors.gd](Nachtschicht/interiors.gd)) umgesetzt und abgenommen — sowohl für Solo als auch für Koop (Windows Forward+ und Chromebook OpenGL).

### Paket 1 – Kern-Gameplay-Loop (Spielspaß & Wiederspielwert)

- [x] **Zombie-Power-Up-Drops** ([powerups.gd](Nachtschicht/powerups.gd)) – Leuchtende 3D-Pickups mit eigener Silhouette, Bodenring, synthetischen SFX und HUD-Timer-Badges (host-authoritativ über Koop-Protokoll 12 synchronisiert): *Volle Munition* (Reserve & Magazine, bricht Nachladen sauber ab), *Doppelte Punkte* (2× für 25 s), *Sofort-Kill* (20 s, inklusive Messer, normale Gegner) und *Atomblitz / Nuke* (Druckwelle + Blitz gegen normale Gegner + 400 Punkte bzw. 800 bei 2×, 25 % Max-LP-Schaden an Bossen). Shuffle-Bag, Pity-Timer, max. 4 Drops/Welle, garantierter Boss-Drop und Etagen-Höhenprüfung.
- [x] **Spezialwellen & Runden-Pacing** ([rules.gd](Nachtschicht/rules.gd), [augments.gd](Nachtschicht/augments.gd), [game.gd](Nachtschicht/game.gd)) – Alle fünf Runden (Welle 5, 15, 25 …) eine *Hetzjagd*-Spezialwelle (58 % Läufer bzw. Kletterer) mit 50er-Sirenen-Cue, automatischer *Voller Munition* und +15 Augment-Raritätsbonus beim Abschluss. Dazu ein 2,6-Sekunden-Übergangsfenster nach dem Augment-Draft im normalen Spielbetrieb.
- [x] **Exfiltration (freiwilliges Run-Finale)** ([exfil.gd](Nachtschicht/exfil.gd), [hud_screens.gd](Nachtschicht/hud_screens.gd)) – Ab Welle 15 alle fünf Runden über das leuchtende 3D-Funkgerät am Wendeplatz startbar (im Koop per Mehrheitsabstimmung): 60-Sekunden-Abschlusswelle inklusive Boss und Lichtsäule; Erfolg vergibt +50 % Karriere-Marken und Waffen-XP samt eigenem `EVAKUIERT`-Endbildschirm (Zeitablauf lässt die Partie regulär weiterlaufen).
- [x] **Treffer und Pack-a-Punch** ([Spiel](Nachtschicht/game.gd), [Material](Nachtschicht/finish.gdshader)) – Trefferkreuz und Trefferklänge bleiben erhalten. Schadenszahlen, Schalter für Schadenszahlen und Mehrfachkill-Anzeige entfallen. Beim Zielen bleiben Kimme, Korn und Optik frei von animierten PaP-Mustern. Der Mündungsblitz wird kleiner und Leuchtspuren beginnen mit Abstand zur Kamera. Schockwelle, Nadel-Detonation und Splitter-Airburst bleiben erhalten.
- [x] **Zielanzeige** ([HUD](Nachtschicht/hud.gd)) – Statt Spawnpfeilen zeigt ein Kompass neben der Rundenzahl Richtung, Entfernung und Höhenunterschied zum Stromschalter. Der zeitweise verfügbare Evakuierungsfunk hat Vorrang. Bei direkter Interaktion übernimmt die Tastenanzeige. Einsatzaufträge erhalten keine Richtungsmarker.
- [x] **Auflösung** ([Einstellungen](Nachtschicht/display_options.gd), [Tests](tests/display_options.gd)) – Fenstergröße, 3D-Auflösung und Grafikdetails sind separat wählbar. Das Profil speichert die Auswahl. Auto verwendet auf dem Chromebook die bisherige Skalierung und auf dem Hauptrechner die native Auflösung.
- [x] **Augment-Kill-Zurechnung korrigieren** ([augments.gd](Nachtschicht/augments.gd), [game.gd](Nachtschicht/game.gd), [tests/augments.gd](tests/augments.gd)) – Direkter Elementschaden aus `imbue()`/`secondary_damage()` (Blitz/Metall bei *Kopfimpuls*, *Erstkontakt*, *Kaskade*, *Runenklinge* sowie Funkenschlag-Metall) bewahrt jetzt Kopf-/Messer-Bonus, Waffen-XP, Tarnungsfortschritt und `direct_hit`-Kill-Augments, während die Ketten-Rekursionssperre für Nachbarziele erhalten bleibt.
- [x] **Dynamische Einsatz-Aufträge im Lauf** ([contracts.gd](Nachtschicht/contracts.gd), [hud.gd](Nachtschicht/hud.gd), [coop.gd](Nachtschicht/coop.gd)) – Alle 3–4 regulären Wellen (Welle 3, 7, 11, 14 …; nie auf Boss-, Hetzjagd- oder Exfil-Wellen) startet ein optionaler Kurz-Auftrag (*Kopfjagd*, *Unberührt*, *Nahkampf* oder *Sektor halten*) mit eigenem HUD-Tracker oben rechts: Erfolg zahlt +600–750 Punkte (skaliert mit 2× Punkte) plus garantierten Power-Up-Drop bzw. volle Waffen-Reserve; Ablauf/Fehlschlag ohne Strafe; host-synchronisiert im Koop.
- [x] **Automatisierte Paket-1- & Loop-Prüfung** ([tests/gameplay_loop.gd](tests/gameplay_loop.gd)) – Prüft alle vier Power-Ups, Etagen-Abstand, Hetzjagd-Wellen, PaP-Spezialeffekte, Leuchtspuren beim Zielen, Zielanzeige, wandernde Mystery Box (4 Nuketown-Spots + Himmelsstrahl + Kollider/Station), alle vier Einsatz-Aufträge und Exfiltration (Timeout & Sieg mit +50 % Bonus) unter Windows- und Chromebook-Quellen.

### Paket 2 – Nuketown interaktiv & lebendig machen

- [ ] **Strom-Inszenierung** – Vor dem Einschalten sind Haus-, Garagen- und Schild-Beleuchtung gedimmt bzw. flackernd; beim Umlegen des Schalters in der Westgarage springen Lichter, das `Welcome to NUKETOWN`-Schild, Automatenbeleuchtung und ein Generator-/Sirenen-Sound an.
- [ ] **Feuerwache-Falle** – Das rote Drehlicht auf dem Feuerwachendach ([town.gd](Nachtschicht/town.gd#L774)) für 1.000 Punkte (45 s Abklingzeit) aktivierbar machen: Sirene heult auf, Drehlicht rotiert und eine Hochspannungs-/Schockzone am Wendeplatz-Tor röstet durchlaufende Horden (host-synchronisiert im Koop).
- [x] **Wandernde Mystery Box** ([mystery.gd](Nachtschicht/mystery.gd), [coop.gd](Nachtschicht/coop.gd), [recovery.gd](Nachtschicht/recovery.gd)) – Wechselt nach 5–7 Zügen (mit Aufstiegs-Animation, HUD-Hinweis, bewegtem Kollider/Station und Koop-Synchronisierung inkl. Reconnect-Wiederherstellung) zwischen vier kollisions- und nav-geprüften Nuketown-Positionen (*Feuerwache* Nord, *Südtor* vor dem Welcome-Schild, *Gartenhaus* West, *Ostgarten* Ost) mit weithin sichtbarer gold-cyanfarbener Lichtsäule.
- [x] **Schaufensterpuppen auf Nuketown** – Sechs verschiedene Köpfe und eingeschalteter Strom entriegeln die Panzertür im Ostgarten.
- [x] **Hochspannung im Schutzraum** – Drei Sicherungen aktivieren den Bunker-Generator. Die Fundorte und den Rundweg beschreibt die [Spielhilfe](README.md#so-öffnest-du-die-panzertür).
- [ ] **Combat-Flow & Routen-Feinschliff** – Abgeschrägte unsichtbare Slide-Kollider an Bus, Umzugswagen und Autos am Wendeplatz gegen Hängenbleiben beim Kiten; sicherer, schneller Fenster-/Balkon-Abstieg aus den oberen Etagen von Haus Mint und Haus Sonne.
- [ ] **Anti-Cheese & Safe-Spot-Kollisionen schließen *(Übergabe an Codex mit Asset-Umbau)*** – Begehbare/bespringbare Stellen schließen, an denen Zombies den Spieler nicht erreichen können (Büsche/Hecken bei den Munitionsboxen und hinter den Perk-Hütten, schmaler Spalt hinter `FALLOUT SHELTER` bei `(49.50, -27.00)` sowie weitere bespringbare Vorsprünge). Die automatische Diagnose liegt unter [tests/safe_spots.gd](tests/safe_spots.gd) bereit (aktueller Befund: 30 bespringbare Kanten, 3 enge Bodenspalten; per `--strict` als Abnahmetest für Codex' Kollider- und Asset-Anpassungen nutzbar; ohne Zombie-Wurfmechanik).

### Paket 2b – TITAN-Bunker und Upgrades auf Nuketown

- [x] **Küchenboden- & Erdgeschoss-Stabilität** ([town.gd](Nachtschicht/town.gd), [tests/floor_stability.gd](tests/floor_stability.gd)) – Der dünne Bodenkollider `BoxShape3D(157, 0.25, 82)` wurde durch eine analytische `WorldBoundaryShape3D` ersetzt. `0` vertikale Sprünge in beiden Küchen, Gärten und auf der Straße (Forward+ und Chromebook OpenGL).
- [x] **Schritt 2 – Draft-Rerolls, Rüstungsstation & Waffen-Seltenheit**
  - [x] **Draft-Rerolls für die gesamte Partie** ([career.gd](Nachtschicht/career.gd), [game.gd](Nachtschicht/game.gd), [hud_screens.gd](Nachtschicht/hud_screens.gd), [hud.gd](Nachtschicht/hud.gd), [recovery.gd](Nachtschicht/recovery.gd), [tests/paket2b_finale.gd](tests/paket2b_finale.gd)): `2` Rerolls standardmäßig pro Lauf; zusätzliche permanente Rerolls über Karriere-Marken (`+1..+4` → bis `6` pro Partie, `[60, 150, 280, 450]` Marken, bleiben bei Prestige erhalten). Taste **`[R]`** oder Button `NEU WÜRFELN` im Draft, vermeidet Wiederholungen der aktuellen drei Karten.
  - [x] **Rüstungsstation (`Panzerung I–III`)** ([titan_armory.gd](Nachtschicht/titan_armory.gd), [powerups.gd](Nachtschicht/powerups.gd), [hud.gd](Nachtschicht/hud.gd), [tests/bunker_machines.gd](tests/bunker_machines.gd)): `100 / 200 / 300` Rüstung mit `35 / 45 / 55 %` Schadensabsorption, Platten nachfüllen (`1.000 P`, `[E]`/`[T]`), seltene `ARMOR_PLATE`-Drops und blaue Rüstungsleiste im HUD.
  - [x] **Waffen-Seltenheit aufwerten** ([augments.gd](Nachtschicht/augments.gd), [titan_armory.gd](Nachtschicht/titan_armory.gd), [tests/bunker_machines.gd](tests/bunker_machines.gd)): Im Run an der Waffen-Werkbank aufwertbar (`Gewöhnlich → Selten → Episch → Legendär → Meisterwerk` mit `+42 %` Schaden & `+15 %` Kopfschuss-Bonus).
- [x] **Schritt 3 – Mannequin-Easter-Egg & Fallout-Bunker TEST-06 TITAN**
  - [x] **[Schaufensterpuppen](Nachtschicht/titan_targets.gd) und Panzertür**. Sechs verschiedene Köpfe pro Partie abschießen, ohne Zeitlimit. Treffer lösen Gipsbruch und Funken aus. Erst mit sechs Treffern und Strom aus der Westgarage dreht sich das Handrad, danach schwenken beide Flügel nach innen. Im Koop prüft der Host Treffer und teilt den Fortschritt mit dem Team. [Spieltest](tests/titan_unlock.gd)
  - [x] **Begehbarer [Bunker V3.1](Nachtschicht/titan.gd)** in Solo und Koop. Auch im F4-Testmodus muss der Zugang freigeschaltet werden. Der Grundriss misst 86 × 34 m (2.924 m²) und liegt am Nordrand bei `X ∈ [-40..+46]`, `Z ∈ [-70..-36]`, `y = -4,5 m`. Die Rampe beginnt beim Betreten des Schutzraums links neben der bestehenden Bodenluke.
  - [x] **Sechs Zonen im Rundlauf** verbinden Ostschleuse, Prüflabor, Generatorhalle, Raketensilo, Quartiere mit Kantine und Waffenkammer. Beide 7 m breiten Zugänge von der Schleuse zur Waffenkammer bleiben frei. Zwischen Küche und Generatorhalle steht eine durchgehende Wand. [Laufwegtest](tests/bunker.gd)
  - [x] **Schutzraum und Ostschleuse** mit Strahlenwarnzeichen, Schott, Zugangsleuchte, Handläufen, Deckendüsen, Bodenabläufen, drei begehbaren Duschen und zwei Umkleidebänken. Der [Sprühbogen](Nachtschicht/titan_rinse.gd) reagiert auf die Spielfigur und sperrt den Weg während der Reinigung nicht.
  - [x] **[Prüflabor](Nachtschicht/titan_lab.gd)** mit beidseitig umgehbarer Overclock-Schmiede, animierten Messgeräten und Prüfkammer. Die Lichtbögen reagieren auf Hochspannung und Waffenaufwertung (umgesetzt in Schritt 4).
  - [x] **[Generatorhalle](Nachtschicht/titan_power.gd)** mit Motor und Turbine auf einem gemeinsamen Sockel, Schaltwand, animiertem Schwungrad/Schalthebel und Messinstrumenten. Drei einsetzbare Sicherungen schalten Hochspannung frei (umgesetzt in Schritt 4).
  - [x] **[Raketensilo](Nachtschicht/titan_silo.gd)** mit vertieftem Schacht, Geländer, Wartungsring und Startpult mit animiertem Radarschirm. Die Startsequenz folgt in Schritt 5.
  - [x] **[Quartiere und Kantine](Nachtschicht/titan_quarters.gd)** mit vier Betten, Leselampen, Spinden, Küchenzeile und acht Sitzplätzen. Der Rundweg führt außen um die Tischgruppe.
  - [x] **[Waffenkammer](Nachtschicht/titan_armory.gd)** mit Werkbank, Waffenständern, Vorratskisten und blauer Rüstungsstation. Beide Stationen sind funktionsfähig (Seltenheit & Panzerung I–III, umgesetzt in Schritt 2). Der [Laufwegtest](tests/bunker.gd) prüft beide Durchgänge und die Wege um die neuen Einbauten.
  - [x] **Gebietsnamen auf Nuketown und im Bunker** erscheinen im HUD und auf der Taktikkarte. An den Kauftüren bleiben Preis und Stromhinweis sichtbar.
  - [x] **[Variante C im gesamten Bunker](Grafikleitfaden.md#variante-c--materialien-der-mustersiedlung)** mit Schott, Bodenluke, Schutzraumautomat, Rampe und allen sechs Zonen. Der [Test](tests/bunker.gd) prüft Materialprofile und Schaltzustände.
  - [x] **Weiterer Ausbau** ([titan.gd](Nachtschicht/titan.gd), [arrivals.gd](Nachtschicht/arrivals.gd), [tests/paket2b_finale.gd](tests/paket2b_finale.gd)): `5` dynamische Bunker-Spawnluken (Prüflabor, Generatorhalle, Raketensilo NE/SW, Quartiere SE) aktiv bei geöffnetem Bunker inkl. Etagenerkennung (`y < -2,0`). *(Die beiden Notausgänge inkl. Wandschotts und Außenluken wurden auf Wunsch vollständig entfernt.)*
- [x] **Schritt 4 – 3 Sicherungen, Bunker-Generator, Overclock-Schmiede & Perk-Überladung** ([tests/bunker_machines.gd](tests/bunker_machines.gd), **Koop-Protokoll 15**)
  - **3 versteckte 1950er-Sicherungen** auf Nuketown (Westgarten-Tisch, Haus Sonne OG Hi-Fi, Feuerwache-Werkbank) einsammeln und im Extra-Generator des Bunkers einsetzen → **Hochspannung aktiv** (inkl. Reconnect-Snapshot-Sync in [recovery.gd](Nachtschicht/recovery.gd)).
  - **Getrennte Schmieden** ([rules.gd](Nachtschicht/rules.gd), [forge.gd](Nachtschicht/forge.gd), [titan_lab.gd](Nachtschicht/titan_lab.gd)): Normale Resonanzschmiede (Ostgarage) deckelt auf Nuketown bei Stufe `10` (`I–X`); die separate **Overclock-Schmiede im Bunker** übernimmt Stufe `11–20` (`XI–XX`) + **Dual-Element** (zweites Element mit `[T]` wählbar) mit deutlich größerem Preis- und Stat-Sprung (ab `14.000 P` steigend, `+35 %` Schaden, `+6 %` Feuerrate, `+15 %` Magazin/Reserve pro Overclock-Stufe).
  - **Perk-Überladung (`II` & `III`)** ([dispenser.gd](Nachtschicht/dispenser.gd), [coop.gd](Nachtschicht/coop.gd), [game.gd](Nachtschicht/game.gd)): Nach Generator-Start leuchten alle 7 Perk-Automaten deutlich heller auf und entsperren **Stufe-II- & Stufe-III-Upgrades** (`5.000 P` / `10.000 P`, u. a. 3. Waffenslot bei *Schnellzug III*, 2. Schockwellen-Ladung bei *Taktgeber III*, zusätzliche Selbstrettung bei *Selbstrettung III*, Funkenschlag II/III).
- [x] **Schritt 5 – Finales Atomraketen-Exfil & Nuke-Cutscene** ([titan_silo.gd](Nachtschicht/titan_silo.gd), [exfil.gd](Nachtschicht/exfil.gd), [nuke_cutscene.gd](Nachtschicht/nuke_cutscene.gd), [sound.gd](Nachtschicht/sound.gd), [tests/paket2b_finale.gd](tests/paket2b_finale.gd))
  - **Raketenstartpult in der Silo-Halle**: Nach aktivierter Hochspannung auslösbar (`75 s` Abwehrwelle inkl. Boss, Sirenen, rotem Silo-Alarm, Schachtglühen & Koop-Mehrheitsabstimmung). Scheitern ermöglicht einen erneuten Versuch in der nächsten Runde.
  - **[TITAN-06 im Spiel](output/TITAN/TITAN-06.mp4?raw=true)** – Vier Kameraeinstellungen zeigen die Siloklappen, den Raketenstart, den Steigflug und die Druckwelle über dem Wendeplatz. [Vorher und nachher](output/TITAN/Vorher-Nachher.mp4?raw=true) · [Frühere Galerie beider Grafikprofile](output/Paket2b-Finale/index.html)
  - **Spielton** – Die [28 Effekte](Nachtschicht/interaction_audio/) unterscheiden Käufe, Augmentkarten, Maschinen und Alarmsignale. [Hörvergleich](output/TITAN/Soundvergleich.mp3?raw=true) · [Audiotest](tests/interaction_audio.gd)
  - **Koop und Abschluss** – Die Mehrheit der kampffähigen Spieler entscheidet über die Exfil. Der Einsatz endet bei Erfolg mit dem TITAN-Abzeichen und +100 % Marken und Waffen-EP. [Test der Abstimmung und Bosswelle](tests/exfil_coop.gd) · [Wiederverbindung](tests/exfil_rejoin.gd)

### Paket 3 – Nuketown-Grafik, Beleuchtung & Asset-Pipeline (Forward+ & OpenGL)

#### Nächster Grafikschritt – Haus Mint als Qualitätsreferenz

Dieser Ablauf läuft parallel zu Geminis Gameplay-Arbeit. Maßgeblich sind der [Grafikleitfaden](Grafikleitfaden.md) und die [Vergleichsvorgaben für Haus Mint](Grafikleitfaden.md#5-erster-vergleich-an-haus-mint).

- [x] [Entwurf 3](referenzen/Nuketown-Nacht-Zielbild-03.png) als verbindliche Referenz für Codex und Gemini festgelegt. Er bestimmt Formensprache, Materialtiefe, Nachthimmel und Beleuchtung. Das [Godot-Original](output/Nuketown-High/14-Nacht.png) dient dem Vergleich.
- [x] **Fassadenvergleich** – [Drei Ansichten nebeneinander](output/Haus-Mint/index.html) mit [A · 18 cm](output/Haus-Mint/Mint-A-18cm.png), [B · 23 cm](output/Haus-Mint/Mint-B-23cm.png) und [C · 28 cm](output/Haus-Mint/Mint-C-28cm.png). Kamera `02-Fassade`, Mittag, Hoch, 960 × 540, Seed 9214. Nur die sichtbare Bretthöhe an Haus Mint variiert. [Aufnahmen wiederholen](tools/Nuketown-Grafik.md#haus-mint).
- [x] **Variante B** – Haus Mint und Haus Sonne verwenden auf beiden Grafikprofilen 23 cm sichtbare Bretthöhe. Garagen und Schuppen behalten ihre bisherigen Materialien.
- [x] **Fenster und Gebäudehülle** – [Fensterrahmen, Eckleisten, Giebel und Dachanschlüsse](Nachtschicht/house_exterior.gd) angepasst. Das Erdgeschossfenster endet neben der Waffentafel. [Sieben Ansichten auf Hoch und Niedrig](output/Haus-Mint/Umbau/index.html) mit der ursprünglichen Variante B vergleichen. Der [Geometrietest](tests/house_exterior.gd) prüft die acht Wandseiten einschließlich Öffnungen, die Eingänge und Dachmaße beider Häuser. Alle 245 Kollisionsformen des statischen Hauptkörpers blieben beim Umbau unverändert. Im [Routentest](tests/phase2_routes.gd) erreichten auf jeder der drei Karten alle sechs Gegner ihr Ziel.
- [x] **Häuser 61 und 62** – [Sockel, Türen und Veranden](output/Haeuser/index.html) mit offenen Flügeln, Türrahmen, Schwelle, Wandleuchten, Hausnummern und abgestimmten Vordächern. Haus Sonne übernimmt auch die Fenster, Eckleisten, Dachkanten und Materialübergänge von Haus Mint.
- [x] **Tageslicht auf Niedrig** – [Direktes Sonnenlicht korrigiert](tools/Nuketown-Grafik.md#licht-auf-dem-chromebook). Die Korrektur gilt für Nuketown auf dem Chromebook und klingt bis zur Nacht aus.
- [ ] Flackern bei Kamerafahrt sowie Sprünge, Treppen und Kaufpunkte im laufenden Spiel kontrollieren. *(Überstrahlung am [Seitenbeet von Haus Sonne](output/Pflanzen-C/index.html) auf Niedrig über Kalkstein-Einfassung und matte Blender-Blüten von 5,82 % auf 2,31 % fast weiße Pixel gesenkt.)*
- [x] **Blumen und Wohnzimmer in beiden Häusern** – Beete, Fensterkästen, Bücher, Regalfächer, Raumteiler, Röhrenfernseher, Sofas und Beistelltische mit Lampe, Telefon und Tasse überarbeitet. [Neun Perspektiven pro Haus auf Hoch und Niedrig](output/Einrichtung/index.html) mit festem Mittagslicht.
- [x] **Geometrietest für die Einrichtung** – [Auflagepunkte und Abstände](tests/house_props.gd) für die Bücher und Sofapolster sowie Bodenkontakt der Sofa- und Fernsehfüße prüfen. Pflanzen gegen Fassade und Fensterbank prüfen. [Befehle und Umfang](tools/Nuketown-Grafik.md#blumen-und-wohnzimmer).
- [x] **Küche und Obergeschoss beider Häuser** – [Vergleich der 36 Aufnahmen](output/Kueche-OG/index.html) mit offenen Schrankfächern, Herd, Mixer, Sideboard, Musikanlagen und Galerie. [Geometrietest](tests/house_kitchen.gd) für ausgewählte Auflagepunkte, Abstände und Blender-Flächen. [Modellbau und Messwerte](tools/Nuketown-Grafik.md#küche-und-obergeschoss).
- [ ] Die dunkle Musikecke von Haus Mint auf Hoch bei wechselndem Licht im Spiel beurteilen. Den Test auf zusätzliche lose Gegenstände ausweiten. Kontaktschatten und Flimmern feiner Details beim Vorbeigehen im Spiel prüfen.
- [x] Nach Abnahme beider Häuser die bestätigten Regeln auf Garagen und Feuerwache übertragen ([building_exterior.gd](Nachtschicht/building_exterior.gd), [building_objects.gd](Nachtschicht/building_objects.gd)). 23-cm-Fassadenbretter, Eckleisten, Betonsockel, umlaufende Traufen/Gesimse, Fallrohre, Oberlichter sowie in Blender 4.5 modellierte Außenleuchten, Alarmglocke und Drehlicht ohne Änderung an Kollisionen, Sprungwegen oder Navigation. [Vorher/Nachher-Vergleich](output/Fassaden-C/index.html).

#### Variante C – materialspezifische Oberflächen

Die [Vorgaben pro Objekt](Grafikleitfaden.md#variante-c--materialien-der-mustersiedlung) gelten in beiden Profilen. Für jeden Abschnitt zuerst den bisherigen Stand sichern, dann bei gleicher Perspektive, Tageszeit und Auflösung vergleichen. Änderungen an Material und Beleuchtung getrennt bewerten.

- [x] [Materialbibliothek](Nachtschicht/material_library.gd) und [Shader](Nachtschicht/material_c.gdshader) für beide Profile anlegen.
- [x] Beide Küchen als ersten Bereich umstellen. [Küchenvergleich](output/Kueche-C/index.html) mit fünf Perspektiven je Haus auf Hoch und Niedrig.
- [x] [Geometrievariante C](output/Kuechen-ABC/index.html) für beide Küchen auf Hoch und Niedrig als Standard aktivieren. 27.144 Dreiecke pro Küchenmodell.
- [x] [Wohnzimmer und Obergeschosse](output/Interieur-C/index.html) in Mint und Sonne an Variante C angleichen. Gleiche Materialbibliothek, abgerundete Griffe, feinere Polster und Hi-Fi-Details auf Hoch und Niedrig.
- [x] [Stoffe und Innenputz beider Häuser sowie die Beleuchtung im Obergeschoss von Mint](output/Wohnlicht/index.html) verfeinern und aus acht Kamerapositionen pro Haus auf Hoch und Niedrig vergleichen.
- [x] [Fassaden und Gebäudeteile](output/Fassaden-C/index.html) einschließlich Fugen, Kanten, ruhigerer PBR-Variation (Fassade, Ziegel, Dach, Putz, Eiche, Stahl), rauschfreiem Glas (`PANE`), geglätteten `CREAM`-Decken/Geländern, korrigierter Treppen-Holzrichtung sowie Garagen, Schuppen und Feuerwache auf Variante C umgestellt und in [building_exterior.gd](tests/building_exterior.gd) auf beiden Profilen geprüft.
- [x] [Pflanzen und Gärten](output/Pflanzen-C/index.html) sowie [Außenpflanzen (Bäume, Kakteen, Büsche & Hecken)](output/Flora-C/index.html) auf Variante C & Blender-4.5-Modelle umgestellt: organische Blütenkelche, Büschelblüten, Knospen, geschwungene Blätter und Keramiktöpfe ([plant_objects.gd](Nachtschicht/plant_objects.gd), [house_plants.gd](Nachtschicht/house_plants.gd)), vollständig in Blender 4.5 modellierte Vorortbäume, 14-rippige Saguaros, Kugelkakteen mit Stachelkämmen, mehrgablige Joshua-Bäume mit trockenem Blattkragen, fleischige 4-stufige Agaven, knorrige Kreosotbüsche sowie asymmetrische Buchsbaum-Hecken und Beetsaum-Steine ([build_flora_objects.py](tools/build_flora_objects.py), [flora_objects.gd](Nachtschicht/flora_objects.gd), [flora_mesh.gd](Nachtschicht/flora_mesh.gd)), Blattadern & matte Rinde/Erde in [material_c.gdshader](Nachtschicht/material_c.gdshader), geprüft in [plant_materials.gd](tests/plant_materials.gd) und [house_props.gd](tests/house_props.gd) auf beiden Profilen.
- [x] [Fahrzeuge und Straßenobjekte](output/Strasse-C/index.html) auf Variante C umgestellt: in Blender 4.5 modellierte kantige 1950er-Rechteck-Straßenlaternen (12×), 3-Schirm-Porzellan-Isolatoren und runde Ortsschild-Glühbirnen ([street_objects.gd](Nachtschicht/street_objects.gd), `844` Dreiecke), Briefkästen, Ortsschild samt Sputnik, Transformatoren, verzinkte Mülltonnen, Schlauchrollen, Betonbordsteine, Gullys, Kanaldeckel, ruhigere Holzzäune sowie alle Fahrzeuge (`test_vehicles.gd`, Feuerwehrauto, Nachbar-Einfahrten; kantige 1950er-Blechfasen ohne Weichzeichnung und ohne Geometrie-Neubau bis zum späteren `.glb`-Austausch) mit klaren Glas-/Chrom-Reflexen und Nachtabsenkung, geprüft in [street_materials.gd](tests/street_materials.gd) auf beiden Profilen.
- [x] [Gelände, Wüstenfelsen und Ferne](output/Gelaende-C/index.html) auf Variante C umgestellt: beruhigte Fahrbahnmarkierungen (`75 %`), Gehwege & distanzgefilterte Betonfugen (`65 %`), Mojave-Sand (`50 %`) und matter Asphalt (`45 %`, `roughness ≥ 0,56`) in [suburb.gdshader](Nachtschicht/suburb.gdshader), drei geschichtete Blender-4.5-Mojave-Sandsteinfelsen (`2.320` Dreiecke, 56 Instanzen auf `C.ROCK` / `exterior_material()`, [terrain_objects.gd](Nachtschicht/terrain_objects.gd), [terrain_mesh.gd](Nachtschicht/terrain_mesh.gd)), 3-stufige Bergkette (`80 %`, [mesa.gdshader](Nachtschicht/mesa.gdshader)) sowie ruhiger Himmel & Wolkenbänke (`100 %` / `75 %`, [fallout.gdshader](Nachtschicht/fallout.gdshader)) mit Entwurf-3-Nachtabgleich und OpenGL-sRGB-Parität, geprüft in [terrain_materials.gd](tests/terrain_materials.gd) auf beiden Profilen.
- [x] **Feinschliff Schritt 4 (Gehwege, Markierungen & Wüstenfelsen)** – In [suburb.gdshader](Nachtschicht/suburb.gdshader) wieder mehr fühlbare, leicht unebene Beton-/Körnungstextur, Besenstrich-Relief (`walk_bump`) und leicht variierende Rauheit (`0,78–0,94`) für die Gehwege zugelassen sowie die gelben/weißen Fahrbahnmarkierungen (`mark_wear`, `asphalt_pores`, `asphalt_tint`) abgenutzter und durchscheinender abgestimmt, sodass die echte Asphaltstruktur samt Poren und Reifenspuren wieder durchscheint (inkl. Service-Straße). In [build_terrain_objects.py](tools/build_terrain_objects.py) alle drei Mojave-Sandsteinausbisse (`terrain_objects.gd`, `1.160` Tris gesamt, geschlossen & mannigfaltig) durch exakt mit `bisect_plane` gespaltene, mehrstufig geschichtete Blöcke mit harten Bruchkanten (`8°`-Knickwinkel), flachen Spaltflächen, Geröllkeilen und feiner Sandstein-Mikrokörnung ([material_c.gdshader](Nachtschicht/material_c.gdshader) `id == 30`) ersetzt. Geprüft mit [terrain_materials.gd](tests/terrain_materials.gd) (`rock_tris=1160 rocks=56 nodes=3 errors=0`) und [asset_world.gd](tests/asset_world.gd) (`exhibits=91 errors=0`) auf Hauptrechner und Chromebook sowie optisch auf Hoch und Niedrig abgenommen ([Galerie](output/Gelaende-C/index.html)).
- [x] **Asset-Testwelt / Inspektions-Galerie** ([asset_world.gd](Nachtschicht/asset_world.gd), [Galerie Hoch & Niedrig](output/Asset-Welt/index.html)) – Startbar direkt im Hauptmenü über **INSPEKTION → Asset-Welt** oder per `--asset-world` (`./Chromebook/start.py -- --asset-world` bzw. `godot --path Nachtschicht -- --asset-world`). Präsentiert alle `91` realen Nuketown-Exponate in acht beschrifteten Zonen (Vegetation, Wüstenfelsen & PBR-Muster, Straßenobjekte & Architektur, Fahrzeuge, Garten- & Feuerwache-Props, Innenräume/Möbel, Spielobjekte/Stationen sowie Mannequins & alle 12 Zombie-Archetypen) mit Live-Dreiecks-/Maß-Plaketten, `1-m`-Raster (`G`), Geh-/Freiflugmodus (`F`), Zoom, Tageszeitwechsel (`T` inkl. Entwurf-3-Nacht) und Zonen-Teleport (`1`–`8` / `Tab`), geprüft in [asset_world.gd](tests/asset_world.gd) auf beiden Profilen.
- [ ] Gameplay-Objekte und Figuren separat prüfen. Waffentarnungen erhalten.
- [ ] Auf dem Hauptrechner Kontaktschatten, Reflexionen, Fasen und gebackene Beleuchtung prüfen.

#### Stufe 1 – PBR-Materialien, Licht und Atmosphäre

**Technischer Stand** – Zehn [CC0-Materialsets](tools/town_assets.json) sind in [town_surface.gdshader](Nachtschicht/town_surface.gdshader) und [suburb.gdshader](Nachtschicht/suburb.gdshader) eingebunden. Forward+ High nutzt SSIL, SSR und drei Reflexionssonden. Aktuell blendet „Dynamisch“ bei Wellenwechseln sechs Sekunden lang zum nächsten Lichtstand über. Bis zum folgenden Wechsel bleibt das Licht stehen. Grillrauch, Staub und Straßenlicht sind profilabhängig. [Testanleitung und Aufnahmen](tools/Nuketown-Grafik.md).

- [ ] Auf echter Hardware die 1K- und 512-Pixel-Varianten vergleichen. Texturmaßstab, Flimmern in Bewegung und Übergänge zwischen Asphalt, Beton, Gras und Sand prüfen.
- [ ] Nachtlicht mit dem Entwurf vergleichen. Durchgänge, Gegner und Fahrzeugunterseiten müssen lesbar bleiben. Helle Leisten, Fenster und Lampen auf Überstrahlung prüfen.
##### Spieluhr für Nuketown

**Geplant für den nächsten Arbeitstag.** Die Umsetzung und sämtliche Tests sind offen. Der Fassadenvergleich an Haus Mint bleibt der erste gestalterische Arbeitsschritt und verwendet festes Tageslicht.

| Aktive Spielzeit | Ortszeit im Spiel | Lichtstimmung |
|---|---|---|
| 0 min | 09:00 | Klarer Morgen |
| 5 min | 12:00 | Mittagssonne |
| 10 min | 15:00 | Warmer, staubiger Nachmittag |
| 15 min | 17:30 | Goldene Stunde mit langen Schatten |
| 20 min | 19:00 | Sonnenuntergang |
| 23 min | 20:30 | Blaue Stunde |
| 26 min | 22:00 | Nacht gemäß Entwurf 3 |
| 35 min | 04:30 | Morgendämmerung |
| 40 min | 09:00 | Nahtloser Beginn des nächsten Zyklus |

**Umsetzung**

- [ ] In [town_daylight.gd](Nachtschicht/town_daylight.gd) die Lichtposition aus der verstrichenen aktiven Spielzeit berechnen. Zwischen allen Zeitpunkten kontinuierlich interpolieren, auch über Mitternacht und die Zyklusgrenze. Wellenwechsel verändern die Uhr nicht. Das kurze Horizontleuchten bei Bosswellen bleibt ein separater Effekt.
- [ ] In [game.gd](Nachtschicht/game.gd) die Uhr für „Dynamisch“ nur auf Nuketown fortschreiben. Jede neue Partie beginnt um 09:00 Uhr. Solo-Pause und gemeinsame Augmentauswahl halten die Zeit an. Ein lokales Koop-Menü hält die laufende Partie nicht an. Standard, Tag, Abend und Nacht erhalten ihr bisheriges Verhalten.
- [ ] Sonnen- und Mondrichtung, Schatten, Himmelsfarben, Wolken, Sterne, Bergpanorama, Nebel, Staub und Belichtung fließend abstimmen. Hausbeleuchtung, Straßenlaternen, Grills und Schild gestaffelt ein- und ausblenden. Die Kosten der Reflexionssonden auf High begrenzen und das reduzierte Chromebook-Profil erhalten.
- [ ] Der Host führt die Uhr. In [coop.gd](Nachtschicht/coop.gd) Zeitstände periodisch übertragen und kleine Abweichungen beim Gast sanft ausgleichen. In [recovery.gd](Nachtschicht/recovery.gd) den aktuellen Stand beim Wiedereinstieg direkt übernehmen. Mit der Änderung des Nachrichtenformats das Protokoll von 12 auf 13 anheben und README sowie Versionstests aktualisieren. Bis dahin bleibt Version 12 gültig.

**Prüfung nach der Umsetzung**

- [ ] Zeitpunkte, lange Einzelwelle, schnelle Wellenwechsel, Pause, Augmentauswahl, Neustart, Bossleuchten und zwei vollständige Zyklen beschleunigt ohne Fenster prüfen. Den Verlauf bei 30, 60 und 120 Hz vergleichen.
- [ ] Host und Gast über einen Wellenwechsel und die Zyklusgrenze vergleichen. Wiedereinstieg bei Sonnenuntergang und nachts prüfen. Lokale Simulation und Test auf zwei Geräten getrennt dokumentieren.
- [ ] Vergleichskameras auf feste Zeitpunkte umstellen. Sonnenuntergang und Morgendämmerung zusätzlich in Bewegung auf Helligkeitssprünge, Schattenflimmern und Gegnerlesbarkeit prüfen. Auf Chromebook und Hauptrechner die Leistung im Kampf messen.

#### Stufe 2 – Gezielter `.glb`-Austausch (Hero-Assets, Props, Häuser-Details & Vegetation)
- [ ] **Generelles Blender-Detail-Redo für Gegenstände & Props** – Alle wichtigen Nuketown-Gegenstände (Straßenobjekte, Garten- & Feuerwache-Props, Innenraum-Möbel, Küchengeräte, Hi-Fi/TV, Automaten & Spielobjekte) systematisch anhand der Asset-Testwelt durchgehen und schrittweise durch einheitlich detailreichere, stilistisch passende (kantige 1950er-)Blender-Modelle ersetzen, ohne bestehende Kollider, Sprung- oder Kaufpunkte zu verändern.
- [ ] **Komplettes Vegetations-Redo in Blender *(nachrangige Kleinigkeit / Detail-Ausbau)*** – Die gesamte Vegetation auf Nuketown (Vorortbäume, Hecken, Büsche, Saguaros, Kugelkakteen, Joshua-Bäume, Agaven und Gartenpflanzen) komplett neu und deutlich detaillierter in Blender ausarbeiten (feine Äste/Blattkarten bzw. gebackene Foliage-Cards mit leichtem Wind-Shader, glaubwürdige Kakteenrippen/-stacheln und dichte Sträucher) und über den bestehenden unsichtbaren Kollidern einbinden.
- [ ] **Häuser-Nahbereich & Innenräume (*Haus Mint*, *Haus Sonne*, Feuerwache)** – Grundriss, Treppen, Fenster-Sprünge und Navmesh unverändert lassen; Nahbereich durch modulare Blender-`.glb`-Bauteile aufwerten (abgeschrägte Fensterrahmen, Türen, Veranda-Säulen, Dachrinnen, Küchenzeile, 50er-TV mit Testbild-Schimmer, Wanduhren, Vorhänge, Möbel) sowie dezente 1950er-Schablonen (`POWER →`, `FORGE →`, `SHELTER →`) zur schnellen Orientierung.
- [ ] **Nuketown-Fahrzeuge als `.glb`-Hüllen** – Schulbus, Umzugswagen, Feuerwehrauto und 1–2 1950er-Autos als echte `.glb`-Modelle (~5k–12k Tris) exakt über die bestehenden Kletter- und Box-Kollider in [test_vehicles.gd](Nachtschicht/test_vehicles.gd) setzen, sodass alle Sprung- und Wegtests erhalten bleiben.
#### Waffen und Charaktere · Stand der Modellierung

1. [x] **Ego-Arme und Hände in Blender.** Zwei gewichtete Handschuhe mit einzelnen Fingergliedern, opponierbarem Daumen, Handgelenk und Unterarmdrehung entwickeln. Beugegrenzen, Armreichweite und Ellenbogenführung in Godot prüfen. Für die eigenen Hände sind 45–55 Knochen zusammen der Richtwert.
   - [Blender-Datei](output/M4A1-Rig/M4A1-Arme.blend) mit 23 Knochen pro Seite und zwölf Posen einschließlich der Öffnungspose für den Daumen. [Skelett](tools/m4_armature.py) und [Geometrie](tools/build_m4_arms.py) in Blender 4.5.18 erzeugt. [Godot-Import](tools/import_m4_arms.gd) übernimmt Gewichte und Posen in zwei Mesh-Ressourcen. Beide Arme zusammen haben 4.888 Tris auf Niedrig und 11.640 auf Hoch.
2. [ ] **M4A1 als Referenz.** Griffposen für Handschutz, Vertikalgriff, Magazin, Ladehebel und Abzug an den vorhandenen Kontaktpunkten ausrichten. Blender-Posen mit dynamischer Armführung in Godot kombinieren. Leere und teilgefüllte Magazine, Abbruch, Fortsetzung, Aufsätze, Tarnungen, Schuss, Sprint und Waffenwechsel prüfen. Munitionsereignisse und Spielzeiten beibehalten.
   - Der [M4A1-Prototyp](Nachtschicht/m4_hand.gd) ist für die Ego-Perspektive aktiv. Die Hand folgt dem jeweiligen Griffpunkt. Der Unterarm richtet sich mit begrenzter Handgelenkbeugung zum virtuellen Ellenbogen aus. Die [Tests](tests/m4_hands.gd) prüfen beide Detailstufen, Fingerpositionen am Magazin, den Abzug und die Rückkehr zur Griffpose. Die vollständige Schulter- und Ellenbogen-IK sowie die Sichtprüfung aller Aufsätze bleiben offen.
3. [ ] **Gemeinsame Sichtprüfung.** Synchronisierte Vorher-Nachher-Zeitlupe und Einzelbilder aus derselben Perspektive. Auf Fingerkontakt, Daumenstellung, verdrehte Handgelenke, schwebende Magazine und sichtbare Durchdringungen achten. Kosten auf Hoch und Niedrig messen.
   - [Zeitlupenvergleich](output/M4A1-Rig/index.html) mit Ego- und Seitenansicht, leerem Standardmagazin, 25 Bildern pro Sekunde und identischer Kameraführung pro Vergleich. Die Aufnahmen zeigen die hohe Geometriedetailstufe im Compatibility-Renderer.
   - [Daumenvergleich](output/M4A1-Daumen/index.html) mit dem ersten Blender-Rig als Ausgangspunkt. Die linke Hand öffnet den Daumen vor der Magazinkante. Beim Zurückgreifen löst er sich je nach Leer- oder Teilnachladung unterschiedlich. Der rechte Daumen liegt gekrümmt am Griff. Der Test prüft die Daumenglieder gegen einen vereinfachten Bereich im sichtbaren Magazin.
4. [x] **Griffposen nach Waffenfamilie übertragen.** Alle 31 weiteren Waffen und fünf Akimbo-Varianten verwenden die gewichteten Ego-Hände. Fünf neue Blender-Posen ergänzen den beidhändigen Pistolengriff, den Griff am Schlitten, die einzelne Patrone sowie breite und schmale Magazine. Die zusätzlichen Posen ändern die Dreieckszahl des M4A1-Rigs nicht.
   - [Nachladen](Nachtschicht/reload_rig.gd) und [Pistolen](Nachtschicht/pistol_motion.gd) berücksichtigen unter anderem Revolvertrommel, Kipplauf, Ladeclip, Röhrenmagazin, P90, Bizon und die Deckel von M249 und PKM. Mitspieler und Waffenansicht im Editor bleiben separat.
   - Der [Bewegungstest](tests/weapon_hands.gd) prüft 32 Waffen und fünf Akimbo-Varianten in je vier Konfigurationen mit leerer und teilgeladener Waffe. Er kontrolliert Beugung, Bewegungssprünge, Rückkehr zur Griffpose und Geometriebudget auf beiden Detailstufen. 296 Abläufe und 47.656 Posen bestanden.
   - [Vorher-Nachher-Galerie](output/Waffengriffe/index.html) mit 108 Bildpaaren aus [Godot](tests/grip_views.gd), hohe Geometriedetails im Compatibility-Renderer. [Galerie erzeugen](tools/grip_gallery.py). Eine Sichtprüfung auf Durchdringungen mit allen Aufsätzen und eine Messung im laufenden Spiel stehen aus.
5. [x] Mitspieler mit [Ganzkörperskelett](output/Koop-Rig/Team.blend), gewichteten Ärmeln, Lauf-, Sprint-, Ziel- und Trefferanimationen sowie den vorhandenen Outfitvarianten ausstatten. Weitere Kleidungsdetails stehen in Phase 2.
6. [ ] Gemeinsames Zombie-Basisskelett mit Körper- und Kleidungsvarianten, Laufen, Sprint, Schlag, Treffer und Tod. Bei Entfernung Fingeranimation und Geometrie reduzieren.
7. [x] **Weitere Waffenmodelle überarbeitet (32 / 32 komplett).** Alle 31 weiteren Waffen (ergänzend zu Codex’ M4A1) besitzen geschlossene, angefaste Blender-4.5-Außenbaugruppen mit Weighted Normals, lokal pro starrer Baugruppe gebackener Vertex-AO und sauberem Finish-Shader (`UV.y += 4.0`, Stahl/Polymer/Messing/Holz/Chrom). [Vorher-Nachher-Galerie](output/Waffen/index.html) und 6 Blender-Dateien unter `output/Waffen/{Pistolen,Sturmgewehre,SMGs,Schrotflinten,Scharfschuetzen,SchwereWaffen}.blend`. Komprimierte Modelldaten (`weapon_shells_*.gd`, ~1,15 MB gesamt) über [weapon_shell.gd](Nachtschicht/weapon_shell.gd) eingebunden; alle Aufsatzpunkte, beweglichen Teile, Tarnungen, PaP-Skins und Codex-Dateien (`m4_shell*`, `m4_hand.gd`, `m4_arms_*.res`, `reload_rig.gd`, `pistol_motion.gd`, `Chromebook/start.py`) bleiben erhalten. Geprüft mit [m4_compat.gd](tests/m4_compat.gd), [weapons_compat.gd](tests/weapons_compat.gd) (2.000 Checks Main & Chromebook, max. 24.266 Tris), [weapon_hands.gd](tests/weapon_hands.gd) (296 Abläufe / 47.656 Posen), [reload_motion.gd](tests/reload_motion.gd) (138 Fälle), [profiles_camos.gd](tests/profiles_camos.gd) und [weapon_surfaces.py](tests/weapon_surfaces.py) (`160 samples, 0 flagged` statisch; `192 samples, 0 flagged` mit `--motion`).

| Modell | Niedrig · Tris | Hoch · Tris |
| --- | ---: | ---: |
| Beide Ego-Arme mit Händen | 5.000 | 12.000 |
| Mitspieler | 5.000 | 12.000 |
| Zombie im Nahbereich | 3.000 | 6.000 |
| Entfernter Zombie | 1.000 | 2.000 |

Die Werte sind Zielbudgets. Grobe Aufwandsschätzung in Personentagen für Modell, Gewichtung und Integration je 1–2, für die M4A1 1–3, weitere Waffen 5–10, Mitspieler 2–4 und Zombies 3–6. Insgesamt etwa 14–29 Personentage. Die Übertragung auf alle Waffen ist erfolgt. Für die weitere Arbeit gilt die folgende Reihenfolge.

#### Phase 1 · Waffen, Griffkontakte und Detailstufen

- [x] Beide Akimbo-Hände verwenden die gewählte Detailstufe. Der Grafikwechsel im Pausenmenü baut die gehaltenen Modelle neu auf und erhält die laufende Nachladung. Der [Spieltest](tests/selftest.gd) prüft beide Seiten und den Wechsel während des Nachladens.
- [x] Der Colt Python nutzt für Trommel und Schnelllader dieselbe Patronenzahl und denselben Teilkreis. Die Geometrie für sechs und acht Patronen wird getrennt zwischengespeichert.
- [x] Alle 32 Standardwaffen besitzen eine reduzierte Geometrie für Niedrig und Mitspieler. Der Waffen-Editor übernimmt die eigene Detailstufe. Die Geometrie auf Hoch bleibt erhalten. Der [Modelltest](tests/weapon_detail.gd) prüft 64 Konfigurationen, den Wechsel der Detailstufe, die Anzahl der Bauteile, die Außenmaße und die vorhandenen Magazin-Griffpunkte.
- [x] Am Holografievisier bleiben die Rundungen des Bedienfelds erhalten. Die großen Trommelmagazine behalten ihre Rundung unter den Rippen. Die [Oberflächenprüfung](tests/weapon_surfaces.py) hat auf beiden Stufen jeweils 160 statische und 192 bewegte Stichproben ohne auffällige deckungsgleiche Flächen abgeschlossen. Sie prüft die Waffe ohne Handschuhe. Für Daumen und Finger ergänzen sich der [M4A1-Test](tests/m4_hands.gd), der [Bewegungstest](tests/weapon_hands.gd) und die Sichtprüfung.
- [x] Die [Vergleichsgalerie](output/Waffen-Phase1/index.html) enthält 344 Aufnahmen. Jede der vier Serien umfasst 32 Standardwaffen, sechs Ego-Ansichten und 48 Einzelbilder aus 16 Griff- und Nachladesituationen. Dazu gehören Akimbo, die Acht-Schuss-Trommel, Röhrenmagazine, Kipplauf, Ladeclip, oben und unten liegende Magazine, Gurte und Trommelmagazine. [Vorschau](output/Waffen-Phase1/Vergleich.jpg) · [Geometriedaten](output/Waffen-Phase1/Messwerte.csv) · [Renderzeiten](output/Waffen-Phase1/Renderzeiten.csv).
- [ ] Die Sichtprüfung jedes Griffs mit allen kombinierbaren Aufsätzen und der Leistungstest auf echter GPU bleiben für die Endabnahme offen.

| Messgröße | Volle Geometrie | Reduzierte Geometrie |
| --- | ---: | ---: |
| Standardwaffen ohne Hände, Summe über 32 Modelle | 391.148 Tris | 302.560 Tris |
| Sichtbare Vertex- und Indexdaten dieser Modelle, unkomprimiert | 24,48 MiB | 17,65 MiB |
| Akimbo, beide Arme zusammen | 10.904 Tris | 4.536 Tris |
| OpenGL, Median im Modellvergleich | 173,23 ms | 165,71 ms |
| Vulkan, Median im Modellvergleich | 32,79 ms | 32,63 ms |

Die Summen beschreiben den gesamten Modellkatalog. Im [Zeitvergleich](tests/weapon_benchmark.gd) wechseln sich beide Geometriestufen unter demselben Renderer ab. Gemessen wurden sechs Standardwaffen bei 640 × 360 Pixeln mit Mesa llvmpipe auf dem Chromebook. Nach zwei Aufwärmdurchläufen pro Stufe folgen sechs Messungen je Waffe einschließlich Bildrücklesung. Die Tabelle zeigt den Median der sechs Waffenmediane. Die Werte schwanken je nach Systemlast und erlauben keine FPS-Prognose für eine laufende Partie.

#### Phase 2 · Charaktere und Animationen

- [x] [Blender-Armatur](output/Koop-Rig/Team.blend) mit 22 Knochen, zwei gewichteten Anzügen und [reproduzierbarem Export](output/Koop-Rig/README.md) in der Codex Cloud erstellt. [Godot](Nachtschicht/partner_rig.gd) führt Schlüsselbeine, Ellenbogen und Handgelenke zu den beweglichen Griffpunkten. Die Stellung der Waffe berücksichtigt die Reichweite beider Arme.
- [x] Anzug, Helm, Weste, Handschuhe und Teamfarben in Koop, Lobby und Outfitvorschau integriert. Ärmel und Hosen verformen sich über mehrere Knochen. Die Handschuhe übernehmen die Fingerposen des Ego-Rigs.
- [x] Laufen, Sprint, Richtungswechsel, Rutschen, Zielen, Nachladen, Rückstoß, Trefferreaktion und Niederknien verbinden. Der [lokale Koop-Test](tests/coop.gd) mit zwei Instanzen prüfte Nachladen, Abbruch durch Messerstich, Waffenwechsel und beide Akimbo-Schüsse.
- [x] [Bewegungstest](tests/partner_motion.gd) auf Hoch und Niedrig im Haupt- und Chromebook-Projekt bestanden. Pro Projekt 5.488 Posen mit 32 Waffen und fünf Akimbo-Varianten. Größter Versatz zwischen Handschuhursprung und Handgelenk unter 0,006 mm. Zusätzlich Bodenabstand an verformten Mesh-Punkten sowie Schaftpositionen dreier Langwaffen in vier Zielwinkeln geprüft.
- [x] [Zeitlupe](output/Koop-Rig/index.html) und [MP4](output/Koop-Rig/Vergleich.mp4) mit 206 Bildpaaren der M4A1 auf Hoch. Kameraführung und Eingabedaten stimmen pro Szene überein.
- [x] Sprint mit abgesenkter Waffe, gebeugten Ellenbogen, stärkerem Vorlauf des Oberkörpers und gegenläufiger Schulterbewegung. Der Wechsel zum Zielen oder Nachladen blendet die Sprintpose aus.
- [x] Auf den Innen- und Außentreppen von Mint und Sonne orientieren sich die Füße an den sichtbaren Stufen. Die Rampen für Bewegung, Kollision und Navigation bleiben unverändert. Der [Treppentest](tests/operator_steps.gd) erfasst 1.200 Posen auf- und abwärts und 120 Drehstellungen. Beim geraden Lauf mit 2 m/s lag der Versatz zwischen zwei aufeinanderfolgenden Bodenkontakten desselben Fußes unter 0,01 mm.
- [x] Geländerkollisionen der Außentreppen enden senkrecht an den Pfosten. Beim Gehen an der Wand oder am Geländer bleibt die Bewegung entlang der Treppe erhalten. Der [Kollisionstest](tests/stair_edges.gd) prüft 160 Laufwege bis auf die Absätze der vier Treppen in Mint und Sonne sowie das Lösen aus direktem Wandkontakt.
- [x] [Stahlhelm, Sturm und Bergung auf Hoch und Niedrig](output/Helme/Vergleich.jpg) ergänzen Einsatz, Aufklärer und Visier. Die Stirnlampe ist ein optisches Detail ohne zusätzliche Lichtquelle. Alle sechs Modelle nutzen die vorhandene Muster- und Farbauswahl. Der [Menütest](tests/operator_menu.gd) prüft 42 Bedienflächen bei 1280 × 720.
- [x] Im [Outfit-Menü](output/Operator/Outfit.png) sind Helm, Jacke, Hose und Weste einzeln anpassbar. Je Teil sechs Muster und 16 Farben. Die Auswahl pro Muster bleibt im Profil. Späher und Pionier ergänzen die drei bisherigen Anzüge. Ärmel im Ego-Modus übernehmen das Jackenmuster. Stoffkoordinaten folgen dem verformten Mesh. Ripstop-Gewebe und Doppelnähte blenden auf Distanz aus.
- [x] Alte Profile, Übernehmen, Abbrechen und Farbspeicher im [Outfittest](tests/operator_style.gd) geprüft. Das LAN-Protokoll verwendet seit dem Bunker-Easter-Egg Version 14. Für die gemeinsame Sitzung benötigen alle Teilnehmer die neue Version. Der lokale Zweispielertest auf Nuketown übertrug den Helm Bergung und eine individuell gestaltete Jacke.
- [x] [Zeitlupe und Musterübersicht](output/Operator/index.html) mit 140 Bildpaaren auf Hoch aus [Godot](tests/operator_views.gd). Je 20 Bilder pro Spielsekunde, identische Kamera und Eingaben, Ausgabe mit halber Geschwindigkeit. Die Treppe im Aufnahmestudio hat die Abmessungen der Gebäudetreppen. Erstellung mit `python3 tools/partner_video.py --operator` aus `tmp/walk-before` und `tmp/walk-after`.
- [ ] Weitere Körperformen, Kontakte mit Ausrüstung bei extremen Winkeln und Aufsätzen, schräge Treppensprints und abrupte Richtungswechsel bei Netzverzögerung im Spiel prüfen. Andere Karten und unregelmäßige Hänge benötigen eigene Bodendaten.

| Sichtbare Figur ohne Waffe | Niedrig · Tris | Hoch · Tris |
| --- | ---: | ---: |
| Gewichteter Anzug | 2.576 | 4.104 |
| Beide Handschuhe | 608 | 3.208 |
| Standardoutfit komplett | 4.052 | 10.104 |
| Größter Wert der drei geprüften Outfits | 4.220 | 10.596 |

Vorher hatte die Standardfigur mit beiden Handschuhen 76.056 Dreiecke ohne Waffe. Die Werte beschreiben die Geometrie und erlauben keine direkte Aussage über die Bildrate.

#### Phase 3 · Zombies

- [ ] Codex baut ein gemeinsames Basisskelett mit unterschiedlichen Körperformen, Gesichtern, Kleidung und Schadensvarianten. Vorhandene Trefferzonen und Angriffszeitpunkte erhalten.
- [ ] Gangarten, Angriffs-, Treffer- und Todesanimationen variieren. Entfernte Gegner mit reduzierter Geometrie und vereinfachter Fingeranimation prüfen. Gruppen in engen Türen, auf Treppen und bei großen Wellen testen.

#### Phase 4 · Nuketown vereinheitlichen

- [ ] Gemini prüft in der Asset-Welt Materialien und Detailgrad der Vegetation, Fahrzeuge, Möbel und Dekoration. Bei Felsen harte Bruchflächen mit weicher gefasten Kanten vergleichen und Geröll sparsam ergänzen.
- [ ] Haus Mint, Haus Sonne und Feuerwache auf Lücken und Überschneidungen an Ecken, Fenstern, Dächern und Innenausstattung prüfen. Kontaktverschattung, Innenlicht und Übergänge des dynamischen Tagesverlaufs abstimmen.
- [ ] Gemini betreut parallel den Gameplay-Loop und die Fehlersuche. Änderungen an gemeinsam genutzten Spiel- und Animationsdateien vorab abstimmen.

#### Phase 5 · Grafische Endabnahme

- [ ] Auf Chromebook und Hauptrechner dieselben Kamerapositionen bei Mittag, Abend und Nacht aufnehmen. Hoch und Niedrig im Stand, beim Nachladen und im Kampf vergleichen.
- [ ] Framezeiten, Speicher, Draw Calls und sichtbare Dreiecke im Einzelspiel und Koop mit großen Zombiewellen messen. Auffälligkeiten mit Waffe, Aufsätzen, Tageszeit und Kameraposition dokumentieren.
- [ ] Grafikleitfaden, Leistungsbudgets, Beispielbilder und Umsetzungsplan nach der gemeinsamen Abnahme aktualisieren.

#### Stufe 3 – Werkzeug-Setup & Asset-Fabrik (für Gemini und Codex)
- [ ] **Blender 4.x CLI als automatisierte Asset-Fabrik** – Lokales `blender --background --python ...` (optional zusätzlich interaktiv per Blender-MCP) für reproduzierbare Nachbearbeitung: einheitliche Skalierung/Ausrichtung, Poly-Budget & LOD-Erzeugung (*Props 0,5–2k Tris · Zombies 4–6k Tris · Fahrzeuge 5–12k Tris*), Bevels, 1K-ORM-Texturpacking, AO-/Foliage-Baking und Godot-`.glb`-Export.
- [ ] **`raw_assets/`-Übergabeordner & Stil-Kalibrierung** – Roh-Assets aus kuratierten Quellen (**Poly Haven / ambientCG** CC0 per API, **Fab / Sketchfab** CC0/CC-BY, **Mixamo** sowie **3D-AI-Generatoren** wie Tripo/Meshy/Hunyuan3D für Nuketown-Unikate wie Atom-Mannequins, Sputnik-Schild oder Retro-Perk-Automaten) laufen vor dem Einbau immer durch dieselbe Blender-Pipeline zur Anpassung an die einheitliche, leicht eingestaubte 50er-Nevada-Palette; Herkunft und Lizenz werden je Asset dokumentiert.
- [ ] **Feste Nuketown-Vergleichskameras** – Die vorhandenen [Vergleichskameras](tests/town_views.gd) und [High-Aufnahmen](tests/town_high.gd) um den A/B/C-Vergleich erweitern. Anschließend bei größeren Änderungen dieselben Ansichten auf beiden Profilen sichern.

**Abnahme für Nuketown (Paket 1–3)**
- Solo- und 2-Spieler-Koop-Läufe auf Nuketown inklusive Power-Up-Drops, Spezialwelle, Falle, Box-Wechsel, Strom-Event und Exfiltration testen; bei geänderten Koop-Nachrichten Protokollversion erhöhen.
- Vergleichsbilder (Tag, Abend/Nacht, Innenräume, Gestrüpp, Kampf) auf Windows (Forward+) und Chromebook (OpenGL) sichern; Chromebook hält 60 FPS bei 960 × 540 / 720p (über VRAM-Kompression, Mipmaps und LODs).

## 6. Menüs und Präsentation

- [x] Die gewählte Karte im [Hauptmenü](output/Hauptmenue-OpenGL.png) mit Kamerafahrt und wechselndem Licht ohne Spielfigur zeigen ([menu_stage.gd](Nachtschicht/menu_stage.gd)).
- [x] Alle verbundenen Spieler in der Lobby mit Modell, Name und Bereitschaft anzeigen. Kartenwahl und Verbindungsstatus sichtbar halten ([coop_ui.gd](Nachtschicht/coop_ui.gd), [menu_stage.gd](Nachtschicht/menu_stage.gd)).
- [x] Alle 32 Waffen im Gunsmith dreh- und zoombar darstellen und die Aufsätze in der Vorschau zeigen.
- [x] **M4A1 als erste Blender-Überarbeitung.** [Vergleich auf Hoch und Niedrig](output/M4A1/index.html) und [Blender-Datei der drei Außenbaugruppen](output/M4A1/M4A1-Huelle.blend). Der [Blender-Export](tools/build_m4_shell.py) erzeugt die [Modelldaten](Nachtschicht/m4_shell_data.gd) für die bestehenden Godot-Meshes. 17.392 Tris im Standardmodell, 19.746 Tris mit der gezeigten Kombination aus fünf Aufsätzen. [Bewegungen, Aufsätze und Tarnungen](tests/m4_compat.gd) auf beiden Profilen geprüft. Die Kameras der [Aufnahmeszene](tests/m4_views.gd) zeigen die Modelle unter neutralem Licht.
- [x] Im [Waffen-Editor](output/Waffen-Editor-OpenGL.png) eine freigeschaltete Startpistole auswählen. [Tarnungen](output/Tarnungen-OpenGL.png) pro Waffe ansehen und zwischen Galaxy, Energierissen und „Ohne PaP-Skin“ wechseln.
- [x] Nach der Partie Schaden, Abschüsse, Wiederbelebungen, Währung, Waffenfortschritt und neue Freischaltungen übersichtlich zusammenfassen ([hud.gd](Nachtschicht/hud.gd)).

**Abnahme und Feinschliff**

- [x] Der [Phase-6-Test](tests/phase6.gd) prüft unter anderem die Menüszene auf drei Karten, die Vierer-Lobby, Freischaltungen und die Abrechnung. Layout und Bildschirmfotos benötigen einen Durchlauf mit Grafik.
- [ ] Am Hauptrechner 720p, 1080p und 21:9 prüfen. Auf dem Chromebook bei 960 × 540 die FPS-Anzeige vom Profil- und Leveltext trennen und die kleinsten Beschriftungen vergrößern.
- [ ] Den [Editorentwurf](output/Waffen-Editor-Entwurf-V2.png) mit einer beleuchteten Waffenkammer erproben. Vorschaubilder einmal aus den vorhandenen 3D-Modellen rendern und wiederverwenden. Bei der Visierwahl den Bildausschnitt auf die Optik bewegen und die ursprüngliche Ansicht beim Zurückgehen wiederherstellen.
- [x] Beim Vergleich eines Aufsatzes dessen Vor- und Nachteile mit Zahlen und Symbolen (`▲`/`▼`/`◆`) sowie numerischen Balken-Deltas anzeigen ([hud_editor.gd](Nachtschicht/hud_editor.gd), [arsenal.gd](Nachtschicht/arsenal.gd)). Gesperrte Teile lassen sich live in 3D ansehen (`VORSCHAU · LVL X`), ohne die gespeicherte Ausrüstung zu verändern ([game.gd](Nachtschicht/game.gd), geprüft in [tests/profiles_camos.gd](tests/profiles_camos.gd)).

## 7. Android-Port mit Controller

Erstes Zielgerät ist das CMF Phone 2 Pro von Nothing mit dem VOYEE S08 über Bluetooth. Die erste Android-Version soll sich ab dem Hauptmenü vollständig per Controller bedienen lassen. Touch-Steuerung ist für diese Phase nicht vorgesehen.

- [ ] Eine direkt installierbare Android-APK aus dem gemeinsamen Godot-Projekt erstellen. Querformat, Bildschirmränder und separate Grafikprofile für Android einrichten. Die Windows-Grafikeinstellungen beibehalten.
- [ ] VOYEE S08 koppeln. A und HOME mindestens drei Sekunden halten und in den Android-Bluetooth-Einstellungen „Gamepad“ auswählen. Die tatsächliche Tasten- und Achsenzuordnung am Gerät prüfen.
- [ ] Hauptmenü, Lobby, Waffen-Editor, Käufe, Pause und Endabrechnung per Controller bedienbar machen. Bei Verbindungsverlust eine Meldung anzeigen und nach erneutem Verbinden weiterspielen lassen.
- [ ] Freie Tastenbelegung, Stick-Empfindlichkeit, Totzonen und Zielhilfe anbieten und die Einstellungen dauerhaft speichern.
- [ ] Alle drei Karten, 32 Waffen, beide Pack-a-Punch-Skins, Fortschritt und Spielstände auf Android prüfen. Solo und Koop getrennt testen.

**Vorgesehene Belegung für den VOYEE S08**

| Taste | Aktion |
|---|---|
| Linker / rechter Stick | Laufen / Umsehen |
| L3 / R3 | Sprinten / Messer |
| ZL / ZR | Zielen / Schießen |
| B / A | Springen / Rutschen |
| Y | Interagieren in Reichweite, sonst nachladen |
| X | Waffe wechseln |
| L / R | Fähigkeiten |
| + / − | Pause / Karte |

**Grafikziele für den Gerätetest**

| Profil | Interne Auflösung | FPS-Ziel | Schatten | Partikel |
|---|---|---|---|---|
| Sparmodus | 540p | 30 | Aus | Niedrig |
| Ausgewogen | 720p | 45 | Niedrig | Mittel |
| Performance | 720p | 60 | Aus | Niedrig |

**Abnahme**
Die APK auf dem Zielgerät installieren und vom Hauptmenü bis zum Start einer zweiten Partie ohne Touch-Eingaben spielen. Nach einer Bluetooth-Unterbrechung die Steuerung erneut prüfen. Zuerst stabile 30 FPS mit vielen Zombies und aktiven Schmiedeeffekten anstreben. Bildrate und Erwärmung über längere Partien messen, bevor die höheren FPS-Ziele bewertet werden.

## 8. Qualität und Veröffentlichung

- [x] **Profilwechsel** ([tests/profiles_camos.gd](tests/profiles_camos.gd)) – Im Standardprofil Fortschritt und Ausrüstung gesichert, beim ersten Wechsel ohne vorhandenes Testprofil in den Test-Account gewechselt, Upgrades gekauft, Diamant angelegt, neu geladen und zurückgewechselt: Marken, Waffenstatistik, Rekorde und Tarnungen im Standardprofil blieben unverändert.
- [x] **Tarnungen** ([game.gd](Nachtschicht/game.gd), [arsenal.gd](Nachtschicht/arsenal.gd), [tests/profiles_camos.gd](tests/profiles_camos.gd)) – Waffenspezifische Auswahl (`camo_set`) überschreibt die globale Karrieretarnung nicht mehr; explizites Zurücksetzen einer einzelnen Waffe auf *Standard* bleibt auch ohne Aufsätze über Speichern & Neuladen erhalten, während unberührte Waffen weiterhin der Karrieretarnung folgen.
- [ ] **Koop** – Nach Kartenwechsel und Wiedereinstieg Startwaffe, Tarnung und Bereitschaft auf Host und Gast vergleichen. Einen Bossabschuss mit geschmiedeter Waffe genau einem Spieler zurechnen und dessen Fortschritt nach Neustart prüfen.
- [ ] **Automatische Tests** – Bei Änderungen an Spiel oder Menüs die Prüfungen aus der [README](README.md#lokale-prüfung-mit-powershell) auf einer frischen Arbeitskopie starten. Fehlerprotokolle je Test aufbewahren. Einen Test mit Grafik für Layout und Shader ergänzen.
- [x] **Wartbarkeit** – Selbsttests (`tests/selftest.gd`) aus `game.gd` sowie Waffen-Editor (`hud_editor.gd`) und Overlay-/Endabrechnungs-Screens (`hud_screens.gd`) aus `hud.gd` ausgelagert, toten Code entfernt und alle automatischen Tests ohne Regressionen bestanden.
- [ ] **Windows-Paket** – Aus einem frischen Checkout exportieren. Auf einem System ohne Godot Schriften, 32 Soundclips, Profilsicherung und Start einer zweiten Runde prüfen. Schriftlizenzen beilegen und Version sowie Änderungen dokumentieren.

## 9. Weitere Spielideen

| Vorschlag | Nutzen | Erster spielbarer Test |
|---|---|---|
| Schießstand im Zeughaus | Aufsätze vor dem Kauf vergleichen | Dieselbe Waffe auf 10 und 30 Meter testen. Munition, EP und Aufträge bleiben unverändert. |
| Freiwillige Evakuierung | Zwischen sicherem Abschluss und der nächsten Welle entscheiden | Nach einer Bosswelle am Torhaus 60 Sekunden durchhalten. Im Koop stimmt die Gruppe ab. Belohnungen nur einmal auszahlen. |
| Tagesherausforderung | Wiederholbare Läufe unter gleichen Bedingungen | Karte, Startwaffe und Augmentangebot aus dem Tagesdatum ableiten. Ergebnisse getrennt von normalen Rekorden speichern. |
| Nebenauftrag in der Burg | Die Seitenwege der neuen Festung spielerisch nutzen | In der Schmiede eine Sicherung holen und das Funkgerät in der Sternwarte aktivieren. Der normale Wellenablauf bleibt auch bei Abbruch spielbar. |

## Prüfung vor jedem größeren Update

- [ ] Solo und Koop getrennt testen. Freie Tastenbelegung, Empfindlichkeit, kompakte Anzeige und Käufe ohne zusätzliche Bestätigungsfenster erhalten.
- [ ] Bestehende Spieltests und die betroffenen Kartenprüfungen ausführen. Fehler und noch ausstehende Tests dokumentieren.
- [ ] Windows-Version erstellen, starten und die geänderte Funktion im Spiel prüfen. Bei Modell- und UI-Änderungen Vergleichsbilder sichern.
- [ ] Erst nach der Abnahme die erledigten Aufgaben abhaken und das nächste Arbeitspaket beginnen.
