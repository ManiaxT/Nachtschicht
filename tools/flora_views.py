"""Build the Vorher/Nachher comparison gallery for Außenpflanzen (Bäume, Kakteen, Büsche & Hecken)."""
from pathlib import Path
import struct

base = Path("output/Flora-C")
views = [
    ("Vorortbaum", "Vorortgürtel · Schattenbäume (Stamm, Äste & 3D-Laubkrone)", "Baeume"),
    ("Saguaro-Kugelkaktus", "Wüstenrand · Saguaro, Kugelkaktus & Kreosotbusch", "Wueste"),
    ("Joshua-Busch", "Wüstenrand · Joshua-Bäume, Rinde, Blattkragen & Büsche", "Wueste"),
    ("Agave-Kugelkaktus", "Südostrand · Mojave-Agave, Kugelkaktus & Saguaro", "Wueste"),
    ("Hecke-Saum", "Haus Mint · Ligusterhecke & trockener Gartensaum", "Baeume"),
    ("Wueste-Panorama", "Wüstenstraße · Gesamtansicht aller Außenpflanzen", "Wueste"),
]

html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nuketown · Außenpflanzen (Blender 4.5 · Variante C)</title>
<style>
*{box-sizing:border-box}body{max-width:1990px;margin:auto;padding:2vw;background:#101a1c;color:#fff4db;font:16px/1.5 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(28px,4vw,48px);letter-spacing:-.04em}h2{font-size:22px}
p,small,figcaption{color:#b4c9c6}figure+figure figcaption{color:#91f5ca}
nav,fieldset{display:flex;align-items:center;gap:12px;flex-wrap:wrap}
nav{position:sticky;top:0;background:#101a1cf7;padding:15px 0;gap:24px;z-index:2}
fieldset{padding:0;border:0;margin:0}label{border-radius:8px;padding:6px 12px;border:1px solid #536c70;cursor:pointer}
input{margin:0;accent-color:#a2e8cf}input:checked+label{background:#a2e8cf;color:#101a1c}
section{padding:16px 0 24px;border-top:1px solid #34514a}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
img{display:block;width:100%;height:auto;border-radius:8px}figcaption{margin:8px 0}
body:has(#Hoch:checked) .Niedrig,body:has(#Niedrig:checked) .Hoch{display:none}
body:has(#Baeume:checked) .Wueste,body:has(#Wueste:checked) .Baeume{display:none}
@media(max-width:780px){div{grid-template-columns:1fr}nav{gap:8px}}
</style><body><small>NACHTSCHICHT · AUSSENPFLANZEN · BLENDER 4.5 &amp; VARIANTE C</small>
<h1>Außenpflanzen: Bäume, Kakteen &amp; Büsche</h1>
<p>Mittag · 960 × 540 · Dieselben Kameras und Instanzpositionen in beiden Durchläufen. Ein Klick öffnet das Original.</p>
<p>In Blender 4.5 modellierte Vorortbäume, 14-rippige Saguaros, Kugelkakteen mit Stachelkämmen, mehrgablige Joshua-Bäume, fleischige Agaven, knorrige Kreosotbüsche sowie asymmetrische Buchsbaum-Hecken.</p><nav>"""

for group, choices in [
    ("Bereich", [("Alle", "Alle"), ("Wueste", "Kakteen, Joshua, Agaven & Büsche"), ("Baeume", "Vorortbäume & Hecken")]),
    ("Profil", [("Hoch", "Hoch (Forward+)"), ("Niedrig", "Niedrig (Chromebook)")]),
]:
    html += f'<fieldset aria-label="{group}">'
    for i, (cid, text) in enumerate(choices):
        checked = "checked" if i == 0 else ""
        html += f'<input type="radio" name="{group}" id="{cid}" {checked}><label for="{cid}">{text}</label>'
    html += "</fieldset>"
html += "</nav>"

for profile in ("Hoch", "Niedrig"):
    for key, title, group in views:
        html += f'<section class="{group} {profile}"><small>{profile}</small><h2>{title}</h2><div>'
        for phase in ("Vorher", "Nachher"):
            src = f"{phase}/{profile}/{key}.png"
            with (base / src).open("rb") as f:
                assert struct.unpack(">II", f.read(24)[16:]) == (960, 540), f"Bad size: {src}"
            html += (
                f'<figure><figcaption>{phase}</figcaption>'
                f'<a href="{src}"><img width="960" height="540" src="{src}" loading="lazy" '
                f'alt="{title} · {profile} · {phase}"></a></figure>'
            )
        html += "</div></section>"

(base / "index.html").write_text(html + "</body></html>", encoding="utf-8")
print("Wrote", base / "index.html")
