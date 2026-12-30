"""Generate the M4A1 comparison from two runs of tests/m4_views.gd."""
import csv
from pathlib import Path
from PIL import Image

root = Path("output/M4A1")
views = dict(Profil="Gesamtansicht", Gehaeuse="Gehäuse", Vorderschaft="Vorderschaft",
             Schaft="Standardschaft", Ego="Spielerperspektive", Nachladen="Magazinwechsel",
             Visier="Reflexvisier", Aufsaetze="Fünf Aufsätze", Tarnung="Wüsten-Splitter")
profiles = ("Hoch","Niedrig")
phases = ("Vorher","Nachher")
stats = {}
for phase in phases:
    for profile in profiles:
        with (root/phase/profile/'tris.csv').open() as f:
            for r in csv.DictReader(f):
                v = int(r['triangles']), int(r['meshes'])
                assert stats.setdefault((phase,r['view']),v)==v
        for key in views:
            with Image.open(root/phase/profile/f'{key}.png') as im:
                assert im.format=='PNG' and im.size==(1280,720)
                im.verify()

def num(n):
    return f"{n:,}".replace(',', '.')

html = """<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>M4A1 · Modellvergleich</title>
<style>
*{box-sizing:border-box}
body{margin:auto;padding:clamp(14px,3vw,48px);max-width:2100px;background:#11171c;color:#f6f1e7;font:16px/1.48 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(32px,4vw,55px);letter-spacing:-.043em}
p{color:#c3cdd5;max-width:106ch}small,a{color:#edc37c}small{letter-spacing:.13em}
table{width:min(860px,100%);font-variant-numeric:tabular-nums;border-collapse:collapse;margin:15px 0}
th,td{text-align:right;border-bottom:1px solid #3c4853;padding:10px 6px}th:first-child,td:first-child{text-align:left}
nav{display:flex;align-items:center;gap:12px;flex-wrap:wrap;position:sticky;top:0;background:#11171cf5;padding:16px 0;z-index:5}
input{accent-color:#edc37c}label{cursor:pointer}select{font:inherit;background:#25323a;color:inherit;padding:5px;border:1px solid #445768;border-radius:4px}
section{padding:18px 0 24px;border-top:1px solid #35414a;scroll-margin-top:80px}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}
img{display:block;width:100%;height:auto;border-radius:6px}
figcaption{color:#c5cfd7;margin:6px 0}figure+figure figcaption{color:#edc37c}
body:has(#high:checked) .Niedrig,body:has(#low:checked) .Hoch{display:none}
body:has(#big:checked) div{grid-template-columns:1fr;max-width:1280px;margin:auto}
@media(max-width:740px){nav{position:static}div{grid-template-columns:1fr}td,th{padding:6px 2px;font-size:12px}}
</style><body id="top"><small>NACHTSCHICHT &nbsp; / &nbsp; BLENDER • GODOT</small>
<h1>M4A1 im Vergleich</h1>
<p>Neue Außenformen für Gehäuse, Vorderschaft und Standardschaft. Neun feste Kameras unter Studiolicht, jeweils mit demselben Bildausschnitt vor und nach dem Umbau. Ein Klick öffnet das Original in 1280 × 720.</p>
<table><thead><tr><th>Modell</th><th>Tris vorher</th><th>Tris nachher</th><th>Zuwachs</th><th>Meshes</th></tr></thead><tbody>"""
for key,title in [('Profil','Standard'), ('Aufsaetze','Mit Aufsätzen')]:
    a,n = stats['Vorher',key]
    b,m = stats['Nachher',key]
    assert n==m
    delta = f"{(b/a-1)*100:.1f}".replace('.',',')
    html+=f'<tr><td>{title}</td><td>{num(a)}</td><td>{num(b)}</td><td>+{num(b-a)} · {delta} %</td><td>{m}</td></tr>'
html+='''</tbody></table>
<p>Dreiecke der eingeblendeten Waffenmeshes im Editor ohne Hände, auf beiden Profilen identisch. Die zweite Konfiguration enthält Holo-Visier, Schalldämpfer, Vertikalgriff, erweitertes Magazin und Taktik-Schaft. Dieser Schaft ersetzt den neuen Standardschaft.</p>
<nav><label><input id="high" name="p" type="radio" checked> Hoch</label><label><input id="low" name="p" type="radio"> Niedrig</label>
<label><input id="big" type="checkbox"> Großansicht</label>
<select aria-label="Ansicht" onchange="document.getElementById((document.getElementById('high').checked?'Hoch':'Niedrig')+this.value).scrollIntoView();this.selectedIndex=0"><option disabled selected>Zur Ansicht …</option>'''
for k,title in views.items():
    html+=f'<option value="{k}">{title}</option>'
html+='</select><a href="#top">Nach oben</a></nav>'
for k,title in views.items():
    for profile in profiles:
        renderer='Forward+ · TAA' if profile=="Hoch" else 'OpenGL · Compatibility'
        html+=f'<section id="{profile}{k}" class="{profile}"><small>{profile} · {renderer}</small><h2>{title}</h2><div>'
        for phase in phases:
            src=f'{phase}/{profile}/{k}.png'
            html+=f'<figure><figcaption>{phase}</figcaption><a href="{src}"><img width="1280" height="720" src="{src}" alt="{phase} · {profile} · {title}" loading="lazy"></a></figure>'
        html+='</div></section>'
html+='<p><a href="M4A1-Huelle.blend">Drei Blender-Baugruppen</a> · Animationen, Aufsätze und Tarnungen werden in Godot ergänzt.</p></body></html>'
(root/'index.html').write_text(html,encoding="utf-8")
