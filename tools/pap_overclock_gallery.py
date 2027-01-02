"""Build the HTML side-by-side gallery for PaP/Overclock skins and TITAN bunker machines."""
from pathlib import Path
import struct

base = Path("output/PaP-Overclock")
views = [
    ("02-Galaxy-Dual-Hell", "Galaxy Dual · STIL: HELL (Frost + Feuer)"),
    ("02b-Galaxy-Dual-Dunkel", "Galaxy Dual · STIL: DUNKEL (Frost + Feuer)"),
    ("04-Energierisse-Dual-Hell", "Energierisse Dual · STIL: HELL (Feuer + Blitz)"),
    ("04b-Energierisse-Dual-Dunkel", "Energierisse Dual · STIL: DUNKEL (Feuer + Blitz)"),
    ("06-Hochspannung-Dual-Hell", "Hochspannung Dual · STIL: HELL (Frost + Feuer)"),
    ("06b-Hochspannung-Dual-Dunkel", "Hochspannung Dual · STIL: DUNKEL (Frost + Feuer)"),
    ("08-Ego-Hochspannung-Hell", "Ego · Hochspannung Dual · STIL: HELL"),
    ("08b-Ego-Hochspannung-Dunkel", "Ego · Hochspannung Dual · STIL: DUNKEL"),
    ("01-Galaxy-Mono", "01 · Galaxy · Mono (Stufe X · Frost)"),
    ("02-Galaxy-Dual", "02 · Galaxy · Dual-Ton (Stufe XX · Frost + Feuer)"),
    ("03-Energierisse-Mono", "03 · Energierisse · Mono (Stufe X · Feuer)"),
    ("04-Energierisse-Dual", "04 · Energierisse · Dual-Ton (Stufe XX · Feuer + Blitz)"),
    ("05-Hochspannung-Mono", "05 · Hochspannung · Mono (Stufe X · Frost)"),
    ("06-Hochspannung-Dual-FrostFeuer", "06 · Hochspannung · Dual-Ton (Stufe XX · Frost + Feuer)"),
    ("07-Hochspannung-Dual-BlitzMetall", "07 · Hochspannung · Dual-Ton (Stufe XX · Blitz + Metall)"),
    ("08-Ego-Hochspannung-Dual", "08 · Ego-Perspektive · Hochspannung Dual-Ton (Frost + Feuer)"),
    ("09-Ego-Galaxy-Dual", "09 · Ego-Perspektive · Galaxy Dual-Ton (Feuer + Blitz)"),
    ("10-Bunker-Generator-HV", "10 · TITAN-Bunker · Generatorhalle (Hochspannung 3/3 aktiv)"),
    ("11-Bunker-Overclock-HV", "11 · TITAN-Bunker · Overclock-Schmiede (Hochspannung aktiv)"),
    ("12-Bunker-Armory", "12 · TITAN-Bunker · Waffenkammer (Rüstungsstation III & Werkbank)"),
]

html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nachtschicht · PaP-Overclock &amp; Bunker-Maschinen (Hoch vs. Chromebook)</title>
<style>
*{box-sizing:border-box}body{max-width:1990px;margin:auto;padding:2vw;background:#0e151b;color:#f3f7fa;font:16px/1.5 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(26px,4vw,44px);letter-spacing:-.03em}h2{font-size:20px;margin-bottom:4px}
p,small,figcaption{color:#a9bcc9}
section{padding:16px 0 24px;border-top:1px solid #2b4250}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
img{display:block;width:100%;height:auto;border-radius:8px;border:1px solid #233744}figcaption{margin:8px 0;color:#6de6ff;font-weight:600}
@media(max-width:780px){div{grid-template-columns:1fr}}
</style><body><small>NACHTSCHICHT · PACK-A-PUNCH OVERCLOCK &amp; TITAN-BUNKER</small>
<h1>Vergleich: Hoch (PC Forward+) vs. Chromebook (OpenGL)</h1>
<p>Links: Forward+ / Vulkan (1280 × 720, hohe Details) · Rechts: OpenGL3 / Compatibility (960 × 540, Chromebook-Profil).</p>"""

for key, title in views:
    html += f"<section><h2>{title}</h2><div>"
    for profile, label in (("Hoch", "Hoch (PC · Forward+)"), ("Chromebook", "Chromebook (OpenGL)")):
        src = f"{profile}/{key}.png"
        p = base / src
        if p.is_file():
            with p.open("rb") as f:
                w, h = struct.unpack(">II", f.read(24)[16:])
            html += (
                f'<figure><figcaption>{label} · {w}×{h}</figcaption>'
                f'<a href="{src}"><img width="{w}" height="{h}" src="{src}" loading="lazy" alt="{title} · {label}"></a></figure>'
            )
        else:
            html += f'<figure><figcaption>{label} · fehlt</figcaption></figure>'
    html += "</div></section>"

(base / "index.html").write_text(html + "</body></html>", encoding="utf-8")
print("Wrote", base / "index.html")
