"""Build Blender 4.5 exterior shells for all 4 sniper/DMR rifles (IDs 22..25).

Run: ../.tools/blender-4.5.18-linux-x64/blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_snipers.py
Outputs: Nachtschicht/weapon_shells_snipers.gd, output/Waffen/Scharfschuetzen.blend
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


def build_ax50():
    pal = {
        "tan": ("786a54", RUBBER),
        "tan_d": ("584d3d", RUBBER),
        "upper": ("252b31", STEEL),
        "dark": ("15191d", STEEL),
        "metal": ("737e88", STEEL),
        "brass": ("caa468", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("ax50", pal)

    # --- Frame (Accuracy International FDE modular chassis + steel upper + vented AI handguard) ---
    b.assembly("frame")
    b.part("tan", [(4, 24), (-342, 24), (-342, -38), (4, -32)], 23.6, 2.0)
    b.bar("dark", -332, -196, -42, -34, 24.4, 1.3)
    # Dark-steel monolithic upper rail spine (top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (6.0, 22.0, 18.8, 12.0, 47.6, 2.5, 4.5),
        (-520.0, 21.0, 17.8, 12.0, 45.2, 2.5, 4.5),
    ], bevel=1.0)
    for s in (-1, 1):
        b.bar("tan_d", -262, -60, -21, -3, 1.5, 0.7, y=23.6 * s)
        b.bar("dark", -252, -70, -17, -7, 1.0, 0.45, y=24.6 * s)
        for dx in (-70, -260):
            b.cyl_y("metal", dx, -26, 22.8 * s, 25.4 * s, 3.6, segs=12, bevel=0.45)
    # Precision octagonal vented AI handguard shroud (x=-340..-560)
    b.loft_oct("tan", [
        (-340.0, 24.4, 22.4, -17.0, 34.0, 5.8, 6.2),
        (-560.0, 22.6, 20.8, -15.5, 32.8, 5.5, 6.0),
    ], bevel=1.15)
    b.shell("upper", -356, -334, 26.0, -19.0, 36.0, 1.3, 5.5, 6.0)
    b.shell("dark", -564, -546, 23.8, -16.5, 34.0, 1.2, 5.0, 5.5)
    for s in (-1, 1):
        for j in range(4):
            vx = -376 - j * 44
            b.bar("metal", vx - 15, vx + 15, 2, 16, 1.1, 0.45, y=23.2 * s)
            b.bar("dark", vx - 12, vx + 12, 4.5, 13.5, 0.9, 0.35, y=24.0 * s)
        b.bar("brass", -540, -366, -7, -3.5, 0.85, 0.3, y=22.8 * s)

    # --- Stock (AI AX50 precision folding thumbhole chassis stock) ---
    b.assembly("stock")
    b.part("tan", [
        (-6, 22), (120, 20), (264, 22), (274, 12), (274, -96), (250, -96),
        (228, -38), (120, -30), (-6, -30),
    ], 21.0, 2.0)
    b.part("tan", [(22, -96), (258, -78), (258, -100), (22, -114)], 16.0, 1.6)
    # Adjustable elevated cheek rest with twin thumb-screws
    b.part("rubber", [(116, 38), (240, 38), (240, 18), (116, 18)], 16.5, 1.5)
    for s in (-1, 1):
        b.bar("tan_d", 104, 236, -16, 8, 1.3, 0.6, y=21.0 * s)
        for sx in (132, 212):
            b.cyl_y("metal", sx, 24, 19.8 * s, 23.2 * s, 3.8, segs=12, bevel=0.4)
    # Thick recoil buttpad
    b.part("rubber", [(270, 18), (288, 16), (290, -100), (272, -102)], 21.2, 1.8)
    for j in range(7):
        z = -90 + j * 15.5
        b.bar("dark", 286, 291.5, z, z + 9.5, 18.0, 0.65)

    return b


def build_kar98():
    pal = {
        "wood": ("6e3c22", WOOD),
        "wood_d": ("4c2715", WOOD),
        "steel": ("242a31", STEEL),
        "dark": ("14181c", STEEL),
        "chrome": ("c8d0d6", CHROME),
        "brass": ("c59b56", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("kar98", pal)

    # --- Frame (full-length oiled-walnut Mauser Kar98k stock + steel receiver ring + bands) ---
    b.assembly("frame")
    def k98_ring(hw, zb, zt, pinch=4.8):
        return [
            (-hw + pinch, zb), (hw - pinch, zb), (hw, zb + 6),
            (hw, zt - 5), (hw - pinch, zt), (-hw + pinch, zt),
            (-hw, zt - 5), (-hw, zb + 6),
        ]
    # Sculpted tapered walnut full-length stock (z=+6..-580)
    b.loft("wood", [
        (6.0, k98_ring(19.2, -36.0, 8.0, 4.5)),
        (-120.0, k98_ring(19.8, -36.0, 12.0, 4.8)),
        (-280.0, k98_ring(19.2, -34.0, 14.0, 4.8)),
        (-450.0, k98_ring(17.5, -29.0, 12.5, 4.5)),
        (-564.0, k98_ring(15.0, -24.5, 10.0, 4.0)),
        (-582.0, k98_ring(12.8, -21.0, 6.0, 3.8)),
    ], bevel=1.15)
    # Upper walnut barrel handguard covering rear half of barrel
    b.loft_oct("wood", [
        (-216.0, 16.0, 13.5, 13.0, 31.0, 3.2, 6.5),
        (-310.0, 15.8, 13.2, 13.0, 30.2, 3.2, 6.5),
        (-516.0, 14.2, 11.8, 12.0, 27.8, 3.0, 5.8),
    ], bevel=0.95)
    # Side finger-grasping grooves along Mauser forend
    for s in (-1, 1):
        b.bar("wood_d", -498, -326, -12, -2, 1.1, 0.5, y=18.2 * s)
    # Gleaming brushed-steel Mauser 98 receiver ring & rear bridge (top z=31.5 clear of ry=32)
    b.cyl("chrome", -172, -30, 0.0, 14.0, 19.6, segs=24, bevel=1.1)
    b.bar("chrome", -178, -148, 8.0, 31.5, 17.5, 1.2)
    b.bar("steel", -52, -22, 8.0, 29.0, 16.8, 1.1)
    # Twin blued-steel barrel bands + bayonet lug + cleaning rod
    for bz in (-310.0, -520.0):
        b.ring_x("steel", bz - 7.5, bz + 7.5, 0.0, 2.0, 24.8, 17.5, segs=22, bevel=0.55)
        b.cyl_y("chrome", bz, 2.0, 22.0, 26.2, 3.2, segs=10, bevel=0.35)
    # Front bayonet nosecap lug & stainless cleaning rod underneath
    b.bar("steel", -596, -562, -25, -14, 7.2, 0.8)
    b.cyl("chrome", -680, -480, 0.0, -24.0, 3.8, segs=12, bevel=0.35)
    # Floorplate strip underneath receiver
    b.bar("steel", -210, -86, -38.2, -32.0, 12.5, 0.8)

    # --- Stock (classic curved Mauser Kar98k oiled-walnut buttstock) ---
    b.assembly("stock")
    b.bar("brass", -12, 4.4, -34.6, 4.6, 19.6, 1.4)
    b.loft("wood", [
        (-8.0, k98_ring(18.6, -35.0, 4.0, 4.4)),
        (42.0, k98_ring(16.0, -78.0, -14.0, 4.2)),
        (86.0, k98_ring(16.8, -86.0, -24.0, 4.2)),
        (126.0, k98_ring(19.0, -88.0, -20.0, 4.5)),
        (256.0, k98_ring(20.4, -120.0, -8.0, 4.8)),
        (268.0, k98_ring(20.0, -114.0, -8.0, 4.6)),
    ], bevel=1.2)
    # Iconic Kar98k side metal takedown disc / bolt-disassembly grommet
    for s in (-1, 1):
        b.cyl_y("chrome", 174, -46, 18.8 * s, 21.0 * s, 8.2, segs=16, bevel=0.45)
        b.cyl_y("dark", 174, -46, 19.8 * s, 21.5 * s, 4.2, segs=12, bevel=0.3)
    # Steel/rubber cupped buttplate
    b.part("rubber", [
        (264, -8), (284, -10), (286, -114), (268, -121),
    ], 20.2, 1.8)
    for j in range(6):
        z = -108 + j * 17.5
        b.bar("dark", 282, 287.5, z, z + 10, 16.8, 0.65)

    return b


def build_hdr():
    pal = {
        "chassis": ("2f363b", STEEL),
        "chassis_d": ("1d2327", STEEL),
        "upper": ("46504b", STEEL),
        "dark": ("14181b", STEEL),
        "metal": ("76818b", STEEL),
        "accent": ("8aa69e", BRASS),
        "rubber": ("1a1f23", RUBBER),
    }
    b = WeaponBuilder("hdr", pal)

    # --- Frame (heavy angular CheyTac M200 / HDR chassis + massive ventilated barrel shroud) ---
    b.assembly("frame")
    b.part("chassis", [(4, 24), (-342, 24), (-342, -38), (4, -32)], 23.8, 2.0)
    b.bar("dark", -330, -192, -43, -34, 24.6, 1.3)
    # Massive monolithic upper rail spine (x=+6..-565, top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (6.0, 22.0, 18.8, 12.0, 47.6, 2.5, 4.5),
        (-565.0, 21.0, 17.8, 12.0, 45.2, 2.5, 4.5),
    ], bevel=1.0)
    for s in (-1, 1):
        b.bar("chassis_d", -262, -60, -21, -3, 1.5, 0.7, y=23.6 * s)
        b.bar("accent", -250, -72, -14, -10, 0.9, 0.35, y=24.8 * s)
        for dx in (-70, -260):
            b.cyl_y("metal", dx, -26, 22.8 * s, 25.4 * s, 3.6, segs=12, bevel=0.45)
    # Heavy ventilated octagonal CheyTac M200 shroud (x=-330..-580)
    b.loft_oct("upper", [
        (-330.0, 25.0, 23.0, -17.5, 34.0, 5.8, 6.2),
        (-580.0, 23.0, 21.2, -15.5, 32.8, 5.5, 6.0),
    ], bevel=1.15)
    b.shell("dark", -346, -324, 26.8, -19.5, 36.2, 1.3, 5.5, 6.0)
    b.shell("dark", -584, -566, 24.4, -16.5, 34.2, 1.2, 5.0, 5.5)
    for s in (-1, 1):
        for j in range(5):
            vx = -362 - j * 42
            b.bar("metal", vx - 14, vx + 14, 2, 16, 1.1, 0.45, y=23.6 * s)
            b.bar("dark", vx - 11, vx + 11, 4.5, 13.5, 0.9, 0.35, y=24.4 * s)
        b.bar("accent", -558, -356, -7.5, -4.0, 0.85, 0.3, y=23.2 * s)

    # --- Stock (CheyTac M200 sliding chassis sniper stock with twin guide bars) ---
    b.assembly("stock")
    b.bar("dark", -10, 24, -30.8, 22.8, 22.6, 1.8)
    for s in (-1, 1):
        b.cyl("metal", 12, 266, 17.5 * s, -4.0, 6.2, segs=16, bevel=0.5)
        b.cyl("chassis_d", 12, 266, 17.5 * s, -32.0, 5.2, segs=14, bevel=0.45)
    # Rear heavy frame & elevated adjustable cheek saddle
    b.part("chassis", [
        (206, 24), (272, 22), (274, -98), (236, -98), (218, -42), (206, -40),
    ], 21.0, 1.9)
    b.part("rubber", [(116, 38), (242, 38), (242, 18), (116, 18)], 16.8, 1.5)
    b.bar("accent", 126, 232, 16.5, 20.5, 18.0, 0.8)
    b.part("rubber", [(270, 18), (288, 16), (290, -100), (272, -102)], 21.4, 1.8)
    for j in range(7):
        z = -90 + j * 15.5
        b.bar("dark", 286, 291.5, z, z + 9.5, 18.0, 0.65)

    return b


def build_ebr14():
    pal = {
        "sage": ("5f686f", STEEL),
        "sage_d": ("3f474e", STEEL),
        "upper": ("2c333a", STEEL),
        "dark": ("161a1e", STEEL),
        "metal": ("88929b", CHROME),
        "brass": ("c69a57", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("ebr14", pal)

    # --- Frame (machined Sage aluminum Mk 14 EBR chassis + dark M14 action + vented handguard) ---
    b.assembly("frame")
    b.part("sage", [(4, 22), (-332, 22), (-332, -34), (4, -32)], 21.8, 1.9)
    # Dark steel M14 upper action (top z=43.5 clear of ry=44!)
    b.loft_oct("upper", [
        (6.0, 20.5, 17.5, 14.0, 43.6, 2.5, 4.8),
        (-328.0, 20.5, 17.5, 14.0, 43.6, 2.5, 4.8),
    ], bevel=1.0)
    # Side relief channels & op-rod guide
    for s in (-1, 1):
        b.bar("sage_d", -312, -46, -12.6, 8.8, 1.3, 0.6, y=21.8 * s)
        b.bar("dark", -298, -62, -8.2, 1.8, 1.0, 0.4, y=22.7 * s)
        b.bar("brass", -302, -210, 14, 18, 0.9, 0.35, y=22.2 * s)
    # Perforated machined Sage aluminum EBR handguard (x=-320..-520)
    b.loft_oct("sage", [
        (-320.0, 21.6, 19.8, -11.0, 31.0, 4.8, 5.2),
        (-520.0, 20.2, 18.6, -10.0, 30.2, 4.5, 5.0),
    ], bevel=1.1)
    b.shell("dark", -334, -314, 23.0, -13.0, 33.0, 1.2, 4.5, 5.0)
    for s in (-1, 1):
        for j in range(4):
            vx = -352 - j * 42
            b.bar("dark", vx - 14, vx + 14, 4, 16, 1.1, 0.45, y=20.8 * s)
        b.bar("dark", -504, -342, -8, -4, 0.9, 0.35, y=20.4 * s)

    # --- Stock (Sage EBR collapsible twin-rod telescoping chassis stock) ---
    b.assembly("stock")
    b.cyl("dark", -12, 16, 0.0, -4.0, 21.4, segs=22, bevel=1.0)
    b.bar("sage_d", -8, 20, -28, 18, 22.0, 1.5)
    for s in (-1, 1):
        b.bar("metal", 2, 236, -11, 1, 2.8, 0.85, y=20.0 * s)
    # Elevated kydex cheek rest saddle
    b.part("rubber", [(124, 26), (228, 26), (232, -8), (128, -8)], 18.5, 1.6)
    b.part("rubber", [(230, 28), (250, 28), (252, -86), (232, -88)], 21.0, 1.8)
    for j in range(6):
        z = -76 + j * 16
        b.bar("dark", 248, 253.5, z, z + 9.5, 17.6, 0.65)

    return b


def main():
    clear_scene()
    builders = [build_ax50(), build_kar98(), build_hdr(), build_ebr14()]
    export_class("snipers", "Scharfschuetzen", builders)


if __name__ == "__main__":
    main()
