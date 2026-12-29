#!/usr/bin/env python3
"""Builds the offline Vorher/Nachher HTML gallery for Step 4 (Terrain, Rocks, Mountains & Sky - Variant C)."""
from pathlib import Path

ROOT = Path("output/Gelaende-C")
VIEWS = [
    ("Asphalt-Markierung", "Asphalt, gelbe Fahrbahnmarkierung & Reifenspuren (Mittag)"),
    ("Gehweg-Beton", "Gehweg, Betonfugen, Bordstein & rote Bordsteinfarbe (Mittag)"),
    ("Wueste-Felsen", "Mojave-Wüstensand, Übergang & Felsen (Mittag)"),
    ("Felsen-Nah", "Sandsteinfelsen in der Nahansicht (Blender 4.5 vs. Alt)"),
    ("Berge-Himmel-Tag", "3-stufige Bergkette, Tiefenstaffelung & Tageshimmel"),
    ("Abend-Berge", "Goldene Stunde · Abendrot, Wolken & Bergstaffelung"),
    ("Nacht-Entwurf3", "Nachtstimmung · Matter Asphalt, Nachthimmel, Berge & Entwurf-3-Abgleich"),
]

rows = []
for tag, desc in VIEWS:
    rows.append(
        f"""
        <section class="shot">
          <h2>{tag}</h2>
          <p class="desc">{desc}</p>
          <div class="grid">
            <figure><figcaption>Vorher · Hoch (Forward+)</figcaption><img src="Vorher/Hoch/{tag}.png" loading="lazy"></figure>
            <figure><figcaption>Nachher · Hoch (Forward+)</figcaption><img src="Nachher/Hoch/{tag}.png" loading="lazy"></figure>
            <figure><figcaption>Vorher · Niedrig (Chromebook)</figcaption><img src="Vorher/Niedrig/{tag}.png" loading="lazy"></figure>
            <figure><figcaption>Nachher · Niedrig (Chromebook)</figcaption><img src="Nachher/Niedrig/{tag}.png" loading="lazy"></figure>
          </div>
        </section>
        """
    )

html = f"""<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>Nuketown · Schritt 4: Gelände, Wüstenfelsen &amp; Ferne (Variante C)</title>
<style>
  body {{ font-family: system-ui, -apple-system, sans-serif; margin: 24px auto; max-width: 1480px; background: #14171c; color: #eceae4; padding: 0 16px; }}
  h1 {{ margin: 0 0 8px; font-size: 1.7rem; }}
  .lead {{ color: #b7bec8; margin: 0 0 28px; line-height: 1.5; }}
  .shot {{ margin: 0 0 36px; padding: 18px; background: #1c2028; border: 1px solid #2b313d; border-radius: 10px; }}
  .shot h2 {{ margin: 0 0 4px; font-size: 1.2rem; }}
  .desc {{ margin: 0 0 14px; color: #9ea8b6; font-size: 0.94rem; }}
  .grid {{ display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }}
  figure {{ margin: 0; background: #111419; border-radius: 6px; overflow: hidden; border: 1px solid #262c36; }}
  figcaption {{ padding: 6px 10px; font-size: 0.84rem; color: #cfd5df; background: #171b22; border-bottom: 1px solid #262c36; }}
  img {{ display: block; width: 100%; height: auto; }}
</style>
</head>
<body>
  <h1>Nuketown · Schritt 4: Gelände, Wüstenfelsen &amp; Ferne (Variante C)</h1>
  <p class="lead">
    Identische Kamerapositionen, Seed <code>9214</code>, 960 &times; 540, jeweils auf <strong>Hoch (Forward+)</strong> und <strong>Niedrig (Chromebook / OpenGL)</strong>:
    Asphalt &amp; Markierungen, Gehweg &amp; Betonfugen, Mojave-Wüstensand, geschichtete Blender-4.5-Sandsteinfelsen, 3-stufige Bergkette und Tages-/Abend-/Nachthimmel im Abgleich mit Entwurf 3.
  </p>
  {"".join(rows)}
</body>
</html>
"""

ROOT.mkdir(parents=True, exist_ok=True)
(ROOT / "index.html").write_text(html, encoding="utf-8")
print("Wrote", ROOT / "index.html")
