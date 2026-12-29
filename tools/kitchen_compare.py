"""Generate the static comparison and verify capture coverage, from repo root."""
from pathlib import Path
import csv
from statistics import median

base = Path("output/Kuechen-ABC")
views = dict(Kueche="Gesamtansicht", Kuehlschrank="Kühlschrankgriff", Griffe="Schrankgriffe",
             Armatur="Wasserhahn", Kessel="Wasserkessel", Geschirr="Geschirr")
houses = ["Mint","Sonne"]
levels = "ABC"
profiles = ["Hoch","Niedrig"]
data = {}
counts = {}
def number(n):
    return f"{round(n):,}".replace(",",".")
for profile in profiles:
    with (base/profile/"times.csv").open() as f:
        rows=list(csv.DictReader(f))
    assert len(rows)==36
    for row in rows:
        key=(profile,row['house'],row['view'],row['variant'])
        assert key not in data
        data[key]=int(row['frame_us'])/1000
        level=key[-1]
        assert int(row['triangles'])==counts.setdefault(level,int(row['triangles']))
        assert int(row['edge_filter'])==int(level=="C" and profile=="Niedrig")
        assert int(row['screen_aa'])==int(level=="C" and profile=="Hoch")
        assert row["taa"]==str(profile=="Hoch").lower()
stats={}
for profile in profiles:
    for level in levels:
        times=[data[profile,h,v,level] for h in houses for v in views]
        ratios=[data[profile,h,v,level]/data[profile,h,v,"A"] for h in houses for v in views]
        stats[profile,level]=median(times)
        print(profile,level,counts[level],round(median(times),2),"ms, range",round(min(times)),round(max(times)),
              "median paired delta",round((median(ratios)-1)*100,1),"%")
html="""<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Küchen · Kanten und Rundungen</title>
<style>
*{box-sizing:border-box}
body{margin:auto;padding:clamp(14px,3vw,48px);max-width:2300px;background:#101918;color:#f6f1e4;font:16px/1.5 system-ui,sans-serif}
h1,h2,p{margin:0}h1{font-size:clamp(28px,4vw,48px);letter-spacing:-.04em}h2{font-size:23px}
p,footer{color:#c0cfcb;max-width:95ch}small{color:#a7e1cf;letter-spacing:.11em;text-transform:uppercase}
table{width:100%;max-width:950px;border-collapse:collapse;font-variant-numeric:tabular-nums;margin:18px 0}
th,td{text-align:right;border-bottom:1px solid #34514a;padding:8px}th:first-child,td:first-child{text-align:left}
a{color:inherit;text-underline-offset:4px}a:hover{color:#a7e1cf}
nav,fieldset,figcaption{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
nav{position:sticky;top:0;background:#101918fa;padding:14px 0;gap:18px}
fieldset{padding:0;border:0;margin:0}label{cursor:pointer;border:1px solid #507468;border-radius:6px;padding:5px 11px;font-size:14px}
input{margin:0;accent-color:#a7e1cf}input:checked+label{background:#a7e1cf;color:#101918}
section{padding:16px 0 24px;border-top:1px solid #37534e;scroll-margin-top:85px}
.grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px}
figure{margin:0}figcaption{justify-content:space-between;font-size:14px;color:#a7e1cf;padding:8px 0}figure:nth-child(2) figcaption{color:#ffcd83}figure:last-child figcaption{color:#c8beff}
img{display:block;width:100%;height:auto;border-radius:6px}
body:has(#Mint:checked) .Sonne,body:has(#Sonne:checked) .Mint,body:has(#Hoch:checked) .Niedrig,body:has(#Niedrig:checked) .Hoch{display:none}
body:has(#large:checked) .grid{grid-template-columns:1fr;max-width:960px;margin:auto}
@media(max-width:850px){.grid{grid-template-columns:1fr}nav{position:static}table{font-size:13px}th,td{padding:4px}}
</style>
<small>Nachtschicht · Nuketown · Haus 61 und 62</small><h1>Kanten und Rundungen</h1>
<p>Alle Varianten verwenden dieselben Küchenmaterialien. B glättet die Flächen und verfeinert Rundungen. C ergänzt gebogene Griffe, Fasen und Kantenglättung.</p>
<table><thead><tr><th>Variante</th><th>Dreiecke je Küche</th><th>Zuwachs</th><th>Hoch</th><th>Niedrig</th></tr></thead><tbody>"""
names={"A":"Ausgangsmodell","B":"Glättung","C":"Griffe und AA"}
for k in levels:
    diff=(counts[k]/counts["A"]-1)*100
    delta=("+"+f"{diff:.1f}".replace(".",",")+" %") if diff else "–"
    html+=f'<tr><td>{k} · {names[k]}</td><td>{number(counts[k])}</td><td>{delta}</td>'
    for profile in profiles:
        html+=f'<td>{number(stats[profile,k])} ms</td>'
    html+='</tr>'
html+='''</tbody></table>
<p>Median über zwölf Ansichten je Variante und Profil. Ganze Szene mit Bildauslese, ohne PNG-Speicherung, nach einem Aufwärmbild. Mesa llvmpipe auf zwei CPU-Kernen, 960 × 540, Mittag. Die Dreieckszahl umfasst das Küchenmodell mit Geräten und Geschirr. Boden, Arbeitsplatte und Gebäude sind separat.</p>
<p>Hoch nutzt TAA, bei C zusätzlich FXAA. Niedrig nutzt nur bei C einen Kontrastkantenfilter. Die Messzeiten schwanken mit der Systemlast und entsprechen keiner Spielbildrate.</p>
<nav>'''
for group,choices in [('Haus',houses),('Profil',profiles),('Größe',['Reihe','large'])]:
    html+=f'<fieldset aria-label="{group}">'
    for i,choice in enumerate(choices):
        checked='checked' if i==0 else ''
        title='Groß' if choice=='large' else choice
        html+=f'<input type="radio" name="{group}" id="{choice}" {checked}><label for="{choice}">{title}</label>'
    html+='</fieldset>'
html+='</nav>'
for h in houses:
    for profile in profiles:
        for v,title in views.items():
            html+=f'<section class="{h} {profile}"><small>Haus {h} · {profile}</small><h2>{title}</h2><div class="grid">'
            for k in levels:
                path=f'{profile}/{h}-{v}-{k}.png'
                assert (base/path).is_file()
                html+=f'<figure><figcaption><b>{k} · {names[k]}</b>{number(data[profile,h,v,k])} ms</figcaption><a href="{path}"><img width="960" height="540" src="{path}" loading="lazy" alt="{title} · {h} · {profile} · {k}"></a></figure>'
            html+='</div></section>\n'
html+='<footer>Messdaten '+" · ".join(f'<a href="{p}/times.csv">{p}</a>' for p in profiles)+'</footer></html>'
(base/'index.html').write_text(html)
