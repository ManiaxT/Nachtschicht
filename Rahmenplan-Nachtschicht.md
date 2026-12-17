# Nachtschicht

**Rahmenplan für die Vollversion eines Zombie-Roguelites in der Ego-Perspektive**

Arbeitstitel · Spielmechaniken und Produktion · Stand 17. Dezember 2026 · Zielversion 1.0

## 01 / Spielidee und Umfang

Du hast 1.000 Punkte. An der Wand hängt eine Maschinenpistole. Hinter dem Schott blinkt das Zeichen für den Stromraum. Und aus der Kiste könnte eine Waffe kommen, die dich zwanzig Runden lang trägt. Für welche Möglichkeit gibst du deine Punkte aus?

### Das Ziel jeder Partie

Allein überlebst du möglichst viele Runden in einer stillgelegten Küstenanlage. Pumpwerk, Hafen und Leuchtturm sind Teile derselben zufällig erzeugten Karte. Mit jeder geöffneten Tür wächst dein Bewegungsraum. Zugleich kann die Horde dich aus einer neuen Richtung angreifen.

### Von der Referenz zum eigenen Spiel

| Mechanik bei Mortuus | Umsetzung in Nachtschicht |
|---|---|
| Rundenbasierter Überlebenskampf | Zwei wählbare Modi. In „Endlos“ zählt die höchste überlebte Runde. In „Funkspur“ führt ein Rätsel zum entscheidenden Bosskampf. |
| Wechselnde Karte und Stromsuche | Die Karte entsteht bei jedem Start neu. Ein Hauptschalter versorgt die Anlage für den Rest der Partie. |
| Wandwaffen und Zufallskiste | An der Wand sind Modell und Preis bekannt. Die Kiste kann seltene Waffen liefern. Alle Käufe gehen vom eigenen Punktekonto ab. |
| Automaten, Waffenaufstieg und Rundenauswahl | Ein Perk stärkt die Figur. Ein Umbau stärkt die gewählte Waffe. Nach jeder fortgesetzten Runde formt eine kostenlose Karte die weitere Spielweise. |
| Spezialgegner und Trefferzonen | Läufer halten auf den nächsten Schritt des Spielers zu. Ein Beintreffer kann einen Läufer zum Kriechen zwingen. |

### Umfang der Vollversion 1.0

Die spielbare Windows-Fassung bietet eine Karte mit 16 verbundenen Räumen, 32 Waffenvarianten, sechs Perk-Automaten, fünf Elemente und 40 Verbesserungskarten. Die Horde umfasst einen Grundtyp mit mehreren Verhaltensweisen, vier Spezialgegner, zwei wiederkehrende Bosse und einen geheimen Boss.

> Stand der Umsetzung · Die Windows-Fassung läuft offline in Godot 4.5.1. Online-Koop und eine Steam-Veröffentlichung sind geplant. Die angegebenen Werte sind eigene Spielregeln und können sich nach Spieltests ändern.

Die Mechaniken der linken Spalte beschreibt Hamuno auf der [offiziellen Steam-Seite von Mortuus](https://store.steampowered.com/app/3680170/Mortuus/). Ergänzende Beobachtungen zur spielbaren Fassung sind an den jeweiligen Stellen verlinkt.

## 02 / Eine Runde, ein Punktekonto

Punkte sind im laufenden Kampf sofort verfügbar. Wer unter Druck ein Schott öffnet, schafft Platz. Wer stattdessen eine Waffe kauft, muss mit der Horde im bisherigen Raum fertigwerden.

### Vom ersten Schuss bis zur nächsten Runde

1. Starten. Mit 500 Punkten, Dienstpistole, Messer und 100 Lebenspunkten beginnen. Das erste Wandangebot und zwei verschiedene Ausgänge sind vom Start aus sichtbar.
2. Kämpfen und kaufen. Abschüsse bringen je 100 Punkte, ein tödlicher Kopftreffer 25 zusätzlich. Türen, Waffen und Stationen lassen sich auch während einer Welle bedienen. Bei der Waffenauswahl und am Umbau-Menü pausiert der Solokampf.
3. Auswählen. Sobald alle vorgesehenen Gegner besiegt sind, erhält jeder eine persönliche Auswahl aus drei Karten. Eine davon ist kostenlos. Nach einem abschließenden Sieg entfällt die Wahl. Im Solospiel pausiert die Auswahl den Kampf.
4. Vorbereiten. Nach der Wahl bleiben 20 Sekunden für Einkäufe und Positionswechsel. Enter startet früher. Die nächste Runde beginnt am aktuellen Standort.

### Beispielpreise für den ersten Spieltest

| Ausgabe | Punkte | Was du dafür bekommst |
|---|---|---|
| Munition | 200 | An der passenden Wand günstiger nachladen. Vorratsstationen kosten für Pistolen 200 und für andere Waffen 400. |
| Tür oder Schutt | 600 bis 1.400 | Zugang zu einem Raum, einer Station oder einem zweiten Rückweg für alle. |
| Zufallskiste | 900 | Ein Modell wird angeboten. Ablehnen kostet den Einsatz, bewahrt aber die bisherige Waffe. |
| Wandwaffe | 1.000 bis 2.200 | Bekanntes Modell mit voller Munition und günstigem Nachschub am selben Ort. |
| Perk | 1.500 bis 3.000 | Eine persönliche Fähigkeit vom Automaten. Erfordert Strom. |
| Waffenaufstieg | ab 2.500 | Eine Waffe dauerhaft für diese Partie aufwerten. Jede weitere Stufe kostet mehr. |

### So verändert ein Kauf die nächste Runde

Liegt die Kiste nahe dem Start, bieten sich drei Wege. Nach fünf Abschüssen ohne Bonus stehen 1.000 Punkte bereit. Die Maschinenpistole verbraucht alles. Die Kiste lässt 100 übrig. Wer das Schott für 600 öffnet und für 200 die Pistole auffüllt, behält 200 und kommt dem Hauptschalter näher.

> Balancetest · Dieselbe Karte dreimal spielen und jeweils anders einkaufen. Bis Runde 5 müssen alle drei Wege eine realistische Chance bieten, Strom, Nachschub und einen zweiten Fluchtweg zu erreichen.

## 03 / Karte, Türen und Strom

Die Spieler sollen lernen, wie sie sich in einer unbekannten Anlage orientieren. TAB zeigt Räume, offene Verbindungen und Stationen. Eine türkisfarbene Aufschrift am Start markiert den Weg zum Stromschalter. Die Zeit läuft bei geöffneter Karte weiter.

### Beispielkarte aus der Windows-Fassung

![Anlagenplan mit freigeschalteten Wegen und Stationen](output/Windows/Anlagenplan.png)

Helle Flächen zeigen die freigeschalteten Räume. Ein Gang zwischen zwei Räumen erscheint als türkisfarbene Verbindung. Der Pfeil im aktuellen Raum zeigt die Blickrichtung.

### Regeln für die Kartenerzeugung

- Der Grundriss besteht aus einem Raster mit vier mal vier Räumen. Die Kartennummer bestimmt Schotts, Durchgänge, Raumgestaltung, Warenangebot und Orte der Geräte. Tageszeit und Sichtweite variieren.
- Alle Räume sind über freischaltbare Übergänge erreichbar. Am Start stehen Pistolenmunition, eine Wandwaffe und die Zufallskiste. Der Hauptschalter liegt hinter einem Schott für 600 Punkte.
- Gekaufte Türen bleiben offen. Nach dem Einschalten funktionieren Automaten, Werkbänke und Funkempfänger. Kiste und Wandwaffen funktionieren von Beginn an.

### Geplanter Ausbau der Küstenanlage

Die Schleuse soll in einer späteren Ausbaustufe zwei Laufwege verbinden. Nach dem Einschalten des Stroms lässt sie sich kurz fluten, um Verfolger auszubremsen. Für acht Sekunden ist auch der eigene Rückweg gesperrt. Eine Sirene und Bodenleuchten warnen das Team. Solange jemand in der Schleuse steht, kann sie nicht schließen.

> Kartentest · Als Ziel vor Veröffentlichung 1.000 Karten mit gespeicherter Startnummer prüfen. Jeder Pflichtort muss erreichbar bleiben. Bei gesperrter Schleuse müssen Spieler und Gegner ausweichen können. Fehlerhafte Karten verwerfen und ihre Nummer protokollieren.

## 04 / Waffen und Aufstiege

Ein gutes Angebot aus der Kiste kann eine Partie drehen. Wer schon viel in seine Schrotflinte investiert hat, braucht aber einen guten Grund, sie für ein unbekanntes Modell wegzugeben.

### Arsenal und Rollen

| Gruppe | Anzahl | Stärke und Schwäche |
|---|---|---|
| Pistolen und Revolver | 5 | Schnell gezogen, präzise auf kurze Distanz. Wenig Reserve gegen dichte Gruppen. |
| Maschinenpistolen | 6 | Hohe Beweglichkeit, hoher Munitionsverbrauch. |
| Schrotflinten | 5 | Stoppen Angreifer im Türrahmen. Schwach auf Distanz. |
| Sturmgewehre | 6 | Vielseitig. Lange Feuerstöße verziehen. |
| Präzisionsgewehre | 4 | Durchschlagen Reihen, erfordern freie Sicht. |
| Leichte MGs | 3 | Lange Feuerdauer. Beim Nachladen ist Deckung nötig. |
| Spezialwaffen | 3 | Nur aus der Kiste. Ein Druckwerfer etwa stößt Gruppen zurück, braucht aber nach jedem Schuss Zeit. |

### Zwei Waffenplätze und ein Messer

Die erste zusätzliche Waffe belegt den freien Platz. Danach ersetzt ein Kauf die aktive Waffe erst nach Bestätigung. Der Hinweis zeigt den Namen und die Stufe der zu ersetzenden Waffe. Die Kiste bietet das gezogene Modell zehn Sekunden lang exklusiv dem Käufer an.

Das Messer bleibt bei leerer Reserve verfügbar. Sprinten, seitliches Ausweichen, Zielen, Hüftfeuer und schneller Waffenwechsel halten den Kampf beweglich. Ein leeres Magazin braucht länger zum Nachladen als ein angebrochenes.

### Wiederholbarer Aufstieg an der Werkbank

1. Die aktive Waffe einlegen. Während der Auswahl pausiert das Spiel. Die Station zeigt Preis und drei mögliche Umbauten. Bei Abbruch kommt die Waffe unverändert zurück.
2. Pro Stufe 2.500 Punkte plus 1.500 je vorhandener Stufe zahlen. Die ersten drei Käufe kosten somit 2.500, 4.000 und 5.500 Punkte. Die Munition wird aufgefüllt.
3. Jede Stufe erhöht den Schaden um 20 Prozent des Grundwerts. Dazu einen Umbau wählen, etwa engeren Streukegel, größeres Magazin oder Durchschlag. Alle drei Umbauten lassen sich mehrfach wählen.

> Bindung an die Waffe · Ein Wechsel zwischen beiden Plätzen erhält alle Stufen. Beim Ersetzen gehen die Investitionen in dieses Exemplar verloren. Ein späterer Neukauf startet auf Stufe null.

## 05 / Perks, Karten und Elemente

Zwei Spieler können dieselbe Flinte kaufen und sie völlig anders einsetzen. Einer friert die erste Reihe ein. Der andere stößt die Angreifer mit einem Druckstoß von sich weg.

### Was eine Verbesserung verändert

| System | Wie man es erhält | Wie lange es wirkt |
|---|---|---|
| Perk | Gezielt am passenden Automaten kaufen. | Für die Figur bis zum Verlust des Perks oder zum Ende der Partie. |
| Waffenaufstieg | An der Werkbank eine Stufe und einen Umbau kaufen. | Nur für das aufgewertete Exemplar, auch wenn es gerade im zweiten Platz steckt. |
| Rundenkarte | Vor der nächsten Runde eine von drei Karten wählen. | Wirkt auf die Figur oder eine passende Waffenklasse bis zum Ende der Partie. |
| Element | Vor dem Start ein Element ausrüsten. | Bestimmt, welche Elementkarten zusätzlich erscheinen können. |

### Sechs Automaten, vier Plätze

Für 1.500 Punkte gibt es schnelleren Waffenwechsel oder kürzere Nachladezeiten. Für 2.000 gibt es mehr Sprintausdauer oder schnellere Regeneration. Für 3.000 gibt es mehr maximale Lebenspunkte oder eine einmalige Selbstrettung. Sind vier Plätze belegt, ist kein weiterer Kauf möglich. Eine verbrauchte Selbstrettung gibt ihren Platz frei.

### Aus 40 Karten eine Spielweise entwickeln

20 allgemeine Karten verbessern etwa Präzision, Bewegung und Versorgung. Jedes der fünf Elemente steuert vier weitere Karten bei. Pro Partie stehen also 24 verschiedene Karten zur Verfügung. Die Auswahl enthält mindestens eine verfügbare allgemeine Karte und keine doppelten Angebote.

- Feuer entzündet getroffene Gruppen. Frost bremst die vordere Reihe. Blitz springt auf benachbarte Gegner über.
- Druck stößt nahe Gegner zurück. Metall verstärkt den Durchschlag und belohnt gut ausgerichtete Schüsse.
- Karten dürfen mehrere Stufen haben. Jede Wahl erhöht die Stufe der gewählten Karte. Gibt es zu wenige unterschiedliche Angebote, ergänzen Munition, Punkte oder Heilung die Auswahl.

> Beispiel · Mit Frost, Schrotflinte und engem Streukegel wählst du „Kälteschock“. Mehrere Treffer auf ein Ziel bremsen es. „Spröde“ erhöht später den Schaden gegen gebremste Ziele. Ein schnellerer Waffenwechsel hilft, mit dem Gewehr nachzusetzen.

Die Verbindung zwischen Elementwahl und Kartenangebot orientiert sich an der [Systemanalyse von Game Design Lab](https://teemo.dev/game-design/mortuus/systems/economy-and-progression/). Die Effekte und Zahlen oben gehören zum eigenen Entwurf.

## 06 / Horde, Treffer und Schwierigkeit

Jeder neu geöffnete Durchgang verändert die Laufwege. Eine Markierung am Fadenkreuz warnt, wenn ein Gegner sich von hinten oder von der Seite nähert.

### Die Horde reagiert auf die Laufroute

Die Infizierten folgen dem Spieler durch offene Räume. Sobald er einen Raum betritt, berechnet das Spiel die kürzesten Wege dorthin. Im Nahbereich versuchen Läufer, den Spieler abzufangen. Brecher nähern sich seitlich, wenn der Raum dafür ausreicht.

### Vier Spezialgegner und ihre Warnzeichen

| Ab Runde | Verhalten | Gegenmaßnahme |
|---|---|---|
| 3 · Läufer | Ein kurzer Schrei kündigt einen Sprint an. | Seitlich ausweichen oder gezielt die Beine treffen. |
| 6 · Rufer | Beschleunigt mit seinem Ruf die Horde. | Früh ausschalten und Abstand halten. |
| 9 · Kletterer | Fällt von oben auf einen Laufweg. | Den Landeplatz verlassen und dann schießen. |
| 12 · Brecher | Setzt zu einem schnellen Sturmangriff an. | Seitlich ausweichen und die kurze Erholung ausnutzen. |

### Was ein Treffer auslöst

Kopftreffer verursachen doppelten Schaden. Ausreichender Beinschaden zwingt normale Infizierte und Läufer zum Kriechen. Ein schwerer Körpertreffer kann einen Arm kosten und den Nahkampfschaden senken. Durchschlag kann weitere Ziele treffen. Treffer erkennt man an Rückstoß, Partikeln und der Markierung am Fadenkreuz.

### So steigen die Runden an

Im Solospiel starten fünf Gegner. Bis Runde 20 kommen pro Runde vier hinzu, danach zwei bis zur Grenze von 141 pro Runde. Höchstens 30 sind gleichzeitig aktiv. Weitere Gegner rücken über erreichbare Räume nach. Orte außerhalb des Blickfelds und mit Abstand zum Spieler haben Vorrang.

Gewöhnliche Gegner erhalten pro Runde acht Prozent ihrer Startlebenspunkte hinzu. Ab Runde 3 sind zehn Prozent der Horde Spezialgegner. Ab Runde 21 steigt ihr Anteil pro Runde um einen Prozentpunkt auf höchstens 25 Prozent. Leicht senkt die Menge der Horde um 20 Prozent, Schwer erhöht sie um 20 Prozent.

> Test für lange Partien · Auf Normal solo kommen in Runde 1 und 5 jeweils 5 und 21 Gegner. In Runde 10 sind es mit Boss 28, in Runde 20 mit Boss 55. In Runde 50 prüfen, ob Spezialgegner, Nachladen und Laufwege weiterhin Entscheidungen erzwingen.

## 07 / Endlos und Funkspur

Im Hauptmenü wählst du „Endlos“ oder „Funkspur“. Beide starten in Runde 1. Ausrüstung, Karte und Käufe bleiben während des gesamten Durchlaufs erhalten.

### Wann die Partie endet

- Endlos. Spiele ohne feste Rundengrenze bis zur Niederlage oder zum freiwilligen Ausstieg. Der geheime Boss ist optional. Nach seinem Sieg folgen Kartenwahl und nächste Runde. Der Rekord zählt nur vollständig überstandene Runden.
- Funkspur. Entschlüssele den Notruf und besiege den geheimen Boss samt Begleithorde. Der Sieg beendet die Partie mit der letzten Nachricht der Besatzung und der Auswertung.

### Zwei wiederkehrende Gefahren

| Begegnung | Angriff und Warnzeichen | Wie man sie besiegt |
|---|---|---|
| Der Taucher | Kündigt mit einem Brüllen einen geraden Sturmangriff an. | Seitlich ausweichen. Nach dem Ansturm ist er kurz verlangsamt. |
| Die Lotsin | Markiert vor dem Angriff eine rote Gefahrenzone am Boden. | Aus der Spur treten und aus der Deckung zurückschießen. |

Jede zehnte Runde erscheint abwechselnd einer der beiden Bosse. In Bossrunden schrumpft die Begleithorde um ein Drittel. In Runde 15 sind alle Spezialgegner Läufer, in Runde 25 Kletterer. Danach wechseln sich diese Sonderrunden alle zehn Runden ab. Ein Bosskampf hat Vorrang.

### Der Weg zum geheimen Boss

1. Einschalten. Hinter dem Schott mit der Aufschrift „Strom“ den Hauptschalter mit E bedienen. Die Anzeige nennt eine zufällige Reihenfolge der Empfänger A, B und C.
2. Suchen. Die drei Empfänger auf der Karte finden und in der richtigen Reihenfolge aktivieren. Ein Fehler setzt nur die Folge zurück. Die Gegner bleiben aktiv.
3. Antworten. Am Sendemast die Übertragung mit E bestätigen. Der Echogeber ersetzt die nächste Welle mit seiner Begleithorde. Ein regulärer Boss verschiebt sich bei Bedarf um eine Runde.
4. Überleben. Der Echogeber erzeugt einen orangefarbenen Ring. Vor dem Schallstoß mindestens sechs Meter Abstand gewinnen. Danach angreifen. Die Funkspur lässt sich einmal pro Partie lösen.

> Abnahmetest · Rufe den Echogeber für Runde 10. Im Endlosmodus folgt der verdrängte Taucher in Runde 11. Im Modus Funkspur endet das Spiel nach Runde 10 mit dem Sieg.

## 08 / Profil und geplanter Koop

Im Solospiel schaltet jede fünfte überstandene Runde bis Runde 20 eine weitere Startpistole frei. Ob du allein eine Bestmarke jagst oder die Funkspur löst, entscheidest du bei jedem Start neu.

### Aktueller Fortschritt im Einzelspiel

Rekorde werden nach Modus und Schwierigkeitsgrad getrennt gespeichert. Die fünf Elemente sind ab dem ersten Spiel wählbar. Im Hauptmenü kannst du die freigeschaltete Startwaffe wechseln. Punkte, Türen, Waffenstufen, Perks und Karten gelten jeweils für eine Partie.

Die Auswertung zeigt Abschüsse, Rundenzahl und Rekord. Mit Enter beginnst du sofort einen neuen Versuch. Im Benutzerordner von Godot bleibt die Profildatei erhalten.

### Geplanter Koop für zwei bis vier Spieler

| Gilt für alle | Gehört dem einzelnen Spieler |
|---|---|
| Karte, Wetter, Türen, Strom, Schleuse und Funkspur | Punkte, zwei Waffen, Munition, Umbauten, Element, Perks und Karten |
| Gegner, Bossfortschritt und Rundenwechsel | Abschüsse, Unterstützungen, freigeschaltete Startoptionen und persönliche Rekorde |

Die geplante Lobby bietet Einladungen über Steam, öffentliche oder private Partien und eine Bereitschaftsanzeige. Markierungen zeigen Stationen, Gefahren und Hilferufe. Ein Abschuss bringt dem Schützen den vollen Betrag. Wer am selben Ziel Schaden verursacht hat, erhält einmalig 40 Punkte Unterstützung.

### Vorschlag für die Netzwerkregeln

- Pro weiterer Person steigt die Gegnerzahl gegenüber dem Solowert um 70 Prozent. Erst nach allen Änderungen auf ganze Gegner runden. Gleichzeitig aktiv sind höchstens 30, 36, 42 oder 48 Gegner für ein bis vier Personen.
- In der Kartenauswahl haben alle gleichzeitig 30 Sekunden. Bei Zeitablauf gilt die erste Karte. Danach beginnt die gemeinsame Einkaufszeit. Wer vorzeitig fertig ist, kann Stationen markieren.
- Am Boden bleiben 25 Sekunden für eine Rettung. Helfer benötigen drei ungestörte Sekunden. Danach verliert der Gerettete den zuletzt gekauften Perk. Bei Selbstrettung verfällt nur der dafür genutzte Perk.
- Wer ausscheidet, kehrt nach überstandener Welle mit Pistole, Karten und 1.000 Punkten zurück. Waffenstufen und Perks gehen verloren. Sobald niemand mehr kämpfen oder sich selbst retten kann, endet die Partie.

> Orientierung · Die Trennung zwischen persönlichen Käufen und gemeinsamen Türen ist auch im [inoffiziellen Koop-Leitfaden zu Mortuus](https://mortuusgame.com/guides/co-op/) beschrieben. Zeiten, Verluste und Belohnungen sind eigene Testwerte.

## 09 / Grafik, Ton und Bedienung

Nasse Betonwände, hohe Pumpenhallen und Gitterstege geben der Küstenanlage ihren Charakter. Im Spiel muss auf einen Blick klar sein, wo der nächste Ausgang liegt, welcher Automat aktiv ist und aus welcher Richtung der Angriff kommt.

### Farben und Signale

| Farbe | Farbwert | Funktion im Spiel |
|---|---|---|
| Tiefsee | #132831 | Schatten, Wasser und entfernte Wände |
| Stahl | #657D83 | Laufstege, Metallrohre und Geländer |
| Elfenbein | #E9E6D8 | Preise, Wegweiser und Waffensilhouetten |
| Türkis | #42CDB6 | Aktive Geräte mit leuchtendem Schaltsymbol |
| Signalorange | #F87743 | Gefahrenflächen mit Warnstreifen und Alarmton |

### Zielbild für die weitere Produktion

| Paket | Umfang und sichtbare Wirkung |
|---|---|
| Schauplätze | 24 kombinierbare Räume mit korrekten Anschlüssen. Pumpwerk mit Wasserlinien, Hafen mit rostigen Containern, Turm mit wanderndem Licht. Tag, Nacht, klares Wetter und Sturm testen. |
| Figuren | Eigene Arme in der Ego-Perspektive, Grundgegner, vier Spezialgegner und drei Bosse. Eigenständige Silhouetten und Vorwarnungen für jeden Spezialangriff. |
| Waffen | 32 Waffenvarianten mit Zielen, Rückstoß, Nachladen und Wechsel. Erste Aufwertung sichtbar machen. Der Schuss muss exakt mit Ton, Mündungsfeuer und Trefferanzeige zusammenpassen. |
| Treffer | Trefferzonen für Kopf, Rumpf, Arme und Beine. Übergänge zu Kriechen, Taumeln und Fallen. Funken, Blut, Frost und Brand mit begrenzter Effektdichte. |

### Anforderungen an Ton und Bedienung

Rundenzahl und Punkte stehen oben, Leben und Perks unten links, Munition und Waffenstufe unten rechts. Beim Anvisieren einer Station erscheinen Preis, Taste und Wirkung. Im Team kommen Zustand und Entfernung gefallener Spieler hinzu.

Schritte und Spezialangriffe sind räumlich hörbar. Warnlaute senken kurz die Musiklautstärke. Untertitel und Richtungssymbole helfen ohne Ton. Die Tastenbelegung soll anpassbar werden. Sichtfeld, Empfindlichkeit, Helligkeit, Blut, Kamerawackeln und Lichtblitze sollen anpassbar werden.

> Sichttest · In einer stürmischen Nacht müssen Testspieler aus 15 Metern einen Läufer vom Brecher unterscheiden und den Weg zum Stromschalter auch ohne Farbinformation erkennen.

## 10 / Umsetzung und Veröffentlichung

Zuerst muss eine einzige Halle mit zwei Ausgängen, wenigen Zombies und einer Kaufentscheidung funktionieren. Danach wächst das Spiel Schritt für Schritt bis zur vollständigen Steam-Version.

### Entwicklungsstand

Die spielbare Fassung läuft mit Godot 4.5.1 und GDScript. Der Einstieg liegt in Nachtschicht/project.godot. Die Windows-Version startet über Nachtschicht.exe mit der gleichnamigen PCK-Datei im selben Ordner. Das C++-Modul im Ordner Spiel ist eine getrennte Referenz für Rundentests.

### Reihenfolge bis zur Vollversion

| Etappe | Arbeit und Abnahme |
|---|---|
| 01 · Kampfgefühl | Bewegung, Messer, Schusswaffen und Treffer sind in Godot eingebaut. Zehn Minuten laufen, zielen und nachladen, ohne an der Umgebung hängen zu bleiben. |
| 02 · Runden | Die Rundensteuerung berücksichtigt Tod und Nachschub der Gegner. Niederlage, Neustart und beide Ausgänge des geheimen Kampfes testen. |
| 03 · Ökonomie | Punktekonto, Schotts, Strom, Kiste, Automaten, Werkbank und Karteneffekte sind spielbar. Jede Kaufentscheidung aus Abschnitt 02 auf derselben Karte nachspielen. |
| 04 · Koop | Zwei PCs verbinden, dann vier. Der Host bestätigt Treffer, Käufe und Rundenwechsel. Erneuten Beitritt testen. Verlässt der Host die Partie, Ergebnisse sichern und die Gruppe informieren. |
| 05 · Spielwelt | Kartenbau, Licht und Ton an einer Musterhalle prüfen. Alle Räume, Gegner, Waffen, Effekte und die Funkspur fertigstellen. Für externe Inhalte Quellen und Rechte dokumentieren. |
| 06 · Freigabe | Profil, Einführung, Optionen, Menüs und Auswertung ergänzen. Spiel auf einem zweiten PC installieren, aktualisieren und mit vorhandenen Spielständen prüfen. |

### Freigabekriterien

- Beide Modi in jeder Gruppengröße spielen. Eine Stunde Endloskampf mit vier Personen ohne blockierte Runden oder doppelte Käufe. Rekorde nach einem Neustart kontrollieren.
- Auf einem festgelegten Referenz-PC bei 1080p mit 30 aktiven Gegnern solo und 48 im Team 60 Bilder pro Sekunde anstreben. Die langsamsten Szenen messen und Grafikeinstellungen abstufen.
- Vor der Veröffentlichung Abstürze, beschädigte Spielstände und unlösbare Karten beheben. Systemanforderungen, echte Spielszenen, Trailer, Credits, Inhaltsangaben und Supportkontakt vorbereiten.

> Aufwand schätzen · Nach dem ersten fertigen Raum Zeit und Kosten je Waffe, Figur und Raummodul erfassen. Für Netzwerk, Bosse, Bedienung und Fehlersuche eigene Zeitblöcke einplanen.
