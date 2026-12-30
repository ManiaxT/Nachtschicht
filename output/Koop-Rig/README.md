# Nachtschicht · Mitspieler

[Vergleich mit Einzelbildsteuerung](index.html) · [MP4 mit halber Geschwindigkeit](Vergleich.mp4) · [Blender-Datei](Team.blend)

## Aufbau

In Blender enthält die Armatur **Team** 22 Knochen. **Suit.High** ist sichtbar. Zum Prüfen von **Suit.Low** im Outliner die hohe Stufe ausblenden und die niedrige einblenden. Beide verwenden dieselbe Armatur. Die Gelenke lassen sich im Pose-Modus bewegen. Einheiten sind Meter.

Die Laufzeit setzt die Figur aus dem gewichteten Anzug, Helm, Maske, Weste und den beweglichen Handschuhen zusammen. Der [Godot-Code](../../Nachtschicht/partner_rig.gd) berechnet die Pose aus Bewegungsrichtung, Geschwindigkeit, Blickwinkel und den Waffenereignissen. Die Hände verwenden die vorhandenen Finger-Rigs. Ausrüstung und Animationen erscheinen im Spiel. Die Blender-Datei enthält keine gebackenen Animationsclips.

## Herstellung

Der [Generator](../../tools/build_partner.py) lief in der Codex Cloud mit dem Blender-Python-Modul 4.5.18. Die Prüfung nach dem Wiederöffnen umfasste beide Detailstufen, Knochenhierarchie, Gewichte, einzelne 45°-Beugungen an beiden Knien und Ellenbogen sowie Rückkehr in die Ruhepose.

Die mitgelieferte Datei wurde lokal mit Blender 4.5.18 aus demselben Generator neu erzeugt. Der SHA-256-Wert des JSON-Exports mit Mesh, Gewichten, Materialpalette und Knochen war in beiden Läufen identisch.

`9be74bd0c7537c0f1b767e5ea50ab574940ba6dbf7325c57461d1f1f92bce2e3`

Die folgenden Befehle laufen vom Repository-Stamm aus. Die ersten beiden überschreiben die generierte Blender-Datei und die Godot-Ressource.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_partner.py
godot --headless --path Nachtschicht --script ../tools/import_partner.gd
godot --headless --path Nachtschicht --script ../tests/partner_motion.gd
```

## Aufnahmen

[Aufnahmeskript](../../tests/partner_views.gd) mit festem Zeitschritt von 20 ms, Bildausgabe bei jedem zweiten Schritt. Die beiden Figuren erhalten dieselben simulierten Koop-Daten. Die Kamera folgt jeweils dem Figurenursprung. Bei der Nahaufnahme steht die Stützhand im Mittelpunkt. Die Kamera zeigt dabei nur einen Teil des Laufs.

| Szene | Bildpaare | Beginn im MP4 |
| --- | ---: | ---: |
| Laufen und Sprint | 75 | 0,00 s |
| Magazinwechsel | 66 | 6,00 s |
| Rutschen, Zielen und Schießen | 65 | 11,28 s |

Links steht der Stand `ee14b82`, rechts das neue Rig. Beide Seiten nutzen die M4A1, das Standardoutfit, die hohe Figurendetailstufe und das Chromebook-Projekt mit Godot 4.5 im Compatibility-Renderer. Für entfernte Waffen gilt auf beiden Seiten die reduzierte Geometrie aus Phase 1. Keine Zwischenbilder oder KI-generierten Posen.

Für neue Aufnahmen im jeweiligen Projekt das Skript mit `--disable-render-loop --fixed-fps 50` und dem absoluten Zielordner nach `--` starten. [Videowerkzeug](../../tools/partner_video.py) mit Python, Pillow und FFmpeg ausführen, sobald die Bilder unter `tmp/phase2-before` und `tmp/phase2-final` liegen.

Die Griffprüfung vergleicht Handgelenke und Handschuhursprünge. Für den Boden wertet sie zusätzlich verformte Mesh-Punkte an 90 Zeitpunkten je Detailstufe aus. Vereinfachte Prüfvolumen im Oberkörper und Kopf erkennen tiefe Überschneidungen des Schafts bei drei Waffen. Einzelne Stofflagen, Finger und alle Aufsatzkombinationen erfordern weiterhin eine Sichtprüfung.
