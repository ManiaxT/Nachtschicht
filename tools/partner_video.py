"""Pack two runs of tests/partner_views.gd with Pillow and an H.264-capable ffmpeg."""
import os
import sys
from pathlib import Path
import subprocess
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
operator = '--operator' in sys.argv
out = root / 'output' / ('Operator' if operator else 'Koop-Rig')
out.mkdir(parents=True, exist_ok=True)
clips = [('stride', 'Laufen und Sprint', 75), ('reload', 'Magazinwechsel', 66),
         ('action', 'Rutschen, Zielen und Schießen', 65)]
if operator:
    clips = [('sprint', 'Sprint und Abbremsen', 48), ('up', 'Treppe aufwärts', 36),
             ('down', 'Treppe abwärts', 36), ('cloth', 'Stoff und Nähte', 20)]
font = ImageFont.truetype('DejaVuSans-Bold.ttf', 20)
small = ImageFont.truetype('DejaVuSans.ttf', 17)
mono = ImageFont.truetype('DejaVuSansMono.ttf', 16)
accent = '#85e3cd'
side = 448 if operator else 512
width, height = side*2, side+96


def pairs():
    for part, (key, title, size) in enumerate(clips, 1):
        for frame in range(size):
            panel = Image.new('RGB', (width, height), '#111b23')
            ink = ImageDraw.Draw(panel)
            for x, folder, tag, color in [(0, 'before', 'VORHER', '#e7e4dc'),
                                          (side, 'after' if operator else 'final', 'NACHHER', accent)]:
                file = root / 'tmp' / (('walk-' if operator else 'phase2-') + folder) / f'{key}-{frame:03}.png'
                with Image.open(file) as im:
                    assert im.size == (side, side), file
                    panel.paste(im, (x, 48))
                ink.text((x+18, 24), tag, color, font, anchor='lm')
                label = ('Erstes Rig' if not x else 'Überarbeitet') if operator else ('Starre Glieder' if not x else 'Ganzkörper-Rig')
                ink.text((x+side-19, 24), label,
                         '#bccbd3', small, anchor='rm')
            ink.line((side-1, 0, side-1, height-49), '#17252f', 2)
            ink.text((18, height-25), f'0{part}', accent, font, anchor='lm')
            ink.text((62, height-25), title, '#f3f4f6', font, anchor='lm')
            ink.text((width-20, height-25), f'M4A1   /   Bild {frame+1:02} von {size}', '#ccd7df', mono, anchor='rm')
            ink.line((0, height-2, round(width*(frame+1)/size), height-2), accent, 3)
            if (key == 'stride' and frame == 34) or (key == 'sprint' and frame == 18):
                panel.save(out / 'Sprint.jpg', quality=94, subsampling=0)
            yield panel


if __name__ == '__main__':
    cmd = [os.environ.get('FFMPEG', 'ffmpeg'), '-v', 'error', '-y', '-f', 'rawvideo',
           '-pixel_format', 'rgb24', '-video_size', f'{width}x{height}', '-framerate', '10' if operator else '25/2',
           '-i', '-', '-an', '-c:v', 'libx264', '-threads', '2', '-preset', 'veryfast',
           '-crf', '16', '-pix_fmt', 'yuv420p', '-g', '12', '-movflags', '+faststart',
           str(out / 'Vergleich.mp4')]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as encoder:
        for image in pairs():
            encoder.stdin.write(image.tobytes())
    if encoder.returncode:
        raise SystemExit(encoder.returncode)
