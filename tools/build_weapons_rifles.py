"""Build Blender 4.5 exterior shells for the 5 remaining assault rifles (IDs 17..21).

M4A1 (ID 16) is owned by Codex's build_m4_shell.py and is NOT touched.
Run: ../.tools/blender-4.5.18-linux-x64/blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_rifles.py
Outputs: Nachtschicht/weapon_shells_rifles.gd, output/Waffen/Sturmgewehre.blend
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from weapon_shell_lib import (
    BRASS,
    CHROME,
    RUBBER,
    STEEL,
    WOOD,
    WeaponBuilder,
    clear_scene,
    export_class,
)


def build_ak47():
    pal = {
        "steel": ("23282d", STEEL),
        "upper": ("343b42", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("6d7780", STEEL),
        "wood": ("823f22", WOOD),
        "wood_d": ("5c2b17", WOOD),
        "rubber": ("1b1f23", RUBBER),
        "brass": ("c6914b", BRASS),
    }
    b = WeaponBuilder("ak47", pal)
    l = 649.0

    # --- Frame (stamped steel AKM receiver + ribbed dust cover + oiled walnut handguards + gas system) ---
    b.assembly("frame")
    # Stamped AKM lower receiver (matches guns_heavy.gd end=286, z=-32..+22)
    b.part("steel", [
        (4, 22), (-288, 22), (-288, -32), (-268, -34), (-160, -34), (-148, -32), (4, -32),
    ], 21.5, 1.8)
    # Rear trunnion tang & front trunnion shoulder block (stepped clear of body faces)
    b.bar("upper", -28, 5.2, -30.6, 20.6, 22.1, 1.1)
    b.bar("upper", -286.6, -242, -30.6, 20.6, 22.1, 1.1)
    # Sculpted ribbed stamped AKM dust cover (top y=42.8 clear of ry=44)
    cover_base = [
        (-21.2, 16.0), (21.2, 16.0), (20.4, 31.0), (13.0, 42.6), (-13.0, 42.6), (-20.4, 31.0),
    ]
    b.loft("upper", [
        (3.0, cover_base),
        (-244.0, cover_base),
        (-286.0, [
            (-21.2, 16.0), (21.2, 16.0), (19.6, 30.0), (12.0, 40.5), (-12.0, 40.5), (-19.6, 30.0),
        ]),
    ], bevel=0.95)
    # Stamped transverse stiffening ribs on dust cover
    for j in range(6):
        rx = -34.0 - j * 36.0
        b.bar("dark", rx - 4.0, rx + 4.0, 39.2, 43.2, 14.0, 0.55)
    # Stamped side dimples & rivet bosses
    for s in (-1, 1):
        b.bar("dark", -186, -142, -16, -4, 1.1, 0.5, y=21.7 * s)
        for rx in (-272, -254, -22, -8):
            b.cyl_y("metal", rx, 10, 21.0 * s, 23.2 * s, 2.8, segs=10, bevel=0.35)
            b.cyl_y("metal", rx, -20, 21.0 * s, 23.2 * s, 2.6, segs=10, bevel=0.35)
    # Left receiver dovetail optics rail plate
    b.bar("dark", -196, -86, -18, 8, 1.8, 0.65, y=-22.5)
    b.bar("metal", -186, -96, -10, 0, 1.1, 0.4, y=-23.6)

    # Contoured oiled-walnut lower palm-swell handguard (z=-26..+15, x=-288..-468)
    def ak_lower_ring(hw, yb, yt):
        return [
            (-hw + 5, yb), (hw - 5, yb), (hw + 2.2, (yb + yt) * 0.42),
            (hw, yt - 2), (-hw, yt - 2), (-hw - 2.2, (yb + yt) * 0.42),
        ]
    b.loft("wood", [
        (-288.0, ak_lower_ring(20.5, -26.0, 13.5)),
        (-336.0, ak_lower_ring(22.2, -28.0, 13.5)),
        (-420.0, ak_lower_ring(20.5, -25.0, 13.5)),
        (-468.0, ak_lower_ring(18.0, -21.0, 13.5)),
    ], bevel=1.1)
    # Grasping grooves on lower wood handguard flanks
    for s in (-1, 1):
        b.bar("wood_d", -446, -310, 1.5, 9.5, 1.1, 0.55, y=19.8 * s)
    # Upper oiled-walnut gas-tube handguard (arched)
    b.loft_oct("wood", [
        (-290, 15.8, 13.5, 14.0, 38.0, 3.0, 6.5),
        (-360, 16.4, 14.2, 14.0, 39.2, 3.0, 6.8),
        (-458, 15.0, 12.8, 14.0, 37.5, 3.0, 6.2),
    ], bevel=0.95)
    # Front/rear stamped steel handguard retainer ferrules & barrel band
    b.shell("steel", -294, -280, 23.0, -28.0, 37.0, 1.2, 5.0, 7.0)
    b.shell("steel", -476, -460, 21.0, -24.0, 36.0, 1.2, 5.0, 7.0)
    b.cyl_y("metal", -468, -4, -23.0, 23.0, 3.0, segs=10, bevel=0.35)
    # Gas tube & authentic 45° angled AK gas block + cleaning rod
    b.cyl("upper", -550, -455, 0.0, 28.0, 8.8, segs=18, bevel=0.6)
    b.part("steel", [
        (-564, 34), (-542, 34), (-534, 8), (-542, -6), (-566, -6), (-572, 18),
    ], 11.2, 1.1)
    b.cyl("metal", -620, -460, 0.0, -14.0, 3.2, segs=10, bevel=0.3)

    # --- Stock (classic downward-sloping oiled-walnut AK-47 stock) ---
    b.assembly("stock")
    # Steel rear trunnion socket collar
    b.bar("brass", -10, 6.6, -32, 19.6, 21.5, 1.4)
    # Sculpted contoured walnut stock tapering gracefully down toward recoil pad
    def ak_stock_ring(hw, zb, zt, pinch=3.5):
        return [
            (-hw + pinch, zb), (hw - pinch, zb), (hw, zb + 6),
            (hw, zt - 7), (hw - pinch, zt), (-hw + pinch, zt),
            (-hw, zt - 7), (-hw, zb + 6),
        ]
    b.loft("wood", [
        (-6.0, ak_stock_ring(19.0, -37.0, 17.0, 4.0)),
        (64.0, ak_stock_ring(16.8, -56.0, 4.0, 4.0)),
        (165.0, ak_stock_ring(19.5, -86.0, -2.0, 4.5)),
        (254.0, ak_stock_ring(20.5, -110.0, -6.0, 4.5)),
    ], bevel=1.15)
    # Side relief flutes & recessed sling loop
    for s in (-1, 1):
        b.bar("wood_d", 108, 224, -46, -24, 1.0, 0.55, y=19.2 * s, skew=3.0)
    b.box("steel", 242, -20.5, -72, 22, 4.0, 18, bevel=0.8)
    # Grooved rubber/steel buttplate
    b.part("rubber", [
        (252, -6), (270, -8), (272, -104), (256, -111),
    ], 19.6, 1.8)
    for j in range(5):
        z = -98 + j * 21
        b.bar("dark", 268, 274.2, z, z + 11, 16.5, 0.7)

    return b


def build_scar():
    pal = {
        "lower": ("282c30", RUBBER),
        "dark": ("181c20", RUBBER),
        "fde": ("a08966", RUBBER),
        "fde_d": ("7c684b", RUBBER),
        "upper": ("a9916d", STEEL),
        "steel": ("2a3138", STEEL),
        "metal": ("707a84", STEEL),
        "brass": ("c5a468", BRASS),
    }
    b = WeaponBuilder("scar", pal)

    # --- Frame (dark polymer lower + tall monolithic FDE aluminum extruded upper) ---
    b.assembly("frame")
    # Dark polymer lower receiver
    b.part("lower", [
        (4, -2), (-296, -2), (-296, -34), (-268, -36), (-196, -36), (-186, -34), (4, -34),
    ], 21.8, 1.9)
    # Flared bevel magwell skirt & brass takedown pins
    b.bar("dark", -278, -198, -42, -30, 23.8, 1.4)
    for s in (-1, 1):
        b.cyl_y("brass", -40, -20, 21.0 * s, 23.8 * s, 3.6, segs=12, bevel=0.45)
        b.cyl_y("brass", -240, -20, 21.0 * s, 23.8 * s, 3.6, segs=12, bevel=0.45)
        b.bar("dark", -286, -24, -7, -2, 1.0, 0.4, y=22.0 * s)

    # Tall monolithic FDE SCAR-H upper receiver (top z=55 clear of ry=56!)
    scar_prof = [
        (-24.0, -5.0), (-19.0, -6.0), (19.0, -6.0), (24.0, -5.0),
        (24.0, 44.0), (18.5, 55.2), (-18.5, 55.2), (-24.0, 44.0),
    ]
    b.loft("upper", [
        (6.0, scar_prof),
        (-534.0, scar_prof),
        (-544.0, [
            (-22.0, -3.5), (-17.5, -4.5), (17.5, -4.5), (22.0, -3.5),
            (22.0, 42.5), (17.0, 53.6), (-17.0, 53.6), (-22.0, 42.5),
        ]),
    ], bevel=1.15)
    # Sculpted forward gas-regulator nose block & barrel clamp collar
    b.cyl("steel", -564, -536, 0.0, 24.0, 9.0, segs=16, bevel=0.6)
    b.bar("steel", -546, -504, -5, 42, 20.5, 1.2)
    # Side cooling vents, chamfered relief plates & machined Picatinny side rails
    for s in (-1, 1):
        b.bar("fde_d", -520, -310, 4, 34, 1.4, 0.7, y=23.7 * s)
        for j in range(6):
            vx = -334 - j * 30
            b.bar("dark", vx - 14, vx, 10, 28, 1.0, 0.45, y=24.8 * s)
        # Side brass bolts holding monolithic barrel trunnion
        for bx in (-332, -396, -460):
            b.cyl_y("brass", bx, 4, 23.0 * s, 25.8 * s, 3.0, segs=10, bevel=0.35)
        # Bottom bevel trim & rear charging slot guide lip
        b.bar("fde_d", -280, -30, 34, 44, 1.0, 0.45, y=23.6 * s)
    # Lower forward handguard Picatinny shroud lip
    b.bar("steel", -518, -320, -10.0, -4.0, 14.5, 0.9)

    # --- Stock (iconic FDE SCAR-H folding "boot" stock) ---
    b.assembly("stock")
    # Heavy steel folding hinge block anchored inside rear receiver
    b.bar("steel", -8, 28, -32, 25, 22.8, 1.8)
    b.cyl_z("dark", 18, -22.5, -34, 26, 6.2, segs=14, bevel=0.55)
    # Main FDE boot stock body
    b.part("fde", [
        (22, 24), (86, 24), (114, 32), (236, 32), (264, 20),
        (266, -88), (232, -96), (204, -88), (190, -38), (22, -32),
    ], 18.8, 2.0)
    # Elevated adjustable cheek riser saddle
    b.bar("fde_d", 94, 232, 22, 34.5, 19.6, 1.2)
    # Side recessed latch pockets, adjustment rail & brass screws
    for s in (-1, 1):
        b.bar("dark", 66, 184, -18, 6, 1.3, 0.65, y=18.6 * s)
        b.bar("fde_d", 78, 174, -14, 2, 1.0, 0.45, y=19.6 * s)
        b.cyl_y("metal", 78, -8, 18.0 * s, 20.6 * s, 3.6, segs=12, bevel=0.4)
        b.bar("steel", 206, 254, -82, -16, 1.2, 0.55, y=18.5 * s)
    # Grooved rubber recoil buttpad
    b.part("dark", [(258, 24), (278, 22), (280, -92), (260, -96)], 19.8, 1.8)
    for j in range(6):
        z = -84 + j * 17
        b.bar("lower", 276, 282.2, z, z + 10, 16.5, 0.65)

    return b


def build_kilo():
    pal = {
        "lower": ("293138", STEEL),
        "upper": ("47525b", STEEL),
        "hg": ("3f4952", STEEL),
        "dark": ("181d22", STEEL),
        "metal": ("76818b", STEEL),
        "accent": ("74afa4", BRASS),
        "rubber": ("1f2429", RUBBER),
    }
    b = WeaponBuilder("kilo", pal)

    # --- Frame (crisp HK433 extruded receiver + precision octagonal M-LOK handguard) ---
    b.assembly("frame")
    b.part("lower", [
        (4, 5), (-296, 5), (-296, -32), (-272, -36), (-196, -36), (-184, -32), (4, -32),
    ], 21.5, 1.8)
    b.bar("dark", -280, -198, -42, -30, 23.0, 1.3)
    # Monolithic faceted HK433 upper receiver (top z=43 clear of ry=44)
    b.loft_oct("upper", [
        (6.0, 22.0, 18.8, 4.0, 43.2, 2.5, 5.5),
        (-296.0, 22.0, 18.8, 4.0, 43.2, 2.5, 5.5),
    ], bevel=1.05)
    # Recessed side lightening pockets + crisp teal HK accent inlay
    for s in (-1, 1):
        b.bar("dark", -280, -206, 12, 31, 1.2, 0.55, y=21.8 * s)
        b.bar("accent", -272, -214, 19, 24, 0.9, 0.35, y=22.6 * s)
        b.bar("dark", -180, -34, -22, -16, 1.0, 0.4, y=21.7 * s)

    # Precision beveled octagonal M-LOK free-float handguard (x=-290..-540)
    b.loft_oct("hg", [
        (-290.0, 23.0, 21.2, -16.5, 33.0, 5.5, 6.2),
        (-318.0, 22.0, 20.4, -15.5, 32.5, 5.5, 6.0),
        (-520.0, 20.6, 19.2, -14.0, 31.8, 5.2, 5.8),
        (-542.0, 21.4, 20.0, -14.5, 32.2, 5.2, 5.8),
    ], bevel=1.15)
    # Clamped barrel-nut rear collar with side bolts
    b.shell("dark", -306, -284, 24.5, -18.5, 34.5, 1.2, 5.0, 6.0)
    for s in (-1, 1):
        b.cyl_y("accent", -295, -4, 23.2 * s, 25.6 * s, 3.3, segs=12, bevel=0.4)
        # Elongated M-LOK side slots
        for j in range(5):
            sx = -336 - j * 42
            b.bar("metal", sx - 16, sx + 16, 1.0, 14.0, 1.1, 0.5, y=21.2 * s)
            b.bar("dark", sx - 13, sx + 13, 3.5, 11.5, 0.9, 0.35, y=22.0 * s)
        b.bar("accent", -508, -326, -7.5, -3.5, 0.85, 0.3, y=21.0 * s)
        b.bar("dark", -510, -324, 21.5, 26.5, 0.9, 0.35, y=20.0 * s)
    # Bottom hand-stop rail strip
    b.bar("dark", -524, -318, -19.0, -13.5, 13.0, 0.9)

    # --- Stock (HK433 folding trapezoid tactical stock) ---
    b.assembly("stock")
    b.bar("dark", -8, 24, -28.8, 20.8, 22.0, 1.8)
    b.cyl_z("metal", 16, -21.5, -28.0, 20.0, 5.5, segs=12, bevel=0.5)
    b.part("hg", [
        (20, 20), (88, 22), (118, 28), (228, 26), (264, 18),
        (266, -92), (236, -94), (218, -50), (116, -30), (20, -24),
    ], 17.5, 1.9)
    b.part("dark", [(106, 20), (236, 20), (240, 32), (112, 32)], 16.5, 1.3)
    for s in (-1, 1):
        b.bar("dark", 52, 198, -16, 10, 1.4, 0.65, y=17.4 * s)
        b.bar("accent", 122, 186, -4, 2, 0.9, 0.35, y=18.5 * s)
        b.bar("upper", 224, 256, -78, -18, 1.2, 0.55, y=17.4 * s)
    b.part("rubber", [(260, 20), (282, 18), (284, -95), (262, -97)], 18.8, 1.8)
    for j in range(6):
        z = -85 + j * 17
        b.bar("dark", 279, 285.5, z, z + 10, 15.6, 0.65)

    return b


def build_ram7():
    pal = {
        "od": ("454f3f", RUBBER),
        "od_d": ("31392d", RUBBER),
        "upper": ("282f2b", STEEL),
        "dark": ("181c1a", RUBBER),
        "metal": ("707a74", STEEL),
        "accent": ("a6976c", BRASS),
    }
    b = WeaponBuilder("ram7", pal)

    # --- Frame (monolithic olive-drab IWI Tavor bullpup chassis + M-LOK forend) ---
    b.assembly("frame")
    # Monolithic Tavor polymer body (rear face z=+170 joins stock_assembly buttpad cleanly!)
    b.part("od", [
        (170, 42), (-270, 42), (-286, 24), (-282, -38), (-120, -38),
        (-50, -28), (56, -28), (80, -56), (170, -76),
    ], 22.8, 2.1)
    # Beveled upper steel rail spine (top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (40.0, 21.0, 17.8, 16.0, 47.6, 2.5, 4.5),
        (-272.0, 21.0, 17.8, 16.0, 47.6, 2.5, 4.5),
    ], bevel=1.0)
    # Cheek weld saddle atop rear bullpup body
    b.bar("dark", 42, 164, 38, 44.5, 19.8, 1.2)
    # Layered side grip panels, recessed pockets, brass accent line & takedown bosses
    for s in (-1, 1):
        b.bar("od_d", -22, 134, -22, 10, 1.5, 0.75, y=22.4 * s)
        b.bar("dark", 6, 118, -16, 4, 1.1, 0.5, y=23.5 * s)
        b.bar("od_d", -220, -90, -16, 2, 1.3, 0.6, y=22.6 * s)
        b.bar("accent", -232, 110, 16, 22, 0.9, 0.35, y=23.0 * s)
        for dx in (-180, -40, 100):
            b.cyl_y("metal", dx, -24, 21.8 * s, 24.4 * s, 3.6, segs=12, bevel=0.45)
    # Flared rear bullpup magwell collar at z=+92
    b.box("dark", 92, 0, -34, 76, 48, 16, bevel=1.5)
    # Sculpted tactical M-LOK forend (x=-260..-420, stepped inside chassis hw=22.8)
    b.loft_oct("od_d", [
        (-260.0, 21.6, 19.8, -16.0, 32.5, 5.2, 5.6),
        (-405.0, 20.8, 19.2, -14.5, 31.8, 5.0, 5.4),
        (-422.0, 21.4, 19.8, -15.5, 32.2, 5.0, 5.4),
    ], bevel=1.1)
    for s in (-1, 1):
        for j in range(3):
            vx = -304 - j * 40
            b.bar("dark", vx - 13, vx + 13, 2, 14, 1.0, 0.45, y=21.2 * s)
        b.bar("accent", -404, -290, -6, -2, 0.85, 0.3, y=21.2 * s)
    # Underside hand-stop lip
    b.bar("dark", -420, -396, -20, -12, 14.5, 0.9)

    return b


def build_m13():
    pal = {
        "lower": ("20252b", STEEL),
        "upper": ("2f3740", STEEL),
        "hg": ("262d35", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("707a84", STEEL),
        "bronze": ("b7824b", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("m13", pal)

    # --- Frame (billet SIG MCX receiver + perforated cylindrical LVAW suppressor handguard) ---
    b.assembly("frame")
    b.part("lower", [
        (4, 5), (-296, 5), (-296, -32), (-272, -36), (-196, -36), (-184, -32), (4, -32),
    ], 21.5, 1.8)
    b.bar("dark", -280, -198, -42, -30, 23.0, 1.3)
    # Billet MCX upper receiver (top z=43 clear of ry=44)
    b.loft_oct("upper", [
        (6.0, 22.0, 18.8, 4.0, 43.2, 2.5, 5.2),
        (-296.0, 22.0, 18.8, 4.0, 43.2, 2.5, 5.2),
    ], bevel=1.0)
    for s in (-1, 1):
        b.bar("dark", -282, -210, 12, 31, 1.2, 0.55, y=21.8 * s)
        b.bar("bronze", -270, -222, 19, 23.5, 0.9, 0.35, y=22.6 * s)
        b.bar("dark", -176, -30, -23, -17, 1.0, 0.4, y=21.7 * s)

    # Iconic SIG MCX LVAW suppressor-ready round-octagonal vented handguard shroud
    b.cyl("hg", -548, -290, 0.0, 8.0, 23.6, segs=24, bevel=1.2)
    b.shell("upper", -550, -530, 23.8, -15.0, 32.5, 1.2, 6.0, 6.5)
    b.shell("dark", -312, -288, 25.0, -17.0, 34.0, 1.2, 6.0, 6.5)
    # Raised cooling collar rings + bronze index bands + slotted vents
    for j in range(6):
        rx = -318 - j * 40
        b.ring_x("dark", rx - 3.5, rx + 3.5, 0.0, 8.0, 25.0, 22.0, segs=22, bevel=0.45)
    b.ring_x("bronze", -532, -526, 0.0, 8.0, 25.2, 22.6, segs=22, bevel=0.35)
    b.ring_x("bronze", -318, -312, 0.0, 8.0, 25.4, 22.8, segs=22, bevel=0.35)
    for s in (-1, 1):
        for j in range(5):
            vx = -336 - j * 40
            b.bar("dark", vx - 12, vx + 12, 3, 13, 1.0, 0.4, y=23.4 * s)
    # Underside rail mounting flat
    b.bar("dark", -524, -320, -18.5, -13.0, 12.5, 0.9)

    # --- Stock (minimalist SIG MCX folding skeleton stock on Picatinny rear rail) ---
    b.assembly("stock")
    b.bar("dark", -6, 22, -26.8, 20.8, 21.6, 1.6)
    b.cyl_z("metal", 14, -21.0, -26.0, 19.6, 5.2, segs=12, bevel=0.45)
    # Twin machined steel skeleton struts (stepped clear to avoid coplanar overlap)
    b.part("upper", [(18, 17.0), (264, 17.0), (266, -2), (18, 0)], 11.5, 1.5)
    b.part("upper", [(18, -12), (242, -88), (254, -70), (26, 0)], 10.5, 1.4)
    b.bar("dark", 122, 138, -42, 4, 9.8, 0.9)
    b.part("upper", [(234, 19.0), (266, 19.0), (268, -94), (238, -94)], 14.5, 1.6)
    b.bar("rubber", 104, 228, 16, 22.5, 13.8, 1.1)
    # Compact rubber buttpad
    b.part("rubber", [(262, 20), (282, 18), (284, -95), (264, -97)], 17.5, 1.7)
    for j in range(6):
        z = -85 + j * 17
        b.bar("dark", 279, 285.0, z, z + 10, 14.5, 0.65)

    return b


def main():
    clear_scene()
    builders = [build_ak47(), build_scar(), build_kilo(), build_ram7(), build_m13()]
    export_class("rifles", "Sturmgewehre", builders)


if __name__ == "__main__":
    main()
