"""Build Blender 4.5 exterior shells for all 5 shotguns (IDs 11..15).

Run: ../.tools/blender-4.5.18-linux-x64/blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_shotguns.py
Outputs: Nachtschicht/weapon_shells_shotguns.gd, output/Waffen/Schrotflinten.blend
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from weapon_shell_lib import (
    BRASS,
    CHROME,
    ENAMEL,
    RUBBER,
    STEEL,
    WOOD,
    WeaponBuilder,
    clear_scene,
    export_class,
)


def _shotgun_wood_stock(b, pal_wood="wood", pal_dark="rubber", pal_brass="brass", top_z=6.0):
    """Shared sculpted oiled-walnut sporting shotgun buttstock (z=-12..+286)."""
    b.assembly("stock")
    # Brass receiver collar / spacer (stepped clear of receiver rear face x=4.0)
    b.bar(pal_brass, -10, 5.4, -34.8, top_z + 0.8, 21.0, 1.5)
    def st_ring(hw, zb, zt, pinch=4.5):
        return [
            (-hw + pinch, zb), (hw - pinch, zb), (hw, zb + 6),
            (hw, zt - 6), (hw - pinch, zt), (-hw + pinch, zt),
            (-hw, zt - 6), (-hw, zb + 6),
        ]
    b.loft(pal_wood, [
        (-8.0, st_ring(19.0, -35.0, top_z, 4.5)),
        (42.0, st_ring(16.0, -78.0, -14.0, 4.2)),
        (86.0, st_ring(16.8, -86.0, -24.0, 4.2)),
        (124.0, st_ring(19.2, -88.0, -20.0, 4.5)),
        (256.0, st_ring(20.6, -120.0, -8.0, 4.8)),
        (268.0, st_ring(20.2, -114.0, -8.0, 4.6)),
    ], bevel=1.2)
    # Subtle sculpted Monte Carlo cheek ridge on both flanks
    for s in (-1, 1):
        b.bar(pal_wood, 126, 250, -52, -15, 2.2, 1.0, y=19.8 * s, skew=3.0)
    # Grooved rubber recoil pad
    b.part(pal_dark, [
        (264, -8), (284, -10), (286, -114), (268, -121),
    ], 20.5, 1.8)
    for j in range(6):
        z = -108 + j * 17.5
        b.bar("dark", 282, 287.6, z, z + 10, 17.0, 0.65)


def build_pump():
    pal = {
        "steel": ("242a30", STEEL),
        "upper": ("373f47", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("78828b", STEEL),
        "wood": ("804124", WOOD),
        "wood_d": ("582a16", WOOD),
        "brass": ("cfa054", BRASS),
        "rubber": ("1b1f23", RUBBER),
        "shell_r": ("b23023", ENAMEL),
        "chrome": ("c4cdd4", CHROME),
    }
    b = WeaponBuilder("pump", pal)
    l = 725.0

    # --- Frame (sleek rounded Remington 870 receiver + ventilated rib + 5-shell side saddle) ---
    b.assembly("frame")
    b.loft_oct("steel", [
        (4.0, 22.0, 19.2, -34.0, 39.2, 6.0, 9.5),
        (-296.0, 22.0, 19.2, -34.0, 39.2, 6.0, 9.5),
    ], bevel=1.2)
    # Subtle brass top accent rails & crisp sculpted underside bevel
    for s in (-1, 1):
        b.bar("brass", -272, -20, 36.2, 39.0, 0.9, 0.35, y=12.0 * s)
    # Tactical 5-shell side saddle carrier on left receiver flank (-Y / Godot -X)
    b.bar("rubber", -249, -81, -28, 28, 4.4, 1.1, y=-25.0)
    for i in range(5):
        sx = -98.0 - 33.0 * i
        b.cyl_z("shell_r", sx, -36.0, -30.0, 24.0, 10.2, segs=16, bevel=0.55)
        b.cyl_z("brass", sx, -36.0, 20.0, 36.0, 11.0, segs=16, bevel=0.45)
        b.cyl_z("brass", sx, -36.0, 35.0, 38.6, 12.0, segs=16, bevel=0.35)
        b.cyl_z("chrome", sx, -36.0, 37.8, 39.2, 4.0, segs=10, bevel=0.2)

    # --- Action (separate AO: sculpted turned oiled-walnut corncob pump forend!) ---
    b.assembly("action")
    mid_x = -l * 0.655
    stations = [
        (mid_x + 102, 18.0),
        (mid_x + 86, 28.0),
        (mid_x + 68, 30.2),
        (mid_x - 68, 29.5),
        (mid_x - 86, 27.0),
        (mid_x - 102, 22.0),
        (mid_x - 108, 18.0),
    ]
    b.cyl_taper("wood", stations, cy=0.0, cz=-26.0, segs=26, bevel=0.6)
    # Deep machined corncob grip grooves & twin brass end-cap ferrules
    for i in range(10):
        gx = mid_x + 58.0 - i * 12.5
        b.ring_x("wood_d", gx - 2.0, gx + 2.0, 0.0, -26.0, 30.8, 26.8, segs=22, bevel=0.35)
    for sx in (-1, 1):
        b.ring_x("brass", mid_x + sx * 90 - 2.6, mid_x + sx * 90 + 2.6, 0.0, -26.0, 28.4, 21.5, segs=24, bevel=0.4)

    _shotgun_wood_stock(b, "wood", "rubber", "brass", 6.0)
    return b


def build_origin12():
    pal = {
        "steel": ("222930", STEEL),
        "upper": ("38434e", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("78828b", STEEL),
        "rubber": ("1b1f24", RUBBER),
        "accent": ("82a8b2", BRASS),
    }
    b = WeaponBuilder("origin12", pal)

    # --- Frame (wide Origin-12 receiver + flared magwell + wide ventilated quad-rail handguard) ---
    b.assembly("frame")
    b.loft_oct("steel", [
        (4.0, 24.0, 22.0, -34.0, 43.2, 4.5, 5.5),
        (-328.0, 24.0, 22.0, -34.0, 43.2, 4.5, 5.5),
    ], bevel=1.15)
    # Heavy flared magwell collar at z_mag = -230
    b.box("dark", -230, 0, -36, 92, 52, 18, bevel=1.6)
    for s in (-1, 1):
        b.bar("accent", -312, -160, 22, 26.5, 0.9, 0.35, y=24.0 * s)
    # Wide ventilated quad-rail handguard (x=-320..-570)
    b.loft_oct("upper", [
        (-320.0, 25.0, 23.2, -18.0, 34.0, 5.5, 6.0),
        (-570.0, 24.0, 22.4, -17.0, 33.2, 5.2, 5.8),
    ], bevel=1.15)
    b.shell("dark", -332, -314, 27.0, -20.0, 35.8, 1.3, 5.0, 5.5)
    b.shell("dark", -574, -558, 25.8, -18.5, 34.8, 1.3, 5.0, 5.5)
    for s in (-1, 1):
        b.bar("rubber", -546, -344, -2, 18, 3.0, 0.9, y=25.8 * s)
        for j in range(10):
            rx = -352 - j * 20
            b.bar("dark", rx - 3, rx + 3, 0, 16, 1.0, 0.35, y=28.6 * s)
    for j in range(7):
        bx = -346 - j * 32
        b.bar("dark", bx - 5, bx + 5, -22.5, -16.5, 11.5, 0.8)

    # --- Stock (heavy tactical collapsible shotgun stock) ---
    b.assembly("stock")
    b.cyl("dark", -8, 260, 0.0, -2.0, 16.0, segs=22, bevel=0.9)
    b.part("steel", [(78, 20), (262, 22), (270, 10), (270, -26), (78, -22)], 19.8, 1.9)
    b.part("upper", [(86, -18), (118, -18), (232, -88), (258, -96), (226, -98), (112, -38)], 15.5, 1.6)
    b.part("steel", [(234, 14), (268, 14), (270, -96), (238, -96)], 18.2, 1.8)
    for s in (-1, 1):
        b.bar("accent", 122, 212, -4, 2, 0.9, 0.35, y=20.0 * s)
    b.part("rubber", [(264, 22), (284, 20), (286, -98), (266, -100)], 20.0, 1.8)
    for j in range(6):
        z = -88 + j * 17
        b.bar("dark", 281, 287.5, z, z + 10, 16.8, 0.65)

    return b


def build_aa12():
    pal = {
        "od": ("3b433d", RUBBER),
        "od_d": ("282e29", RUBBER),
        "upper": ("4b554d", STEEL),
        "dark": ("161a17", RUBBER),
        "metal": ("768078", STEEL),
        "accent": ("c98d4c", BRASS),
    }
    b = WeaponBuilder("aa12", pal)

    # --- Frame (iconic monolithic olive-slate bolted clam-shell AA-12 chassis) ---
    b.assembly("frame")
    # Monolithic body reaching z=+184 (joins stock_assembly buttpad cleanly!)
    b.part("od", [
        (184, 46), (-428, 46), (-442, 24), (-434, -36), (-330, -38),
        (-100, -32), (20, -32), (56, -62), (184, -78),
    ], 27.6, 2.2)
    # Bolted steel upper spine (top z=47.5 clear of ry=48!)
    b.loft_oct("upper", [
        (40.0, 24.5, 21.0, 18.0, 47.6, 3.0, 4.8),
        (-426.0, 24.5, 21.0, 18.0, 47.6, 3.0, 4.8),
    ], bevel=1.05)
    # Recessed side lightening pockets, 5 angled forward cooling vents, bolts & brass accent strip
    for s in (-1, 1):
        b.bar("od_d", -48, 130, -26, 2, 1.8, 0.85, y=27.5 * s)
        b.bar("od_d", -222, -78, -18, 0, 1.6, 0.75, y=27.5 * s)
        b.bar("accent", -252, 170, 9, 15, 1.0, 0.35, y=28.0 * s)
        for j in range(5):
            vx = -240 - j * 34
            b.bar("dark", vx - 8, vx + 6, -12, 22, 1.3, 0.5, y=27.8 * s, skew=3.0)
        for dx in (-80, 130):
            b.cyl_y("metal", dx, -18, 26.8 * s, 29.8 * s, 4.0, segs=12, bevel=0.45)
        b.bar("dark", -220, 100, -32, -28, 1.0, 0.35, y=27.9 * s)
    # Forward collar shroud & underside hand-stop lip
    b.shell("dark", -446, -424, 28.0, -38.0, 45.0, 1.5, 5.5, 6.0)
    b.bar("dark", -430, -398, -41.8, -35.8, 14.8, 1.0)

    return b


def build_double_barrel():
    pal = {
        "steel": ("2c3137", STEEL),
        "upper": ("444b52", STEEL),
        "dark": ("161a1e", STEEL),
        "chrome": ("c4cdd4", CHROME),
        "wood": ("7e4022", WOOD),
        "wood_d": ("562916", WOOD),
        "brass": ("d4a659", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("double_barrel", pal)
    l = 785.0

    # --- Frame (engraved steel Browning 725 boxlock receiver + brass side bands + top lever) ---
    b.assembly("frame")
    b.part("steel", [
        (4, 33), (-224, 33), (-232, 20), (-228, -36), (-10, -36), (4, -28),
    ], 21.8, 2.1)
    # Machined engraved brass side-bands & pivot hinge screw
    b.bar("brass", -190, -42, -11, 7, 23.0, 1.2)
    for s in (-1, 1):
        b.bar("dark", -176, -56, -7, 3, 1.0, 0.4, y=22.9 * s)
        b.cyl_y("chrome", -72, -6, 22.0 * s, 24.4 * s, 4.2, segs=14, bevel=0.4)
        b.cyl_y("chrome", -202, -16, 21.0 * s, 24.0 * s, 5.0, segs=14, bevel=0.45)
    # Curved brushed-chrome break-action top locking lever
    b.box_rot("chrome", -38, 0, 36.2, 44, 9, 8, rx=0, ry=0, rz=8.5, bevel=0.9)

    # --- Action (hinged twin stacked over/under barrels + schnabel walnut forend!) ---
    b.assembly("action")
    for bz in (18.0, -14.0):
        b.cyl("upper", -l, -215.0, 0.0, bz, 14.8, segs=26, bevel=0.7)
        b.ring_x("chrome", -216.0, -212.0, 0.0, bz, 15.0, 11.0, segs=20, bevel=0.35)
        b.cyl("dark", -215.0, -213.0, 0.0, bz, 10.9, segs=18, bevel=0.2)
        b.ring_x("chrome", -l - 3.0, -l + 4.0, 0.0, bz, 15.1, 10.5, segs=22, bevel=0.4)
    # Ventilated center joining rib
    b.bar("dark", -l + 6.0, -216.0, -6.0, 10.0, 6.2, 0.6)
    # Sculpted tapered oiled-walnut schnabel forend hugging lower barrel
    b.loft_oct("wood", [
        (-218.0, 19.6, 18.2, -42.0, -10.0, 6.0, 4.0),
        (-360.0, 18.6, 17.4, -40.5, -10.5, 6.0, 4.0),
        (-445.0, 16.8, 15.6, -37.5, -12.0, 5.5, 3.8),
        (-476.0, 13.0, 12.2, -30.0, -16.0, 4.5, 3.5),
    ], bevel=1.15)
    for j in range(7):
        gx = -242 - j * 27
        b.bar("wood_d", gx - 3.0, gx + 3.0, -43.0, -39.0, 13.5, 0.5)
    # Brass forend release catch plate
    b.bar("brass", -428, -398, -42.5, -36.5, 6.2, 0.6)

    _shotgun_wood_stock(b, "wood", "rubber", "brass", 6.0)
    return b


def build_ksg():
    pal = {
        "tan": ("645a48", RUBBER),
        "tan_d": ("4a4234", RUBBER),
        "steel": ("2b3137", STEEL),
        "dark": ("161a1e", RUBBER),
        "metal": ("76818b", STEEL),
        "accent": ("74b8a8", BRASS),
    }
    b = WeaponBuilder("ksg", pal)
    l = 618.0

    # --- Frame (iconic tan Kel-Tec KSG bolted clam-shell bullpup + dual-tube front yoke) ---
    b.assembly("frame")
    # Rear face z=+184 joins stock_assembly buttpad cleanly!
    b.part("tan", [
        (184, 42), (-316, 42), (-326, 22), (-322, -38), (-130, -38),
        (-60, -28), (40, -28), (64, -62), (184, -74),
    ], 27.6, 2.2)
    b.bar("dark", -10, 130, 39.5, 47.0, 21.0, 1.3)
    for s in (-1, 1):
        b.bar("tan_d", -220, 120, -1, 17, 1.6, 0.75, y=27.6 * s)
        b.bar("tan_d", -280, -80, -29, -15, 1.5, 0.65, y=27.6 * s)
        b.bar("accent", -230, 150, 28, 33, 0.9, 0.35, y=28.0 * s)
        for dx in (-220, -60, 100):
            b.cyl_y("metal", dx, -22, 26.8 * s, 29.8 * s, 4.0, segs=12, bevel=0.45)
        for j in range(4):
            sx = 20 + j * 32
            b.bar("dark", sx - 5, sx + 5, -8, 20, 1.8, 0.6, y=28.4 * s)
    # Heavy steel dual-tube front clamp yoke anchored at -l*0.82
    b.box("dark", -l * 0.82, 0, -4, 15, 54, 54, bevel=1.8)
    for s in (-1, 1):
        b.cyl("steel", -l * 0.92, -l * 0.30, 16.0 * s, -22.0, 13.0, segs=20, bevel=0.6)
        b.cyl("metal", -l * 0.94, -l * 0.90, 16.0 * s, -22.0, 14.2, segs=18, bevel=0.5)

    # --- Action (separate AO: wide matte-black KSG dual-tube pump forend!) ---
    b.assembly("action")
    b.loft_oct("dark", [
        (-340.0, 27.6, 25.0, -48.0, -8.0, 7.5, 6.5),
        (-518.0, 26.8, 24.2, -48.0, -8.0, 7.5, 6.5),
    ], bevel=1.3)
    # Front & rear hand-stop flanges + crisp grip ribs
    b.shell("steel", -346, -334, 29.5, -52.0, -7.0, 1.2, 6.5, 6.0)
    b.shell("steel", -524, -512, 28.8, -52.0, -7.0, 1.2, 6.5, 6.0)
    for j in range(8):
        rx = -360 - j * 18.5
        b.bar("steel", rx - 3.0, rx + 3.0, -50.8, -45.5, 21.0, 0.65)

    return b


def main():
    clear_scene()
    builders = [build_pump(), build_origin12(), build_aa12(), build_double_barrel(), build_ksg()]
    export_class("shotguns", "Schrotflinten", builders)


if __name__ == "__main__":
    main()
