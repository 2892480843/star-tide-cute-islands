"""Model the cloud whale and the rideable swallow kite in Blender."""

import math

from mathutils import Vector
from mathutils.bvhtree import BVHTree

from build_star_kite import soft_corners
from build_star_whale import BODY, body_point, face_patch, loft, mesh, mix, node, profile_at, smile, steps
from starlight_asset_geometry import clay, lens, linear, relief, round_box, rounded_rectangle, star_outline, sweep


def smoothstep(low, high, value):
    t = min(1, max(0, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)


def whale_colors(y, vertical):
    midwater = mix(linear("51B7E0"), linear("8370DA"), smoothstep(12, -15, y) * .79)
    night = mix(linear("343F88"), linear("7652BE"), .5 + .45 * math.sin(y * .099))
    pearl = mix(linear("B8F1FA"), linear("E4D4FB"), .46 + .36 * math.sin(y * .20 + .4))
    wash = vertical + .073 * math.sin(y * .69 + vertical * 7)
    return mix(mix(midwater, night, smoothstep(.17, .98, wash)), pearl, smoothstep(-.13, -.95, wash))


def swimming_fin(parent, name, rows, mat, side, *, stations=12, sides=20, mist=False):
    def point(x, angle):
        y, z, breadth, height = profile_at(rows, x)
        return (side * x, y + breadth * math.cos(angle), z + height * math.sin(angle))

    def paint(x, height):
        along = smoothstep(rows[0][0], rows[-1][0], x)
        base = mix(linear("7666CE"), linear("A3DFF5"), along * .82 + .10 * (1 - height))
        return mix(base, linear("F5E6FC"), .35) if mist else base

    axes = [rows[0][0] + .5 * (rows[-1][0] - rows[0][0]) * (1 - math.cos(math.pi * t))
            for t in steps(0, 1, stations)]
    return loft(parent, name, mat, axes, point,
                sides=sides, shades=paint, reverse=side > 0)


def constellation_stamp(parent, name, y, angle, radius, mat, *, rays=4):
    outline = star_outline(radius, inner=.43, rays=rays, turn=.13)
    center = body_point(y, angle, .20)
    height = profile_at(BODY, y)[2]
    vertices = [center] + [body_point(y + u, angle + v / height, .17) for u, v in outline]
    length = len(outline)
    return mesh(parent, name, vertices, [(0, i + 1, (i + 1) % length + 1) for i in range(length)], mat)


def whale():
    root = node("StarCloudWhale")
    skin = clay("Hand-painted night opal", "FFFFFF", alpha=.86, roughness=.51, glow=.032, gradient=True)
    fins = clay("Blue-violet translucent fins", "FFFFFF", alpha=.75, roughness=.49, glow=.035, gradient=True)
    mist = clay("Translucent pearl tail wisps", "FFFFFF", alpha=.36, roughness=.76, glow=.075, gradient=True)
    plum = clay("Blueberry bean eyes", "292243", roughness=.29)
    rose = clay("Watercolor cheek pink", "EDABC9", alpha=.78, roughness=.75, glow=.09)
    luster = clay("Pearly eye catchlights", "FFF5EB", glow=.23)
    gold = clay("Amber constellation", "FFD18A", glow=.80, roughness=.48)
    thread = clay("Fine gold starmap lines", "EFB476", glow=.36, roughness=.65)
    foam = clay("Blue moon mist", "DFE6FF", alpha=.67, glow=.14, roughness=.78)

    loft(root, "Rounded whale body", skin, steps(BODY[0][0], BODY[-1][0], 36), body_point,
         sides=40, shades=whale_colors)
    tail = node("Tail", root, (0, -15.1, .20))
    spine = ((-9.7, 1.36, 0, 0), (-8.1, 1.07, 2.39, .91), (-5.65, .47, 2.43, 1.16),
             (-2.6, .18, 2.30, 1.49), (-.45, .12, 2.44, 1.60), (1.65, .12, 0, 0))

    def tail_point(y, angle):
        z, width, height = profile_at(spine, y)
        return (width * math.cos(angle), y, z + height * math.sin(angle))

    loft(tail, "Rounded tail stem", fins, steps(spine[0][0], spine[-1][0], 12), tail_point, sides=18,
         shades=lambda y, height: whale_colors(y - 13, height * .8))
    fluke = ((0, -7.38, .95, 2.65, .82), (2.7, -7.95, 1.05, 3.19, 1.08),
             (6.5, -8.47, 1.75, 3.33, 1.02), (10.3, -9.4, 2.59, 2.67, .77),
             (13.05, -10.29, 3.49, 1.93, .62), (14.31, -10.56, 3.98, 1.23, .46),
             (14.84, -10.74, 4.15, .76, .29), (15.10, -10.78, 4.20, 0, 0))
    wisp = ((2.9, -9.5, .93, 0, 0), (5.7, -10.86, 1.12, 1.46, .50),
            (9.2, -12.38, 1.55, 1.45, .48), (12.2, -13.49, 2.16, 1.04, .32),
            (14.02, -14.04, 3.19, .82, .26), (14.59, -14.17, 3.37, .53, .17), (14.83, -14.21, 3.40, 0, 0))
    fin_profile = ((-.8, .1, .20, 0, 0), (1.5, -.06, -.3, 2.91, 1.04), (4.3, -1.17, -1.25, 2.75, .89),
                   (7.0, -2.72, -2.02, 1.78, .59), (9.04, -3.96, -2.26, 1.10, .43),
                   (9.72, -4.25, -2.25, .65, .25), (10.00, -4.30, -2.24, 0, 0))
    points = ((8.7, .69, .64), (5.39, .91, .70), (2.35, .52, .53),
              (-1.24, .78, .56), (-4.74, .50, .45), (-7.90, .69, .43))
    for side in (-1, 1):
        tag = "L" if side < 0 else "R"
        swimming_fin(tail, f"{tag} opal fluke", fluke, fins, side)
        swimming_fin(tail, f"{tag} mist fringe", wisp, mist, side, stations=9, sides=14, mist=True)
        fin = node(f"Fin_{tag}", root, (side * 6.87, .80, -2.78))
        swimming_fin(fin, "Rounded pectoral fin", fin_profile, fins, side, stations=10, sides=18)

        def angle(value):
            return value if side > 0 else math.pi - value

        eye = angle(.15)
        face_patch(root, "Bean eye", plum, 12.95, eye, 1.02, .195, raised=.145)
        face_patch(root, "Rounded catchlight", luster, 13.33, eye + side * .065, .285, .061, raised=.21)
        face_patch(root, "Eye pinlight", luster, 12.76, eye - side * .080, .105, .025, raised=.21)
        face_patch(root, "Soft blush", rose, 11.15, angle(-.20), 1.50, .124, raised=.14)

        for i, (y, theta, radius) in enumerate(points):
            constellation_stamp(root, "Amber constellation star", y, angle(theta), radius, gold)
            if i == len(points) - 1:
                continue
            next_y, next_theta, _ = points[i + 1]
            path = [body_point(y + (next_y - y) * t, angle(theta + (next_theta - theta) * t), .148)
                    for t in steps(.09, .91, 6)]
            sweep(root, "Constellation arc", path, (.046, .046), thread, sides=6)
        for y, theta, size in ((9.42, .89, .21), (6.14, .51, .22), (4.33, 1.06, .17), (1.02, .91, .235),
                               (-1.14, .36, .24), (-3.18, .90, .19), (-5.83, .34, .19), (-8.48, .95, .16),
                               (-10.36, .50, .20), (10.74, .49, .22)):
            constellation_stamp(root, "Stardust fleck", y, angle(theta), size, gold)
        for x, y, z, size in ((13.22, -13.74, 3.59, .23), (15.48, -12.18, 4.50, .16),
                              (14.31, -15.00, 3.72, .13)):
            lens(tail, "Pearl tail dust", (side * x, y, z), (size, size, size), luster, sides=6, rings=2)

    smile(root, plum)
    for pos, scale in (((-.64, 8.00, 6.44), (.96, 1.12, .57)), ((.53, 7.64, 6.75), (1.20, 1.10, .75)),
                       ((-.49, 7.04, 7.65), (.54, .68, .63)), ((.06, 6.55, 8.83), (.42, .44, .48))):
        lens(root, "Soft cloud spout", pos, scale, foam, sides=13, rings=6)
    return root


def kite_shade(x, y, lift):
    cyan = mix(linear("31AFDF"), linear("B5EDFF"), .39 + .12 * math.cos(y * 4 + x * 2))
    cream = linear("FFF0D9")
    peach = mix(linear("FFB7B0"), linear("E070A6"), smoothstep(-.12, -.78, y))
    leading = smoothstep(-.14, .64, y + abs(x) * .16 + .035 * math.sin(x * 7))
    trailing = smoothstep(-.10, -.82, y - .030 * math.sin(x * 5))
    return mix(mix(cyan, cream, leading), peach, trailing * .94 + (1 - lift) * .033)


def foil_height(x, y):
    return -.025 + .28 * (abs(x) / 2.49) ** 2.1 + .028 * y


def quilted_panel(parent, name, outline, focus, mat, crown=.14):
    """Closed low-poly airfoil with color painted across the surface."""
    if sum(a.x * b.y - a.y * b.x for a, b in zip(outline, outline[1:] + outline[:1])) < 0:
        outline.reverse()
    center = Vector(focus)
    n = len(outline)
    vertices, tints = [], []
    sections = ((.31, 1), (.68, 1), (1, 1), (1, -1), (.56, -1))
    for scale, lift in sections:
        for x, y in [center.lerp(p, scale) for p in outline]:
            depth = (.033 + crown * (1 - scale * scale)) * lift
            vertices.append((x, y, foil_height(x, y) + depth))
            tints.append(kite_shade(x, y, lift))
    faces = [tuple(range(n))]
    for i in range(len(sections) - 1):
        offset = i * n
        for j in range(n):
            k = (j + 1) % n
            faces.append((offset + k, offset + j, offset + j + n, offset + k + n))
    faces.append(tuple(reversed(range(len(vertices) - n, len(vertices)))))
    return mesh(parent, name, vertices, faces, mat, smooth=True, colors=tints)


def gold_binding(parent, outline, mat, radius):
    return sweep(parent, "Glowing amber binding", [(x, y, foil_height(x, y) + .013) for x, y in outline],
                 (radius, radius), mat, sides=6, closed=True)


def kite_glint(parent, name, center, radius, mat, *, turn=0, rays=4):
    outline = star_outline(radius, turn=turn, rays=rays)
    return relief(parent, name, center, outline, .16 * radius, .038 * radius, mat, bevel_steps=1)


def wing_detail(parent, panel, side, gold, white):
    surface = BVHTree.FromPolygons([v.co for v in panel.data.vertices], [f.vertices for f in panel.data.polygons])

    def contact(x, y, lift):
        point, _, _, _ = surface.ray_cast((x, y, 3), (0, 0, -1))
        return (x, y, (point.z if point else foil_height(x, y) + .033) + lift)

    spar = [contact(side * (.46 + t * 1.84), .18 - .51 * t + .16 * math.sin(math.pi * t), .007)
           for t in steps(0, 1, 14)]
    sweep(parent, "Glowing wing spar", spar, (.022, .019), gold, sides=6)
    for x, y, size in ((1.27, -.14, .115), (1.58, -.18, .073), (1.87, -.25, .044)):
        edge = star_outline(size, turn=side * .13, rays=4)
        vertices = [contact(side * x, y, .005)] + [contact(side * x + u, y + v, .005) for u, v in edge]
        faces = [(0, i + 1, (i + 1) % len(edge) + 1) for i in range(len(edge))]
        mesh(parent, "Hand-painted wing glint", vertices, faces, white)


def flying_ribbon(parent, side, mat, edge, charm):
    label = "Left" if side < 0 else "Right"
    pivot = node("Ribbon" + label, parent, (side * .28, -1.10, -.007))
    vertices, faces, binding = [], [], []
    for i, t in enumerate(steps(0, 1, 24)):
        x = side * (.47 * t + .21 * math.sin(2.25 * math.pi * t) * math.sin(math.pi * t) + .11 * t ** 3)
        y = -(2.14 if side < 0 else 1.99) * t
        z = -.044 * t + .19 * math.sin(t * math.tau * 1.15 + side * .70) * t
        width = .055 * (1 - t) + .010 + .244 * math.sin(math.pi * t) ** .62
        twist = .60 * math.sin(t * math.tau - .27 * side)
        for j in (-1, 0, 1):
            vertices.append((x + j * width / 2 * math.cos(twist), y, z + j * width / 2 * math.sin(twist)
                             + (width * .08 if j == 0 else 0)))
        binding.append(vertices[-1 if side < 0 else -3])
        if i:
            for j in range(2):
                k = (i - 1) * 3 + j
                faces.append((k, k + 3, k + 4, k + 1))
    mesh(pivot, "Flowing gold silk", vertices, faces, mat, smooth=True)
    sweep(pivot, "Luminous ribbon selvedge", binding, (.010, .010), edge, sides=5)
    tip = Vector(vertices[-2])
    kite_glint(pivot, "Rounded star tassel", tip + Vector((0, -.040, .013)), .115, charm, turn=side * .23, rays=5)
    node("Stardust" + label, pivot, tip)


def kite():
    root = node("StarlightKiteDesign")
    clay_paper = clay("Glacier cyan, peach and ivory paper clay", "FFFFFF", roughness=.71, glow=.06, gradient=True)
    ivory = clay("Ivory flight deck", "FFF1DA", roughness=.71)
    peach = clay("Peach clay", "F0A2B6", roughness=.67)
    grip = clay("Lilac standing grips", "8F84B9", roughness=.84)
    gold = clay("Amber wing bones", "FFBF70", glow=.52, roughness=.44)
    glint = clay("Star gold", "FFD88F", glow=.90, roughness=.50)
    silk = clay("Satiny honey ribbon", "F3AE50", glow=.28, roughness=.53)
    plum = clay("Deep plum ink", "403153", roughness=.53)
    white = clay("Cream wing constellation", "FFF2DB", glow=.49)

    half = ((.20, .86), (.67, .77), (1.52, .37), (2.26, -.025), (2.52, -.37), (2.47, -.57),
            (2.22, -.68), (1.72, -.53), (1.33, -.65), (.91, -.86), (.55, -.77), (.22, -.55))
    for side in (-1, 1):
        wing = node("WingLeft" if side < 0 else "WingRight", root)
        shape = soft_corners([(side * x, y) for x, y in half], radius=.26, steps=2)
        panel = quilted_panel(wing, "Rounded swallow wing", shape, (side * 1.03, -.03), clay_paper)
        gold_binding(wing, shape, gold, .029)
        wing_detail(wing, panel, side, gold, white)

    body_outline = soft_corners([(-.22, 1.41), (-.48, 1.16), (-.53, .73), (-.56, -.25), (-.47, -.79),
                                 (-.45, -1.30), (-.12, -1.11), (0, -.96), (.12, -1.11), (.45, -1.30),
                                 (.47, -.79), (.56, -.25), (.53, .73), (.48, 1.16), (.22, 1.41)], radius=.20, steps=2)
    body = node("SwallowBody", root)
    quilted_panel(body, "Padded fork-tailed kite body", body_outline, (0, .16), clay_paper, crown=.17)
    gold_binding(body, body_outline, gold, .026)
    lens(body, "Rounded paper-clay swallow head", (0, 1.02, .095), (.37, .43, .212), ivory, sides=22, rings=9)
    lens(body, "Honey beak", (0, 1.437, .073), (.13, .10, .068), gold, sides=13, rings=6)
    for side in (-1, 1):
        lens(body, "Tiny swallow eye", (side * .28, 1.225, .204), (.057, .048, .063), plum, sides=12, rings=5)
        lens(body, "Pink cheek", (side * .317, 1.174, .142), (.047, .069, .045), peach, sides=10, rings=5)
    kite_glint(body, "Forehead amber glint", (0, 1.12, .297), .115, glint)

    deck = node("StandingDeck", root, (0, -.14, 0))
    relief(deck, "Peach footboard base", (0, 0, .155), rounded_rectangle(1.16, 1.16, .25, 3), .21, .057,
           peach, bevel_steps=1)
    relief(deck, "Cream footboard", (0, 0, .256), rounded_rectangle(1.06, 1.10, .23, 3), .097, .037,
           ivory, bevel_steps=1)
    for side in (-1, 1):
        round_box(deck, "Flat nonslip foothold", (side * .235, 0, .312), (.359, .75, .051), .024, grip, segments=2)
        for y in (-.215, 0, .215):
            round_box(deck, "Grip ridge", (side * .235, y, .341), (.245, .033, .012), .005, ivory, segments=1)
        flying_ribbon(root, side, silk, gold, glint)
    node("RiderStand", deck, (0, 0, .347))
    node("KiteNose", root, (0, 1.525, .073))
    return root
