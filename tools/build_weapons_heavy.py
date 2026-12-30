"""Build Blender 4.5 exterior shells for all 3 LMGs + 3 Specials (IDs 26..31).

Run: ../.tools/blender-4.5.18-linux-x64/blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_heavy.py
Outputs: Nachtschicht/weapon_shells_heavy.gd, output/Waffen/SchwereWaffen.blend
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from weapon_shell_lib import (
    BRASS,
    CHROME,
    LIGHT,
    RUBBER,
    STEEL,
    WOOD,
    WeaponBuilder,
    clear_scene,
    export_class,
)


def _lmg_top_cover(b, upper_tone, dark_tone):
    """Separate AO hinged feed-tray top cover for M249/PKM (hinges around x=-278, z=48)."""
    b.assembly("action")
    b.loft_oct(upper_tone, [
        (-16.0, 24.5, 22.0, 37.0, 52.8, 3.0, 4.8),
        (-274.0, 24.5, 22.0, 37.0, 52.8, 3.0, 4.8),
    ], bevel=1.0)
    # Stamped longitudinal & transverse stiffening ribs
    for s in (-1, 1):
        for j in range(5):
            rx = -60 - j * 42
            b.bar(dark_tone, rx - 5.0, rx + 5.0, 49.5, 54.4, 3.6, 0.55, y=19.8 * s)
    # Rear cover latch housing
    b.bar(dark_tone, -34, -12, 42, 53.6, 12.0, 0.85)


def build_m249():
    pal = {
        "steel": ("2b3238", STEEL),
        "upper": ("3d4750", STEEL),
        "dark": ("15191d", STEEL),
        "metal": ("78828b", STEEL),
        "brass": ("d2a052", BRASS),
        "rubber": ("1b1f23", RUBBER),
        "od": ("4a513e", RUBBER),
    }
    b = WeaponBuilder("m249", pal)

    # --- Frame (heavy stamped M249 box receiver + ventilated heat-shield handguard + carry handle) ---
    b.assembly("frame")
    b.part("steel", [(4, 30), (-320, 30), (-320, -38), (4, -36)], 27.6, 2.0)
    b.loft_oct("upper", [
        (6.0, 27.0, 24.0, 16.0, 39.8, 3.0, 4.5),
        (-318.0, 27.0, 24.0, 16.0, 39.8, 3.0, 4.5),
    ], bevel=1.05)
    # Hinge barrel pivot at (x=-278, z=48) & brass barrel-change latch
    b.cyl_y("metal", -278, 48.0, -31.5, 31.5, 8.8, segs=16, bevel=0.55)
    b.bar("brass", -273, -247, 21, 35, 3.2, 0.75, y=-29.0)
    # Side reinforcement ribs & rivets
    for s in (-1, 1):
        b.bar("dark", -300, -40, -24, -16, 1.2, 0.5, y=27.6 * s)
        for rx in (-288, -220, -140, -60):
            b.cyl_y("metal", rx, 10, 26.8 * s, 29.4 * s, 2.8, segs=10, bevel=0.35)
    # Ventilated perforated heat-shield handguard (x=-310..-510)
    b.loft_oct("steel", [
        (-310.0, 26.8, 25.0, -21.0, 33.0, 6.2, 6.5),
        (-510.0, 25.8, 24.0, -20.0, 32.0, 6.0, 6.2),
    ], bevel=1.2)
    b.shell("dark", -324, -304, 28.5, -23.0, 35.0, 1.3, 5.5, 6.0)
    b.shell("dark", -514, -496, 27.2, -21.5, 33.8, 1.2, 5.0, 5.5)
    for s in (-1, 1):
        for j in range(5):
            vx = -336 - j * 36
            b.bar("dark", vx - 10, vx + 10, 2, 16, 1.1, 0.45, y=26.6 * s)
    # Angled top right carry handle
    b.rod("dark", (-240, 26, 30), (-240, 52, 66), 4.8, segs=8, bevel=0.35)
    b.rod("rubber", (-240, 52, 66), (-340, 52, 66), 6.2, segs=10, bevel=0.45)
    b.rod("dark", (-340, 52, 66), (-340, 23, 26), 4.8, segs=8, bevel=0.35)

    _lmg_top_cover(b, "upper", "dark")

    # --- Stock (heavy M249 SAW/Para open-frame skeletonized buttstock) ---
    b.assembly("stock")
    b.bar("dark", -8, 26, -32, 24, 24.0, 1.8)
    b.part("steel", [(2, 22), (262, 20), (268, -8), (80, -16), (2, -18)], 20.0, 1.9)
    b.part("steel", [(50, -16), (254, -94), (266, -70), (90, -14)], 18.8, 1.8)
    b.part("steel", [(232, 18), (268, 18), (270, -102), (234, -102)], 21.0, 1.9)
    b.part("rubber", [(264, 20), (284, 18), (286, -104), (266, -106)], 22.0, 1.8)
    for j in range(6):
        z = -94 + j * 18
        b.bar("dark", 282, 287.5, z, z + 10.5, 18.5, 0.65)

    return b


def build_pkm():
    pal = {
        "steel": ("333c37", STEEL),
        "upper": ("46504a", STEEL),
        "dark": ("161b18", STEEL),
        "metal": ("76817b", STEEL),
        "wood": ("734023", WOOD),
        "wood_d": ("502b17", WOOD),
        "brass": ("cc964d", BRASS),
        "rubber": ("1b1f23", RUBBER),
    }
    b = WeaponBuilder("pkm", pal)

    # --- Frame (Soviet olive-slate stamped PKM receiver + riveted ribs + carry handle) ---
    b.assembly("frame")
    b.part("steel", [(4, 30), (-320, 30), (-320, -38), (4, -36)], 27.6, 2.0)
    b.loft_oct("upper", [
        (6.0, 27.0, 24.0, 16.0, 39.8, 3.0, 4.5),
        (-318.0, 27.0, 24.0, 16.0, 39.8, 3.0, 4.5),
    ], bevel=1.05)
    b.cyl_y("metal", -278, 48.0, -31.5, 31.5, 8.8, segs=16, bevel=0.55)
    b.bar("brass", -273, -247, 21, 35, 3.2, 0.75, y=-29.0)
    for s in (-1, 1):
        b.bar("dark", -300, -30, -24, -14, 1.3, 0.55, y=27.6 * s)
        b.bar("brass", -280, -170, 8, 12, 0.9, 0.35, y=28.0 * s)
        for rx in (-288, -226, -158, -92, -32):
            b.cyl_y("metal", rx, 12, 26.8 * s, 29.4 * s, 2.8, segs=10, bevel=0.35)
    # Heavy ventilated forward gas-tube shroud & handguard
    b.loft_oct("steel", [
        (-310.0, 26.8, 24.8, -21.0, 33.0, 6.2, 6.5),
        (-510.0, 25.4, 23.6, -20.0, 32.0, 6.0, 6.2),
    ], bevel=1.2)
    b.shell("dark", -324, -304, 28.5, -23.0, 35.0, 1.3, 5.5, 6.0)
    for s in (-1, 1):
        for j in range(5):
            vx = -336 - j * 36
            b.bar("dark", vx - 10, vx + 10, 2, 16, 1.1, 0.45, y=26.6 * s)
    # Angled carry handle
    b.rod("dark", (-240, 26, 30), (-240, 52, 66), 4.8, segs=8, bevel=0.35)
    b.rod("wood", (-240, 52, 66), (-340, 52, 66), 6.4, segs=10, bevel=0.45)
    b.rod("dark", (-340, 52, 66), (-340, 23, 26), 4.8, segs=8, bevel=0.35)

    _lmg_top_cover(b, "upper", "dark")

    # --- Stock (iconic hollow Russian laminated oiled-walnut PKM buttstock!) ---
    b.assembly("stock")
    b.bar("dark", -12, 6, -32, 20, 24.0, 1.6)
    b.part("wood", [(-6, 20), (90, 10), (260, 4), (264, -28), (106, -22), (-6, -14)], 20.8, 2.0)
    b.part("wood", [(-6, -22), (124, -42), (264, -72), (258, -106), (100, -64), (-6, -38)], 19.8, 1.9)
    b.part("wood", [(234, 4), (268, 4), (268, -108), (234, -102)], 21.8, 2.0)
    b.part("rubber", [(264, 4), (282, 2), (284, -108), (266, -110)], 22.8, 1.8)
    for j in range(6):
        z = -98 + j * 18
        b.bar("dark", 280, 285.5, z, z + 10.5, 19.0, 0.65)

    return b


def build_holger():
    pal = {
        "poly": ("23282d", RUBBER),
        "upper": ("343d46", STEEL),
        "dark": ("14181c", STEEL),
        "metal": ("76818b", STEEL),
        "accent": ("a69375", BRASS),
    }
    b = WeaponBuilder("holger", pal)

    # --- Frame (HK G36/MG36 receiver + iconic open-arch carry-rail bridge + long slotted handguard) ---
    b.assembly("frame")
    b.part("poly", [(4, 30), (-320, 30), (-320, -38), (4, -36)], 27.0, 2.0)
    b.loft_oct("upper", [
        (6.0, 26.8, 23.8, 16.0, 49.6, 3.0, 4.5),
        (-318.0, 26.8, 23.8, 16.0, 49.6, 3.0, 4.5),
    ], bevel=1.05)
    # Iconic HK G36 open-arch carry-rail bridge (top z=71.8 clear of ry=72!)
    b.part("upper", [(-40, 48), (-56, 67), (-84, 67), (-72, 48)], 18.0, 1.5)
    b.part("upper", [(-268, 48), (-272, 67), (-300, 67), (-314, 48)], 18.0, 1.5)
    b.loft_oct("upper", [
        (-51.0, 19.0, 16.5, 62.0, 71.8, 2.0, 3.0),
        (-304.0, 19.0, 16.5, 62.0, 71.8, 2.0, 3.0),
    ], bevel=0.85)
    # Side relief panels & accent inlay
    for s in (-1, 1):
        b.bar("dark", -286, -42, -14, 8, 1.3, 0.6, y=27.0 * s)
        b.bar("accent", -274, -56, -5, -1, 0.9, 0.35, y=27.9 * s)
    # Long ventilated slotted polymer MG36 handguard (x=-310..-530)
    b.loft_oct("upper", [
        (-310.0, 26.8, 25.0, -21.0, 33.0, 6.2, 6.5),
        (-530.0, 25.4, 23.8, -20.0, 32.0, 6.0, 6.2),
    ], bevel=1.2)
    b.shell("dark", -324, -304, 28.5, -23.0, 35.0, 1.3, 5.5, 6.0)
    for s in (-1, 1):
        for j in range(5):
            vx = -342 - j * 38
            b.bar("dark", vx - 12, vx + 12, 2, 16, 1.1, 0.45, y=26.6 * s)
            b.bar("accent", vx - 9, vx + 9, -10, -6.5, 0.85, 0.3, y=26.0 * s)

    # --- Stock (HK G36 side-folding perforated skeleton polymer stock) ---
    b.assembly("stock")
    b.bar("dark", -8, 24, -28.8, 22.8, 22.5, 1.7)
    b.cyl_z("metal", 16, -22.0, -28.0, 22.0, 5.8, segs=12, bevel=0.5)
    b.part("poly", [(18, 20), (242, 18), (244, -2), (18, 0)], 14.5, 1.5)
    b.part("poly", [(18, -18), (236, -88), (244, -68), (24, -4)], 13.5, 1.5)
    b.bar("dark", 122, 140, -48, 6, 12.0, 1.0)
    b.part("poly", [(232, 20), (254, 18), (256, -94), (236, -96)], 19.0, 1.7)
    for j in range(6):
        z = -84 + j * 17
        b.bar("dark", 251, 257.0, z, z + 10, 15.8, 0.65)

    return b


def build_railgun():
    pal = {
        "steel": ("242e38", STEEL),
        "upper": ("3a4957", STEEL),
        "dark": ("141a20", STEEL),
        "metal": ("788996", STEEL),
        "brass": ("d29c4a", BRASS),
        "glow": ("52e6ff", LIGHT),
        "rubber": ("1b2128", RUBBER),
    }
    b = WeaponBuilder("railgun", pal)
    l = 620.0
    rlen = l - 325.0
    rxc = -305.0 - rlen * 0.5

    # --- Frame (armored electromagnetic railgun chassis + twin parallel rails + plasma core + coils) ---
    b.assembly("frame")
    b.part("steel", [(4, 44), (-308, 44), (-322, 24), (-316, -36), (4, -34)], 24.0, 2.1)
    # Recessed side cooling vents & glowing cyan energy conduit inlays (stepped cleanly off chassis face)
    for s in (-1, 1):
        b.bar("dark", -290, -48, -2, 14, 1.4, 0.55, y=24.3 * s)
        b.bar("glow", -278, -60, 3, 9, 0.9, 0.3, y=25.6 * s)
        for j in range(4):
            vx = -210 - j * 24
            b.bar("dark", vx - 9, vx, -21, -7, 1.2, 0.4, y=24.6 * s)
        b.bar("brass", -296, -36, 26, 31, 1.0, 0.35, y=24.6 * s)
    # Twin parallel machined electromagnetic accelerator rails
    for s in (-1, 1):
        b.box("upper", rxc, 17.0 * s, 8.0, rlen, 12.0, 38.0, bevel=1.3)
        b.bar("dark", -305.0 - rlen, -305.0, 14.0, 22.0, 1.2, 0.4, y=23.2 * s)
    # Glowing inner plasma core strip between the rails
    b.box("glow", rxc, 0.0, 8.0, rlen, 10.0, 12.0, bevel=0.6)
    # 5 beveled copper/brass electromagnetic induction coil yokes
    for j in range(5):
        cx = -310.0 - j * ((rlen - 20.0) / 4.0)
        b.box("brass", cx, 0.0, 8.0, 12.0, 54.0, 48.0, bevel=1.4)
    # Sculpted forward accelerator muzzle housing cap anchored at -l
    b.loft_oct("upper", [
        (-l + 32.0, 29.0, 25.0, -18.0, 34.0, 5.5, 6.2),
        (-l, 26.0, 22.0, -14.0, 30.0, 5.2, 5.8),
    ], bevel=1.15)
    b.ring_x("glow", -l - 1.5, -l + 4.0, 0.0, 8.0, 19.0, 13.0, segs=22, bevel=0.35)

    # --- Stock (armored capacitor-housing tactical stock) ---
    b.assembly("stock")
    b.bar("dark", -6, 24, -30, 24, 22.0, 1.7)
    b.part("steel", [
        (16, 24), (110, 26), (266, 24), (272, 16), (272, -104), (242, -104),
        (220, -44), (124, -30), (16, -28),
    ], 19.8, 1.9)
    b.part("upper", [(112, 22), (246, 22), (248, 36), (118, 36)], 16.5, 1.4)
    for s in (-1, 1):
        b.bar("dark", 46, 206, -16, 8, 1.3, 0.6, y=19.8 * s)
        b.bar("glow", 62, 190, -6, -1, 0.9, 0.3, y=20.9 * s)
    b.part("rubber", [(268, 22), (286, 18), (288, -108), (270, -108)], 20.6, 1.8)
    for j in range(7):
        z = -96 + j * 17
        b.bar("dark", 284, 289.5, z, z + 10, 17.5, 0.65)

    return b


def build_needler():
    pal = {
        "poly": ("2b2834", RUBBER),
        "upper": ("403b4d", STEEL),
        "dark": ("18161f", STEEL),
        "chrome": ("c6d0d6", CHROME),
        "glow": ("ff8247", LIGHT),
        "teal": ("6ee5d8", BRASS),
        "rubber": ("1b1922", RUBBER),
    }
    b = WeaponBuilder("needler", pal)
    l = 632.0

    # --- Frame (sleek faceted flechette carbine cowling + tri-barrel chrome emitter cluster) ---
    b.assembly("frame")
    b.part("poly", [
        (4, 48), (-290, 48), (-380, 44), (-420, 28), (-414, -34), (4, -32),
    ], 23.8, 2.2)
    # Stepped steel upper spine (keeps flank crystal rack at y=±22, z=54 completely clear!)
    b.loft_oct("upper", [
        (-60.0, 25.5, 21.0, 18.0, 53.5, 3.0, 5.0),
        (-408.0, 23.5, 19.0, 18.0, 44.0, 3.0, 5.0),
    ], bevel=1.05)
    for s in (-1, 1):
        b.bar("teal", -300, -60, 2, 10, 1.0, 0.35, y=24.2 * s)
        b.bar("dark", -230, -50, -21, -7, 1.3, 0.6, y=24.0 * s)
        for j in range(4):
            vx = -310 - j * 24
            b.bar("dark", vx - 8, vx, -6, 18, 1.1, 0.4, y=24.4 * s, skew=2.5)
    # Glowing side status lens
    b.cyl_y("glow", -50, -8, -26.5, -22.5, 8.8, segs=14, bevel=0.4)
    # Tri-barrel fluted chrome emitter cluster & front shroud collar ring
    nlen = l - 390.0
    for k in range(3):
        ang = k * math.tau / 3.0
        by = math.cos(ang) * 11.0
        bz = 8.0 + math.sin(ang) * 11.0
        b.cyl("chrome", -l, -390.0, by, bz, 7.6, segs=14, bevel=0.45)
        b.ring_x("dark", -l - 3.5, -l + 2.5, by, bz, 7.8, 4.2, segs=12, bevel=0.3)
    b.ring_x("dark", -l + 38.0, -l + 52.0, 0.0, 8.0, 21.4, 15.8, segs=22, bevel=0.5)

    # --- Stock (angular chamfered futuristic carbine stock) ---
    b.assembly("stock")
    b.bar("dark", -6, 24, -30, 24, 21.5, 1.7)
    b.part("poly", [
        (16, 24), (112, 26), (266, 24), (272, 16), (272, -104), (242, -104),
        (220, -44), (124, -30), (16, -28),
    ], 19.2, 1.9)
    b.part("upper", [(114, 22), (246, 22), (248, 36), (118, 36)], 16.0, 1.4)
    for s in (-1, 1):
        b.bar("teal", 62, 194, -6, -1, 0.9, 0.35, y=19.8 * s)
    b.part("rubber", [(268, 22), (286, 18), (288, -108), (270, -108)], 20.0, 1.8)
    for j in range(7):
        z = -96 + j * 17
        b.bar("dark", 284, 289.5, z, z + 10, 17.0, 0.65)

    return b


def build_flak():
    pal = {
        "steel": ("373330", STEEL),
        "upper": ("4d4641", STEEL),
        "dark": ("181615", STEEL),
        "metal": ("7a746f", STEEL),
        "brass": ("d49a4e", BRASS),
        "accent": ("e07b3a", BRASS),
        "rubber": ("1b1918", RUBBER),
    }
    b = WeaponBuilder("flak", pal)

    # --- Frame (rugged 40mm flak launcher chassis + top brass grab rib + 4-ring heat-sink shroud) ---
    b.assembly("frame")
    b.part("steel", [(4, 48), (-322, 48), (-332, 30), (-326, -38), (4, -36)], 27.6, 2.2)
    for s in (-1, 1):
        b.bar("brass", -290, -150, 16.5, 23.5, 1.1, 0.4, y=28.0 * s)
        b.bar("dark", -155, -25, -24, -8, 1.4, 0.6, y=28.0 * s)
        for j in range(5):
            gx = -210 - j * 22
            b.bar("dark", gx - 7, gx, -10, 18, 1.1, 0.4, y=28.2 * s)
        for rx in (-304, -34):
            b.cyl_y("metal", rx, 34, 26.8 * s, 29.8 * s, 3.6, segs=12, bevel=0.4)
    # Rear top brass-trimmed grab rib / carry rail
    b.rod("dark", (-220, 22, 46), (-220, 22, 64), 4.5, segs=8, bevel=0.35)
    b.rod("brass", (-220, 22, 64), (-300, 22, 64), 5.6, segs=10, bevel=0.45)
    b.rod("dark", (-300, 22, 64), (-300, 22, 46), 4.5, segs=8, bevel=0.35)
    # Heavy 4-ring finned brass/steel heat-sink shroud wrapping the 40mm barrel
    for j in range(4):
        rx = -350.0 - j * 52.0
        b.ring_x("accent", rx - 5.5, rx + 5.5, 0.0, 12.0, 33.4, 24.0, segs=24, bevel=0.55)
    b.shell("upper", -340, -314, 30.0, -24.0, 44.0, 1.4, 6.0, 6.5)

    # --- Stock (rugged reinforced recoil-absorbing flak launcher stock) ---
    b.assembly("stock")
    b.bar("dark", -8, 28, -32, 26, 24.0, 1.8)
    b.cyl("metal", 12, 160, 0.0, -4.0, 14.0, segs=20, bevel=0.8)
    b.part("steel", [
        (18, 24), (112, 26), (266, 24), (272, 16), (272, -104), (242, -104),
        (220, -44), (124, -30), (18, -28),
    ], 21.0, 1.9)
    b.part("upper", [(114, 22), (246, 22), (248, 36), (118, 36)], 17.5, 1.4)
    for s in (-1, 1):
        b.bar("brass", 64, 210, -8, -2, 1.0, 0.35, y=21.6 * s)
    b.part("rubber", [(268, 22), (286, 18), (288, -108), (270, -108)], 21.8, 1.8)
    for j in range(7):
        z = -96 + j * 17
        b.bar("dark", 284, 289.5, z, z + 10, 18.2, 0.65)

    return b


def main():
    clear_scene()
    builders = [build_m249(), build_pkm(), build_holger(), build_railgun(), build_needler(), build_flak()]
    export_class("heavy", "SchwereWaffen", builders)


if __name__ == "__main__":
    main()
