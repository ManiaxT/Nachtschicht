"""Build the local comparison from the fixed interior_views.gd camera set."""
from pathlib import Path
import struct

base = Path("output/Wohnlicht")
views = {"Polster":"Kissen und Polster", "Sofa":"Sofa", "Wand":"Innenputz", "Obergeschoss":"Obergeschoss",
         "Anlage":"Hi-Fi-Anlage", "Telefon":"Leselampe und Telefon", "Regal":"Bücherregal", "Fernseher":"Fernseher"}
html = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wohnräume · Vorher und nachher</title>
<style>
*{box-sizing:border-box}body{max-width:1990px;margin:auto;padding:2vw;background:#101a1c;color:#fff4db;font:16px/1.5 system-ui}
h1,h2,p,figure{margin:0}h1{font-size:clamp(28px,4vw,48px);letter-spacing:-.04em}h2{font-size:22px}
p,small,figcaption{color:#b4c9c6}figure+figure figcaption{color:#91f5ca}
nav,fieldset{display:flex;align-items:center;gap:12px;flex-wrap:wrap}
nav{position:sticky;top:0;background:#101a1cf7;padding:15px 0;gap:24px}
fieldset{padding:0;border:0;margin:0}label{border-radius:8px;padding:6px 12px;border:1px solid #536c70;cursor:pointer}
input{margin:0;accent-color:#a2e8cf}input:checked+label{background:#a2e8cf;color:#101a1c}
section{padding:16px 0 24px;border-top:1px solid #34514a}
div{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
img{display:block;width:100%;height:auto;border-radius:8px}figcaption{margin:8px 0}
body:has(#Mint:checked) .Sonne,body:has(#Sonne:checked) .Mint,body:has(#Hoch:checked) .Niedrig,body:has(#Niedrig:checked) .Hoch{display:none}
@media(max-width:780px){div{grid-template-columns:1fr}nav{gap:8px}}
</style><body><small>NACHTSCHICHT · INNENRÄUME</small>
<h1>Stoff, Putz und Licht</h1>
<p>Mittag · 960 × 540 · Dieselben Kameras in beiden Durchläufen. Ein Klick öffnet das Original.</p>
<p>Stoff und Innenputz in beiden Häusern. Die Beleuchtung wurde nur im Obergeschoss von Mint angepasst.</p><nav>"""
for group, choices in [('Haus', ['Mint','Sonne']), ('Profil',['Hoch','Niedrig'])]:
    html+=f'<fieldset aria-label="{group}">'
    for i, choice in enumerate(choices):
        checked='checked' if i==0 else ''
        html+=f'<input type="radio" name="{group}" id="{choice}" {checked}><label for="{choice}">{choice}</label>'
    html+='</fieldset>'
html+='</nav>'
for house in ('Mint','Sonne'):
    for profile in ('Hoch','Niedrig'):
        for key,title in views.items():
            html+=f'<section class="{house} {profile}"><small>Haus {house} · {profile}</small><h2>{title}</h2><div>'
            for phase in ('Vorher','Nachher'):
                src=f'{phase}/{profile}/{house}-{key}.png'
                with (base/src).open('rb') as f:
                    assert struct.unpack('>II',f.read(24)[16:])==(960,540)
                html+=f'<figure><figcaption>{phase}</figcaption><a href="{src}"><img width="960" height="540" src="{src}" loading="lazy" alt="{house} · {title} · {profile} · {phase}"></a></figure>'
            html+='</div></section>'
(base/'index.html').write_text(html+'</body></html>',encoding='utf-8')
