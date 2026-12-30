"""Validate Vorher/Nachher weapon renders and build output/Waffen/index.html + comparison collages."""
import csv
import html
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "Waffen"
ART_DIR = Path("/home/willy/.gemini/antigravity/brain/cbb96533-5a08-41e9-84f6-ea6c6d592cd1/waffen-vergleich")

CLASSES = [
    ("pistols", "01-Pistolen", "Pistolen", [0, 1, 2, 3, 4]),
    ("rifles", "02-Sturmgewehre", "Sturmgewehre (ohne M4A1)", [17, 18, 19, 20, 21]),
    ("smgs", "03-SMGs", "SMGs", [5, 6, 7, 8, 9, 10]),
    ("shotguns", "04-Schrotflinten", "Schrotflinten", [11, 12, 13, 14, 15]),
    ("snipers", "05-Scharfschuetzen", "Scharfschützen & DMR", [22, 23, 24, 25]),
    ("heavy", "06-SchwereWaffen", "MGs & Spezialwaffen", [26, 27, 28, 29, 30, 31]),
]
EGO_IDS = [0, 5, 11, 17, 23, 26]
HERO_IDS = [0, 3, 4, 5, 7, 11, 14, 17, 18, 22, 23, 26, 29]
HERO_EGO_IDS = [0, 17]


def load_font(size):
    for candidate in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ):
        if Path(candidate).is_file():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default()


def read_csv(path):
    rows = {}
    with path.open(encoding="utf-8") as f:
        for r in csv.DictReader(f):
            rows[int(r["id"])] = {
                "style": r["style"],
                "name": r["name"],
                "tris": int(r["triangles"]),
                "meshes": int(r["meshes"]),
            }
    return rows


def check_png(path):
    with Image.open(path) as im:
        assert im.format == "PNG" and im.size == (960, 540), f"Bad PNG: {path} {im.size}"
        im.verify()


def num(n):
    return f"{n:,}".replace(",", ".")


def build_class_collage(title, items, dst):
    """Build a crisp 2-column Vorher/Nachher collage PNG for a weapon class."""
    tw, th = 480, 270
    gap = 12
    pad = 24
    header_h = 64
    row_lbl_h = 26
    rows = len(items)
    cw = pad * 2 + tw * 2 + gap
    ch = pad * 2 + header_h + rows * (th + row_lbl_h + gap) - gap
    canvas = Image.new("RGB", (cw, ch), (17, 23, 28))
    draw = ImageDraw.Draw(canvas)
    f_title = load_font(28)
    f_sub = load_font(16)
    f_lbl = load_font(16)

    draw.text((pad, pad), title, fill=(246, 241, 231), font=f_title)
    draw.text((pad, pad + 38), "Links: Vorher (Niedrig · OpenGL)   |   Rechts: Nachher (Blender 4.5 · OpenGL)", fill=(195, 205, 213), font=f_sub)

    y = pad + header_h
    for label, before_p, after_p in items:
        draw.text((pad, y + 3), label, fill=(237, 195, 124), font=f_lbl)
        y += row_lbl_h
        for col_i, img_p in enumerate((before_p, after_p)):
            with Image.open(img_p) as im:
                thumb = im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
            x = pad + col_i * (tw + gap)
            canvas.paste(thumb, (x, y))
        y += th + gap

    dst.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dst, "PNG", optimize=True)


def build_grid_collage(title, subtitle, items, cols, dst):
    """Build a crisp grid collage for Ego comparisons or Forward+ High heroes."""
    tw, th = 480, 270
    gap = 12
    pad = 24
    header_h = 64
    row_lbl_h = 24
    rows = (len(items) + cols - 1) // cols
    cw = pad * 2 + cols * tw + (cols - 1) * gap
    ch = pad * 2 + header_h + rows * (th + row_lbl_h + gap) - gap
    canvas = Image.new("RGB", (cw, ch), (17, 23, 28))
    draw = ImageDraw.Draw(canvas)
    f_title = load_font(28)
    f_sub = load_font(16)
    f_lbl = load_font(15)

    draw.text((pad, pad), title, fill=(246, 241, 231), font=f_title)
    draw.text((pad, pad + 38), subtitle, fill=(195, 205, 213), font=f_sub)

    for idx, (label, img_p) in enumerate(items):
        r = idx // cols
        c = idx % cols
        x = pad + c * (tw + gap)
        y = pad + header_h + r * (th + row_lbl_h + gap)
        draw.text((x, y + 2), label, fill=(237, 195, 124), font=f_lbl)
        with Image.open(img_p) as im:
            thumb = im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
        canvas.paste(thumb, (x, y + row_lbl_h))

    dst.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dst, "PNG", optimize=True)


def main():
    before_low = OUT / "Vorher" / "Niedrig"
    after_low = OUT / "Nachher" / "Niedrig"
    after_high = OUT / "Nachher" / "Hoch"

    b_stats = read_csv(before_low / "tris.csv")
    a_stats = read_csv(after_low / "tris.csv")
    assert set(b_stats.keys()) == set(a_stats.keys()) and len(b_stats) == 31, f"Expected 31 weapons, got {len(b_stats)}/{len(a_stats)}"

    for wid, info in a_stats.items():
        fname = f"{wid:02d}_{info['style']}.png"
        check_png(before_low / fname)
        check_png(after_low / fname)

    for eid in EGO_IDS:
        fname = f"ego_{eid:02d}_{a_stats[eid]['style']}.png"
        check_png(before_low / fname)
        check_png(after_low / fname)

    has_high = (after_high / "tris.csv").is_file()
    high_items = []
    if has_high:
        h_stats = read_csv(after_high / "tris.csv")
        for hid in HERO_IDS:
            fname = f"{hid:02d}_{a_stats[hid]['style']}.png"
            hp = after_high / fname
            if hp.is_file():
                check_png(hp)
                high_items.append((f"{a_stats[hid]['name']} (Hoch · Forward+)", hp))
        for heid in HERO_EGO_IDS:
            fname = f"ego_{heid:02d}_{a_stats[heid]['style']}.png"
            hp = after_high / fname
            if hp.is_file():
                check_png(hp)
                high_items.append((f"Ego: {a_stats[heid]['name']} (Hoch · Forward+)", hp))

    # Build 7 artifact collages
    ART_DIR.mkdir(parents=True, exist_ok=True)
    for cls_key, file_stem, cls_title, ids in CLASSES:
        items = []
        for wid in ids:
            st = a_stats[wid]["style"]
            nm = a_stats[wid]["name"]
            bt = b_stats[wid]["tris"]
            at = a_stats[wid]["tris"]
            delta = at - bt
            sign = "+" if delta >= 0 else ""
            lbl = f"{nm}  ({num(bt)} → {num(at)} Tris, {sign}{num(delta)})"
            items.append((lbl, before_low / f"{wid:02d}_{st}.png", after_low / f"{wid:02d}_{st}.png"))
        build_class_collage(cls_title, items, ART_DIR / f"{file_stem}.png")

    ego_high_items = []
    for eid in EGO_IDS:
        st = a_stats[eid]["style"]
        nm = a_stats[eid]["name"]
        ego_high_items.append((f"Ego Nachher: {nm} (OpenGL)", after_low / f"ego_{eid:02d}_{st}.png"))
    for lbl, hp in high_items[:6]:
        ego_high_items.append((lbl, hp))
    build_grid_collage(
        "Ego-Ansicht & Hoch (Forward+)",
        "Erste Person mit Codex-Arm-Rig (OpenGL) & ausgewählte Waffen in Forward+ (Hoch)",
        ego_high_items,
        3 if len(ego_high_items) > 6 else 2,
        ART_DIR / "07-Ego-und-Hoch.png",
    )

    # Generate interactive HTML comparison gallery
    total_before = sum(v["tris"] for v in b_stats.values())
    total_after = sum(v["tris"] for v in a_stats.values())
    delta_pct = (total_after / total_before - 1.0) * 100.0

    parts = [
        '<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
        "<title>Nachtschicht · Alle 31 Waffen im Vergleich</title>",
        "<style>",
        "*{box-sizing:border-box}",
        "body{margin:auto;padding:clamp(14px,3vw,42px);max-width:2100px;background:#11171c;color:#f6f1e7;font:16px/1.48 system-ui}",
        "h1,h2,h3,p,figure{margin:0}h1{font-size:clamp(30px,4vw,52px);letter-spacing:-.04em}",
        "p{color:#c3cdd5;max-width:108ch}small,a{color:#edc37c}small{letter-spacing:.12em}",
        "table{width:min(980px,100%);font-variant-numeric:tabular-nums;border-collapse:collapse;margin:16px 0}",
        "th,td{text-align:right;border-bottom:1px solid #35414a;padding:7px 8px}th:first-child,td:first-child{text-align:left}",
        "nav{display:flex;align-items:center;gap:12px;flex-wrap:wrap;position:sticky;top:0;background:#11171cf5;padding:14px 0;z-index:5;border-bottom:1px solid #35414a}",
        "nav button{font:inherit;background:#202b33;color:#f6f1e7;border:1px solid #445768;border-radius:5px;padding:6px 12px;cursor:pointer}",
        "nav button.active{background:#edc37c;color:#11171c;border-color:#edc37c;font-weight:600}",
        "section{padding:20px 0;border-top:1px solid #2b363f}",
        ".pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;margin:10px 0 22px}",
        ".grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(420px,1fr));gap:12px;margin:10px 0}",
        "img{display:block;width:100%;height:auto;border-radius:6px;background:#182128}",
        "figcaption{color:#c5cfd7;margin:5px 0;font-size:14px}figure.after figcaption{color:#edc37c}",
        "@media(max-width:760px){.pair,.grid{grid-template-columns:1fr}}",
        "</style><body id='top'>",
        "<small>NACHTSCHICHT &nbsp; / &nbsp; BLENDER 4.5 • GODOT 4.5</small>",
        "<h1>Alle 31 weiteren Waffen im Modellvergleich</h1>",
        f"<p>Neue geschlossene, angefaste Blender-4.5-Außenbaugruppen mit Weighted Normals, lokal gebackener Vertex-AO und sauberem Finish-Shader (ergänzend zu Codex’ M4A1 = 32/32 Waffen). Gesamt über alle 31 Waffen: {num(total_before)} → {num(total_after)} Tris ({delta_pct:+.1f} %).</p>".replace(".", ",", 1),
        "<nav>",
        '<button class="active" data-cls="all">Alle</button>',
    ]
    for cls_key, _, cls_title, _ in CLASSES:
        parts.append(f'<button data-cls="{cls_key}">{html.escape(cls_title)}</button>')
    parts.append('<button data-cls="ego">Ego-Ansicht</button>')
    if high_items:
        parts.append('<button data-cls="hoch">Hoch (Forward+)</button>')
    parts.append('<button data-cls="stats">Tabelle</button>')
    parts.append("</nav>")

    for cls_key, _, cls_title, ids in CLASSES:
        parts.append(f'<section class="cls-sec" data-cls="{cls_key}"><h2>{html.escape(cls_title)}</h2>')
        for wid in ids:
            st = a_stats[wid]["style"]
            nm = a_stats[wid]["name"]
            bt, at = b_stats[wid]["tris"], a_stats[wid]["tris"]
            d = at - bt
            parts.append(f'<h3>{html.escape(nm)} <small>· {st} · {num(bt)} → {num(at)} Tris ({d:+d})</small></h3>')
            parts.append('<div class="pair">')
            parts.append(f'<figure><figcaption>Vorher · Niedrig (OpenGL)</figcaption><a href="Vorher/Niedrig/{wid:02d}_{st}.png"><img src="Vorher/Niedrig/{wid:02d}_{st}.png" width="960" height="540" loading="lazy"></a></figure>')
            parts.append(f'<figure class="after"><figcaption>Nachher · Niedrig (OpenGL)</figcaption><a href="Nachher/Niedrig/{wid:02d}_{st}.png"><img src="Nachher/Niedrig/{wid:02d}_{st}.png" width="960" height="540" loading="lazy"></a></figure>')
            parts.append("</div>")
        parts.append("</section>")

    parts.append('<section class="cls-sec" data-cls="ego"><h2>Ego-Ansicht mit Codex-Arm-Rig (OpenGL)</h2>')
    for eid in EGO_IDS:
        st = a_stats[eid]["style"]
        nm = a_stats[eid]["name"]
        parts.append(f'<h3>{html.escape(nm)}</h3><div class="pair">')
        parts.append(f'<figure><figcaption>Vorher</figcaption><a href="Vorher/Niedrig/ego_{eid:02d}_{st}.png"><img src="Vorher/Niedrig/ego_{eid:02d}_{st}.png" width="960" height="540" loading="lazy"></a></figure>')
        parts.append(f'<figure class="after"><figcaption>Nachher</figcaption><a href="Nachher/Niedrig/ego_{eid:02d}_{st}.png"><img src="Nachher/Niedrig/ego_{eid:02d}_{st}.png" width="960" height="540" loading="lazy"></a></figure>')
        parts.append("</div>")
    parts.append("</section>")

    if high_items:
        parts.append('<section class="cls-sec" data-cls="hoch"><h2>Ausgewählte Waffen · Hoch (Forward+ · Vulkan)</h2><div class="grid">')
        for lbl, hp in high_items:
            rel = hp.relative_to(OUT).as_posix()
            parts.append(f'<figure class="after"><figcaption>{html.escape(lbl)}</figcaption><a href="{rel}"><img src="{rel}" width="960" height="540" loading="lazy"></a></figure>')
        parts.append("</div></section>")

    parts.append('<section class="cls-sec" data-cls="stats"><h2>Dreiecksstatistik (Standardmodell ohne Hände)</h2>')
    parts.append("<table><thead><tr><th>Waffe</th><th>Stil</th><th>Vorher</th><th>Nachher</th><th>Differenz</th><th>Meshes</th></tr></thead><tbody>")
    for wid in sorted(a_stats.keys()):
        st = a_stats[wid]["style"]
        nm = a_stats[wid]["name"]
        bt, at = b_stats[wid]["tris"], a_stats[wid]["tris"]
        m = a_stats[wid]["meshes"]
        parts.append(f"<tr><td>{html.escape(nm)}</td><td>{st}</td><td>{num(bt)}</td><td>{num(at)}</td><td>{at - bt:+d}</td><td>{m}</td></tr>")
    parts.append(f"<tr><td><strong>Summe (31 Waffen)</strong></td><td></td><td><strong>{num(total_before)}</strong></td><td><strong>{num(total_after)}</strong></td><td><strong>{total_after - total_before:+d}</strong></td><td></td></tr>")
    parts.append("</tbody></table></section>")

    parts.append(
        "<script>document.querySelectorAll('nav button').forEach(b=>b.addEventListener('click',()=>{"
        "document.querySelectorAll('nav button').forEach(x=>x.classList.remove('active'));b.classList.add('active');"
        "const c=b.dataset.cls;document.querySelectorAll('.cls-sec').forEach(s=>s.style.display=(c==='all'||s.dataset.cls===c)?'block':'none');"
        "}));</script></body></html>"
    )
    (OUT / "index.html").write_text("\n".join(parts), encoding="utf-8")
    print(f"Generated {OUT / 'index.html'} and 7 collages in {ART_DIR}")


if __name__ == "__main__":
    main()
