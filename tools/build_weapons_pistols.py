"""Build Blender 4.5 exterior shells for all 5 pistols (IDs 0..4).

Run: blender -b --factory-startup --python-exit-code 1 -P tools/build_weapons_pistols.py
Outputs: Nachtschicht/weapon_shells_pistols.gd, output/Waffen/Pistolen.blend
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
    SATIN,
    STEEL,
    WeaponBuilder,
    clear_scene,
    export_class,
)


def build_glock():
    pal = {
        "poly": ("242a30", RUBBER),
        "poly_d": ("181c20", RUBBER),
        "slide": ("38414a", STEEL),
        "slide_d": ("232930", STEEL),
        "metal": ("525c66", STEEL),
        "chrome": ("c4cdd4", CHROME),
        "brass": ("c49b57", BRASS),
        "hood": ("9c8354", BRASS),
        "red": ("c63529", PAINT),
    }
    b = WeaponBuilder("glock", pal)
    l = 194.0

    # --- Frame (matte polymer dust cover + integral tactical rail + controls) ---
    b.assembly("frame")
    b.part("poly", [
        (16, -10), (-183, -10), (-188, -16), (-188, -29), (-180, -34),
        (-16, -34), (-2, -24), (20, -22), (20, -14),
    ], 16.5, 1.8)
    # Beveled dust cover taper + recoil shoulder relief
    b.bar("poly_d", -182, -106, -40.5, -33.5, 14.2, 1.1)
    for j in range(3):
        rx = -172 + j * 24
        b.bar("poly", rx, rx + 11, -43.0, -39.5, 13.8, 0.7)
    # Frame rails & recessed slide-stop / takedown notch ledges
    for s in (-1, 1):
        b.bar("poly_d", -166, -110, -23, -16, 1.1, 0.55, y=16.6 * s)
        b.bar("metal", -98, -74, -27, -19, 1.2, 0.55, y=16.8 * s)
        b.cyl_y("metal", -86, -22, 15.8 * s, 18.2 * s, 3.6, segs=12, bevel=0.45)
        b.bar("metal", -72, -40, -21, -15, 1.3, 0.55, y=16.9 * s)
        b.cyl_y("poly_d", -124, -22, 15.8 * s, 17.6 * s, 2.4, segs=10, bevel=0.35)
        b.cyl_y("metal", -36, -19, 15.8 * s, 17.5 * s, 2.3, segs=10, bevel=0.35)
    # Front inner recoil guide rod visible under muzzle
    b.cyl("metal", -193, -165, 0, -20, 4.4, segs=14, bevel=0.5)

    # --- Slide (crisp chamfered flat-top Glock slide + serrations + ejection port) ---
    b.assembly("slide")
    # Classic Glock squared-shoulder beveled cross-section (flat top at z=30 clear of sights)
    slide_prof = [
        (-16.8, -11), (-15.0, -12), (15.0, -12), (16.8, -11),
        (16.8, 22), (13.4, 30), (-13.4, 30), (-16.8, 22),
    ]
    b.loft("slide", [
        (4.0, slide_prof),
        (-188.0, slide_prof),
        (-192.0, [
            (-15.8, -10.0), (-14.0, -11.0), (14.0, -11.0), (15.8, -10.0),
            (15.8, 21.0), (12.4, 29.0), (-12.4, 29.0), (-15.8, 21.0),
        ]),
    ], bevel=0.95)
    # Recessed ejection port on right (+Y) & top flat
    b.bar("slide_d", -124, -64, 15, 29.6, 5.2, 0.7, y=12.2)
    b.cyl("hood", -120, -70, 2.2, 19.5, 9.8, segs=18, bevel=0.5)
    b.bar("hood", -118, -74, 24.5, 29.9, 6.2, 0.6, y=2.0)
    # Subtle extractor bar on right rear of ejection port
    b.bar("metal", -62, -46, 12.2, 18.8, 1.0, 0.4, y=16.2)
    # Rear striker backplate with crisp vertical relief
    b.bar("poly_d", 1.8, 5.4, -7, 25, 11.4, 0.8)
    b.cyl("red", 4.6, 6.8, 0, -5.5, 2.1, segs=10, bevel=0.35)
    # Crisp slanted front & rear Glock Gen-5 serrations (both flanks clear of lettering)
    for s in (-1, 1):
        for j in range(6):
            rx = -14.0 - j * 7.8
            b.bar("slide_d", rx - 3.0, rx, -4, 18, 0.85, 0.35, y=16.65 * s, skew=2.2)
        for j in range(4):
            fx = -142.0 - j * 7.8
            b.bar("slide_d", fx - 3.0, fx, -3, 18, 0.85, 0.35, y=16.65 * s, skew=2.2)
        # Beveled upper longitudinal light-catcher rib
        b.bar("metal", -180, -10, 21.5, 24.0, 0.7, 0.35, y=15.0 * s)

    return b


def build_m1911():
    pal = {
        "frame": ("5c646c", STEEL),
        "frame_d": ("343b42", STEEL),
        "slide": ("9aa3ab", CHROME),
        "slide_d": ("6a737c", STEEL),
        "dark": ("1f2429", STEEL),
        "chrome": ("c8d0d6", CHROME),
        "brass": ("d2a85f", BRASS),
    }
    b = WeaponBuilder("m1911", pal)
    l = 211.0

    # --- Frame (classic non-railed forged steel 1911 dust cover + plunger tube + controls) ---
    b.assembly("frame")
    b.part("frame", [
        (18, -10), (-195, -10), (-200, -15), (-196, -28), (-188, -33),
        (-20, -33), (-4, -23), (20, -22), (20, -13),
    ], 14.8, 1.9)
    # Tapered scalloped front dust-cover underside
    b.loft_oct("frame", [
        (-102, 13.8, 14.2, -32.0, -22.0, 4.0, 2.0),
        (-196, 11.4, 13.2, -29.0, -20.0, 4.5, 2.0),
    ], bevel=1.0)
    # Left plunger tube, thumb safety, slide stop & scalloped mag release
    b.cyl("frame_d", -76, -22, -15.6, -15.0, 2.9, segs=12, bevel=0.45)
    b.bar("frame_d", -48, -16, -16, -7, 2.2, 0.65, y=-16.2)
    b.bar("frame_d", -82, -52, -15, -9, 1.8, 0.55, y=-16.0)
    for s in (-1, 1):
        b.cyl_y("dark", -96, -21, 14.0 * s, 16.4 * s, 3.0, segs=12, bevel=0.4)
        b.cyl_y("dark", -40, -19, 14.0 * s, 16.4 * s, 2.4, segs=10, bevel=0.35)
    # Right side frame relief strip & rear beavertail blend
    b.bar("frame_d", -14, 12, -21.2, -10.9, 14.2, 1.1)

    # --- Slide (rounded-top brushed stainless 1911 slide + bushing + skeleton hammer) ---
    b.assembly("slide")
    def arch_ring(hw, z_bot, z_top, arch_z):
        pts = [(-hw, z_bot + 1.5), (-hw + 1.5, z_bot), (hw - 1.5, z_bot), (hw, z_bot + 1.5)]
        for i in range(9):
            a = math.pi * i / 8.0
            y = math.cos(a) * hw
            z = arch_z + math.sin(a) * (z_top - arch_z)
            pts.append((y, z))
        return pts

    r_std = arch_ring(14.9, -11.5, 30.0, 16.0)
    r_tip = arch_ring(13.8, -10.5, 29.0, 16.0)
    b.loft("slide", [
        (4.0, r_std),
        (-168.0, r_std),
        (-178.0, arch_ring(14.5, -11.0, 29.6, 16.0)),
        (-206.0, r_tip),
        (-209.0, arch_ring(13.0, -9.8, 28.4, 16.0)),
    ], bevel=0.75)
    # Lowered & flared ejection port on right (+Y) exposing chrome barrel hood
    b.bar("dark", -132, -72, 13.0, 28.8, 4.6, 0.7, y=10.6)
    b.cyl("chrome", -129, -76, 2.0, 18.0, 9.6, segs=18, bevel=0.5)
    # Barrel bushing muzzle collar & front recoil plug
    b.ring_x("frame_d", -212.5, -206.0, 0.0, 10.0, 12.6, 8.8, segs=22, bevel=0.45)
    b.cyl("chrome", -210.5, -195.0, 0.0, -18.0, 5.8, segs=16, bevel=0.45)
    # 7 crisp slanted rear serrations on both sides
    for s in (-1, 1):
        for j in range(7):
            rx = -14.0 - j * 6.8
            b.bar("dark", rx - 2.3, rx, -4, 16, 0.75, 0.3, y=14.75 * s, skew=2.0)
        # Classic forward ball/stirrup cut recess
        b.bar("slide_d", -196, -158, -9.5, 3.0, 0.85, 0.4, y=14.4 * s)
    # Skeletonized commander ring hammer (on bolt pivot)
    b.part("frame_d", [
        (-10, 12), (4, 12), (10, 24), (16, 28), (18, 22), (12, 12), (4, 6), (-8, 6),
    ], 4.2, 0.9)
    b.ring_x("slide", 2.0, 13.0, 0.0, 23.0, 8.0, 4.0, segs=16, bevel=0.4)
    b.bar("dark", 1.5, 4.5, -8, 24, 10.5, 0.7)

    return b


def build_beretta():
    pal = {
        "frame": ("252f39", STEEL),
        "frame_d": ("181f26", STEEL),
        "slide": ("2c3846", STEEL),
        "slide_d": ("1b232b", STEEL),
        "chrome": ("c4cdd4", CHROME),
        "metal": ("6d7882", STEEL),
        "red": ("c33229", PAINT),
    }
    b = WeaponBuilder("beretta", pal)
    l = 216.0

    # --- Frame (anodized M9A3 rail frame + stepped takedown lever) ---
    b.assembly("frame")
    b.part("frame", [
        (16, -10), (-205, -10), (-210, -15), (-208, -28), (-200, -34),
        (-18, -34), (-2, -23), (20, -22), (20, -13),
    ], 16.5, 1.9)
    # Integrated accessory dust-cover rail
    b.bar("frame_d", -202, -106, -40.5, -33.5, 14.5, 1.1)
    for j in range(3):
        rx = -188 + j * 30
        b.bar("metal", rx, rx + 10, -43.0, -39.5, 14.0, 0.7)
    for s in (-1, 1):
        b.bar("frame_d", -180, -110, -23, -16, 1.1, 0.55, y=16.6 * s)
        b.cyl_y("metal", -98, -21, 15.8 * s, 18.8 * s, 4.2, segs=14, bevel=0.45)
        b.bar("metal", -84, -46, -21, -15, 1.3, 0.55, y=16.9 * s)
        b.cyl_y("frame_d", -40, -19, 15.8 * s, 17.6 * s, 2.5, segs=10, bevel=0.35)
    # Expose front chrome guide rod cap
    b.cyl("chrome", -212, -184, 0, -20, 4.8, segs=14, bevel=0.45)

    # --- Slide (iconic open-top cutaway Beretta M9 slide + exposed chrome barrel) ---
    b.assembly("slide")
    # Front bridge ring enclosing the barrel
    b.loft_oct("slide", [
        (-213, 15.6, 14.0, -11.5, 29.0, 2.5, 5.5),
        (-168, 16.4, 15.0, -12.0, 30.0, 2.5, 5.5),
    ], bevel=0.9)
    # Rear bridge block holding rear sight & safety
    b.loft_oct("slide", [
        (-48, 16.6, 15.4, -12.0, 29.5, 2.5, 5.2),
        (4, 16.6, 15.4, -12.0, 29.5, 2.5, 5.2),
    ], bevel=0.9)
    # Twin open-top side rails along cutaway exposing chrome locking-block barrel
    for s in (-1, 1):
        b.bar("slide", -172, -46, -12.0, 14.5, 2.6, 0.85, y=14.1 * s)
        b.bar("slide_d", -166, -54, 4.0, 12.0, 1.1, 0.45, y=16.3 * s)
        # Slanted rear cocking serrations
        for j in range(6):
            rx = -14.0 - j * 6.0
            b.bar("slide_d", rx - 2.1, rx, -4, 18, 0.8, 0.3, y=16.6 * s, skew=1.8)
        # Ambidextrous slide-mounted safety / decocker wing with red dot
        b.bar("metal", -34, -10, 12.0, 20.5, 2.0, 0.65, y=17.4 * s, skew=-2.5)
        b.cyl_y("red", -20, 17.5, 16.8 * s, 19.6 * s, 2.6, segs=10, bevel=0.3)
    # Gleaming exposed chrome M9 barrel & locking block wings
    b.cyl("chrome", -217, -46, 0.0, 16.0, 12.2, segs=26, bevel=0.55)
    b.bar("chrome", -150, -104, 2.0, 14.0, 14.2, 0.8)
    # Rear exposed round hammer spur (subtle)
    b.part("metal", [(-6, 8), (6, 8), (11, 20), (8, 25), (0, 20), (-6, 15)], 4.0, 0.7)

    return b


def build_revolver():
    pal = {
        "steel": ("677078", CHROME),
        "steel_d": ("3c444c", STEEL),
        "dark": ("1b2026", STEEL),
        "chrome": ("cdd4d9", CHROME),
        "brass": ("d1a050", BRASS),
    }
    b = WeaponBuilder("revolver", pal)
    l = 271.0

    # --- Frame (solid sculpted Colt Python frame + ventilated top rib + full underlug) ---
    b.assembly("frame")
    # Solid rear breech block + curved recoil shield (open window at x in [-118, -58])
    b.part("steel", [
        (-56, 36), (-18, 36), (-5, 26), (-4, 8), (-12, -16), (-16, -38),
        (-56, -42),
    ], 17.0, 2.0)
    # Forward crane yoke frame pillar & bottom strap bridging under the cylinder
    b.part("steel", [
        (-136, -26), (-132, 24), (-128, 36), (-118, 36), (-118, -42), (-128, -42),
    ], 17.0, 2.0)
    b.bar("steel", -124, -52, -44, -33, 15.5, 1.5)
    # Slim top strap spanning across cylinder top (clear of ry=40!)
    b.loft_oct("steel", [
        (-22, 13.5, 11.5, 26.5, 38.0, 1.8, 2.5),
        (-124, 13.5, 11.5, 26.5, 38.0, 1.8, 2.5),
    ], bevel=0.8)
    # Sideplate relief, screws & left cylinder-release latch thumbpiece
    for s in (-1, 1):
        b.bar("steel_d", -50, -18, -32, 22, 1.1, 0.55, y=17.0 * s)
        b.cyl_y("chrome", -36, -18, 16.5 * s, 18.8 * s, 3.3, segs=12, bevel=0.4)
        b.cyl_y("dark", -42, 18, 16.5 * s, 18.5 * s, 2.6, segs=10, bevel=0.35)
    b.bar("dark", -36, -14, -12, 4, 2.8, 0.65, y=-18.4)
    for j in range(3):
        b.bar("steel_d", -33 + j * 7, -30 + j * 7, -10, 2, 0.8, 0.25, y=-21.0)
    # Heavy full-underlug barrel shroud + hollow bore
    b.cyl("steel", -270, -122, 0.0, 15.0, 13.4, segs=26, bevel=0.8)
    b.ring_x("chrome", -273.5, -267.0, 0.0, 15.0, 13.8, 8.8, segs=22, bevel=0.45)
    b.loft_oct("steel", [
        (-124, 10.6, 10.6, -26.0, 5.0, 2.2, 1.5),
        (-266, 9.6, 10.2, -23.0, 5.0, 2.2, 1.5),
    ], bevel=0.95)
    # Exposed chrome ejector rod tucked underneath
    b.cyl("chrome", -240, -130, 0.0, -16.0, 5.0, segs=14, bevel=0.4)
    b.cyl("dark", -244, -236, 0.0, -16.0, 6.4, segs=14, bevel=0.4)
    # Iconic Colt Python ventilated top rib with TRUE open bridge pillars!
    b.bar("steel", -268, -120, 34.0, 38.2, 11.2, 0.9)
    for px in (-126, -156, -186, -216, -246, -262):
        b.bar("steel_d", px - 5.0, px + 5.0, 22.0, 35.2, 8.8, 0.7)

    # --- Bolt (curved checkered spur hammer) ---
    b.assembly("slide")
    b.part("brass", [
        (-12, 16), (4, 16), (8, 28), (16, 38), (12, 43), (2, 36), (-10, 28),
    ], 5.2, 1.0)
    for j in range(3):
        b.bar("dark", 4 + j * 3, 6 + j * 3, 33 + j * 2, 37 + j * 2, 5.4, 0.3)

    # --- Cylinders: TRUE fluted manifolds (recessed scalloped flutes, zero sticky boxes!) ---
    def build_cylinder(asm_name, chambers, cyl_r, flute_r, flute_depth):
        b.assembly(asm_name)
        x0, x1 = -117.5, -58.5
        segs = chambers * 8
        pts = []
        for i in range(segs):
            a = i * math.tau / segs
            # Modulate radius for crisp machined cylinder flutes centered between chambers
            phase = ((a + math.pi / chambers) * chambers) % math.tau
            dist = abs(phase - math.pi)
            if dist > 0.75:
                t = math.cos(min(1.0, (phase - math.pi if phase > math.pi else phase) / 0.75) * 0.5)
                r = cyl_r - flute_depth * max(0.0, math.cos(((a - math.pi / chambers) * chambers) % math.tau - math.pi)) ** 4
            else:
                r = cyl_r
            # Better clean sinusoidal scallop centered at angle (k + 0.5)*TAU/chambers
            fl = math.cos(a * chambers + math.pi)  # +1 on flute center, -1 on ridge
            if fl > 0.25:
                r = cyl_r - flute_depth * ((fl - 0.25) / 0.75) ** 1.3
            else:
                r = cyl_r
            pts.append((math.cos(a) * r, -6.0 + math.sin(a) * r))
        # Build front & back fluted ends smoothly (flutes fade near front/rear rims)
        pts_rim = [
            (math.cos(i * math.tau / segs) * cyl_r, -6.0 + math.sin(i * math.tau / segs) * cyl_r)
            for i in range(segs)
        ]
        b.loft("steel", [
            (x0, pts_rim),
            (x0 + 5.0, pts_rim),
            (x0 + 8.0, pts),
            (x1 - 12.0, pts),
            (x1 - 7.0, pts_rim),
            (x1, pts_rim),
        ], bevel=0.45)
        # Central arbor pin boss
        b.cyl("dark", x0 - 4.0, x1 + 2.0, 0.0, -6.0, 6.2, segs=14, bevel=0.4)

    build_cylinder("mag6", 6, 27.6, 5.2, 4.4)
    build_cylinder("mag8", 8, 29.6, 4.6, 3.8)

    return b


def build_deagle():
    pal = {
        "frame": ("1f2428", STEEL),
        "frame_d": ("14181b", STEEL),
        "chrome": ("aeb6bd", CHROME),
        "chrome_d": ("68727b", STEEL),
        "dark": ("1a1f24", STEEL),
        "brass": ("d5a454", BRASS),
        "red": ("c33229", PAINT),
    }
    b = WeaponBuilder("deagle", pal)
    l = 259.0

    # --- Frame (heavy black lower + iconic fixed trapezoidal brushed-chrome barrel shroud) ---
    b.assembly("frame")
    # Heavy black steel lower frame
    b.part("frame", [
        (16, -10), (-248, -10), (-254, -17), (-252, -32), (-244, -38),
        (-16, -38), (-2, -24), (20, -22), (20, -13),
    ], 18.8, 2.0)
    # Integrated under-rail
    b.bar("frame_d", -242, -108, -44.5, -37.5, 16.4, 1.1)
    for j in range(3):
        rx = -226 + j * 38
        b.bar("dark", rx, rx + 12, -46.8, -43.5, 15.8, 0.7)
    for s in (-1, 1):
        b.cyl_y("chrome_d", -86, -22, 18.0 * s, 20.6 * s, 4.2, segs=12, bevel=0.45)
        b.bar("chrome_d", -72, -40, -21, -15, 1.4, 0.55, y=19.0 * s)

    # Fixed trapezoidal brushed-chrome Desert Eagle front barrel shroud (top z=38, clear of ry=38!)
    shroud_prof = [
        (-19.5, -13.0), (-16.5, -14.0), (16.5, -14.0), (19.5, -13.0),
        (19.5, 27.0), (12.8, 38.0), (-12.8, 38.0), (-19.5, 27.0),
    ]
    b.loft("chrome", [
        (-134.0, shroud_prof),
        (-250.0, shroud_prof),
        (-255.0, [
            (-18.5, -12.0), (-15.5, -13.0), (15.5, -13.0), (18.5, -12.0),
            (18.5, 26.0), (11.8, 37.0), (-11.8, 37.0), (-18.5, 26.0),
        ]),
    ], bevel=0.95)
    # Machined Weaver top scope rail slots (clear of front/rear sight)
    b.bar("dark", -246, -140, 36.8, 40.4, 10.6, 0.75)
    for j in range(4):
        sx = -236 + j * 28
        b.bar("chrome_d", sx, sx + 12, 39.2, 41.0, 9.8, 0.5)
    # Sculpted side flutes + crisp gold inlay stripe (no bulky black slab!)
    for s in (-1, 1):
        b.bar("chrome_d", -240, -144, -3.0, 17.0, 1.2, 0.65, y=19.0 * s)
        b.bar("dark", -232, -152, 2.0, 12.0, 1.0, 0.45, y=19.65 * s)
        b.bar("brass", -234, -146, 22.0, 25.4, 0.9, 0.4, y=19.3 * s)
    # Front exposed recoil twin rod recess
    b.cyl("chrome_d", -255, -230, 0.0, -24.0, 5.4, segs=14, bevel=0.45)

    # --- Slide (matching rear reciprocating brushed-chrome trapezoidal slide) ---
    b.assembly("slide")
    slide_prof = [
        (-19.5, -11.5), (-17.0, -12.0), (17.0, -12.0), (19.5, -11.5),
        (19.5, 27.0), (13.0, 36.8), (-13.0, 36.8), (-19.5, 27.0),
    ]
    b.loft("chrome", [(4.0, slide_prof), (-134.0, slide_prof)], bevel=0.95)
    # Top ejection port bevel on rear slide
    b.bar("dark", -122, -74, 24.0, 37.5, 6.2, 0.6, y=3.5)
    b.bar("dark", 1.8, 5.6, -6, 25, 11.4, 0.8)
    for s in (-1, 1):
        for j in range(6):
            rx = -18.0 - j * 9.5
            b.bar("dark", rx - 3.0, rx, -4, 22, 0.9, 0.35, y=19.35 * s, skew=2.2)
        b.bar("chrome_d", -28, -8, 12, 20, 1.6, 0.55, y=19.9 * s)
        b.cyl_y("red", -14, 18, 18.8 * s, 21.4 * s, 2.7, segs=10, bevel=0.35)
    # Exposed rounded hammer spur at rear
    b.part("dark", [(-6, 6), (5, 6), (11, 19), (8, 25), (0, 20), (-6, 14)], 4.4, 0.7)

    return b


def main():
    clear_scene()
    builders = [build_glock(), build_m1911(), build_beretta(), build_revolver(), build_deagle()]
    export_class("pistols", "Pistolen", builders)


if __name__ == "__main__":
    main()
