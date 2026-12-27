# Nachtschicht – Umsetzungsplan

Godot 4.5.x · Windows (Forward+) und Chromebook (OpenGL) · Solo und Koop für bis zu vier Spieler · Frostwacht, Nuketown und Hafen

Dieser Plan ersetzt die Reihenfolge im [früheren Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md). Abgehakte Punkte sind umgesetzt. Offene Punkte beschreiben den nächsten Ausbau oder eine noch ausstehende Prüfung.

## Aktueller Stand

Die Phasen 1 bis 4 und die Kernfunktionen von Phase 6 sind spielbar. Die bisherige Frostwacht bleibt aktiv. **[Frostwacht V2](#5a-frostwacht-v2) ist als vierte Karte im Solo-Menü spielbar.** Phase 5 ist teilweise umgesetzt. Der Android-Port ist offen.

Für Koop gilt Protokoll 10 mit individuellen Augmentvarianten. Der frühere Spieltest auf zwei getrennten PCs bleibt dokumentiert. Für Protokoll 9 haben zwei lokale Godot-Instanzen den Kauf von Funkenschlag, den Nachladeschock und zwei Wiederverbindungen einschließlich Wellenwechsel und Abrechnung geprüft. Beide Spieler benötigen dieselbe Spielversion.

| Bereich | Bereits spielbar |
|---|---|
| Partien | Solo und privater Koop für bis zu vier Spieler über LAN oder Hamachi, Endlosmodus, Bosswellen und direkter Wellenwechsel nach der Kartenwahl |
| Karten | Frostwacht, Nuketown und Hafen mit freischaltbaren Wegen, Wandkäufen, Munitionsstationen, Mystery Box und sieben Perkautomaten |
| Bewegung und Kampf | Unbegrenzter Sprint, Slide mit Abklingzeit, Slide-Jump, begrenzter Sprungbonus, Dash, Schockwelle und Messer |
| Waffen | 32 Waffen, fünf Akimbo-Varianten, dreh- und zoombare Vorschau, sechs Aufsatzplätze, 100 Waffenlevel, Inspektion und klassenspezifischer Rückstoß |
| Fortschritt | Vier Seltenheiten für Augmente und Waffen, fünf Elemente, 20 Schmiedestufen, 23 dauerhafte Verbesserungen, Aufträge, Erfolge, Tarnungen und Prestige I |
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
| 1 | [Profile und Freigabe prüfen](#8-qualität-und-veröffentlichung) | Fortschritt bleibt getrennt, der Windows-Export läuft mit Schriften und Ton |
| 2 | [Leistung auf allen Karten messen](#5-grafik-umgebung-und-klang) | Für beide Geräte liegen vergleichbare Messungen mit großen Wellen vor |
| 3 | [Frostwacht V2 als Rohbau erproben](#5a-frostwacht-v2) | Spieler und Gegner können alle drei Rundwege auf der richtigen Etage nutzen |
| 4 | [Waffen-Editor verfeinern](#6-menüs-und-präsentation) | Aufsätze, Werte und Freischaltungen bleiben auch bei 960 × 540 lesbar |
| 5 | [Android mit Controller testen](#7-android-port-mit-controller) | Eine vollständige Partie inklusive Neustart ist ohne Touch möglich |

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
- [x] Unter **Koop → Mein Outfit** drei Helme, drei Anzüge und fünf Ausrüstungsfarben pro Profil anbieten. Die Ärmel in der Ego-Perspektive passen zur Kleidung. Teamfarben und Namensschilder bleiben unabhängig vom Outfit.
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

**Spielbarer Solo-Rohbau.** Im Hauptmenü unter „Karte“ Frostwacht V2 wählen und „Solo starten“. Die bisherige Frostwacht bleibt mit ihren Rekorden separat erhalten. Die Koop-Lobby bietet weiterhin die bisherigen drei Karten an. [28 Aufnahmen der erweiterten Burg](output/Frostwacht-V2-Ausbau/README.md) · [Früherer Rohbau](output/Frostwacht-V2/README.md) · [Kartenaufbau](Nachtschicht/frost_v2.gd) · [Lauf- und Wegtests](tests/frost_v2.gd)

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

## 6. Menüs und Präsentation

- [x] Die gewählte Karte im [Hauptmenü](output/Hauptmenue-OpenGL.png) mit Kamerafahrt und wechselndem Licht ohne Spielfigur zeigen ([menu_stage.gd](Nachtschicht/menu_stage.gd)).
- [x] Alle verbundenen Spieler in der Lobby mit Modell, Name und Bereitschaft anzeigen. Kartenwahl und Verbindungsstatus sichtbar halten ([coop_ui.gd](Nachtschicht/coop_ui.gd), [menu_stage.gd](Nachtschicht/menu_stage.gd)).
- [x] Alle 32 Waffen im Gunsmith dreh- und zoombar darstellen und die Aufsätze in der Vorschau zeigen.
- [x] Im [Waffen-Editor](output/Waffen-Editor-OpenGL.png) eine freigeschaltete Startpistole auswählen. [Tarnungen](output/Tarnungen-OpenGL.png) pro Waffe ansehen und zwischen Galaxy, Energierissen und „Ohne PaP-Skin“ wechseln.
- [x] Nach der Partie Schaden, Abschüsse, Wiederbelebungen, Währung, Waffenfortschritt und neue Freischaltungen übersichtlich zusammenfassen ([hud.gd](Nachtschicht/hud.gd)).

**Abnahme und Feinschliff**

- [x] Der [Phase-6-Test](tests/phase6.gd) prüft unter anderem die Menüszene auf drei Karten, die Vierer-Lobby, Freischaltungen und die Abrechnung. Layout und Bildschirmfotos benötigen einen Durchlauf mit Grafik.
- [ ] Am Hauptrechner 720p, 1080p und 21:9 prüfen. Auf dem Chromebook bei 960 × 540 die FPS-Anzeige vom Profil- und Leveltext trennen und die kleinsten Beschriftungen vergrößern.
- [ ] Den [Editorentwurf](output/Waffen-Editor-Entwurf-V2.png) mit einer beleuchteten Waffenkammer erproben. Vorschaubilder einmal aus den vorhandenen 3D-Modellen rendern und wiederverwenden. Bei der Visierwahl den Bildausschnitt auf die Optik bewegen und die ursprüngliche Ansicht beim Zurückgehen wiederherstellen.
- [ ] Beim Vergleich eines Aufsatzes dessen Vor- und Nachteile mit Zahlen und Symbolen anzeigen. Gesperrte Teile dürfen sich ansehen lassen, ohne die gespeicherte Ausrüstung zu verändern.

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

- [ ] **Profilwechsel** – Im Standardprofil Fortschritt und Ausrüstung sichern, im Testprofil einkaufen und Diamant anlegen, neu starten und zurückwechseln. Marken, Waffenstatistik, Rekorde und Tarnungen im Standardprofil müssen unverändert sein. Auch den ersten Wechsel ohne vorhandenes Testprofil prüfen.
- [ ] **Tarnungen** – Bei zwei Waffen unterschiedliche Tarnungen wählen, eine auf Standard setzen und neu laden. Waffenspezifische Auswahl und globale Karrieretarnung dürfen sich nicht unbeabsichtigt überschreiben.
- [ ] **Koop** – Nach Kartenwechsel und Wiedereinstieg Startwaffe, Tarnung und Bereitschaft auf Host und Gast vergleichen. Einen Bossabschuss mit geschmiedeter Waffe genau einem Spieler zurechnen und dessen Fortschritt nach Neustart prüfen.
- [ ] **Automatische Tests** – Bei Änderungen an Spiel oder Menüs die Prüfungen aus der [README](README.md#lokale-prüfung-mit-powershell) auf einer frischen Arbeitskopie starten. Fehlerprotokolle je Test aufbewahren. Einen Test mit Grafik für Layout und Shader ergänzen.
- [ ] **Wartbarkeit** – Waffen-Editor und Endabrechnung schrittweise aus `hud.gd` auslagern. Vor und nach jedem Schritt Navigation, Tastaturfokus und Ergebniswerte vergleichen.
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
