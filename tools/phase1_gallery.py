"""Combine paired Godot audit runs into the self-contained Phase 1 gallery.

Each input subfolder (before-gl, before-vk, after-gl, after-vk, prefixed
with p1-) contains weapon_gallery and grip from the corresponding Godot
scripts using the audit switch. Use low for GL, high for Vulkan. For the
original Akimbo fixture only, pass legacy_left to reproduce its second arm.
"""
import base64
import csv
import io
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'output/Waffen-Phase1'
RUNS = [ROOT / ('tmp/p1-' + key) for key in ('before-gl', 'before-vk', 'after-gl', 'after-vk')]


def rows(path):
    with path.open(encoding='utf-8') as f:
        return {int(row['id']): row for row in csv.DictReader(f)}


def collect():
    names = (RUNS[0] / 'grip/names.txt').read_text(encoding='utf-8')
    poses = {}
    files = []
    data = {}
    unique = {}
    for folder in RUNS:
        if names != (folder / 'grip/names.txt').read_text(encoding='utf-8'):
            raise ValueError(f'Pose times or names differ in {folder}')
        for line in names.splitlines():
            key, label, times = line.split('|')
            poses[int(key)] = (label, json.loads(times))
    stats = [rows(r / 'weapon_gallery/tris.csv') for r in RUNS]
    sizes = [rows(r / 'weapon_gallery/measurement.csv') for r in RUNS]

    def capture(relative):
        result = []
        for folder in RUNS:
            with Image.open(folder / relative) as im:
                expected = (640, 360) if relative.startswith('grip/') else (960, 540)
                if im.size != expected or im.convert('L').getextrema()[0] == im.convert('L').getextrema()[1]:
                    raise ValueError(folder / relative)
                buf = io.BytesIO()
                im.convert('RGB').save(buf, 'WEBP', lossless=True, method=2)
            payload = buf.getvalue()
            if payload not in unique:
                unique[payload] = len(files)
                files.append(base64.b64encode(payload).decode('ascii'))
            result.append(unique[payload])
        return result

    for idx in [*range(32), 32, 35]:
        views = []
        if idx < 32:
            row = stats[0][idx]
            name = row['name']
            stem = f"{idx:02d}_{row['style']}.png"
            views.append(['Modell', capture('weapon_gallery/' + stem)])
            if (RUNS[0] / 'weapon_gallery' / ('ego_' + stem)).exists():
                views.append(['Ego', capture('weapon_gallery/ego_' + stem)])
        else:
            name = poses[idx][0]
        if idx in poses:
            for j, t in enumerate(poses[idx][1]):
                label = f'{round(t*100)} %' if t else 'Halten'
                views.append([label, capture(f'grip/{idx:02d}-{j}.png')])
        data[idx] = dict(name=name, views=views, tris=[int(s[idx]['triangles']) for s in stats] if idx < 32 else [])
    if sum(len(r['views']) for r in data.values()) != 86:
        raise ValueError('Missing views')
    OUT.mkdir(exist_ok=True, parents=True)
    with (OUT / 'Messwerte.csv').open('w', newline='', encoding='utf-8') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['ID','Modell','Stand','Profil','Tris','Meshes','Geometrie_Bytes','Godot_statisch_Bytes'])
        for idx in range(32):
            for i, size in enumerate(sizes):
                m = size[idx]
                w.writerow([idx, data[idx]['name'], 'Vorher' if i < 2 else 'Nachher',
                            'Hoch' if i % 2 else 'Niedrig', data[idx]['tris'][i], stats[i][idx]['meshes'],
                            int(m['vertices_bytes']) + int(m['indices_bytes']), m['static_bytes']])
    page = (ROOT / 'tools/phase1_template.html').read_text(encoding='utf-8')
    page = page.replace('__DATA__', json.dumps(data).replace('</', '<\\/')).replace('__IMAGES__', json.dumps(files))
    (OUT / 'index.html').write_text(page, encoding='utf-8')
    print(f'{len(data)} entries, 344 captures, {len(files)} distinct images')


if __name__ == '__main__':
    collect()
