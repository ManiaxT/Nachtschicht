"""Build the Vorher/Nachher comparison gallery for Fassaden & Gebäudeteile (Variante C)."""
from pathlib import Path
import struct

base = Path("output/Fassaden-C")
views = [
    ("Mint-Strasse", "Haus Mint · Straße & Veranda", "Haeuser"),
    ("Mint-Ecke", "Haus Mint · Ecke, Rahmen & Dach", "Haeuser"),
    ("Mint-Garage", "Westgarage · Anschluss & Tor", "Garagen"),
    ("Mint-Treppe", "Haus Mint · Rücktreppe & Holzrichtung", "Haeuser"),
    ("Sonne-Strasse", "Haus Sonne · Straße & Veranda", "Haeuser"),
    ("Feuerwache-Front", "Feuerwache · Front, Tore & Hardware", "Feuerwache"),
    ("Feuerwache-Seite", "Feuerwache · Seitenwand, Gesims & Sockel", "Feuerwache"),
    ("Wendeplatz-Nacht", "Wendeplatz · Nachtlesbarkeit (Referenz Entwurf 3)", "Feuerwache"),
]

html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nuketown · Fassaden &amp; Gebäudeteile (Variante C)</title>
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
body:has(#Haeuser:checked) .Garagen,body:has(#Haeuser:checked) .Feuerwache{display:none}
body:has(#Garagen:checked) .Haeuser,body:has(#Garagen:checked) .Feuerwache{display:none}
body:has(#Feuerwache:checked) .Haeuser,body:has(#Feuerwache:checked) .Garagen{display:none}
@media(max-width:780px){div{grid-template-columns:1fr}nav{gap:8px}}
</style><body><small>NACHTSCHICHT · SCHRITT 1 · VARIANTE C</small>
<h1>Fassaden, Garagen &amp; Feuerwache</h1>
<p>Mittag &amp; Nacht · 960 × 540 · Dieselben Kameras in beiden Durchläufen. Ein Klick öffnet das Original.</p>
<p>Variante C für Fassaden, Mauerwerk, Glas, Rahmen, Treppenholz sowie übertragene Architekturregeln auf Garagen und Feuerwache.</p><nav>"""

for group, choices in [
    ("Bereich", [("Alle", "Alle"), ("Haeuser", "Häuser"), ("Garagen", "Garagen"), ("Feuerwache", "Feuerwache & Nacht")]),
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
