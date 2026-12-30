"""Build Blender 4.5 exterior shells for all 6 SMGs (IDs 5..10).

Run: ../.tools/blender-4.5.18-linux-x64/blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_smgs.py
Outputs: Nachtschicht/weapon_shells_smgs.gd, output/Waffen/SMGs.blend
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from weapon_shell_lib import (
    BRASS,
    CHROME,
    PAINT,
    RUBBER,
    STEEL,
    WeaponBuilder,
    clear_scene,
    export_class,
)


def build_mp5():
    pal = {
        "steel": ("20262c", STEEL),
        "upper": ("2f3740", STEEL),
        "poly": ("1b1f24", RUBBER),
        "dark": ("13171b", STEEL),
        "metal": ("737e88", STEEL),
        "brass": ("b58c52", BRASS),
    }
    b = WeaponBuilder("mp5", pal)

    # --- Frame (classic tubular HK MP5 upper + cocking tube + tropical ribbed forearm) ---
    b.assembly("frame")
    b.part("steel", [
        (4, 8), (-234, 8), (-234, -34), (-150, -34), (-136, -42), (-20, -40), (4, -28),
    ], 19.6, 1.8)
    # Iconic tubular stamped upper receiver
    b.cyl("upper", -240, 6, 0.0, 16.0, 20.0, segs=26, bevel=1.2)
    # Upper cocking tube extending above forearm + left cocking slot & front cap ring
    b.cyl("upper", -404, -220, 0.0, 26.0, 10.8, segs=20, bevel=0.8)
    b.ring_x("dark", -410, -396, 0.0, 26.0, 12.6, 8.8, segs=20, bevel=0.45)
    b.bar("dark", -338, -228, 22.0, 30.0, 1.8, 0.5, y=-10.2)
    # Sloped magwell collar & paddle release frame
    b.bar("dark", -232, -148, -42, -26, 20.8, 1.3)
    for s in (-1, 1):
        b.bar("dark", -142, -32, -24, -18, 1.0, 0.4, y=19.8 * s)
        b.bar("metal", -196, -158, -14, -4, 0.9, 0.35, y=20.2 * s)
    # Sculpted wide tropical ribbed polymer forearm (z=-32..+24, x=-230..-392)
    def mp5_hg_ring(hw, zb, zt):
        return [
            (-hw + 8, zb), (hw - 8, zb), (hw + 2.0, (zb + zt) * 0.40),
            (hw - 1.5, zt - 6), (hw - 9, zt), (-hw + 9, zt),
            (-hw + 1.5, zt - 6), (-hw - 2.0, (zb + zt) * 0.40),
        ]
    b.loft("poly", [
        (-230.0, mp5_hg_ring(22.0, -32.0, 24.0)),
        (-310.0, mp5_hg_ring(21.5, -31.0, 23.0)),
        (-388.0, mp5_hg_ring(19.5, -28.0, 22.0)),
        (-395.0, mp5_hg_ring(17.5, -25.0, 21.0)),
    ], bevel=1.1)
    # Grip grooves & recessed sling pin on wide MP5 forearm
    for j in range(5):
        gx = -252 - j * 27
        b.bar("dark", gx - 3.5, gx + 3.5, -33.0, -28.0, 16.0, 0.65)
    for s in (-1, 1):
        b.bar("dark", -364, -254, -14, 0, 1.1, 0.45, y=21.6 * s)
    b.cyl_y("metal", -382, 16, -21.0, 21.0, 3.0, segs=10, bevel=0.35)

    # --- Stock (iconic HK MP5A3 collapsible twin-rail steel stock) ---
    b.assembly("stock")
    b.cyl("steel", -12, 18, 0.0, -2.0, 21.6, segs=24, bevel=1.1)
    b.bar("dark", -8, 22, -26, 20, 22.4, 1.5)
    for s in (-1, 1):
        b.bar("metal", 2, 236, -12, 2, 2.8, 0.9, y=20.0 * s)
        b.bar("dark", 4, 228, -9, -1, 1.2, 0.4, y=22.4 * s)
    # Concave ribbed rubber buttplate
    b.part("poly", [
        (228, 28), (250, 28), (253, -86), (232, -88), (230, -30), (226, 10),
    ], 20.8, 1.8)
    for j in range(6):
        z = -76 + j * 16
        b.bar("dark", 249, 254.5, z, z + 9, 17.5, 0.65)

    return b


def build_vector():
    pal = {
        "poly": ("262b31", RUBBER),
        "poly_d": ("181c20", RUBBER),
        "upper": ("343b43", STEEL),
        "dark": ("13171b", STEEL),
        "metal": ("737e88", STEEL),
        "accent": ("d88e46", BRASS),
    }
    b = WeaponBuilder("vector", pal)

    # --- Frame (iconic angular KRISS Super-V descending recoil block chassis) ---
    b.assembly("frame")
    b.part("poly", [
        (6, 14), (-356, 14), (-366, 2), (-356, -42), (-276, -48),
        (-264, -122), (-186, -132), (-150, -82), (-136, -26), (6, -26),
    ], 21.8, 2.0)
    # Upper machined steel receiver hood (top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (8.0, 21.5, 18.8, 10.0, 47.6, 2.8, 4.8),
        (-356.0, 21.5, 18.8, 10.0, 47.6, 2.8, 4.8),
    ], bevel=1.05)
    # Beveled forward shroud nose cap
    b.shell("dark", -370, -352, 22.8, -44.0, 44.0, 1.4, 4.5, 5.5)
    # Recessed Super-V side service hatches, cooling gills & crisp orange-gold trim stripe
    for s in (-1, 1):
        b.bar("poly_d", -252, -182, -92, -30, 1.8, 0.85, y=21.8 * s)
        b.bar("dark", -242, -192, -82, -40, 1.0, 0.45, y=23.2 * s)
        b.bar("accent", -286, -74, 16.0, 22.8, 1.1, 0.4, y=22.4 * s)
        for j in range(4):
            gx = -270 - j * 22
            b.bar("dark", gx - 10, gx, -22, 6, 1.2, 0.45, y=22.2 * s)
        for px in (-264, -162, -62):
            b.cyl_y("metal", px, -18, 21.0 * s, 23.8 * s, 3.0, segs=10, bevel=0.35)
    # Lower forward accessory rail lip
    b.bar("dark", -352, -280, -49.5, -42.0, 14.0, 0.9)

    # --- Stock (angular KRISS Vector folding boxy skeleton polymer stock) ---
    b.assembly("stock")
    b.bar("upper", -8, 24, -29.0, 25.0, 22.0, 1.7)
    b.cyl_z("metal", 16, -21.5, -28.0, 24.0, 5.6, segs=12, bevel=0.5)
    # Chamfered upper & lower beams + bracing web
    b.part("poly", [(18, 22), (242, 22), (246, -2), (18, 2)], 15.5, 1.6)
    b.part("poly", [(18, -12), (236, -86), (244, -62), (26, -4)], 14.0, 1.5)
    b.bar("poly_d", 122, 144, -52, 8, 13.0, 1.2)
    b.part("poly", [(222, 20), (246, 20), (248, -92), (226, -92)], 17.5, 1.7)
    # Grooved buttpad
    b.part("dark", [(240, 22), (256, 20), (258, -94), (242, -96)], 19.0, 1.7)
    for j in range(6):
        z = -84 + j * 17
        b.bar("poly", 253, 259.0, z, z + 10, 15.6, 0.65)

    return b


def build_p90():
    pal = {
        "od": ("343e38", RUBBER),
        "od_d": ("232a26", RUBBER),
        "upper": ("444f48", STEEL),
        "dark": ("161b18", RUBBER),
        "metal": ("748078", STEEL),
        "accent": ("73b8a6", BRASS),
    }
    b = WeaponBuilder("p90", pal)

    # --- Frame (true monolithic FN P90 thumbhole bullpup body + open top-mag bridge!) ---
    b.assembly("frame")
    # Upper main body (rear face z=+184 joins stock_assembly buttpad cleanly!)
    b.part("od", [
        (184, 44), (-280, 44), (-294, 30), (-294, -34), (-286, -52), (-218, -62),
        (-134, -54), (-80, -42), (-36, 4), (64, 8), (106, -12), (128, -60), (184, -62),
    ], 21.8, 2.2)
    # Lower thumbhole bridge & sweeping integrated forward grip
    b.part("od", [
        (184, -42), (118, -44), (20, -46), (-42, -60), (-82, -58),
        (-110, -40), (-220, -40), (-220, -68), (-40, -80), (184, -86),
    ], 19.8, 2.0)
    # Molded side relief pockets, textured grip grooves & teal trim accent (clear of thumbhole!)
    for s in (-1, 1):
        b.bar("od_d", 134, 174, -52, -16, 1.4, 0.7, y=21.7 * s)
        b.bar("od_d", -260, -110, -34, -12, 1.4, 0.7, y=21.7 * s)
        b.bar("accent", -265, -25, 22, 27, 0.9, 0.35, y=22.2 * s)
        for j in range(4):
            gz = -18 - j * 6.5
            b.bar("dark", -118, -94, gz, gz + 3.0, 0.9, 0.3, y=22.3 * s)
        b.cyl_y("metal", 145, -52, 21.0 * s, 23.6 * s, 4.5, segs=12, bevel=0.4)
    # Integral curved trigger guard & trigger blade
    b.rod("od", (-148, 0, -46), (-162, 0, -76), 4.5, segs=10, bevel=0.4)
    b.rod("od", (-162, 0, -76), (-214, 0, -76), 4.5, segs=10, bevel=0.4)
    b.rod("od", (-214, 0, -76), (-226, 0, -48), 4.5, segs=10, bevel=0.4)
    b.bar("metal", -190, -178, -68, -46, 5.0, 0.8)

    # Twin-pillar upper optic bridge (keeps z=44..64 magazine channel open to -Y / Godot -X!)
    b.part("upper", [(-12, 42), (-18, 70), (-46, 70), (-43, 42)], 17.8, 1.5)
    b.part("upper", [(-260, 42), (-260, 70), (-280, 70), (-286, 42)], 17.8, 1.5)
    b.loft_oct("upper", [
        (-15.0, 19.0, 16.5, 65.5, 73.8, 2.0, 3.0),
        (-283.0, 19.0, 16.5, 65.5, 73.8, 2.0, 3.0),
    ], bevel=0.85)
    # Side accessory rail pads near muzzle
    for s in (-1, 1):
        b.bar("dark", -264, -196, 23, 37, 2.6, 0.7, y=22.4 * s)

    return b


def build_mp7():
    pal = {
        "poly": ("283036", RUBBER),
        "poly_d": ("1a2025", RUBBER),
        "upper": ("3d464f", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("7a8690", STEEL),
        "accent": ("7a9aa6", BRASS),
    }
    b = WeaponBuilder("mp7", pal)

    # --- Frame (compact angular HK MP7A1 PDW chassis + louver cooling gills) ---
    b.assembly("frame")
    b.loft_oct("poly", [
        (4.0, 19.8, 19.5, -26.0, 14.0, 3.2, 2.5),
        (-308.0, 19.8, 19.5, -26.0, 14.0, 3.2, 2.5),
    ], bevel=1.1)
    # Upper steel rail spine & hood (top z=39.5 clear of ry=40!)
    b.loft_oct("upper", [
        (6.0, 20.6, 17.5, 10.0, 39.6, 2.2, 3.8),
        (-306.0, 20.6, 17.5, 10.0, 39.6, 2.2, 3.8),
    ], bevel=0.95)
    # Forward chamfered muzzle collar shroud
    b.shell("dark", -312, -296, 21.6, -27.0, 38.0, 1.3, 4.0, 4.5)
    # Angled side cooling gills & crisp accent trim strip
    for s in (-1, 1):
        b.bar("poly_d", -286, -138, -8, 18, 1.3, 0.65, y=19.8 * s)
        for j in range(5):
            gx = -156 - j * 27
            b.bar("dark", gx - 8, gx + 4, -5, 15, 0.9, 0.35, y=20.9 * s, skew=3.0)
        b.bar("accent", -280, -34, 17, 21.5, 0.9, 0.35, y=20.2 * s)
        for dx in (-24, -124):
            b.cyl_y("metal", dx, -14, 19.0 * s, 21.6 * s, 3.0, segs=10, bevel=0.35)
    # Lower forward hand-stop lip
    b.bar("dark", -306, -276, -30.5, -24.5, 13.0, 0.8)

    # --- Stock (authentic retractable HK MP7 twin-rod wire stock) ---
    b.assembly("stock")
    b.cyl("dark", -12, 16, 0.0, -4.0, 20.6, segs=22, bevel=1.0)
    b.bar("dark", -8, 20, -24, 16, 21.0, 1.4)
    for s in (-1, 1):
        b.bar("metal", 2, 236, -11, 1, 2.5, 0.8, y=19.5 * s)
    b.part("poly", [
        (228, 28), (249, 28), (252, -86), (231, -88),
    ], 19.6, 1.7)
    for j in range(6):
        z = -76 + j * 16
        b.bar("dark", 248, 253.5, z, z + 9, 16.5, 0.6)

    return b


def build_bizon():
    pal = {
        "steel": ("25292c", STEEL),
        "upper": ("363d42", STEEL),
        "dark": ("14181b", STEEL),
        "metal": ("737e88", STEEL),
        "brass": ("c38b4e", BRASS),
        "rubber": ("1b1f22", RUBBER),
    }
    b = WeaponBuilder("bizon", pal)

    # --- Frame (stamped AK-74U-derived PP-19 Bizon receiver + scalloped helical collar) ---
    b.assembly("frame")
    b.part("steel", [(4, 22), (-264, 22), (-264, -28), (4, -28)], 20.8, 1.8)
    # Stamped ribbed upper dust cover (top z=39.5 clear of ry=40!)
    b.loft_oct("upper", [
        (2.0, 20.2, 16.0, 14.0, 39.6, 2.2, 7.5),
        (-262.0, 20.2, 16.0, 14.0, 39.6, 2.2, 7.5),
    ], bevel=0.95)
    for j in range(5):
        rx = -34 - j * 42
        b.bar("dark", rx - 4, rx + 4, 36.2, 40.2, 13.0, 0.5)
    # Rivet plates & rear left hinge boss
    for s in (-1, 1):
        b.bar("dark", -180, -138, -14, -2, 1.0, 0.45, y=20.9 * s)
        for rx in (-250, -234, -20, -6):
            b.cyl_y("metal", rx, 10, 20.0 * s, 22.4 * s, 2.7, segs=10, bevel=0.35)
    # Forward scalloped upper handguard shroud cradling top of helical drum mag
    b.loft_oct("steel", [
        (-262.0, 21.8, 19.0, -4.0, 35.0, 4.0, 6.5),
        (-388.0, 20.2, 17.5, -2.0, 33.5, 4.0, 6.0),
    ], bevel=1.0)
    b.shell("dark", -276, -260, 23.0, -6.0, 36.5, 1.2, 4.0, 6.0)
    for s in (-1, 1):
        for j in range(3):
            vx = -298 - j * 30
            b.bar("dark", vx - 10, vx + 10, 8, 22, 1.0, 0.4, y=20.8 * s)
        b.bar("brass", -376, -280, -0.5, 3.0, 0.85, 0.3, y=21.2 * s)

    # --- Stock (iconic AKS-74 / Bizon side-folding triangular steel skeleton stock) ---
    b.assembly("stock")
    b.bar("dark", -8, 22, -29.0, 21.0, 21.5, 1.7)
    b.cyl_z("metal", 14, -21.5, -28.0, 20.0, 5.5, segs=12, bevel=0.45)
    b.part("upper", [(16, 18), (242, 18), (244, 0), (16, 2)], 10.5, 1.4)
    b.part("upper", [(16, -22), (236, -86), (244, -68), (24, -4)], 9.8, 1.4)
    b.bar("dark", 122, 138, -46, 6, 8.8, 0.85)
    b.part("rubber", [(234, 20), (254, 18), (256, -94), (236, -96)], 18.0, 1.7)
    for j in range(6):
        z = -84 + j * 17
        b.bar("dark", 251, 257.0, z, z + 10, 15.0, 0.6)

    return b


def build_aug_smg():
    pal = {
        "tan": ("625b47", RUBBER),
        "tan_d": ("484234", RUBBER),
        "upper": ("2c3238", STEEL),
        "dark": ("181c20", RUBBER),
        "metal": ("76818b", STEEL),
        "accent": ("85b59f", BRASS),
    }
    b = WeaponBuilder("aug_smg", pal)

    # --- Frame (iconic khaki Steyr AUG bullpup polymer chassis + black extruded receiver) ---
    b.assembly("frame")
    # Monolithic AUG bullpup chassis (rear face z=+172 joins stock_assembly cleanly!)
    b.part("tan", [
        (172, 42), (-280, 42), (-296, 24), (-292, -38), (-130, -38),
        (-60, -28), (56, -28), (78, -44), (172, -76),
    ], 22.0, 2.2)
    # Matte-black extruded AUG upper receiver housing (top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (20.0, 20.5, 17.2, 14.0, 47.6, 2.8, 4.8),
        (-312.0, 20.5, 17.2, 14.0, 47.6, 2.8, 4.8),
    ], bevel=1.0)
    # Molded cheek pad saddle, side relief pockets & grip grooves
    b.bar("dark", 42, 166, 38, 44.5, 19.0, 1.1)
    for s in (-1, 1):
        b.bar("tan_d", -28, 128, -26, 4, 1.4, 0.7, y=22.0 * s)
        b.bar("dark", -14, 114, -20, -2, 1.0, 0.45, y=23.0 * s)
        b.bar("tan_d", -224, -108, -20, 2, 1.4, 0.65, y=22.0 * s)
        b.bar("accent", -202, 78, 16, 22, 0.9, 0.35, y=22.4 * s)
        for j in range(4):
            vx = -236 - j * 18
            b.bar("dark", vx - 4, vx + 4, -18, 0, 0.9, 0.35, y=22.5 * s)
        b.cyl_y("metal", 100, -14, 21.0 * s, 23.8 * s, 3.6, segs=12, bevel=0.4)
    # Flared rear magwell collar at z=+92
    b.box("dark", 92, 0, -32, 56, 48, 16, bevel=1.5)
    # Forward tapered barrel shroud nose
    b.shell("upper", -324, -296, 21.0, -14.0, 38.0, 1.3, 4.5, 5.5)

    return b


def main():
    clear_scene()
    builders = [build_mp5(), build_vector(), build_p90(), build_mp7(), build_bizon(), build_aug_smg()]
    export_class("smgs", "SMGs", builders)


if __name__ == "__main__":
    main()
