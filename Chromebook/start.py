#!/usr/bin/env python3
"""Startet das lokale Godot-Projekt mit den aktuellen Nachtschicht-Quellen."""
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile

base = Path(__file__).resolve().parent
project = base / "spiel"
source = base.parent / "Nachtschicht"


def adapt(path, text):
    if path.suffix == ".gdshader":
        # Der Compatibility-Renderer rechnet bereits in sRGB.
        if path.name in ("finish.gdshader", "infected.gdshader"):
            text = text.replace("vec3(2.2)", "vec3(1.0)")
        return text.replace("instance uniform ", "uniform ")
    return re.sub(
        r"(\w+(?:\[i\])?)\.set_instance_shader_parameter\(",
        r'preload("res://materials_gl.gd").apply(\1, ',
        text,
    )


if not (source / "game.gd").is_file():
    sys.exit(f"Nachtschicht fehlt unter {source}")

for path in source.iterdir():
    if path.suffix not in (".gd", ".gdshader"):
        continue
    target = project / path.name
    original = path.read_text(encoding="utf-8")
    local = adapt(path, original)
    if local == original and target.is_symlink():
        continue
    if local == original and not target.exists():
        target.symlink_to(os.path.relpath(path, project))
    elif target.is_symlink() or not target.exists() or target.read_text(encoding="utf-8") != local:
        # Atomarer Austausch bewahrt auch bei gleichzeitigen Starts die Originale.
        with tempfile.NamedTemporaryFile("w", dir=project, encoding="utf-8", delete=False) as out:
            out.write(local)
        os.replace(out.name, target)

for asset_dir in ("weapon_audio", "interaction_audio", "fonts", "town_pbr", "m4_arms_low.res", "m4_arms_high.res", "partner.res"):
    asset_src = source / asset_dir
    asset_dst = project / asset_dir
    if asset_src.exists() and not asset_dst.exists() and not asset_dst.is_symlink():
        asset_dst.symlink_to(os.path.relpath(asset_src, project))

godot = os.environ.get("GODOT") or (str(base / "godot") if (base / "godot").is_file()
                                    else shutil.which("godot4") or shutil.which("godot"))
if not godot:
    sys.exit("Godot 4.5 fehlt. Bitte GODOT auf den Pfad zur ausführbaren Datei setzen.")
os.execlp(godot, godot, "--path", str(project), "--rendering-method", "gl_compatibility",
         "--windowed", "--resolution", "960x540", "--disable-vsync", *sys.argv[1:])
