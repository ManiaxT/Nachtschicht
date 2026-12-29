"""Build the HTML inspection gallery for the Nuketown Asset-Testwelt."""
from pathlib import Path
import struct

base = Path("output/Asset-Welt")
views = [
    ("00-Uebersicht", "Gesamtübersicht · Alle 8 Zonen auf der Nevada-Ausstellungsfläche"),
    ("01-Vegetation-Flora", "Zone 1A · Außenflora (Baum, Saguaros, Kugelkaktus, Joshua-Bäume, Büsche)"),
    ("01b-Vegetation-Garten", "Zone 1B · Gartenpflanzen (Hecke, Trockenbeet, Eingangsbeete, Blumenkästen, Topf)"),
    ("02-Felsen-Materialien", "Zone 2 · Wüstenfelsen (1× & 1,6×) sowie PBR-Boden- & Fassadenmuster"),
    ("03-Strasse-Architektur", "Zone 3A · Laternen, Strommast/Trafo, Ortsschild/Sputnik, Veranda, Eingang, Markise, Radar"),
    ("03b-Strasse-Nah", "Zone 3B · Nahbereich (Briefkästen, Tonne, Schlauchrolle, Hydrant, Bordstein, Blender-Leuchten, Fässer)"),
    ("04-Fahrzeuge", "Zone 4 · 1950er-Fuhrpark (Schulbus, Umzugswagen, Feuerwehrauto, Limousinen, Cabrio)"),
    ("05-Garten-Feuerwache", "Zone 5 · Terrassen-Sets, Schaukel & offene Feuerwache-Innenausstattung"),
    ("06-Innenraeume-Moebel", "Zone 6 · Wohnzimmer, Röhren-TV (CRT), Bücherregal, Raumteiler, OG-HiFi & Küchen (Variante C)"),
    ("07-Spielobjekte", "Zone 7 · 7 Perk-Automaten, Schmiede (PaP), Mystery Box (Zu/Offen), Waffenwand, Power-Ups & Exfil"),
    ("08-Figuren-Zombies", "Zone 8 · 1950er-Mannequins & alle 12 Zombie-Archetypen nebeneinander"),
    ("09-Nacht-Inspektion", "Nacht-Umschaltung (Entwurf 3) · Beleuchtung & Lesbarkeit bei Nacht"),
    ("10-HUD-Ansicht", "Live-HUD · Zonen-Banner, Exponat-Inspektor & Steuerungsleiste"),
]

html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nuketown · Asset-Testwelt (Inspektions-Galerie)</title>
<style>
*{box-sizing:border-box}body{max-width:1990px;margin:auto;padding:2vw;background:#101a1c;color:#fff4db;font:16px/1.5 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(28px,4vw,48px);letter-spacing:-.04em}h2{font-size:21px}
p,small,figcaption{color:#b4c9c6}
section{padding:16px 0 24px;border-top:1px solid #34514a}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
img{display:block;width:100%;height:auto;border-radius:8px}figcaption{margin:8px 0;color:#91f5ca}
@media(max-width:780px){div{grid-template-columns:1fr}}
</style><body><small>NACHTSCHICHT · NUKETOWN · ASSET-TESTWELT</small>
<h1>Asset-Testwelt (Alle 8 Zonen)</h1>
<p>Hoch (Forward+) &amp; Niedrig (Chromebook / OpenGL) · 960 × 540 · Startbar direkt im Hauptmenü über <b>ASSET-WELT</b> oder per <code>--asset-world</code>.</p>"""

for key, title in views:
    html += f"<section><h2>{title}</h2><div>"
    for profile in ("Hoch", "Niedrig"):
        src = f"{profile}/{key}.png"
        p = base / src
        if p.is_file():
            with p.open("rb") as f:
                w, h = struct.unpack(">II", f.read(24)[16:])
            html += (
                f'<figure><figcaption>{profile} ({w}×{h})</figcaption>'
                f'<a href="{src}"><img width="{w}" height="{h}" src="{src}" loading="lazy" alt="{title} · {profile}"></a></figure>'
            )
    html += "</div></section>"

(base / "index.html").write_text(html + "</body></html>", encoding="utf-8")
print("Wrote", base / "index.html")
