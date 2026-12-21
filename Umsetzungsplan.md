# Nachtschicht – Umsetzungsplan

Godot 4.5.1 · Windows · Solo und Koop für bis zu vier Spieler · Frostwacht, Nuketown und Hafen

Dieser Plan ersetzt die Reihenfolge im [früheren Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md). Abgehakte Punkte sind umgesetzt. Offene Punkte beschreiben den nächsten Ausbau oder eine noch ausstehende Prüfung.

## Aktueller Stand

**Die Funktionen der Phasen 1 bis 4 sind umgesetzt.** Koop-Protokoll 8 stellt sicher, dass alle Spieler dieselben Regeln für Heilung und Zombie-Boni verwenden. Die lokalen Tests liefen mit bis zu vier Instanzen. Für die Abnahme von Phase 3 fehlen noch die Partien auf getrennten PCs im LAN und über Hamachi.

| Bereich | Bereits spielbar |
|---|---|
| Partien | Solo und privater Koop für bis zu vier Spieler über LAN oder Hamachi, Endlosmodus, Bosswellen und direkter Wellenwechsel nach der Kartenwahl |
| Karten | Frostwacht, Nuketown und Hafen mit freischaltbaren Wegen, Wandkäufen, Munitionsstationen, Mystery Box und sechs Perkautomaten |
| Bewegung und Kampf | Unbegrenzter Sprint, Slide mit Abklingzeit, Slide-Jump, begrenzter Sprungbonus, Dash, Schockwelle und Messer |
| Waffen | 32 Waffen, fünf Akimbo-Varianten, dreh- und zoombare Vorschau, sechs Aufsatzplätze, 100 Waffenlevel, Inspektion und klassenspezifischer Rückstoß |
| Fortschritt | Vier Seltenheiten für Augmente und Waffen, fünf Elemente, 20 Schmiedestufen, 22 dauerhafte Verbesserungen, Aufträge, Erfolge, Tarnungen und Prestige I |
| Bedienung | Frei belegbare Tasten, Maus- und Zielempfindlichkeit, kompaktes HUD mit Perks und Fähigkeiten, Übersichtskarte und direkte Käufe |

### Geprüft für dieses Update

- [x] Windows-Version exportiert und die eingebauten Spieltests bestanden. Sie prüfen unter anderem alle drei Karten, die Berechnung von 1.000 Wellen, Nachladen, Inspektion, Bewegung und Fortschritt.
- [x] Vier lokale Koop-Instanzen auf Nuketown bis Welle 2 getestet, einschließlich Wiederbelebung, Abbruch und Abrechnung.
- [x] Der [Flächentest](tests/weapon_surfaces.py) hat 32 Waffen mit je fünf Aufsatzvorgaben aus sechs Richtungen geprüft. Keiner der 160 Fälle erreichte die Warnschwelle. Der Test erfasst die sichtbaren Flächen im Ruhezustand.
- [x] Bei 94 Kombinationen aus Langwaffe und Unterlauf die Position der Stützhand in der Ego- und Mitspieleransicht verglichen. Dazu die Pumpbewegung, den Messerwechsel mit Akimbo und die Landung bei 30, 60 und 120 Hz geprüft.
- [x] Den Hülsenauswurf nach links, rechts und unten, die Entnahme beim Nachladen, Bodenkontakt, Lebensdauer und Obergrenze getestet. Der automatische Test prüft, ob die vier Klänge geladen werden. Der Hörvergleich verwendet eine reproduzierbare Mischung aus den Spielklängen.
- [x] Vergleichsbilder für M4, P90, Bizon, Pumpgun, KSG, AX-50 und M249 mit verschiedenen Unterläufen sowie für den schnellen Messerangriff angesehen.
- [ ] Dasselbe Update auf getrennten PCs im LAN und über Hamachi testen. Der lokale Test deckt die reale Netzwerkverbindung zwischen den Rechnern nicht ab.

## Reihenfolge der nächsten Arbeiten

| Reihenfolge | Priorität | Spielbares Ergebnis | Voraussetzung |
|---|---|---|---|
| 1 | Sehr hoch | Hände greifen und bedienen jede Waffe glaubwürdig | Griff- und Modelltests bei Änderungen wiederholen |
| 2 | Hoch | Treffer und Gegnerverhalten sind klar lesbar | Trefferzonen und Schaden eindeutig zuordnen |
| 3 | Hoch | Koop bleibt auch bei Verbindungsproblemen konsistent | Aktionen aus 1 und 2 über das Netzwerk abbilden |
| 4 | Mittel | Mehr Entscheidungen während und nach einem Lauf | Belohnungen pro Spieler verlässlich abrechnen |
| 5 | Mittel | Karten wirken lebendiger und bleiben flüssig | Vergleichsszenen und Leistung vor dem Umbau messen |
| 6 | Mittel | Ausrüstung, Gruppe und Fortschritt sind direkt sichtbar | Modelle aus 1 und 3 sowie Statistikdaten aus 4 wiederverwenden |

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
- [ ] LAN auf getrennten PCs prüfen. Bisher nur lokale Instanzen auf einem Rechner.
- [ ] Hamachi auf getrennten PCs prüfen. Bisher kein Test über ein virtuelles Netzwerk.

## 4. Roguelike und langfristiger Fortschritt

- [x] Gewöhnliche, seltene, epische und legendäre Waffen mit 0, 10, 20 und 35 % zusätzlichem Schaden. Der Bonus wirkt mit Aufsätzen, allen 20 Schmiedestufen und permanenten Klassenboni.
- [x] [Augmente](output/Augmente.png) in vier Seltenheitsstufen mit 18 eigenständigen Zusatzeffekten und drei Sofortboni. Der Grundrang steigt bei jeder Wahl um eins. Die Pause zeigt aktive Zusätze.
- [x] Elementkarten verstärken die Schockwelle und beschleunigen das Aufladen passender Schmiedeeffekte. Flächenschaden, Kontrolle und Abklingzeit gegen dieselbe Gruppe verglichen.
- [x] Alle fünf Runden einen weiteren [Zombie-Bonus](output/Gefahr.png) hinzufügen. Alle Stufen von Panzerhaut, Jagdtrieb, Blutrausch und Raserei bleiben bis zum Ende der Partie aktiv. Ab Runde 80 sind beide Tempoboni ausgereizt. Danach erhöhen sich Leben und Schaden abwechselnd.
- [x] Abschussheilung auf insgesamt 6 LP pro Sekunde begrenzen. Die Regeneration beginnt nach 4 Sekunden. Normale Nahkampftreffer verursachen 22 LP Schaden, Boss-Schläge 32 LP. Das kürzere Ausholen folgt dem neuen Trefferzeitpunkt.
- [x] Startpunkte, Startleben, Reserve und Dash über Marken verbessern. Kosten, aktuelle Stufe und nächsten Bonus vor dem Kauf anzeigen.
- [x] Je zwei tägliche und wöchentliche [Aufgaben](output/Karriere.png), persönliche Bestwerte und Erfolge mit drei freischaltbaren Tarnungen.
- [x] Einmaliges freiwilliges [Prestige I](output/Prestige.png) ab zehn gekauften Rängen. Vor der Bestätigung zeigt das Spiel den Verlust der Ränge und die erhaltenen Werte an. Die erste Übernahme sichert ältere Profile zusätzlich als `profil.cfg.vor-phase4`.

**Abnahme**

- [x] Der [Phase-4-Test](tests/phase4.gd) prüft ein neues Testprofil und ein Testprofil im alten Format mit 18 Rängen, Waffen-EP und Rekord. Er umfasst Sicherung, Käufe, Abrechnung, erneutes Laden, Tages- und Wochenwechsel sowie Prestige. Jede Aufgabe zahlt pro Zeitraum einmal aus.
- [x] Alle 32 Waffen in vier Qualitäten, 27 Kartenangebote, 18 Zusatzeffekte, die vier Gefahren und 8.000 Übergänge mit verschiedenen Startwerten geprüft. Neuer Lauf setzt die temporären Boni zurück.
- [x] Bei zwei gleich platzierten Infizierten mit je einer epischen Elementkarte verursachte die Schockwelle bei Feuer 56 Schaden in zwei Sekunden, Blitz 45 sofort und Metall 25 sofort je Gegner. Frost erhöhte die Verlangsamung von 1,8 auf 2,60 Sekunden. Druck erhöhte den Rückstoß beim ersten Ziel von 16,66 auf 24,99. Passende Infusionen luden insgesamt 35 % schneller.
- [x] Mit zwei lokalen Instanzen die Wellenwechsel bis Welle 11 beschleunigt geprüft. Beide Instanzen erhielten dieselben Gefahren und Gegnerwerte in Welle 5 und 10. Separate Tests prüften die Qualität aus der Mystery Box, das Gastinventar, die Zusatzeffekte und den Wiedereinstieg. Der Aktionstest lief auch mit vier lokalen Instanzen.
- [x] Windows-Export mit eingebauten Spieltests gestartet und neue Anzeigen bei 1280 × 720 im Godot-Projekt geprüft.

**Vergleich auf Nuketown** mit Startwert 104, normaler Schwierigkeit und einer ungeschmiedeten Glock ohne Aufsätze oder Boni. Die Schusszahlen beziehen sich auf Körpertreffer mit 44 bzw. 59,4 Schaden. Für die Überlebenszeit stand die Figur mit 100 LP still, ein normaler Infizierter startete drei Meter entfernt mit derselben Grundgeschwindigkeit. Die Marken sind eine getrennte Abrechnung für 100 Abschüsse, die angegebene Zahl überlebter Wellen und ein frisches Aufgabenkonto.

| Welle | Aktive Boni | Gegner-LP | Schüsse gewöhnlich / legendär | Überlebt | Marken |
|---|---|---:|---:|---:|---:|
| 1 | Keine | 86 | 2 / 2 | 4,62 s | 18 |
| 15 | Panzerhaut, Jagdtrieb, Blutrausch | 229,10 | 6 / 4 | 4,35 s | 46 |
| 40 | Alle vier auf Stufe 2 | 929,49 | 22 / 16 | 2,93 s | 116 |

Bei 60 Hz sank der gemessene Abstand zwischen zwei Treffern von 0,92 s in Welle 1 über 0,83 s und 0,77 s in den Wellen 20 und 40 auf 0,65 s in Welle 80. Der Kampftest prüft die benötigten Treffer, die Zeit bis zum ersten Angriff und den Schlagabstand.

Der Vergleich misst einzelne Mechaniken. Wie sich ein vollständiger Lauf mit verschiedenen Kombinationen spielt, bleibt Gegenstand weiterer Spieltests.

## 5. Grafik, Umgebung und Klang

- [ ] Je Karte feste Vergleichspositionen bei Tag und Nacht aufnehmen. Bildzeiten und Speicherverbrauch in einer ruhigen Szene und einer großen Welle erfassen.
- [ ] Physikalisch basierte Materialien mit Oberflächenstruktur, Rauheit und Gebrauchsspuren erstellen. Zuerst Waffen, Wandkäufe, Mystery Box und Perkautomaten bearbeiten.
- [ ] Innenräume, Fassaden und Requisiten pro Karte ausarbeiten. Deckungshöhen, Fenster, Sprungwege und Laufwege beibehalten.
- [ ] Bewegliche Vegetation, Wetter und ausgewählte zerstörbare Objekte ergänzen. Spielrelevante Zerstörung über den Host synchronisieren.
- [ ] Räumliche Geräusche, Hall in Innenräumen, Schritte und Einschläge je Untergrund abstimmen. Gegnergeräusche müssen im Kampf ortbar bleiben.
- [ ] Einstellungen für Schatten, Effekte, Sichtweite und Wetter anbieten. Entfernte Objekte vereinfachen und aufwendige Effekte begrenzen.

**Abnahme**
Identische Szenen vor und nach dem Umbau vergleichen. Auf derselben Hardware die durchschnittlichen und langsamsten Bildzeiten dokumentieren. Sichtbarkeit, Deckung und Kollisionsgrenzen auf allen Karten bei niedrigen und hohen Einstellungen kontrollieren.

## 6. Menüs und Präsentation

- [ ] Animiertes 3D-Hauptmenü mit dem eigenen Charakter und der gewählten Ausrüstung erstellen.
- [ ] Alle verbundenen Spieler in der Lobby mit Modell, Name und Bereitschaft anzeigen. Kartenwahl und Verbindungsstatus sichtbar halten.
- [x] Alle 32 Waffen im Gunsmith dreh- und zoombar darstellen und die Aufsätze in der Vorschau zeigen.
- [x] Die Vorschau um freischaltbare [Tarnungen](output/Goldader.png) und eine Auswahl der Schmiedeeffekte erweitern.
- [ ] Nach der Partie Schaden, Abschüsse, Wiederbelebungen, Währung, Waffenfortschritt und neue Freischaltungen übersichtlich zusammenfassen.

**Abnahme**
Vom Hauptmenü über Ausrüstung und Lobby bis zur nächsten Runde mit Maus und Tastatur navigieren. Bei 720p, 1080p und Ultrawide auf abgeschnittene Texte prüfen. Die Endabrechnung muss mit den gespeicherten Werten übereinstimmen.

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

## Prüfung vor jedem größeren Update

- [ ] Solo und Koop getrennt testen. Freie Tastenbelegung, Empfindlichkeit, kompakte Anzeige und Käufe ohne zusätzliche Bestätigungsfenster erhalten.
- [ ] Bestehende Spieltests und die betroffenen Kartenprüfungen ausführen. Fehler und noch ausstehende Tests dokumentieren.
- [ ] Windows-Version erstellen, starten und die geänderte Funktion im Spiel prüfen. Bei Modell- und UI-Änderungen Vergleichsbilder sichern.
- [ ] Erst nach der Abnahme die erledigten Aufgaben abhaken und das nächste Arbeitspaket beginnen.
