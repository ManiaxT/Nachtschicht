"""Build the HTML side-by-side gallery for Paket 2b Finale (Rerolls, Bunker Exits/Hatches, TITAN Nuke Exfil)."""
from pathlib import Path
import struct

base = Path("output/Paket2b-Finale")
views = [
    ("01-Draft-Reroll", "01 · Draft-Bildschirm · NEU WÜRFELN [R] (3 / 4 Rerolls übrig)"),
    ("02-Karriere-Reroll-Abzeichen", "02 · Karriere · Einsatz: Neu würfeln (60/150/280/450) & TITAN-ABZEICHEN"),
    ("03-Bunker-Spawnluke-Ohne-Notausgang", "03 · TITAN-Bunker · Aktive Spawnluke & freie Westwand (ohne Notausgang)"),
    ("04-Feuerwache-Ohne-Notausgang", "04 · Außenbereich Feuerwache · Freie Halle (ohne Notausgang)"),
    ("05-Silo-Startpult-Alarm", "05 · Zone 04 Raketensilo · Roter Alarm, Schachtglühen & Startpult-HUD"),
    ("06-Cutscene-Siloklappen-Start", "06 · Cutscene · Geöffnete Siloklappen & TITAN-06 Raketenstart"),
    ("07-Cutscene-Detonation-Druckwelle", "07 · Cutscene · Detonation & Druckwellenring über Nuketown"),
    ("08-Cutscene-Atompilz-Panorama", "08 · Cutscene · Atompilz über dem Wendeplatz"),
    ("09-Sieges-Endabrechnung-TITAN", "09 · Sieges-Endabrechnung · TITAN ABGESCHLOSSEN (+100 % Bonus & Abzeichen)"),
]

html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nachtschicht · Paket 2b Finale (Hoch vs. Chromebook)</title>
<style>
*{box-sizing:border-box}body{max-width:1990px;margin:auto;padding:2vw;background:#0e151b;color:#f3f7fa;font:16px/1.5 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(26px,4vw,44px);letter-spacing:-.03em}h2{font-size:20px;margin-bottom:4px}
p,small,figcaption{color:#a9bcc9}
section{padding:16px 0 24px;border-top:1px solid #2b4250}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
img{display:block;width:100%;height:auto;border-radius:8px;border:1px solid #233744}figcaption{margin:8px 0;color:#6de6ff;font-weight:600}
@media(max-width:780px){div{grid-template-columns:1fr}}
</style><body><small>NACHTSCHICHT · PAKET 2B FINALE · REROLLS, NOTAUSGÄNGE, ATOMRAKETEN-EXFIL &amp; CUTSCENE</small>
<h1>TITAN-06 · PC und Chromebook</h1>
<p>Die Bilder dokumentieren einen früheren Entwicklungsstand. Die <a style="color:#ffcb78" href="../TITAN/index.html">Videogalerie</a> zeigt die neue Schlusssequenz und den direkten Vergleich.</p>
<p>Links: Forward+ / Vulkan 1.4.305 (1280 × 720, hohe Details) · Rechts: OpenGL3 / Compatibility (960 × 540, Chromebook-Profil).</p>"""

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
