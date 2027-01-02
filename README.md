# Nachtschicht

Ein Zombie-Roguelite in der Ego-Perspektive für Solo und privaten Koop mit zwei bis vier Spielern. Kämpfe dich durch die verschneite Festung **Frostwacht**, die 50er-Jahre-Vorstadt **Nuketown** oder den **Hafen**, öffne neue Wege, verbessere deine Waffen im Gunsmith und an der Resonanzschmiede und überlebe mit jeder Runde eine größere Horde.

**[TITAN-06 · Bunker und Clips](#titan-06-in-nuketown)** · [Nuke-Exfil](#nuke-exfil) · [Vorher und nachher](#vorher-und-nachher) · [Rundgang](#bunkerrundgang) · [Soundvergleich](#soundvergleich) · [Lichttest](#lichttest-im-bunker)

**[Windows-Version herunterladen](https://github.com/ManiaxT/Nachtschicht/releases/latest)** · [Spielanleitung](output/Windows/Spielanleitung.txt) · **[Aktueller Umsetzungsplan](Umsetzungsplan.md)** · [Grafikleitfaden](Grafikleitfaden.md) · [Früherer Ausbauplan](Rahmenplan-Nachtschicht-Ausbau.md) · [Ursprünglicher Rahmenplan](Rahmenplan-Nachtschicht.md)

Lade im Release die Datei `Nachtschicht-Windows.zip` herunter, entpacke den gesamten Inhalt und starte `Nachtschicht.exe`. Die Datei `Nachtschicht.pck` muss im selben Ordner bleiben. Godot wird nur zum Bearbeiten des Projekts benötigt.

![Burghof von Frostwacht bei Mondlicht](output/Frostwacht.png)

[Brunnen](output/Brunnen.png) · [Gruft](output/Gruft.png) · [Bastei](output/Bastei.png) · [Ostweg](output/Ostweg.png) · [Sternwarte](output/Sternwarte.png) · [Hafen bei Sonnenuntergang](output/Hafen-Tag.png) · [Hafen bei Nacht](output/Hafen-Nacht.png)

## Grafikeinstellungen für Windows

Forward+ verwendet weiter die bisherigen Standardwerte. Für höhere Schattenauflösung, feinere Umgebungsverdeckung und eine höhere Nebelauflösung liegt [ForwardPlus-Hoch.cfg](ForwardPlus-Hoch.cfg) bei. Wer dieses Profil nutzen möchte, legt eine Kopie als `override.cfg` neben die Windows-EXE und startet das Spiel neu. Eine vorhandene `override.cfg` vorher sichern. Zum Zurückwechseln die Kopie wieder entfernen und eine vorhandene Sicherung zurücklegen.

## Chromebook mit Linux und OpenGL

Im Repository mit Python 3 und Godot 4.5 über `./Chromebook/start.py` starten. Das [Chromebook-Projekt samt Benchmark](Chromebook/README.md) nutzt ein eigenes Grafikprofil und eigene Spielstände. Der Windows-Download kann vom aktuellen Quellstand abweichen. Die interaktive **Nuketown Asset-Testwelt** (alle 8 Exponat-Zonen mit Geh-/Freiflugkamera, 1-m-Raster und Tag-/Nacht-Wechsel; [Galerie](output/Asset-Welt/index.html)) startet direkt im Hauptmenü oben rechts über **INSPEKTION → Asset-Welt** oder per `./Chromebook/start.py -- --asset-world` (bzw. `godot --path Nachtschicht -- --asset-world`).

![Hauptmenü auf Frostwacht V2 im Chromebook-Projekt](output/Hauptmenue-OpenGL.png)

## TITAN-06 in Nuketown

Hinter Haus Sonne liegt der Eingang zu einer unterirdischen Testanlage. Im Bunker kannst du Rüstung kaufen, deiner Waffe ein zweites Element geben und den Einsatz mit einem Raketenstart beenden.

### Clips aus dem Spiel

Die fünf Clips lassen sich hier direkt abspielen. **Ton einschalten** kannst du über das Lautsprechersymbol im jeweiligen Player. [Weiter zur Bunker-Anleitung](#so-öffnest-du-die-panzertür)

#### Nuke-Exfil

**11,5 Sekunden** · Die Siloklappen öffnen sich. Die Kamera folgt der Rakete und wechselt für die Detonation zum Wendeplatz. Die Explosion enthält einen kurzen hellen Lichtblitz.

https://github.com/user-attachments/assets/ab7b06d9-4965-414a-b437-092fbef5f3d9

#### Vorher und nachher

**11,5 Sekunden** · Links läuft die frühere Exfil, rechts die neue Kamerafahrt. Beide Sequenzen starten gleichzeitig. [Silostart als Standbild](output/TITAN/Silostart.png)

https://github.com/user-attachments/assets/9f7be95c-4501-4364-996f-df8e06731fbd

#### Bunkerrundgang

**43 Sekunden** · Ab Sekunde 10 siehst du die Panzertür, den Generator, die Waffenkammer und Overclock. Die Abwehr ist gekürzt. Der Rundgang endet mit der früheren Exfil.

https://github.com/user-attachments/assets/03263822-1fa4-481f-b0d4-1728850946b7

#### Soundvergleich

**10 Sekunden** · Schalte den Ton ein. Bei Waffenkauf, Rolltor, Pack-a-Punch und Augmentauswahl hörst du jeweils zuerst den alten und dann den neuen Sound.

https://github.com/user-attachments/assets/730e0576-2903-4b38-bbdf-17bbaf5488de

#### Lichttest im Bunker

**33 Sekunden** · Die Maschinen und der rote Alarm am Startpult in einem früheren Entwicklungsstand mit dem damaligen Sound und Finale.

https://github.com/user-attachments/assets/649e3daa-88d5-4deb-aa39-e3f09a450780

Die [Originaldateien](output/TITAN/) enthalten auch den Hörvergleich als MP3. Nach dem Klonen kannst du die [Videogalerie](output/TITAN/index.html) lokal im Browser öffnen. Für den aktuellen Bunker starte den [Quellstand in Godot](#spiel-bearbeiten). Der verlinkte Windows-Download hat einen eigenen Versionsstand.

### So öffnest du die Panzertür

1. Schieße in einer Partie die Köpfe aller **sechs Schaufensterpuppen** ab und schalte den **Strom in der Westgarage** ein. Die Reihenfolge ist egal. Es gibt kein Zeitlimit. Im Koop zählt der Fortschritt des Teams.
2. Geh im **Ostgarten hinter Haus Sonne** zum Schutzraum mit dem gelben Strahlenwarnzeichen. Die Leuchte am Schott bleibt rot, solange Köpfe fehlen. Gelb bedeutet, dass der Strom fehlt oder die Tür gerade öffnet. Bei Grün ist der Weg frei.
3. Folge der Rampe zur **Ostschleuse**. Der Sprühbogen startet automatisch. Du kannst während der Dekontamination weiterlaufen. Rechts liegt das Prüflabor, links die Waffenkammer.

<details>
<summary>Fundorte der drei Sicherungen und Weg zum Generator</summary>

- Im Westgarten liegt eine Sicherung auf dem Tisch.
- In Haus Sonne findest du eine im Obergeschoss am Hi-Fi-Regal.
- In der Feuerwache liegt eine auf der Werkbank.

Geh vom Prüflabor zur Generatorhalle und setze alle drei Sicherungen ein. Mit **Hochspannung** laufen Schwungrad und Turbine an. Jetzt sind die Overclock-Schmiede, die Perk-Stufen II und III und das Raketenstartpult aktiv.

</details>

### Stationen und Rundweg

| Ort | Was du dort machen kannst |
| --- | --- |
| Ostgarage an der Oberfläche | An der Resonanzschmiede bringst du deine Waffe auf Stufe X. Mit `T` wählst du das Element, mit `E` kaufst du die Stufe. |
| Prüflabor | Mit Hochspannung verbesserst du eine Waffe ab Stufe X auf **XI bis XX**. Wähle mit `T` ein zweites Element. Der erste Overclock kostet 14.000 Punkte. |
| Waffenkammer | Die Rüstungsstation bietet 100, 200 oder 300 Rüstungspunkte und fängt 35, 45 oder 55 % des Schadens ab. Die Werkbank verbessert die Seltenheit bis **Meisterwerk** mit +42 % Waffenschaden und +15 % Kopfschussbonus. |
| Perk-Automaten | Mit Hochspannung kosten Stufe II und III jeweils 5.000 und 10.000 Punkte. Schnellzug III öffnet einen dritten Waffenslot und Taktgeber III gibt dir eine zweite Schockwellen-Ladung. |

Vom Generator erreichst du das Silo. Folge dem Geländer zum südlichen Durchgang und gehe über die Quartiere mit Kantine durch die Waffenkammer zurück zur Schleuse. Die Küchenwand zur Generatorhalle ist geschlossen. Aus fünf Bodenluken können Infizierte in den Bunker eindringen.

### Raketenstart und Belohnung

Starte die Exfil am Pult im **Raketensilo**. Im Koop muss [mehr als die Hälfte der kampffähigen Spieler zustimmen](#koop-im-lan-oder-über-hamachi). Ihr habt **75 Sekunden**, um die Angreifer samt Boss zu besiegen. Läuft die Zeit ab, geht die Partie weiter. Ab der nächsten Runde könnt ihr den Start erneut versuchen.

Bei Erfolg endet der Einsatz mit **+100 % Marken und Waffen-EP** und dem dauerhaften **TITAN-Abzeichen**. Die Schlusssequenz lässt sich nach 0,8 Sekunden mit Leertaste, Enter oder Esc überspringen.


## Nuketown bei wechselndem Licht

Wähle für **Nuketown** im Menü unter Tageszeit **Dynamisch**. Im Koop stellt der Host die Tageszeit ein. Beim Wechsel zu einer anderen Karte springt die dynamische Auswahl auf Standard zurück.

| Wellen | Licht |
|---|---|
| 1–9 | Klarer Morgen mit steigender Sonne |
| 10–19 | Staubiger Nachmittag, zunehmend warmes Licht |
| 20–24 | Abendrot und einsetzende Dämmerung |
| ab 25 | Mondlicht und beleuchtetes Ortsschild |

Die Übergänge dauern sechs Sekunden Spielzeit. Zu Beginn einer Bosswelle leuchtet der nordöstliche Horizont einmal kurz auf. Das Licht folgt dem Wellenstand, auch nach einem Wiedereinstieg. Eine Solo-Pause hält den Verlauf an. Die festen Tageszeiten bleiben verfügbar.

![Nuketown bei Mondlicht mit kantigen 1950er-Straßenlaternen, beleuchteten Häusern, Fahrzeugen und Bergpanorama](output/Nuketown-Nacht.png)

## Koop im LAN oder über Hamachi

![Koop-Charakter mit Schrotflinte auf Nuketown](output/Koop-Charakter.png)

Am farbigen Armband und am Namensschild erkennst du deine Mitspieler. In der Ego-Perspektive siehst du die gleichen Handschuhe und Ärmel wie deine Teammitglieder.

Verwendet auf allen PCs dieselbe Spielversion mit **Koop-Protokoll 15**. Ältere Versionen können dieser Partie nicht beitreten. Für eine private Runde genügt eine Person als Host. Auf jedem Rechner bleibt das eigene Spielerprofil erhalten.

Für Funk-Evakuierung und Raketenstart muss jeweils mehr als die Hälfte der aktiven, kampffähigen Spieler zustimmen. Bei zwei Spielern braucht ihr beide Stimmen, bei drei Spielern zwei und bei vier Spielern drei. Wer an der anderen Station abstimmt, wechselt seine Stimme. Wer zu Boden geht oder die Verbindung verliert, muss erneut abstimmen. Bei einem Wiedereinstieg während der Abwehrwelle übernimmt der Gast den laufenden Countdown des Hosts.

### Ziele markieren

Ziele auf einen Gegner, einen Wandkauf, eine Station oder einen Ort und drücke die **mittlere Maustaste**. Auf dem Controller markierst du mit **Steuerkreuz rechts**. Im Bedienbereich der Schmiede wählst du damit weiterhin das Element. Die Maus- oder Tastaturbelegung änderst du unter **Steuerung & Maus → Ziel markieren**.

Im Koop sehen alle den Namen des Spielers, das Ziel und die Entfernung. Ein Pfeil am Bildschirmrand weist dir die Richtung. Auch auf der Übersichtskarte und im Solospiel sind die Markierungen sichtbar. [Gegner-Pings](output/Ping-Gegner.png) wandern mit dem Gegner und enden bei seinem Tod. Bei einem [Wandkauf](output/Ping-Waffe.png) bleibt der Preis lesbar.

Pro Spieler bleibt ein Ping bis zu sechs Sekunden aktiv. Nach einer Sekunde kannst du ihn durch einen neuen ersetzen oder durch erneutes Markieren desselben Ziels entfernen.

### Mein Outfit

Öffne **Koop → Mein Outfit** vor dem Beitritt oder in der Lobby, solange du noch nicht bereit bist. Wähle einen von drei Helmen, einen Feld-, Winter- oder Urban-Anzug und eine von fünf Ausrüstungsfarben. Ziehe die Figur mit der linken Maustaste, um sie zu drehen. Das Mausrad zoomt.

**Übernehmen** speichert deine Auswahl im lokalen Profil. **Zurück** oder **Esc** verwirft Änderungen. **Standard** setzt die Vorschau auf die Grundausstattung zurück. Die Ärmel an Waffen und Messer folgen der Kleidungsfarbe. Armbinde und Namensschild zeigen weiterhin die vom Spiel zugewiesene Teamfarbe.

[Ganzkörperansicht](output/Outfit-Winter.png) · [Helm mit Visier](output/Outfit-Visier.png)

### Lobby und Spielstart

1. Verbindet euch mit demselben lokalen Netzwerk oder tretet demselben Hamachi-Netz bei. Wählt die Startpistole im Waffen-Editor und das Element im Hauptmenü.
2. Der Host öffnet **Koop**, trägt einen Namen und bei Bedarf ein Passwort ein und klickt auf **Erstellen**. Das Feld für die Host-IP bleibt leer.
3. Der Host kann in der Lobby durch die verfügbaren IPv4-Adressen schalten und die passende kopieren. Für Hamachi teilt er die virtuelle IPv4-Adresse mit der Gruppe.
4. Die Gäste geben unter **Koop** die Adresse, ihren Namen und gegebenenfalls das Passwort ein und klicken auf **Beitreten**.
5. Der Host wählt Karte, Schwierigkeit und Tageszeit. Alle klicken auf **Bereit**, dann klickt der Host auf **Partie starten**. Jede Änderung der Einsatzoptionen setzt die Bereitschaft zurück.

Gespielt wird über ENet mit UDP-Port 24567. Prüft bei Verbindungsproblemen die gewählte IPv4-Adresse und die Freigabe der Spielanwendung im verwendeten privaten Netzwerk. Verwendet die Funktion nur mit vertrauten Mitspielern. Der Host steuert Welt und Gegner, jeder PC verwaltet seine Bewegung und sein persönliches Inventar. Das Passwort beschränkt den Zutritt. Es gibt keinen öffentlichen Spielersuchdienst, keinen dedizierten Server und keinen Schutz vor manipulierten Spielclients.

- **Gemeinsamer Fortschritt** umfasst Türen, Strom, Gegner und Wellen. Die Box ist während der Verlosung für die kaufende Person reserviert. Waffen, Perks, Geld, Karten und Marken gehören jedem Spieler einzeln. Eine Vorlage bringt 40 Punkte.
- **Rettung** funktioniert 30 Sekunden lang. Geh nahe an den Mitspieler und halte die Benutzen-Taste für drei Sekunden. Verblutete Spieler schauen bis zur nächsten Welle zu und wechseln mit der Leertaste die Perspektive. Liegen alle am Boden, endet die Partie.
- **Kartenwahl** dauert höchstens 20 Sekunden. Wer keine Karte wählt, erhält die erste. Sobald alle gewählt haben, geht es direkt weiter.
- **Tab halten** zeigt in der [Teamübersicht](output/Teamuebersicht.png) Abschüsse, Schaden, Rettungen und die Latenz zum Host. **M** öffnet die Karte. Beide Tasten lassen sich ändern.
- **Verbindung verloren?** Lass das Spiel geöffnet. Während Kampf oder Kartenwahl versucht es bis zu 60 Sekunden lang, deinen Platz wiederzuerlangen. Der Host spielt weiter. Deine Waffen, Munition, Perks und Punkte bleiben erhalten. Verpasste Belohnungen und abgeschlossene Kartenwahlen werden nachgeholt.
- **Esc** öffnet im Kampf das persönliche Menü. Während der Wiederverbindung beendet Esc den Versuch und rechnet die Partie ab. Nach einem Neustart oder freiwilligen Ausstieg ist kein Wiedereinstieg möglich. Verlässt der Host die Partie, endet sie für alle. Der Testmodus ist im Koop deaktiviert.

### Gruppengröße

Die Anzahl verbundener Spieler zu Beginn einer Welle bestimmt deren Stärke. Die Faktoren gelten relativ zur gleichen Solowelle. Ein Boss erscheint weiterhin nur einmal.

| Spieler | Normale Gegner | Gleichzeitig aktiv | Gegnerleben | Bossleben |
|---|---:|---:|---:|---:|
| 1 | ×1,00 | 42 | ×1,00 | ×1,00 |
| 2 | ×1,75 | 45 | ×1,10 | ×1,80 |
| 3 | ×2,40 | 48 | ×1,20 | ×2,50 |
| 4 | ×3,10 | 51 | ×1,30 | ×3,30 |

### Weiterentwicklung

Die Solo-Regeln für Schaden, Waffen, Karten und Gegner gelten auch im Koop. In [coop.gd](Nachtschicht/coop.gd) stehen Netzablauf, Teamgrößenfaktoren und Rettungszeiten. Die eigene Spielfigur bleibt lokal steuerbar. [teammate.gd](Nachtschicht/teammate.gd) zeichnet die anderen Spieler und [coop_ui.gd](Nachtschicht/coop_ui.gd) die Lobby. Bei inkompatiblen Änderungen am Nachrichtenformat muss die Protokollversion erhöht werden.

[Waffenaktionen](Nachtschicht/coop_actions.gd) laufen über zuverlässige Meldungen mit Waffe, laufender Nummer und Startzeit. Der Host prüft, zu welchem Schuss oder Messerangriff ein Treffer gehört. Bei Akimbo sieht die Gruppe, welche Hand schießt und welche nachlädt. Verspätete Bewegungspakete können ein abgebrochenes Nachladen nicht erneut starten. Für Funkenschlag bestätigt der Host den Kauf und berechnet die Entladung aus den registrierten Schüssen pro Waffe und Hand. Jeder Schuss zählt dafür höchstens einmal.

Der [Koop-Test](tests/coop.gd) startet pro Prozess eine Instanz mit Testprofil. Im Projektstamm für zwei Spieler zunächst `godot --headless --path Nachtschicht --script ../tests/coop.gd -- 0 2 1` und dann in einem zweiten Terminal denselben Aufruf mit `1 2 1` am Ende starten. Die drei Zahlen geben Spielerindex, Gruppengröße und Karte an. Hängt in allen Aufrufen `scenario` für Käufe und Treffer oder `actions` für Waffenwechsel, Nachladeabbrüche, Messer und Akimbo an. Mit zwei Instanzen prüft `reconnect` zwei Verbindungsabbrüche und die [Wiederherstellung](Nachtschicht/recovery.gd) im Kampf und über einen Wellenwechsel hinweg.

Für den Test der neuen Regeln fügt ihr bei beiden Instanzen `phase4` ans Ende an. Der Test beschleunigt den Wechsel bis Welle 11 und prüft, ob die Zusatzeffekte für beide Spieler ankommen. Der [Solo-Test](tests/phase4.gd) benutzt ein neues und ein älteres Testprofil. Ohne `--headless` speichert er Vergleichsbilder im lokalen Ordner `tmp`.

## Neue Features & Bedienung

### Kompaktes HUD & Fähigkeiten
Im [Hauptmenü](output/Hauptmenue.png) wählst du mit ↑ und ↓ oder Tab einen Eintrag und bestätigst mit Enter. Karte, Schwierigkeit und Element kannst du mit ← und → oder dem Mausrad ändern. Linksklick schaltet vorwärts, Rechtsklick zurück.

| Hauptmenü auf Frostwacht V2 | Kompaktes HUD mit Fähigkeiten & Perks |
|---|---|
| ![Hauptmenü auf Frostwacht V2](output/Hauptmenue.png) | ![HUD mit Fähigkeiten auf Nuketown](output/HUD-Faehigkeiten.png) |

- **Bewegung:** Halte `Umschalt` für unbegrenzten Sprint. Tippe `C` oder `Strg` für einen **Slide** (1,15 s Cooldown). Mit der `Leertaste` springst du auch aus dem Rutschen ab; für **Bunny-Hops** bei der Landung erneut drücken (Bonus bis 7,5 %).
- **Fähigkeiten** – Unter der Lebensleiste siehst du von links nach rechts den Ladebalken für den Dash (`Q`), die Schockwelle (`G`) und den Slide (`C` oder `Strg`). Ein voller Balken zeigt an, dass die Fähigkeit bereit ist. Der Taktgeber verkürzt die Abklingzeit von Dash und Schockwelle um 30 %.
- **Perks** – Über der Lebensleiste erscheinen bis zu vier Symbole. Sie entsprechen den Leuchtzeichen der Automaten. Doppelpfeil und Kreispfeil stehen für Schnellzug und Ladehilfe, Blitz und Pulslinie für Taktgeber und Regeneration, Kreuz und Aufwärtspfeil für Vitalität und Selbstrettung sowie der pinke Funkenstern für **Funkenschlag**.
- **Funkenschlag** kostet 2.500 Punkte. Ein Nachladevorgang entlädt ein elektrisches Schockfeld im Umkreis. Je leerer das Magazin, desto stärker die Entladung. Die Abklingzeit sinkt mit jedem Karriererang von 4,0 auf bis zu 2,5 Sekunden. Zusätzlich laden sich Elemente schneller auf und Treffer können einen weiteren Elementeffekt auslösen.

| Getränkeautomat „Funkenschlag“ | Elektrisches Nachlade-Schockfeld im Einsatz |
|---|---|
| ![Funkenschlag-Automat mit Tesla-Spulen](output/Funkenschlag.png) | ![Funkenschlag-Schockfeld beim Nachladen auf der Zugbrücke](output/Funkenschlag-Schock.png) |
- **Waffeninspektion** · Mit `I` oder Steuerkreuz links betrachtest du deine Waffe. Erneutes Drücken, Schießen oder Zielen beendet die Animation sofort. Die Taste ist unter „Steuerung & Maus“ frei belegbar.
- **Kampf & Interaktion:** `F` für schnellen Messerhieb, `3` zieht das [Messer](output/Messer.png) (Links: Hieb, Rechts: Stich). `X` oder Mausrad wechseln die Waffe. `E` kauft direkt, `T` wählt das Element an der Schmiede, `M` öffnet die Übersichtskarte. `Tab` zeigt im Koop die Teamübersicht. Unter [Steuerung & Maus](output/Steuerung.png) lassen sich alle Tasten, Empfindlichkeit und Zielfaktor anpassen.
- **Grafik:** Unter `Esc` kannst du zwischen „Hoch“ und „Leistung“ wechseln (Schatten, Schnee, Rauchfahnen, Reflexionen).

### Augmente und Gefahren

Mit `R` oder **Neu würfeln** ziehst du drei neue Karten. Die zwei Versuche gelten für die gesamte Partie. Unter **Karriere → Einsatz** kannst du für 60, 150, 280 und 450 Marken bis zu vier weitere Versuche dauerhaft freischalten.

Nach jeder Runde wählst du mit `1`, `2` oder `3` eine von drei Karten. Die [Übersicht aller Augmente](Augmente.md) zeigt 24 Kartenfamilien mit je fünf Plätzen pro Partie. Gewöhnliche Karten lassen sich stapeln. Jede besondere Variante kannst du pro Familie einmal wählen. Du bekommst genau die beschriebene Wirkung, auch wenn du direkt mit einer legendären Karte einsteigst.

| Seltenheit | Grundchance | Beispiel aus der Familie Hartkern | Schaden einer gefundenen Waffe |
|---|---:|---|---:|
| Gewöhnlich | 55 % | **Hartkern** erhöht den Grundschaden um 10 %. | +0 % |
| Selten | 30 % | **Anbruch** erhöht den Schaden gegen unverletzte Gegner um 35 %. | +8 % |
| Episch | 12 % | **Vollstrecker** erhöht den Schaden gegen Ziele unter 35 % Leben um 50 %. | +16 % |
| Legendär | 3 % | **Schädelbruch** trifft bei einem Kopf-Kill bis zu sechs Gegner in vier Metern für je 90 Schaden. | +28 % |

Nach Runde 1 und jeder fünften Runde wird mindestens ein Angebot selten oder besser ausgewürfelt. Alle fünf Runden steigt die Chance auf Legendär um einen Prozentpunkt auf höchstens 9 %. Die Auswahl bevorzugt andere Familien als in der vorherigen Runde. Ist eine Variante vergriffen, sucht das Spiel eine andere verfügbare Variante. Bei weniger als drei freien Familien ergänzen Versorgungskarten die Auswahl.

Unter **Esc** kannst du deine Karten mit Mausrad, Bild auf/ab oder LB/RB durchblättern. Augmente gelten für die laufende Partie.

| Auswahl vor dem Beginn der fünften Welle | Pausenmenü mit aktiven Augmenten & Zombie-Boni |
|---|---|
| ![Augmente vor dem Beginn der fünften Welle](output/Augmente-Varianten.png) | ![Pausenmenü mit aktiven Augment-Varianten und Zombie-Boni](output/Pause-Augmente.png) |

**Alle fünf Wellen erhalten Zombies und Bosse einen weiteren Bonus bis zum Ende der Partie.** In der Auswahl siehst du den nächsten Bonus. [Neben der Rundenzahl](output/Gefahr.png) und im Pausenmenü stehen die bisherigen Gesamtwerte. Im Koop sind sie für das ganze Team gleich, auch nach einem Wiedereinstieg.

| Zombie-Bonus | Pro Stufe |
|---|---|
| Panzerhaut | +25 % Leben |
| Jagdtrieb | +9 % Lauftempo |
| Blutrausch | +15 % Schaden |
| Raserei | +10 % Schlagtempo |

Die Reihenfolge hängt von der Partie ab. In Welle 20 ist jeder Bonus einmal aktiv, in Welle 40 zweimal. Gleiche Boni addieren sich. Nach Welle 80 bleiben Lauftempo und Schlagtempo bei +36 % und +40 %. Alle fünf Wellen steigen dann abwechselnd Leben und Schaden.

**Schwierigkeit und Punkte** gelten auf allen Karten. Die Trefferzahl bezieht sich auf 100 LP ohne Heilung oder Schutzboni zu Beginn der ersten Runde.

| Schwierigkeit | Gegnerzahl relativ zu Normal | Schaden je Standardschlag | Treffer bis zum K. o. | Basispunkte je Abschuss |
|---|---:|---:|---:|---:|
| Leicht | 80 % | 18,7 LP | 6 | 125 |
| Normal | 100 % | 22 LP | 5 | 100 |
| Schwer | 120 % | 25,3 LP | 4 | 100 |

Für einen Bossabschuss kommen 400 Punkte hinzu. Ein Kopfschuss-Abschuss bringt zusätzlich 25 Punkte vor Kartenboni. Ab Welle 26 steigt das Grundleben pro Welle um einen festen Betrag. Panzerhaut erhöht es weiterhin zusätzlich.

Ein Boss-Schlag kostet auf Normal anfangs 32 LP. Der Schlagabstand beträgt anfangs rund 0,9 Sekunden. Nach einem Treffer schützt dich das Spiel 0,34 Sekunden vor weiterem Schaden. Ohne Perks und Karten setzt die Regeneration nach vier Sekunden ein und heilt 8 LP pro Sekunde.

**Abschüsse heilen zusammen höchstens 6 LP pro Sekunde.** Adrenalin gibt 1 LP pro Rang und Abschuss. Lebenszeichen heilt 3 LP pro Kopf-Kill und Aderlass 4 LP pro Messerkill. Zweiter Wind heilt separat 8 LP pro Dash und Lebensfunke 20 LP pro Schockwelle.

Die erste Elementkarte verstärkt deine Schockwelle. Frost macht Gegner verwundbar, Feuer setzt sie in Brand, Blitz trifft die ganze Gruppe, Druck stößt stärker zurück und Metall ist besonders wirksam gegen Bosse. Weitere Elementränge verstärken diese Wirkung. Stimmt das Schmiedeelement mit deinem gewählten Element überein, lädt die Infusion mit Elementkarte 15 % schneller.

### Waffen-Editor (Gunsmith) & Waffen-Levelsystem
Im **Waffen-Editor** kannst du alle 32 Waffen drehen und zoomen. Abschüsse geben der verwendeten Waffe dauerhaft XP bis **Level 100**. Alte XP und Freischaltungen bleiben erhalten. Es gibt sechs Plätze für Visier, Mündung, Unterlauf, Magazin, Griff oder Schaft und Munition.

**Akimbo** wird für jede der fünf Pistolen auf Level 12 unter **Griff / Schaft** frei. Mit der linken Maustaste (bzw. linkem Trigger) feuerst du die linke Pistole, mit der rechten Maustaste (bzw. rechtem Trigger) die rechte. Beide Pistolen haben getrennte Magazine und laden unabhängig nach – während eine Waffe nachlädt, kannst du mit der anderen weiterfeuern. Die Hüftstreuung steigt um 55 % und die Nachladezeit um 25 %. Andere Waffen erhalten auf Level 12 den Sturmgriff.

Auf Level 35 wird der Wirbeldämpfer frei. Im neuen Munitionsplatz kannst du Hohlspitz (15), Hartkern (25), Hochgeschwindigkeit (45), Überdruck (70) oder Meisterladung (100) auswählen.

Wähle bei einer freigeschalteten Pistole **Als Startwaffe wählen**. Im Bereich **Tarnung** siehst du die Anforderungen der einzelnen Muster. Alle sechs waffenspezifischen Tarnungen ergeben **Gold**. Gold auf allen Waffen einer Klasse ergibt **Diamant**.

| Waffen-Editor mit 3D-Vorschau & Aufsätzen | Gold- und weitere Waffentarnungen |
|---|---|
| ![Waffen-Editor mit 3D-Vorschau](output/Waffen-Editor.png) | ![Gold- und weitere Tarnungen im Waffen-Editor](output/Tarnungen.png) |

[Gestaltungsvorschlag für die Waffenkammer](output/Waffen-Editor-Entwurf-V2.png)

Über **Profil** im Hauptmenü wechselst du zwischen dem Standardprofil und einem separaten Testprofil. Das Testprofil bietet unbegrenzte Marken und alle Tarnungen.

![Akimbo im Spiel](output/Akimbo.png)

### Marken und dauerhafte Upgrades

Eine Niederlage oder **Pause → Partie abrechnen** zahlt zwei Marken je überlebter Runde und eine je zehn Abschüsse aus. Im Hauptmenü und nach der Partie kannst du diese Marken für fünf Ränge pro Verbesserung ausgeben. Die Ränge kosten 6, 14, 28, 45 und 75 Marken.

- **Waffenklassen** erhalten pro Rang 4 % mehr Schaden.
- **Perks** erhalten individuelle Verbesserungen. Sie wirken, sobald du das jeweilige Getränk in einer Partie kaufst.
- **Elemente** werden pro Rang 10 % stärker. Die Verbesserung wirkt mit der entsprechenden Schmiedeinfusion.
- **Einsatz** bietet vier Verbesserungen. Jeder Rang bringt je nach Auswahl 50 zusätzliche Startpunkte, 5 Start-LP, 5 % mehr Munitionsreserve oder 4 % kürzere Dash-Abklingzeit.

Unter **Karriere & Upgrades → Aufgaben** siehst du [Rekorde, Erfolge und Tarnungen](output/Karriere.png). Für 50 Abschüsse und 15 Kopf-Kills gibt es täglich 6 und 4 Marken. Für 30 überlebte Wellen und zwei eigene Bossabschüsse gibt es wöchentlich 20 und 12 Marken. Es zählt die Abrechnung bei Schichtende. Jede Aufgabe zahlt einmal pro Zeitraum aus. Der Tag wechselt um 00 Uhr UTC, die Woche am Montag.

50 Abschüsse in einer Partie schalten **Gletscher** frei, ein Bossabschuss **Glut**. Im Waffen-Editor kannst du eine Tarnung pro Waffe auswählen. Mit **Ohne PaP-Skin** bleibt sie nach dem Schmieden sichtbar.

**Prestige I** ist freiwillig und einmalig ab zehn gekauften Rängen möglich. Die [Vorschau](output/Prestige.png) zeigt vor der Bestätigung, was sich ändert. Du erhältst die Tarnung **Goldader** und setzt alle gekauften Ränge ohne Rückzahlung zurück. Übrige Marken, Waffen-EP, Aufsätze, Startwaffen, Erfolge, Aufgaben, Einstellungen und Rekorde bleiben erhalten. Vor der ersten Übernahme eines älteren Profils legt das Spiel eine separate Kopie `profil.cfg.vor-phase4` an.

Frost und Feuer breiten sich vom Einschlag aus, auch bei einem tödlichen Treffer. Wände blockieren die Ausbreitung. Die Zahlen in der Tabelle gelten für die Schmiedestufen 1, 10 und 20.

| Element | Maximale Ziele | Wirkung |
|---|---|---|
| Frost | 4 / 5 / 6 | Verlangsamt die Gruppe. Folgetreffer verursachen während der Frostnova 15 % mehr Schaden. |
| Feuer | 3 / 4 / 5 | Verursacht 1,8 Sekunden Brandschaden. Das Hauptziel bekommt den stärksten Brand. |
| Blitz | 2 / 3 / 4 weitere | Springt sofort bis zu 4,5 m pro Sprung. Der Schaden sinkt pro Sprung um 18 %. |
| Druck | Alle im Radius | Unterbricht reguläre Nahkampfangriffe und verursacht Flächenschaden an Nachbarn. |
| Metall | 1 / 2 / 3 weitere | Durchschlägt Gegner in einer Linie. |

Die Schmiedeeffekte teilen sich eine Abklingzeit. Ohne Augmente beträgt sie für Frost und Metall 2 Sekunden, für Feuer 2,5, für Blitz 3 und für Druck 3,5 Sekunden. Der Balken unter dem Element zeigt die Bereitschaft an. Waffenwechsel setzen die Wartezeit nicht zurück.

| Aufgaben, Tarnungen und Bestwerte | Dauerhafte Perk-Ränge (inkl. Funkenschlag) |
|---|---|
| ![Aufgaben, Tarnungen und Bestwerte](output/Karriere.png) | ![Karriere-Upgrades für alle sieben Perks inklusive Funkenschlag](output/Karriere-Perks.png) |

### Eigene Musik (MP3-Player)
Du kannst im Hauptmenü und im Spiel deine **eigenen `.mp3`-Dateien** abspielen — einfach neben `Nachtschicht.exe` in `music/` ablegen (Ordner und `LIESMICH.txt` werden automatisch angelegt):

- `music/menu/` → Musik im Hauptmenü, Waffen-Editor, Hilfe & Endbildschirm
- `music/game/` → Standard-Musik im Spiel (alle Karten)
- `music/nuketown/`, `music/frostwacht/`, `music/hafen/` → optional eigene Playlist nur für die jeweilige Karte (fällt auf `music/game/` zurück, wenn leer)
- Alternativ funktionieren auch Einzeldateien direkt in `music/` (`menu.mp3`, `game.mp3`/`ingame.mp3`, `nuketown.mp3`, `frostwacht.mp3`, `hafen.mp3`).

Mehrere Tracks pro Ordner werden zufällig gemischt und überblendet. In den Einstellungen kannst du die Musiklautstärke ändern, den Musikordner öffnen und Titel neu laden. Diese Funktionen sind auch im Pause-Menü verfügbar.

## Infizierte und Spezialangriffe

Treffer an Kopf, Rumpf, Armen und Beinen lösen unterschiedliche Reaktionen aus. Ein verletzter Infizierter kann auch kriechend weiter angreifen. Die Horde nutzt freie Nebenwege, wenn sich Gegner an einer Tür stauen.

- Ab Welle 6 markiert der [Zünder](output/Zuender.png) deine Position mit einem orangefarbenen Kreis. Du hast 1,35 Sekunden, um den Bereich zu verlassen.
- In jeder 30. Welle lädt der [Echogeber](output/Echogeber.png) einen Angriff mit 5,6 Metern Reichweite um sich herum auf. Geh innerhalb von 1,75 Sekunden auf Abstand oder hinter eine feste Wand.

Bei beiden Gegnern unterbricht ein Schuss auf den leuchtenden Brustkern den Angriff und verursacht dreifachen Schaden.

## Karten

Im Hauptmenü wechselt „Karte“ zwischen **Frostwacht**, **Nuketown**, **Hafen** und **Frostwacht V2** (Solo-Rohbau). Mit **Solo starten** beginnt Runde 1. Dein Rekord gilt für die gewählte Karte und Schwierigkeit. Waffen-EP und Aufsätze gelten kartenübergreifend.

In **[Frostwacht V2](output/Frostwacht-V2-Ausbau/README.md)** startest du auf dem befestigten **Brückenkopf** vor der zweibogigen Zugbrücke über einer tiefen Gletscherschlucht. Kaufe das **Burgtor** für 750 Punkte frei, um in Torhaus und Burghof vorzudringen. Erreiche den Strom im Bergfried über die Schmiede im Westen oder die Kapelle im Osten — er öffnet das Fallgitter zur Haupttreppe (alternativ vorab für 1.200 Punkte kaufbar). Der Königssaal hinter dem Stromraum verbindet die Kaserne mit dem Lindenhof (samt dem neuen Automaten **Funkenschlag**). Die Katakomben verbinden beide Seiten unter dem Hof und führen zu den Königsgräbern. Mit `M` siehst du die Taktikkarte der aktuellen Ebene.

![Frostwacht V2: Brückenkopf, Zugbrücke und freikaufbares Burgtor](output/Frostwacht-V2-Brueckenkopf.png)

| Gletscherschlucht, Brückenbögen & Gebirgspass | Burghof mit Brunnen, Bergfried & Sternwarte |
|---|---|
| ![Frostwacht V2 Gletscherschlucht und Zugbrücke](output/Frostwacht-V2-Schlucht.png) | ![Frostwacht V2 Burghof](output/Frostwacht-V2-Burghof.png) |

In **Frostwacht** kannst du vom Burghof durch Zwinger, Ossuarium und Gruft zurück zum Start laufen. Die Schmiede ist von Beginn an offen. Die Rampe unter dem Stern führt zum Torhaus mit dem Hauptschalter. Der Strom versorgt sieben Getränkeautomaten und öffnet zwei Abkürzungen (Galerie ↔ Ostturm, Gruft ↔ Eiskeller). Die [Karte der Festung](output/Windows/Frostwacht.png) zeigt die Startverbindungen.

Frostwacht und Hafen verbinden 16 Bereiche über 25 Wege. In Frostwacht führt ein langer Außenweg vom Westturm zum Zwinger; im Hafen führt der südliche Bogen von Sektor 11 direkt zu Sektor 16.

![Nuketown mit Blick auf den Wendeplatz](output/Nuketown.png)

**Nuketown** ist eine inoffizielle Adaption der 50er-Jahre-Vorstadt für die Zombierunden von Nachtschicht. Am Wendeplatz stehen der Schulbus, der rote Umzugswagen und ein flaches Cabrio mit geschwungenen Chromleisten und Weißwandreifen. Die Ladefläche erreichst du mit einem Sprung von hinten oder von einer der beiden Seiten.

Das mintgrüne und das gelbe Haus erkennst du an den gestreiften Markisen, bepflanzten Fensterkästen und Briefkästen. Drinnen findest du eine Küche mit offenen Geschirrregalen und ein Wohnzimmer mit Röhrenfernseher. Über die Außentreppen und die offenen Fenster im Obergeschoss kannst du der Horde ausweichen. Hinter den Gärten erstreckt sich die Wüste mit dem Wasserturm „SITE B“, Beobachtungstürmen und gestaffelten Sandsteinplateaus.

![Nuketown Übersicht mit Wasserturm, Beobachtungsturm und Nachbarschaft](output/Nuketown-Uebersicht.png)

[Draufsicht](output/Nuketown-Draufsicht.png) · [Ortsschild & Straße](output/Nuketown-Ortsschild.png) · [Nacht](output/Nuketown-Nacht.png) · [Garten & Außentreppe](output/Nuketown-Garten.png) · [Wohnzimmer (Sonne)](output/Nuketown-Wohnzimmer.png) · [Wohnzimmer (Mint)](output/Nuketown-Mint.png) · [Küche](output/Nuketown-Kueche.png) · [Obergeschoss & Wandkauf](output/Nuketown-Fenster.png) · [LKW & Bus](output/Nuketown-Laster.png) · [Umzugswagen](output/Nuketown-Umzugswagen.png) · [Lageplan](output/Windows/Nuketown.png)

Vom Südtor geht es zwischen den Fahrzeugen hindurch oder durch die Gärten. Beide Häuser haben Innen- und Außentreppen sowie je vier springbare Fenster. Der rote Laster hat hinten und beidseitig offene Ladekanten; der Schulbus ist durch die Heck- und Seitentür begehbar. Die Westgarage (Strom) kostet 600 Punkte, Ostgarage (Schmiede) und Feuerwache (Mystery Box) je 950 Punkte.

Pro Partie gibt es acht Wandkäufe (`HK MP5` im Startbereich 10, `Remington 870` in Nuketown in 07, sonst in 13; sechs weitere rotieren). Die sieben Getränkeautomaten (inkl. Funkenschlag) stehen in eigenen Bereichen bzw. in Nuketown in der Feuerwache.

## Resonanzschmiede & Pack-a-Punch-Skins

Schalte den Strom ein und suche auf der Karte (`M`) nach „Schmiede“. Mit `T` wählst du **Frost, Feuer, Blitz, Druck oder Metall**. Mit `E` kaufst du die angezeigte Stufe für deine aktive Waffe. Sie erhält einen neuen Namen, passendes Mündungsfeuer und eigene Treffereffekte.

Im **Waffen-Editor** wählst du für jede Waffe unter **Pack-a-Punch** zwischen **Galaxy** (Standard), **Energierisse**, **Hochspannung** (TITAN-Bunker-Stil mit gegenläufigen Lichtbögen) und **Ohne PaP-Skin**. Über **STIL: HELL / DUNKEL** kannst du auf dem PC direkt zwischen dem leuchtenden Forward+-Look und dem tiefdunklen Obsidian-Stil (bekannt vom Chromebook) umschalten. Mit **Für alle (32)** überträgst du Skin und Stil einmalig auf alle 32 Waffen. Aufsätze bleiben erhalten. Danach kannst du einzelne Waffen wieder individuell gestalten.

In der Vorschau kannst du **Element 1** sowie optional **Overclock 2.** (Dual-Element ab Stufe 11) durchschalten. **Ungeschmiedet** zeigt die normale Waffe und behält deine Skin-Auswahl bei. Die Elemente für die Runde bestimmst du weiterhin an den Schmieden.

Bei **Galaxy** ziehen leuchtende Nebel über die Waffe, bei **Energierisse** laufen Lichtimpulse durch dunkles Metall und bei **Hochspannung** kreuzen sich zwei elektrische Lichtbögen über Reaktor-Metall mit Kupferleiterbahnen. Mit einem aktiven **Overclock-Zweitelement** (`XI–XX`) schalten alle drei PaP-Skins automatisch auf **Dual-Ton** um — inklusive zweifarbigem Mündungsfeuer und wechselnden Leuchtspuren. Die Bilder zeigen die M4 als **Pale Rider XX** mit Energierissen.

Auf **Nuketown** endet die normale Schmiede bei X. Danach übernimmt die Overclock-Schmiede im [Prüflabor](#stationen-und-rundweg). Auf den anderen Karten bietet die normale Schmiede alle 20 Stufen.

| Verbesserung pro Stufe | Schaden | Feuerrate | Magazin und Reserve |
| --- | ---: | ---: | ---: |
| Resonanzschmiede | +20 % | +4 % | +10 % |
| Overclock | +35 % | +6 % | +15 % |

Nach dem letzten Ausbau der jeweiligen Schmiede kostet ein Elementwechsel 2.500 Punkte an der Resonanzschmiede und 5.000 Punkte an der Overclock-Schmiede. [Galerie der Overclock-Skins](output/PaP-Overclock/index.html)

![Resonanzschmiede in Frostwacht](output/Schmiede.png)

| Frost | Feuer | Blitz |
|---|---|---|
| ![Eisblaue Risse](output/Frostanker.png) | ![Glutrote Risse](output/Glutanker.png) | ![Violette Risse](output/Sturmanker.png) |

| Druck | Metall |
|---|---|
| ![Mintgrüne Risse](output/Schallanker.png) | ![Goldene Risse](output/Stahlanker.png) |

## Waffen und Mystery Box

Die Startwaffe ist gewöhnlich. Bei Wandwaffen bleibt die angebotene Seltenheit für die ganze Partie gleich. In der Waffenkammer kannst du deine gekaufte Waffe weiter aufwerten. Die Mystery Box würfelt sie bei jeder Ziehung neu und bietet bessere Chancen auf legendäre Waffen. Die Anzeige zeigt vor der Übernahme die Qualität und den Schadensbonus. Der Bonus multipliziert den Waffenschaden inklusive Aufsätzen, Klassenbonus und Schmiedestufen. Beim Schmieden und Wechseln der Infusion bleibt er erhalten.

Die [Mystery Box](output/Mystery-Box.png) steht in Nuketown in der Feuerwache (08), in Frostwacht und im Hafen in Raum 14. Eine Ziehung kostet 950 Punkte (auch ohne Strom). `E` öffnet die Truhe; die gezogene Waffe schwebt 12 Sekunden darüber und kann mit `E` übernommen werden. Sie zieht aus den Langwaffen, die in dieser Partie an keiner Wand hängen und die du noch nicht trägst.

[Wandkauf](output/Wandkauf.png) · [Getränkeautomat](output/Getraenkeautomat.png) · [Schrotflinte](output/Schrotflinte.png) · [Sturmgewehr](output/Sturmgewehr.png) · [Zielfernrohr](output/Zielfernrohr.png) · [Einstieg](output/Einstieg.png)

## Spiel bearbeiten

In Godot 4.5.1 die Datei [Nachtschicht/project.godot](Nachtschicht/project.godot) importieren und `F5` drücken. Das Projekt verwendet GDScript und Forward+. Alle Szenen werden zur Laufzeit aus `main.tscn` aufgebaut.

| Datei | Aufgabe |
|---|---|
| [titan.gd](Nachtschicht/titan.gd), [titan_targets.gd](Nachtschicht/titan_targets.gd) | Panzertür, Puppenköpfe, Räume, Maschinen und Sicherungen |
| [nuke_cutscene.gd](Nachtschicht/nuke_cutscene.gd), [nuke_launch.gd](Nachtschicht/nuke_launch.gd), [nuke_atmosphere.gd](Nachtschicht/nuke_atmosphere.gd) | Siloklappen, Rakete, Kamera, Rauch, Explosion und Druckwelle |
| career.gd | Marken, Upgraderänge, Aufgaben, Rekorde, Prestige und Profilsicherung |
| augments.gd | Seltenheiten von Waffen und Karten, Zusatzeffekte und Elementboni |
| game.gd, powerups.gd, contracts.gd, exfil.gd | Eingaben, Kampf, Rundenwechsel, Power-Ups, In-Run-Aufträge, Exfiltration, Waffen-EP, Musik-Sync und Profil |
| controls.gd | Konfigurierbare Tastatur- und Maustasten, Empfindlichkeit und Zielfaktor |
| rules.gd | Waffenwerte, Schmiedestufen, Karten, Elemente, Runden und Bosse |
| arsenal.gd, weapon_parts.gd | 32 Waffen-Spezifikationen, Aufsatz-Slots, XP-Fortschritt und 3D-Anbauteile |
| forge.gd, element_effects.gd | Resonanzschmiede, Re-Infusion und Elementeffekte im Kampf |
| town.gd, asset_world.gd, town_pbr.gd, town_daylight.gd, nevada_details.gd, test_vehicles.gd | Nuketown, interaktive Asset-Testwelt (8 Zonen / 91 Exponate), PBR-Materialsets, dynamischer Tagesverlauf, Straßenobjekte, Fahrzeuge, Puppen, Außenkulisse und Lageplan |
| house_exterior.gd, building_exterior.gd, interiors.gd, kitchen_detail.gd, house_plants.gd, flora_mesh.gd, terrain_mesh.gd | Nuketown-Gebäudehüllen, Garagen, Feuerwache, Einrichtung (Variante C), Bepflanzung, Außenflora und Sandsteinfelsen |
| house_objects.gd, building_objects.gd, plant_objects.gd, flora_objects.gd, street_objects.gd, terrain_objects.gd | Vorgebackene Blender-4.5-Modelle für Küche/Möbel, Fassadenleuchten, Pflanzen, Bäume/Kakteen, Straßenhardware und Wüstenfelsen |
| material_library.gd, material_c.gdshader, kitchen_aa.gdshader, siding.gdshader, suburb.gdshader, mesa.gdshader, fallout.gdshader | Variante-C-Materialbibliothek, Kantenglättung, Nuketown-Fassaden, Gelände, Mojave-Bergkette und Himmel |
| yard.gd | Hafen, Tore, Stationen, Beleuchtung und gemeinsame Kartentechnik |
| crossings.gd | Versetzte Bereiche, geschwungene Brücken, Höhen und Weggabelungen |
| courts.gd | Raumumrisse, Böden, Mauern und Nischen für Waffen und Automaten |
| dispenser.gd, cabinet.gdshader | Sieben Getränkeautomaten (inkl. Funkenschlag mit Tesla-Spulen), Glasfront, Beleuchtung und Flaschenausgabe |
| mystery.gd, aurora.gdshader | Truhe, Zufallsauswahl, Waffenanzeige und Abholzeit |
| frost.gd | Bergfestung, Ebenen, Rampen, Tore, Schneefall und Sternwarte |
| routes.gd | Wegfindung für alle drei Karten mit A* und Hindernissen aus den Kollisionsformen |
| alpine.gd, fir.gdshader, ridge.gdshader | Verschneite Tannen, Bergketten und Dunst über dem Tal |
| masonry.gdshader, polar.gdshader | Mauerwerk, Messingeinlagen im Pflaster, Schneedecke und Polarlicht |
| glass.gdshader, standard.gdshader, pennon.gdshader, fire.gdshader | Bleiglas, bewegte Banner, Turmfahnen und flackerndes Feuer |
| dockworks.gd | Hafenkräne, Industrieanlagen, Frachtcontainer und Beschläge |
| actors.gd | Modelle von Waffen und Gegnern, Trefferreaktionen und Bewegung |
| workshop.gd, finish.gdshader | Wiederverwendbare 3D-Modelle, PBR-Oberflächen und animierte Energierisse |
| firearms.gd, guns_compact.gd, guns_heavy.gd, lens.gdshader, muzzle.gdshader | 32 detaillierte Waffenmodelle, Zieloptiken, bewegliche Teile und Mündungsfeuer |
| reload_plan.gd, reload_rig.gd, pistol_motion.gd, magazine_pair.gd | Nachladezeiten, Handbewegungen, Magazinwechsel und Durchladen |
| weapon_motion.gd | Inspektion, Rückstoß, Waffenbewegung beim Laufen, Sprinten und Sliden sowie Absprung und Landung |
| casings.gd | Auswurf, Flug und Aufprall von bis zu 16 wiederverwendeten Hülsen |
| armory.gd, drafts.gd, print.gdshader | Technische Seitenansichten, Wandkäufe und Munitionskisten |
| blade.gd | Messer, Handschuh und Schlaganimationen |
| sculpt.gd | Gemeinsame Geometrie für Körperteile und Waffen |
| shipyard.gdshader, sky.gdshader, vapor.gdshader | Verwitterte Oberflächen, Pfützen, Wolken und Rauchfahnen |
| arrivals.gd, hatch.gdshader | Bodenluken, Sicherheitsabstände, Warnung und Einstiegsanimation |
| sound.gd, weapon_audio/, interaction_audio/ | 32 Waffen- und Hülsenklänge und 28 Effekte für Käufe, Türen, Augments, Maschinen und Bunker als PCM-WAV. Eigener Kanal für die Sirene, räumliche Geräusche und MP3-Musik-Player |
| menu_stage.gd | Animierte Kartenansicht im Hauptmenü sowie 3D-Koop-Lobby für bis zu vier Spieler |
| hud.gd, hud_editor.gd, hud_screens.gd | 3D-Hauptmenü-UI, kompaktes HUD, Level-Up-Karten, Waffen-Editor, Endabrechnung, Übersichtskarte und Ultrawide-Framing |

### Bunker testen

Starte die Tests im Stammverzeichnis des Repositorys mit Godot 4.5. Unter Windows kannst du `godot` durch den Pfad zur ausführbaren Godot-Datei ersetzen.

```sh
godot --headless --path Nachtschicht --script ../tests/titan_unlock.gd
godot --headless --path Nachtschicht --script ../tests/bunker.gd
godot --headless --path Nachtschicht --script ../tests/bunker_machines.gd
godot --headless --path Nachtschicht --script ../tests/interaction_audio.gd
godot --headless --path Nachtschicht --script ../tests/exfil_coop.gd
godot --headless --path Nachtschicht --script ../tests/paket2b_finale.gd
```

## Lokale Prüfung mit PowerShell

Die folgenden Befehle setzen eine lokale Godot-Installation unter `tmp/godot` voraus:

```powershell
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht -- --verify
foreach ($test in 'phase2', 'phase2_combat', 'phase2_routes', 'phase2_fall', 'coop_actions', 'outfit', 'pings', 'phase3', 'phase4', 'phase6', 'augments', 'gameplay_loop', 'profiles_camos') {
    & ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht --script "../tests/$test.gd" -- --verify
    if ($LASTEXITCODE -ne 0) { throw "$test fehlgeschlagen" }
}
& ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe --headless --path Nachtschicht --export-release "Windows Desktop" "../output/Windows/Nachtschicht.exe"
```

Der Schalter `--verify` führt die vollständige automatische Prüfung ohne Profiländerungen aus. Ohne den Schalter startet das Hauptmenü. Die 1.000 Runden beziehen sich auf die Berechnung der Wellen.

### Waffenflächen prüfen

Der optionale [Modelltest](tests/weapon_surfaces.py) benötigt Python mit NumPy und Godot. Er lädt die Waffen ohne Spielerprofil und schreibt seine Messdaten in einen temporären Ordner.

```powershell
python tests/weapon_surfaces.py ./tmp/godot/Godot_v4.5.1-stable_win64_console.exe
```

Der Test prüft 32 Waffen mit je fünf Aufsatzvorgaben aus sechs Richtungen. Er meldet Modelle mit mindestens 25 mehrfach belegten Tiefenwerten im Millimeterraster. Einzelne Treffer an schrägen Kanten sind möglich. Kleine Details, verdeckte Flächen und Überschneidungen während einer Animation erfordern zusätzlich eine Sichtprüfung.

Mit `--motion` prüft der Modelltest zusätzlich in einem eigenen Durchlauf sechs Nachladeposen pro Waffe mit wechselnden Aufsätzen. Der [Armvergleich](tests/arm_comparison.gd) verwendet das mitgelieferte glTF-Modell. Für die Vergleichsbilder muss der Ordner `tmp` existieren.

```powershell
godot --path Nachtschicht --resolution 1280x720 --windowed --disable-vsync --script ../tests/arm_comparison.gd -- --capture
godot --headless --path Nachtschicht --script ../tests/casing_mix.gd
```

Die Windows-Fassung nutzt ausschließlich die Godot-Skripte.
