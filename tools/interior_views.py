"""Validate the interior captures and build an offline comparison gallery."""
from pathlib import Path
import struct

base = Path("output/Interieur-C")
views = {"Sofa": "Sofa und Polster", "Telefon": "Telefon und Keramiktasse",
         "Fernseher": "Fernseher", "Regal": "Bücherregal und Raumteiler",
         "Obergeschoss": "Obergeschoss", "Anlage": "Hi-Fi-Anlage"}
html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Mint und Sonne · Innenräume C</title>
<style>
body{background:#121c1d;color:#fff4df;font:16px/1.5 system-ui;margin:auto;max-width:1940px;padding:3vw}
h1{font-size:clamp(28px,4vw,48px);letter-spacing:-.04em;margin:0}h2{font-size:30px}
h3{margin:0 0 8px}article{padding:18px 0;border-top:1px solid #405253}
a,small,figcaption{color:#97dec9}a{margin-right:20px}figure,figure a{margin:0}
img{display:block;width:100%;height:auto;border-radius:6px;margin-top:8px}
div{display:grid;grid-template-columns:1fr 1fr;gap:14px}
nav{position:sticky;top:0;padding:12px 0;background:#121c1df5}section{scroll-margin:60px}
@media(max-width:740px){div{grid-template-columns:1fr}}
</style>
<body id="top"><small>NACHTSCHICHT · VARIANTE C</small>
<h1>Wohnzimmer und Obergeschosse</h1>
<p>Mittag · 960 × 540 · Gleiche Kameraposition auf beiden Grafikstufen. Ein Klick öffnet das Original.</p>
<nav><a href="#Mint">Haus Mint</a><a href="#Sonne">Haus Sonne</a><a href="#top">Nach oben</a></nav>"""
for house in ("Mint", "Sonne"):
    html += f'<section id="{house}"><h2>Haus {house}</h2>'
    for key, title in views.items():
        html += f'<article><h3>{title}</h3><div>'
        for profile in ("Hoch", "Niedrig"):
            src = f"{profile}/{house}-{key}.png"
            with (base / src).open("rb") as stream:
                assert struct.unpack(">II", stream.read(24)[16:]) == (960, 540)
            html += f'<figure><figcaption>{profile}</figcaption><a href="{src}"><img width="960" height="540" src="{src}" loading="lazy" alt="{house} · {title} · {profile}"></a></figure>'
        html += "</div></article>"
    html += "</section>"
(base / "index.html").write_text(html + "</body></html>", encoding="utf-8")
