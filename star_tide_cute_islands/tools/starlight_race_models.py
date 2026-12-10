"""Model the star trail's arch, cat-ear lap board, and modular boost lane."""

import math

from build_star_kite import soft_corners
from build_star_whale import node, steps
from starlight_asset_geometry import clay, decal, lens, relief, round_box, rounded_rectangle, star, sweep


def palette():
    return {key: clay(name, color, **settings) for key, name, color, settings in (
        ("cream", "Vanilla marshmallow", "FFF2DC", {}),
        ("peach", "Peach fondant", "F9A7AC", {}),
        ("pink", "Strawberry icing", "DD7099", {}),
        ("rose", "Rose shadow", "B95D8F", {}),
        ("sign", "Peach sign enamel", "FFDFC7", {}),
        ("lilac", "Lavender candy", "B9AEF0", {}),
        ("lavender", "Blueberry porcelain", "8177BD", {}),
        ("rim", "Amethyst enamel", "4F4277", {}),
        ("gold", "Warm amber sugar", "FFBD63", {"glow": .26, "roughness": .48}),
        ("lamp", "Amber starlight", "FFBD62", {"glow": 1.12, "roughness": .4}),
        ("ice", "Glacier candy", "A5E1FA", {}),
        ("blue", "Icy cyan lamp", "76D8FA", {"glow": 1.08, "roughness": .42}),
        ("lane", "Indigo lane enamel", "494F85", {}),
    )}


def arch_path(offset=0, y=0):
    rise = [(x * (5.48 + offset), y, z) for x, z in ((-1, .42), (-1, 1.20), (-1, 2.30))]
    crown = [((5.48 + offset) * math.cos(a), y, 3.02 + (2.73 + offset) * math.sin(a))
             for a in steps(math.pi, 0, 25)]
    drop = [(-x, y, z) for x, _, z in reversed(rise)]
    return rise + crown + drop


def gate(art):
    m = palette()
    root = node("StartrailGate")
    root["track_width_m"] = 9.0
    root["opening_width_at_base_m"] = 9.08
    node("RaceLine", root)
    shell = node("CreamArch", root)
    sweep(shell, "Marshmallow arch", arch_path(), (.73, .64), m["cream"], sides=16,
          guide=(0, 1, 0), power=.68)

    for side in (-1, 1):
        rear = side > 0
        face = node("FinishFace" if rear else "StartFace", root)
        sweep(face, "Peach arch band", arch_path(y=side * .56), (.55, .165), m["peach"], sides=12,
              guide=(0, 1, 0), power=.69)
        sweep(face, "Amber piping", arch_path(.43, side * .693), (.043, .043), m["gold"], sides=6,
              guide=(0, 1, 0))
        plaque = rounded_rectangle(4.58, 1.20, .34)
        relief(face, "Vanilla sign frame", (0, side * .765, 5.53), plaque, .24, .10, m["cream"],
               plane="back" if rear else "front")
        relief(face, "Peach sign face", (0, side * .906, 5.53), rounded_rectangle(4.16, .96, .27),
               .12, .045, m["sign"], plane="back" if rear else "front")
        decal(face, "Start and finish title", (0, side * .968, 5.53), 3.56, .848, art / "race_gate_sign.png",
              rear=rear, glow=.10)

        lights = node("CountdownRear" if rear else "CountdownFront", root, (0, side * .625, 4.68))
        round_box(lights, "Countdown housing", (0, side * .058, 0), (2.25, .38, .62), .18, m["rim"])
        for i in range(3):
            x = (i - 1) * (.59 if not rear else -.59)
            light = node(f"Countdown_{'Rear' if rear else 'Front'}_{3 - i}", lights, (x, side * .258, 0))
            lens(light, "Butterscotch lamp bezel", (0, 0, 0), (.235, .065, .235), m["gold"], sides=14, rings=4)
            lens(light, "Amber lens", (0, side * .054, 0), (.171, .083, .171), m["lamp"], sides=14, rings=5)

    bunting = node("StarBunting", root)
    for side in (-1, 1):
        x = side * 5.48
        round_box(shell, "Rose foundation", (x, 0, .19), (1.88, 1.96, .38), .17, m["rose"], segments=2)
        round_box(shell, "Sugared footing", (x, 0, .46), (1.77, 1.81, .46), .19, m["peach"], segments=2)
        round_box(shell, "Marshmallow collar", (x, 0, .78), (1.62, 1.65, .28), .12, m["cream"], segments=2)
        round_box(shell, "Frosted base label", (x, -.77, 1.19), (.74, .23, .79), .11, m["pink"], segments=2)
        star(shell, "Pillar emblem", (x, -.909, 1.19), .25, m["gold"], plane="front", turn=.13 * side)

        def garland(t):
            return (side * (2.12 + 2.65 * t), -.86 - .23 * math.sin(math.pi * t),
                    6.03 - .95 * t - .17 * math.sin(math.pi * t))

        sweep(bunting, "Draped amber cord", [garland(t) for t in steps(0, 1, 16)], (.035, .035), m["gold"], sides=6)
        for i, t in enumerate((.17, .39, .61, .83)):
            x, y, z = garland(t)
            radius = (.26, .29, .27, .23)[i]
            sweep(bunting, "Flag loop", [(x, y, z + .02), (x, y - .045, z - .19)], (.028, .028),
                  m["gold"], sides=6, guide=(0, 1, 0))
            star(bunting, "Warm gold star flag", (x, y - .062, z - .20 - radius * .80), radius, m["gold"],
                 plane="front", turn=side * math.sin(i + .4) * .25)

    crest = node("StarCrest", root, (0, 0, 6.54))
    round_box(crest, "Crown clip", (0, 0, -.16), (1.65, 1.10, .32), .13, m["peach"])
    star(crest, "Puffed gold crown", (0, -.15, .19), .89, m["gold"], plane="front", turn=-.09)
    star(crest, "Luminous inset", (0, -.278, .19), .59, m["lamp"], plane="front", turn=-.09)
    return root


def leaderboard(art):
    m = palette()
    root = node("StarlightLapBoard")
    chassis = node("CatChassis", root)
    round_box(chassis, "Lavender plinth", (0, 0, .17), (4.46, 1.63, .34), .16, m["lavender"])
    round_box(chassis, "Vanilla plinth cap", (0, 0, .37), (4.21, 1.45, .22), .10, m["cream"])
    for side in (-1, 1):
        round_box(chassis, "Peach pedestal foot", (side * 1.43, -.24, .59), (1.03, 1.15, .78), .25, m["peach"])
        round_box(chassis, "Lavender pedestal stem", (side * 1.43, .07, 1.02), (.60, .80, 1.02), .24, m["lilac"])

    relief(chassis, "Rounded cat shell", (0, .07, 2.20), rounded_rectangle(5.24, 2.77, .64), .76, .20,
           m["lilac"], plane="front")
    for side in (-1, 1):
        ear = soft_corners([(side * u, v) for u, v in ((1.17, 3.23), (2.16, 4.45), (2.42, 4.51),
                                                       (2.57, 3.93), (2.54, 3.16))], radius=.29, steps=3)
        relief(chassis, "Rounded cat ear", (0, .04, 0), ear, .58, .08, m["lilac"], plane="front")
        inset = soft_corners([(side * u, v) for u, v in ((1.67, 3.57), (2.30, 4.28), (2.42, 3.61))],
                             radius=.29, steps=3)
        relief(chassis, "Peach ear inset", (0, -.273, 0), inset, .10, .031, m["peach"], plane="front")

    z = 2.25
    relief(chassis, "Cream screen surround", (0, -.39, z), rounded_rectangle(5.02, 2.50, .45),
           .34, .13, m["cream"], plane="front")
    relief(chassis, "Peach bezel", (0, -.568, z), rounded_rectangle(4.70, 2.28, .37),
           .15, .055, m["peach"], plane="front")
    relief(chassis, "Indigo glass edge", (0, -.648, z), rounded_rectangle(4.47, 2.12, .29),
           .09, .039, m["rim"], plane="front")
    decal(root, "LapTimesDisplay", (0, -.696, z), 4.35, 2.035, art / "lap_time_display.png", glow=.42, radius=.23)
    node("ScreenTopLeft", root, (-2.175, -.698, z + 1.0175))
    node("ScreenBottomRight", root, (2.175, -.698, z - 1.0175))
    star(chassis, "Amber cat badge", (0, -.365, 3.61), .252, m["gold"], plane="front", turn=-.06)
    return root


def boost_lane():
    m = palette()
    root = node("StartrailBoostLane")
    root["length_m"] = 8.4
    node("SnapIn", root, (0, -4.2, 0))
    node("SnapOut", root, (0, 4.2, 0))
    node("TravelForward", root, (0, 1, 0))
    pad = node("BoostSurface", root)
    round_box(pad, "Low lavender pad", (0, 0, .030), (5.82, 8.37, .060), .028, m["lavender"], segments=2)
    round_box(pad, "Indigo runway", (0, 0, .061), (5.59, 8.14, .040), .019, m["lane"], segments=2)

    shape = [(-2.37, -.54), (0, .42), (2.37, -.54), (2.37, .08), (0, 1.06), (-2.37, .08)]
    for i, (y, tint) in enumerate(((-2.75, "blue"), (-.42, "lamp"), (1.91, "blue"))):
        outline = soft_corners(shape, radius=.12, steps=3)
        relief(pad, f"Lit chevron {i + 1}", (0, y, .090), outline, .028, .012, m[tint])
    for side in (-1, 1):
        for i, y in enumerate((-2.66, -.33, 2.00)):
            round_box(pad, "Amber side marker", (side * 2.62, y, .088), (.105, .65, .024), .010,
                      m["gold"] if i == 1 else m["ice"], segments=1)
        rail = node("CandyRail_Left" if side < 0 else "CandyRail_Right", root, (side * 4.27, 0, 0))
        for i, y in enumerate((-2.80, 0, 2.80)):
            tint = ("peach", "lilac", "ice")[i]
            round_box(rail, "Candy guardrail", (0, y, .66), (.39, 2.79, .34), .16, m[tint], segments=3)
        for y in (-3.86, -1.40, 1.40, 3.86):
            round_box(rail, "Vanilla stanchion", (0, y, .34), (.43, .38, .68), .16, m["cream"], segments=2)
            round_box(rail, "Sherbet mount", (0, y, .105), (.52, .50, .21), .09, m["rose"], segments=1)
    return root
