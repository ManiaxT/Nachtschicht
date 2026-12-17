# Nachtschicht – Rahmenplan für den weiteren Ausbau

Stand 17. Dezember 2026 · Godot 4.5.1 · Windows · Einzelspieler

**Empfehlung für das nächste Update**  
Die erste Ausbaustufe konzentriert sich auf faire Treffer, verlässliche Gegnerwege und spürbar unterschiedliche Waffen. Wer in Runde 20 fällt, soll verstehen, woher der Angriff kam, wie er sich hätte vermeiden lassen und welche Ausrüstung beim nächsten Versuch helfen könnte.

Dieser Plan ergänzt den ursprünglichen [Rahmenplan](Rahmenplan-Nachtschicht.md). Er berücksichtigt die inzwischen spielbaren Karten Hafen und Frostwacht, Endlos und Funkspur, die neue Anzeige und die frei belegbare Steuerung. Alle folgenden Änderungen sind Vorschläge. Die Bestandsaufnahme beruht auf dem aktuellen Code und den vorhandenen Tests. Neue Spielmessungen stehen aus.

## 1. Was erhalten bleibt

- Wandkäufe und Werkbank funktionieren ohne Bestätigungsfenster. Bei zwei belegten Plätzen muss vor dem Kauf klar sein, welche Waffe verloren geht.
- Die Bildmitte bleibt für Gegner und Visier frei. Hinweise beziehen sich auf die tatsächlich belegten Tasten.
- Neue Gegner kündigen sich an. Die Mindestabstände von 6 Metern vor dem Spieler, 7 Metern im rückwärtigen Bereich und 10 Metern direkt hinter ihm gelten auch für neue Einstiegstypen.
- Rutschen, schneller Messerhieb und gezogenes Messer bleiben eigenständige Aktionen. Bestehende Rekorde, Freischaltungen und Einstellungen bleiben bei Updates erhalten.
- Beide Karten bleiben in beiden Modi spielbar. Die Funkaufgabe bleibt im Endlosmodus freiwillig.

## 2. Die nächsten fünf Ausbaustufen

| Reihenfolge | Schwerpunkt | Ergebnis für den Spieler | Aufwand |
|---|---|---|---|
| 1 | Fehler und Fairness | Karten halten ihre Versprechen, Deckung und Laufwege sind verlässlich | Mittel |
| 2 | Waffen und Treffer | Schon an Bewegung, Klang und Trefferreaktion ist die Waffenklasse erkennbar | Mittel bis groß |
| 3 | Gegner und Karten | Gegner erzwingen unterschiedliche Entscheidungen, jede Karte hat eigene taktische Möglichkeiten | Groß |
| 4 | Endlosmodus und Fortschritt | Auch späte Runden bieten neue Entscheidungen, lange Partien lassen sich unterbrechen | Groß |
| 5 | Feinschliff und Veröffentlichung | Stabile Bildrate, verständliche Optionen, geprüfte Spielstände und Windows-Pakete | Mittel bis groß |

Die Aufwände sind relative Schätzungen. Bildrate, Rundendauer und Fehler werden schon ab Stufe 1 erfasst. Nach jeder Stufe steht eine separat spielbare Windows-Fassung.

## 3. Stufe 1 – Fehler und Fairness

| Beobachtung im aktuellen Stand | Geplante Arbeit | Abnahme |
|---|---|---|
| „Erste Hilfe“ verspricht +15 maximales Leben, die Spiellogik addiert +5. | Wert und Beschreibung aus derselben Quelle beziehen. Die Ersatzkarte „Medikament“ separat mit +5 behandeln. | Bei 100 maximalen Lebenspunkten ergibt die erste Wahl 115, die zweite 130. Beide Male wird vollständig geheilt. |
| „Fernwirkung“ gilt laut Text ab 10 Metern, die Abfrage greift erst oberhalb von 10 Metern. | Alle Karten und Perks auf Grenzwerte, Stapelung und Kombinationen prüfen. | Automatische Vergleiche bei 9,99, 10 und 10,01 Metern sowie auf Stufe 1 und 5. |
| Frostwacht verwendet Hindernisse für die Wegsuche. Der Hafen führt Gegner vor allem über Raumzentren und Türöffnungen. | Kollisionen und Sichtprüfung für beide Karten vereinheitlichen. Problemstellen an Rampen, Kisten, geschlossenen Türen und Kaufstationen nachstellen. | Keine Treffer durch geschlossene Türen im Prüflauf. Kein Zombie bleibt nach Öffnen eines Weges unerreichbar. |
| Die größte Schrotflinte, das Messer und die Pistole beanspruchen unterschiedlich viel Platz im Blickfeld. | Die im Screenshot gezeigte Rampenstelle als dauerhaften Kameratest aufnehmen. Beide Blickrichtungen, Zielen, Rutschen, Nachladen und Messerwechsel prüfen. | Vergleichsbilder zeigen durchgehende Brüstungen und keine abgeschnittenen Waffenteile in den geprüften Situationen. |
| Die 1.000 berechneten Wellen decken nur „Normal“ ab. | Alle drei Schwierigkeitsgrade, Bossverschiebungen und Missionssiege prüfen. Echte Partien getrennt protokollieren. | Für jede Kombination aus Karte, Modus und Schwierigkeit liegt ein Testprotokoll vor. |

**Der erste Meilenstein ist erreicht, wenn die bekannten Abweichungen behoben sind.** Für weitere Fehler enthält jedes Protokoll Karte, Kartennummer, Runde, Ausrüstung, Position und eine kurze Beschreibung des Auslösers.

## 4. Stufe 2 – Waffen, Treffer und Ton

Die vorhandenen 32 Waffen reichen für die nächste Ausbaustufe. Zuerst werden die Riff MP, die Schrotflinte Brandung und die Pistole Möwe 9 als Vergleichsgruppe überarbeitet.

| Waffe | Gewünschtes Spielgefühl | Geplante Änderungen |
|---|---|---|
| Möwe 9 | Kontrollierte Kopftreffer sparen Munition | Kurzer Rückstoß, schnelle Rückkehr ins Ziel, deutliches Geräusch beim letzten Schuss |
| Riff MP | Beweglich bei engem Gegnerkontakt | Sofortiger erster Schuss bei bereiter Waffe, gut kontrollierbare kurze Feuerstöße, zunehmende Streuung bei langem Dauerfeuer |
| Brandung | Eine Lücke in die Horde schießen | Kräftige Trefferreaktion, wirksamer Nahbereich, sichtbares Durchladen, unterbrechbares Nachladen einzelner Patronen |

**Treffer und Animation.** Kopf, Oberkörper und Beine sollen beim Treffer unterschiedlich reagieren. Trefferzonen werden mit kriechenden, aufsteigenden und taumelnden Modellen verglichen. Ein unterbrochener Ladevorgang darf keine Munition erzeugen oder vernichten.

**Ton und Orientierung.** Schritte, Rufe und Angriffsgeräusche räumlich platzieren. Die Lautstärke hinter geschlossenen Toren verringern. Luke, Treffer und leeres Magazin erhalten klar unterscheidbare Signale. Getrennte Lautstärkeregler für Effekte und Umgebung vorsehen.

**Prüfung.** Mit jeder Vergleichswaffe auf 3, 10 und 20 Meter spielen. Schüsse bis zum Abschuss, Magazinverbrauch, Nachladezeit und Zeit bis zum nächsten präzisen Treffer erfassen. Feuerrate wie bisher bei 30, 60 und 120 Simulationsschritten prüfen. Erst nach diesem Vergleich die übrigen Klassen anpassen.

## 5. Stufe 3 – Gegner und Karten

### Gegner mit erkennbaren Rollen

- **Kletterer** nutzen ausgewählte Mauern und Galerien. Im aktuellen Stand fehlt ihnen eine eigene Kletterroute. Kratzgeräusche, sichtbare Hände und eine kurze Landung kündigen sie an. Ist die Landestelle blockiert, wird der Einstieg verschoben.
- **Rufer** holen nach einem hörbaren Ruf Verstärkung. Der Ruf lässt sich durch gezielte Treffer unterbrechen. Verstärkung nutzt dieselben sicheren Einstiege wie die normale Horde.
- **Brecher** kündigen den Ansturm mit einer deutlichen Körperbewegung an. Nach einem Aufprall auf eine Mauer entsteht ein kurzes Angriffsfenster.
- **Horden** verteilen sich auf tatsächlich offene Wege. Ein Teil der Gruppe darf den längeren Weg um den Brunnen nehmen. Verfolger bleiben sichtbar in der Welt und wechseln ihre Position durch Laufen.

### Eine eigene Mechanik pro Karte

**Frostwacht – die Glocke der Kapelle.** Nach Einschalten des Stroms lässt sich die Glocke einmal pro Runde läuten. Nahe normale Zombies folgen dem Klang für einige Sekunden. Der Spieler gewinnt Zeit, zieht die Gruppe jedoch auf den Weg zur Kapelle. Ein schwingendes Seil und der ausklingende Ton zeigen die Wirkungsdauer. Bosse bleiben unbeeinflusst.

**Hafen – die Flutschleuse.** Eine Schleuse verlangsamt Verfolger im Durchgang und versperrt vorübergehend einen Rückweg. Sirene und Bodenleuchten warnen vor dem Schließen. Die Steuerung verweigert die Aktivierung, wenn jemand im Tor steht oder der letzte Rückweg blockiert würde.

**Prüfung.** Jede Mechanik muss einen gefährlichen Moment entschärfen können und eine erkennbare Folge haben. Drei Situationen je Karte prüfen – beim ersten Freischalten, mit dichter Horde und während einer Bossrunde. Beide Karten bleiben auch ohne Aktivierung abschließbar.

## 6. Stufe 4 – Endlosmodus und Fortschritt

Die Gegnerzahl ist bereits begrenzt. Die Lebenspunkte steigen dagegen pro Runde um acht Prozent des Ausgangswerts. Ein normaler Infizierter hat damit in Runde 1 rund 86 Lebenspunkte, in Runde 50 rund 423 und in Runde 100 rund 767. Vor einer Änderung muss der tatsächliche Waffenschaden mit Aufstiegen und Karten dagegen gemessen werden.

1. **Späte Runden abwechslungsreicher gestalten.** Ab Runde 15 gelegentlich eine angekündigte Sonderwelle einsetzen. Beispiele sind ein Vorstoß schneller Läufer oder ein Angriff über die Galerien. Keine ungewarnten Einstiege und keine gleichzeitige Überlagerung mit einem Missionsboss.
2. **Kartenkombinationen ausbauen.** Die erste Kombination verbindet Frost und Messer. Ein Messerstich gegen einen gebremsten Gegner löst beim Abschuss einen kleinen Kältering aus. Danach eine zweite Kombination für Schrotflinten und Druck testen. In der Auswahl sichtbar machen, welche Voraussetzungen bereits erfüllt sind.
3. **Partien fortsetzen.** Nach der Kartenwahl einen lokalen Speicherpunkt anbieten. Karte, freigeschaltete Wege, Strom, Funkschritte, Waffen, Verbesserungen, Ressourcen und nächste Welle müssen übereinstimmen. Speicherstand mit Versionsnummer und Sicherungskopie schreiben. Nach einer regulären Niederlage darf die Partie nicht erneut fortgesetzt werden.
4. **Rundenabschluss verbessern.** Todesursache, erreichte Runde, Spielzeit, Lieblingswaffe und persönliche Bestleistung anzeigen. Eine Taste startet mit derselben Kartennummer neu, eine weitere erzeugt eine neue Partie.

**Balancetest.** Auf derselben Karte drei Kaufwege vergleichen – zuerst Strom, zuerst SMG, zuerst Schrotflinte. Für Runde 5, 10, 20, 35 und 50 jeweils Rundendauer, Munitionskäufe, Restpunkte und Todesursachen festhalten. Wenn nur ein Kaufweg dauerhaft funktioniert, zuerst Preise oder Nachschub prüfen.

## 7. Stufe 5 – Feinschliff und Veröffentlichung

- **Grafik.** Hand- und Nachladeanimationen verbessern, wiederholte Baum- und Mauerformen variieren, Lichtquellen und Schatten auf beiden Grafikstufen prüfen. Warnlichter und Gegnerkonturen müssen auch im Schneefall erkennbar bleiben.
- **Bedienung.** Sichtfeld, HUD-Größe, Kamerawackeln, Mündungsblitz sowie Halten oder Umschalten beim Zielen anbieten. Alle Hinweise müssen mit geänderten Tasten und dem Controller lesbar bleiben.
- **Leistung.** Als vorläufiges Ziel 60 Bilder pro Sekunde bei 1080p auf dem vorhandenen Testrechner ansetzen. Den Durchschnitt und die langsamsten Einzelbilder bei 30 aktiven Gegnern, Schneefall, Schrotfeuer und Ketteneffekten messen. Das Ziel ist noch kein gemessenes Ergebnis.
- **Langzeittest.** Mindestens ein 60-Minuten-Lauf pro Karte, dazu echte Bosskämpfe, mehrere Neustarts und ein Test mit älterem Profil. Speicherverbrauch und Ruckler beim Öffnen von Toren und beim Waffenwechsel erfassen.
- **Auslieferung.** Die gepackte Windows-Version aus einem frischen Ordner starten. Kauf, Änderung einer Taste, Speichern, Neustart und Fortsetzen prüfen. Anleitung, Kartenbilder und ZIP gemeinsam aktualisieren.

## 8. Spätere Entscheidungen

Online-Koop ist im ursprünglichen Entwurf vorgesehen. Die Windows-Version ist aktuell für einen Spieler ausgelegt. Vor einem Koop-Ausbau müssen gemeinsame Türen, Kaufrechte, Punkte, Wiederbelebung und Kartenwahl bei laufendem Kampf festgelegt werden. Diese Entscheidung gehört vor die endgültige Ausarbeitung des Speichersystems, falls Koop bereits zur ersten Veröffentlichung gehören soll.

Eine dritte Karte und zusätzliche Waffenklassen folgen erst, wenn die beiden vorhandenen Karten im Langzeittest überzeugen. Der nächste konkrete Arbeitsschritt ist Stufe 1 mit den Kartenwerten, der Rampenprüfung und dem Vergleich der Gegnerwege auf beiden Karten.
