"""Pack two complete sets of tests/grip_views.gd captures into an offline viewer."""
import argparse
import base64
import io
import json
from pathlib import Path
from PIL import Image

PAGE = """<!doctype html>
<html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Nachtschicht · Griffe im Vergleich</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#101719;color:#eef6f4;font:16px/1.5 system-ui,sans-serif;color-scheme:dark}
main{width:min(1360px,94%);margin:4vh auto}header,nav,footer,.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap}
header,footer,.row{justify-content:space-between}header,footer{color:#afc2c3;font-size:14px}
header{border-bottom:1px solid #35464a;padding-bottom:14px;letter-spacing:2px;font-size:12px}
b,figure+figure figcaption{color:#9fe6ce}h1{font-size:clamp(24px,3vw,42px);letter-spacing:-.04em;margin:0}
.row{margin:22px 0 16px}button,select{min-height:44px;background:#1a282b;color:inherit;border:1px solid #425457;border-radius:8px;font:inherit;padding:8px 14px;cursor:pointer}
button:hover,select:hover{border-color:#9fe6ce}button[aria-pressed=true]{background:#9fe6ce;color:#0b2421;border-color:transparent;font-weight:bold}
nav{margin:14px 0}section{display:grid;grid-template-columns:1fr 1fr;gap:12px}
figure{margin:0;position:relative;overflow:hidden;border-radius:12px;background:#556471}
img{width:100%;display:block;cursor:zoom-in;transition:transform .18s;transform-origin:50% 80%}
.zoom img{transform:scale(1.65);cursor:zoom-out}figcaption{position:absolute;top:10px;left:10px;background:#131d20ec;padding:4px 12px;border-radius:6px;pointer-events:none}
footer{margin-top:16px}#count{font-variant-numeric:tabular-nums}
@media(max-width:760px){section{grid-template-columns:1fr}main{margin:16px auto}button,select{padding:7px 9px;font-size:14px}nav{gap:6px}figcaption{font-size:13px}}
</style>
<main>
<header><b>NACHTSCHICHT &nbsp; / &nbsp; EGO-ANSICHT</b><span id="count"></span></header>
<div class="row"><h1>Griffe im Vergleich</h1>
<div><button id="prev" aria-label="Vorige Waffe">←</button>
<select id="pick" aria-label="Waffenmodell"></select>
<button id="next" aria-label="Nächste Waffe">→</button></div></div>
<nav aria-label="Zeitpunkt"><button id="a"></button><button id="b"></button><button id="c"></button>
<button id="zoom">Vergrößern</button></nav>
<section id="frames"><figure><img id="old" width="640" style="height:auto" alt="Bisherige Handhaltung"><figcaption>Vorher</figcaption></figure>
<figure><img id="new" width="640" style="height:auto" alt="Handhaltung mit Blender-Rig"><figcaption>Nachher</figcaption></figure></section>
<footer><span>Godot Compatibility · Geometrie auf Hoch · 640 × 360 · gleiche Kamera je Bildpaar</span>
<span>← → Waffen wechseln &nbsp; · &nbsp; 1–3 Zeitpunkt wählen</span></footer>
</main>
<script>
const data=__CAPTURES__;
const el=id=>document.getElementById(id);
const pick=el('pick'), steps=['a','b','c'].map(el);
const families={0:'Pistolen',5:'Maschinenpistolen',11:'Schrotflinten',17:'Sturmgewehre',
22:'Präzisionsgewehre',26:'Maschinengewehre',29:'Spezialwaffen',32:'Akimbo'};
let group, weapon=0, step=1;
data.forEach(({id,name},i)=>{
  if(families[id]){group=document.createElement('optgroup');group.label=families[id];pick.append(group)}
  group.append(new Option(name,i));
});
function show(i,s){
  weapon=(i+data.length)%data.length;step=s;pick.value=weapon;
  const {id,times,images}=data[weapon];
  const labels=id>=32?['Halten','Rechts','Links']:['Halten','Nachladen','Nachladen'];
  el('count').textContent=String(weapon+1).padStart(2,'0')+' / '+data.length;
  steps.forEach((b,j)=>{
    b.textContent=labels[j]+' · '+Math.round(times[j]*100)+' %';
    b.setAttribute('aria-pressed',j===step);
    b.onclick=()=>show(weapon,j);
  });
  ['old','new'].forEach((side,j)=>el(side).src='data:image/webp;base64,'+images[step][j]);
}
pick.onchange=()=>show(Number(pick.value),step);
el('prev').onclick=()=>show(weapon-1,step);
el('next').onclick=()=>show(weapon+1,step);
el('zoom').onclick=el('frames').onclick=()=>{
  const zoom=el('frames').classList.toggle('zoom');
  el('zoom').textContent=zoom?'Gesamtbild':'Vergrößern';
};
document.addEventListener('keydown',e=>{
  if(e.target===pick||e.altKey||e.ctrlKey||e.metaKey)return;
  if(e.key==='ArrowLeft'||e.key==='ArrowRight')show(weapon+(e.key==='ArrowLeft'?-1:1),step);
  if(['1','2','3'].includes(e.key))show(weapon,Number(e.key)-1);
});
show(0,1);
</script></html>"""


def encode(path):
    with Image.open(path) as frame:
        if frame.size != (640, 360):
            raise ValueError(path)
        out = io.BytesIO()
        frame.convert('RGB').save(out, 'WEBP', lossless=True, method=2)
        return base64.b64encode(out.getvalue()).decode('ascii')


def pack(before, after, output):
    names = (before / 'names.txt').read_text(encoding='utf-8')
    if names != (after / 'names.txt').read_text(encoding='utf-8'):
        raise ValueError('Capture lists or frame times differ')
    data = []
    for line in names.splitlines():
        ident, name, times = line.split('|')
        ident = int(ident)
        images = [[encode(folder / f'{ident:02d}-{j}.png') for folder in (before, after)]
                  for j in range(3)]
        data.append(dict(id=ident, name=name, times=json.loads(times), images=images))
    if [row['id'] for row in data] != [i for i in range(37) if i != 16]:
        raise ValueError('Incomplete roster')
    output.parent.mkdir(exist_ok=True, parents=True)
    output.write_text(PAGE.replace('__CAPTURES__', json.dumps(data).replace('</', '<\\/')), encoding='utf-8')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ('before', 'after', 'output'):
        parser.add_argument(arg, type=Path)
    pack(**vars(parser.parse_args()))
