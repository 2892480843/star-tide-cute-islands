"""Cupcake bakery and dressed market assets."""

from math import cos, pi, sin, tau
from random import Random

import bpy

from star_candy_geometry import (
    anchor, ball, box, cutout, cylinder, ear, lathe, node, pillow, shell, spline, star, torus, tube,
)
from build_star_kite import soft_corners
from starlight_asset_geometry import rounded_rectangle


def arch_outline(width, height, steps=18):
    r = width / 2
    rise = height - r * .69
    return [(-r, 0), (r, 0)] + [(r * cos(pi * i / steps), rise + r * .69 * sin(pi * i / steps))
                               for i in range(steps + 1)]


def open_wall(wall, cutter):
    bpy.context.view_layer.update()
    bpy.context.view_layer.objects.active = wall
    opening = wall.modifiers.new('Architectural opening', 'BOOLEAN')
    opening.operation, opening.solver, opening.object = 'DIFFERENCE', 'EXACT', cutter
    bpy.ops.object.modifier_apply(modifier=opening.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


def door_cookie(hinge):
    width, height = 2.18, 2.97
    outline = [(x + width / 2, z) for x, z in arch_outline(width, height)]
    cutout(hinge, 'Caramel biscuit door leaf', (0, 0, 0), outline, .185, 'caramel', bevel=.071, roundness=0)
    for i in range(5):
        x = .25 + i * .417
        top = 2.42 + .27 * sin(pi * i / 4)
        box(hinge, 'Raised biscuit door board', (x, -.10, (top + .139) / 2), (.356, .077, top - .139),
            .035, 'biscuit' if i % 2 else 'caramel', segments=1)
    for z in (.40, 1.98):
        box(hinge, 'Door hinge band', (.315, -.155, z), (.51, .105, .126), .05, 'wood')
    star(hinge, 'Baked door rosette', (1.07, -.16, 2.20), .24, 'cream', sculpted=True)
    ball(hinge, 'Rounded golden door handle', (1.86, -.177, 1.28), (.132, .12, .127), 'gold', sides=14, stacks=7)


def display_window(root, wall, angle, i):
    bay = node(f'Dessert display bay {i}', root)
    bay.rotation_euler.z = angle
    outline = rounded_rectangle(1.98, 1.74, .34, steps=5)
    cutter = cutout(bay, 'Window opening tool', (0, -3.27, 2.54), outline, 1.38,
                    'cream', roundness=0, bevel=.015)
    open_wall(wall, cutter)
    for y, r, key in ((-3.431, .115, 'biscuit'), (-3.492, .052, 'cream')):
        tube(bay, 'Rounded glass window bead', [(x, y + .10 * x * x, z + 2.54) for x, z in outline],
             r, key, sides=8, closed=True)
    cutout(bay, 'Transparent dessert window', (0, -3.393, 2.54), outline,
           .061, 'window', roundness=0, bevel=.018)
    box(bay, 'Cookie dessert sill', (0, -3.242, 1.63), (2.30, .67, .189), .084, 'caramel', segments=3)
    box(bay, 'Display shelf', (0, -3.073, 2.31), (1.94, .44, .092), .043, 'biscuit')
    box(bay, 'Recessed display backdrop', (0, -2.69, 2.49), (2.02, .12, 1.72), .052, 'plum')
    for j, x in enumerate((-.59, 0, .59)):
        color = ('blush', 'ice', 'rose')[(j + i) % 3]
        torus(bay, 'Tiny iced doughnut pastry', (x, -3.124, 2.56), .174, .068, 'biscuit', sides=16, section=6, front=True)
        torus(bay, 'Tiny doughnut frosting', (x, -3.163, 2.565), .175, .060, color, sides=16, section=6, front=True)
        lathe(bay, 'Little fluted cake cup', (x, -3.09, 1.731), [(0, .12), (.035, .153), (.194, .193), (.218, .177)],
              'biscuit', sides=14, flutes=(7, .059))
        ball(bay, 'Little cupcake swirl', (x, -3.09, 1.965), (.189, .175, .145), color, sides=12, stacks=6)
        star(bay, 'Cupcake sugar topper', (x, -3.13, 2.104), .118, 'honey_lamp')


def dessert_house(root):
    lathe(root, 'Broad fluted biscuit footing', (0, 0, 0), [(0, 3.06), (.052, 3.233), (.133, 3.39),
          (.23, 3.40), (.286, 3.31)], 'biscuit', sides=96, flutes=(24, .023))
    contour = [(.239, 3.181), (.346, 3.249), (.537, 3.282), (1.13, 3.297), (1.99, 3.348),
               (2.83, 3.392), (3.58, 3.448), (4.09, 3.50), (4.38, 3.48), (4.46, 3.398)]
    profile = contour + [(z, r - .301) for z, r in reversed(contour)]
    rings = [[(r * cos(a), r * sin(a), z) for a in (tau * i / 96 for i in range(96))] for z, r in profile]
    wall = shell(root, 'Hollow cream cupcake walls', rings, 'cream', closed=True)
    tool = cutout(root, 'Door opening tool', (0, -3.325, .092), arch_outline(2.36, 3.29), 1.67,
                  'caramel', roundness=0, bevel=.019)
    open_wall(wall, tool)
    outline = arch_outline(2.43, 3.26)[1:]
    jamb = [(x, -3.449 + .13 * x * x, z + .274) for x, z in outline]
    tube(root, 'Caramel arched doorway frame', jamb, .179, 'caramel', sides=12)
    tube(root, 'Biscuity inset door trim', [(x, y - .127, z) for x, y, z in jamb], .072, 'biscuit', sides=9)
    hinge = anchor(root, 'DessertDoorHinge', (-1.112, -3.37, .289), '门扇转轴，默认打开')
    hinge.rotation_euler.z = -1.83
    door_cookie(hinge)
    for i, y in enumerate((-3.94, -3.64)):
        box(root, 'Cookie entrance step', (0, y, .072 * (i + 1)), (2.77, .64, .144 * (i + 1)),
            .069, 'biscuit' if i == 0 else 'cream', segments=3)
    for i, angle in enumerate((-.905, .905)):
        display_window(root, wall, angle, i)

    # The lower peaks are the soft scallops of piped frosting, integrated with the roof.
    roof_profile = [(4.15, 3.12, .09), (4.20, 3.43, .165), (4.35, 3.64, .198),
                    (4.54, 3.68, .164), (4.78, 3.55, .115), (4.99, 3.26, .065),
                    (5.14, 2.98, .052), (5.24, 2.70, .034), (5.35, 2.78, .087),
                    (5.50, 2.79, .096), (5.72, 2.63, .081), (5.89, 2.29, .070),
                    (6.01, 2.03, .048), (6.13, 1.64, .043), (6.26, 1.63, .082),
                    (6.44, 1.48, .109), (6.64, 1.19, .118), (6.81, .89, .097),
                    (6.97, .60, .062), (7.06, .32, .04)]
    roof_rings = []
    for z, r, sag in roof_profile:
        ring = []
        for i in range(96):
            a = tau * i / 96
            phase = a * (12 if z < 5.28 else 5) + z * 2.74
            rr = r + .32 * sag * cos(phase)
            ring.append((rr * cos(a), rr * sin(a), z + sag * cos(phase) + .045 * sin(a + z)))
        roof_rings.append(ring)
    shell(root, 'Scalloped strawberry frosting roof', roof_rings, 'blush')
    piping = []
    for i in range(96):
        a = i * tau / 96
        z = 4.53 + .154 * cos(12 * a + 4.53 * 2.74) + .045 * sin(a + 4.53)
        r = 3.671 + .046 * cos(12 * a + 4.53 * 2.74)
        piping.append((r * cos(a), r * sin(a), z))
    tube(root, 'Piped peach cream eave', piping, .094, 'peach', guide=(0, 0, 1), sides=6, closed=True)
    for side in (-1, 1):
        ear(root, 'Oversized cupcake cat ear', (1.57 * side, -.18, 6.27), 1.53, 2.19, 'icing', 'rose', tilt=.37 * side)
        star(root, 'Ear sugar jewel', (1.78 * side, -.58, 6.49), .24, 'honey_lamp', turn=side * .23)
    topper = lathe(root, 'Strawberry cupcake topper', (0, -.44, 6.68), [(0, .14), (.12, .31), (.31, .57),
                   (.54, .70), (.79, .70), (.94, .55), (1.026, .31)], 'berry', sides=36, stretch=(1, .86))
    topper.rotation_euler.y = -.16
    for row, (z, rad) in enumerate(((7.05, .59), (7.23, .70), (7.42, .67), (7.55, .53))):
        for i in range(7):
            a = tau * (i + row * .36) / 7
            ball(root, 'Strawberry golden seed', (rad * cos(a) - .10, -.44 + .86 * rad * sin(a), z),
                 (.052, .034, .075), 'butter', sides=7, stacks=4, yaw=a + pi / 2, tilt=.24 * cos(a))
    for a in (0, 1.25, 2.5, 3.75, 5):
        ball(root, 'Strawberry crown leaf', (.39 * cos(a) - .15, -.44 + .39 * sin(a), 7.675),
             (.36, .117, .074), 'ice', sides=12, stacks=5, yaw=a)
    cylinder(root, 'Donut sign post foot', (2.83, -3.87, .137), .435, .274, 'caramel', sides=22)
    cylinder(root, 'Donut sign biscuit pole', (2.83, -3.87, .755), .103, 1.39, 'biscuit', sides=14)
    torus(root, 'Head of standing doughnut sign', (2.83, -3.87, 1.65), .547, .207, 'biscuit',
          sides=32, section=9, front=True)
    torus(root, 'Luminous peach doughnut frosting', (2.83, -3.98, 1.65), .551, .158, 'pink_lamp',
          sides=32, section=8, front=True)
    for i in range(9):
        a = tau * i / 9 + .09
        ball(root, 'Donut sign sprinkle', (2.83 + .55 * cos(a), -4.127, 1.65 + .55 * sin(a)),
             (.038, .031, .089), ('cream', 'butter', 'ice')[i % 3], sides=9, stacks=5, tilt=a)
    anchor(root, 'DessertEntrance', (0, -3.30, .286), '奶油杯子蛋糕店门洞中心')
    anchor(root, 'DessertInterior', (0, -1.9, .286), '店内地面与摆设参考点')


def milk_tea_stand(root):
    box(root, 'Biscuit shop platform', (0, 0, .159), (4.58, 3.49, .318), .15, 'biscuit', segments=3)
    box(root, 'Shop rear wall', (0, 1.31, 1.915), (4.17, .38, 3.22), .17, 'wood')
    for side in (-1, 1):
        box(root, 'Soft caramel shop wall', (side * 1.978, .24, 1.916), (.41, 2.27, 3.23), .161, 'caramel')
        box(root, 'Icing wood service post', (side * 1.91, -1.25, 1.898), (.37, .36, 3.17), .119, 'biscuit')
        for y in (-.58, -.10, .38, .86):
            box(root, 'Raised shop side slat', (side * 2.214, y, 1.90), (.123, .347, 2.57), .056, 'biscuit', segments=1)
    box(root, 'Milk tea counter base', (0, -1.23, .893), (3.79, .66, 1.23), .16, 'caramel')
    box(root, 'Cream rounded service counter', (0, -1.266, 1.527), (4.26, 1.02, .285), .13, 'cream')
    box(root, 'Counter inset peach panel', (0, -1.578, .898), (2.97, .162, .808), .077, 'peach')
    for x in (-.41, 0, .41):
        star(root, 'Boba shop emblem', (x, -1.666, .902), .188 if x == 0 else .126, 'honey_lamp')
    box(root, 'Shop roof underside', (0, 0, 3.489), (4.72, 3.63, .32), .153, 'cream')
    box(root, 'Biscuit rounded roof', (0, 0, 3.743), (4.48, 3.44, .316), .153, 'peach', segments=3)
    for x in (-1.80, -.90, 0, .90, 1.80):
        ball(root, 'Under eave pearl lamp', (x, -1.72, 3.327), (.126, .12, .153), 'honey_lamp', sides=10, stacks=6)

    z0 = 3.805
    lathe(root, 'Oversized milk tea cup', (0, .14, z0), [(0, .81), (.08, .99), (.22, 1.006),
          (1.65, 1.265), (1.91, 1.266), (2.00, 1.20)], 'biscuit', sides=48)
    lathe(root, 'Creamy tea collar', (0, .14, z0), [(1.47, 1.221), (1.54, 1.264),
          (1.76, 1.294), (1.86, 1.255)], 'cream', sides=48)
    lathe(root, 'Whipped lid for boba cup', (0, .14, z0), [(1.84, 1.12), (1.89, 1.339),
          (2.01, 1.378), (2.14, 1.275), (2.31, 1.115), (2.49, .828), (2.60, .43), (2.63, .25)],
          'icing', sides=36, flutes=(12, .027))
    tea_straw = node('Tilted candy straw', root, (.42, .19, 6.198))
    tea_straw.rotation_euler.y = .35
    cylinder(tea_straw, 'Milk tea peach straw', (0, 0, .56), .158, 1.27, 'rose', sides=15)
    for k in range(4):
        cylinder(tea_straw, 'Straw cream stripe', (0, 0, .16 + .259 * k), .160, .103, 'cream', sides=12)
    for row, z in enumerate((4.20, 4.52, 4.84)):
        for i in range(6 if row < 2 else 4):
            a = -.95 + i * (.38 if row < 2 else .64) + .12 * (row % 2)
            r = 1.025 + row * .062
            ball(root, 'Raised chocolate tapioca pearl', (r * sin(a), .14 - r * cos(a), z + .07 * sin(i * 3)),
                 (.183, .077, .174), 'wood' if row == 2 else 'soil', sides=10, stacks=6, yaw=a)
    star(root, 'Star milk tea badge', (0, -1.097, 5.368), .276, 'honey_lamp', sculpted=True)
    for x, z, key in ((-1.15, 1.64, 'ice'), (1.29, 1.64, 'blush')):
        lathe(root, 'Little tea sample', (x, -1.54, z), [(0, .128), (.178, .161), (.236, .168), (.275, .146)], key, sides=12)
        tube(root, 'Little tea straw', [(x, -1.54, z + .22), (x + .052, -1.54, z + .403)], .023, 'rose', sides=6)
    anchor(root, 'MilkTeaCounter', (0, -1.87, 0), '奶茶铺服务位置')


def candy_stand(root):
    box(root, 'Caramel candy cart platform', (0, 0, .164), (3.53, 2.25, .328), .152, 'biscuit', segments=3)
    for side in (-1, 1):
        for y in (-.78, .782):
            box(root, 'Candy awning solid post', (side * 1.47, y, 1.69), (.218, .218, 3.08), .098, 'caramel')
    box(root, 'Painted cart counter base', (0, -.12, .815), (3.32, 1.60, 1.02), .206, 'peach', segments=3)
    box(root, 'Vanilla rolled candy counter', (0, -.198, 1.338), (3.51, 1.88, .236), .113, 'cream', segments=3)
    box(root, 'Rose carved candy panel', (0, -.933, .826), (2.9, .19, .67), .089, 'rose')
    for x, scale in ((-.68, .16), (0, .25), (.68, .16)):
        star(root, 'Candy cart badge', (x, -1.037, .842), scale, 'honey_lamp', sculpted=True)
    for i in range(10):
        x = .369 * (i - 4.5)
        path = spline([(x, -1.245, 2.878), (x, -.94, 3.083), (x, -.37, 3.319),
                       (x, .30, 3.419), (x, .866, 3.253), (x, 1.115, 3.031)], 2)
        tube(root, 'Plump striped candy awning', path, (.190, .11), ('blush', 'peach', 'rose', 'peach')[i % 4],
             sides=8, guide=(1, 0, 0))
        ball(root, 'Scalloped canopy end', (x, -1.239, 2.872), (.194, .146, .16),
             'peach' if i % 2 else 'blush', sides=10, stacks=6)
    for i in range(9):
        x = .377 * (i - 4)
        z = 2.51 - .14 * (i % 2)
        tube(root, 'Candy floss display string', [(x, -1.17, z + .08), (x, -1.17, 2.89)], .017, 'biscuit', sides=5)
        star(root, 'Hanging sugar star candy', (x, -1.19, z), .195, ('pink_lamp', 'honey_lamp', 'blue_lamp')[i % 3],
             turn=.15 * sin(i * 3), sculpted=i % 2 == 0)
    for x, y in ((-.87, -.55), (.90, -.276)):
        box(root, 'Caramel candy sample tray', (x, y, 1.473), (.695, .42, .095), .044, 'biscuit')
        for j in (-1, 0, 1):
            tube(root, 'Little sugar star stick', [(x + .167 * j, y, 1.50), (x + .184 * j, y, 1.82 + .1 * (j == 0))],
                 .019, 'caramel', sides=5)
            star(root, 'Counter sugar art piece', (x + .184 * j, y - .019, 1.80 + .1 * (j == 0)), .128, 'honey_lamp', turn=j * .27)
    star(root, 'Awning roof candy crest', (0, -.34, 3.574), .373, 'amber_lamp', sculpted=True)
    anchor(root, 'SugarCounter', (0, -1.36, 0), '糖画摊服务位置')


def capsule_machine(root):
    lathe(root, 'Cream rounded capsule pedestal', (0, 0, 0), [(0, .80), (.062, .94), (.16, .962),
          (.248, .849), (.51, .81), (1.17, .796), (1.31, .842), (1.425, .817), (1.47, .72)], 'cream', sides=30)
    torus(root, 'Pink machine foot seal', (0, 0, .218), .872, .063, 'rose', sides=30, section=7)
    torus(root, 'Cap glass peach gasket', (0, 0, 1.45), .694, .096, 'rose', sides=30, section=8)
    ball(root, 'Clear prize globe', (0, 0, 2.238), (.953, .953, .982), 'window', sides=32, stacks=20)
    torus(root, 'Milk white glass crown badge rim', (0, 0, 3.151), .362, .064, 'cream', sides=22, section=8)
    cylinder(root, 'Cream globe cap', (0, 0, 3.181), .356, .157, 'cream', sides=22)
    star(root, 'Lucky globe crest', (0, -.14, 3.42), .31, 'honey_lamp', sculpted=True)
    planets = ((-.45, -.38, 1.832, .257, 'rose'), (.03, -.50, 1.828, .225, 'cyan'),
               (.46, -.26, 1.892, .269, 'lilac'), (-.35, .21, 1.783, .227, 'biscuit'),
               (.09, .37, 1.795, .253, 'icing'), (.41, .34, 1.919, .263, 'ice'),
               (-.53, .17, 2.176, .294, 'cyan'), (-.064, -.31, 2.208, .284, 'peach'),
               (.402, .243, 2.283, .253, 'rose'), (.37, -.385, 2.268, .217, 'butter'),
               (-.31, .34, 2.472, .225, 'lilac'), (.079, .02, 2.606, .268, 'ice'),
               (.379, -.12, 2.644, .175, 'blush'), (-.295, -.268, 2.672, .191, 'cream'))
    for i, (x, y, z, r, key) in enumerate(planets):
        ball(root, 'Toy candy planet', (x, y, z), (r, r, r), key, sides=14, stacks=7)
        if i % 3 == 1 or i == 11:
            ring = torus(root, 'Little orbit around toy planet', (0, 0, 0), r * 1.16, r * .115,
                         'gold' if i % 2 else 'pale_blue', sides=16, section=5)
            ring.location, ring.rotation_euler = (x, y, z), (.21 + .23 * sin(i), .54 * cos(i), 0)
    box(root, 'Capsule crank badge housing', (0, -.793, 1.084), (.633, .20, .471), .098, 'peach')
    crank = anchor(root, 'CapsuleCrank', (0, -.939, 1.098), '扭蛋机手柄转轴')
    torus(crank, 'Caramel turning knob', (0, 0, 0), .164, .048, 'gold', sides=17, section=7, front=True)
    box(crank, 'Knob handle grip', (0, -.066, 0), (.31, .10, .108), .051, 'cream', tilt=-.36)
    box(root, 'Rounded prize chute exterior', (0, -.792, .548), (.821, .335, .471), .138, 'biscuit', segments=3)
    box(root, 'Shadowed capsule dispenser', (0, -.970, .55), (.638, .09, .294), .044, 'night')
    ball(root, 'Capsule peeking out', (0, -1.024, .473), (.141, .138, .119), 'rose', sides=13, stacks=6)
    star(root, 'Drop indicator', (.47, -.654, .967), .112, 'blue_lamp')


def wish_tree(root):
    rng = Random(486)
    trunk_path = spline([(0, 0, .091), (-.16, .03, 1.16), (.041, .063, 2.54),
                         (.25, .10, 3.63), (.02, .11, 4.70), (-.28, .17, 5.54)], 4)
    tube(root, 'Twisting sleepy-purple trunk', trunk_path,
         lambda i: (1.09 - .87 * (i / (len(trunk_path) - 1)) ** .71,
                    .89 - .63 * (i / (len(trunk_path) - 1)) ** .70), 'plum', sides=16)
    for i in range(6):
        a = tau * i / 6 + .19
        x, y = cos(a), sin(a)
        tube(root, 'Thick rounded exposed root', spline([(.35 * x, .35 * y, .62), (1.0 * x, 1.0 * y, .30),
             (1.54 * x, 1.54 * y, .134), (1.83 * x, 1.83 * y, .073)], 4),
             lambda j: (.31 - .021 * j, .29 - .021 * j), 'violet', sides=9, guide=(0, 0, 1))
    branches = ((-2.64, -.19, 5.66), (2.61, -.16, 5.37), (-1.29, -1.29, 5.88),
                (1.39, -1.17, 5.24), (.11, 1.59, 5.52), (-1.44, 1.07, 5.65), (1.62, 1.30, 6.19))
    for i, (x, y, z) in enumerate(branches):
        curve = spline([(.13, .099, 2.53 + .217 * (i % 4)), (x * .43, y * .40, 3.54),
                        (x * .74, y * .789, z - .96), (x, y, z)], 4)
        tube(root, 'Branch carrying wishes', curve, lambda j: (.42 - .025 * j, .40 - .024 * j),
             'violet' if i % 3 else 'plum', sides=11)
    for i in (-1, 0, 1):
        x = .41 * i
        tube(root, 'Painted lavender bark stripe', spline([(x, -.721, .35), (x - .161, -.744, 1.18),
             (x - .096, -.623, 2.08), (x + .17, -.43, 2.98), (x + .18, -.36, 3.62)], 4), .038, 'lavender', sides=6)
    foliage = ((-2.85, .04, 5.64, 1.38, .98, 1.02, 'rose'), (-1.86, -.52, 6.36, 1.64, 1.1, 1.11, 'peach'),
               (-.28, .29, 6.83, 1.69, 1.4, 1.30, 'blush'), (1.42, .28, 6.55, 1.66, 1.13, 1.16, 'rose'),
               (2.67, .21, 5.83, 1.66, 1.22, 1.06, 'peach'), (1.18, -1.08, 5.68, 1.39, 1.03, .81, 'blush'),
               (-1.08, -1.04, 5.65, 1.39, 1.12, .84, 'icing'), (0, 1.42, 5.95, 1.89, 1.10, 1.04, 'peach'),
               (-1.83, 1.34, 5.66, 1.44, .90, .87, 'rose'), (1.77, 1.30, 6.26, 1.31, .88, 1.15, 'blush'))
    for j, (x, y, z, rx, ry, rz, key) in enumerate(foliage):
        ball(root, 'Sugar blush crown of leaves', (x, y, z), (rx, ry, rz), key, sides=20, stacks=10, lobes=5, yaw=j)
        for i in range(10):
            a = tau * i / 10 + rng.uniform(-.23, .23)
            elevation = rng.uniform(-.35, .90)
            r = cos(elevation) * (1 + .085 * cos(elevation) * cos(5 * a))
            u, v = rx * r * cos(a), ry * r * sin(a)
            size = rng.uniform(.32, .57)
            pivot = node('Leaf cutout carrier', root, (x + u*cos(j) - v*sin(j), y + u*sin(j) + v*cos(j),
                         z + rz * sin(elevation)))
            pivot.rotation_euler = (-elevation * .76, rng.uniform(-1.19, 1.19), a + j + pi / 2)
            outline = soft_corners([(0, -.62 * size), (.34 * size, -.12 * size), (.22 * size, .39 * size),
                                    (-.055 * size, .60 * size), (-.33 * size, .22 * size), (-.30 * size, -.26 * size)],
                                   radius=.35, steps=1)
            pillow(pivot, 'Pink gold luminescent leaf', (0, 0, 0), outline, .076 * size,
                   'pink_lamp' if (i + j) % 2 else 'honey_lamp')
    for i in range(36):
        a = tau * i / 36
        r = (1.36 + .98 * (i % 3) / 2 + .26 * sin(i * 2.3))
        x, y = r * 1.24 * cos(a), r * .73 * sin(a)
        top = 5.43 + .22 * cos(i * 1.31)
        z = 3.56 + .81 * sin(i * 1.79) + .35 * cos(a * 2)
        card = node('Hanging wish tag pivot', root, (x, y, top))
        card.rotation_euler.z = .38 * sin(i * 1.233)
        tube(card, 'Slack gold wish string', [(0, 0, 0), (.038 * sin(i), .031, (z-top) / 2), (0, 0, z-top)],
             .014, 'gold', sides=5)
        box(card, 'Caramel wooden wish tag', (0, 0, z-top-.19), (.225, .076, .427), .035, 'caramel', segments=1)
        box(card, 'Amber glowing wish surface', (0, -.041, z-top-.201), (.171, .026, .322), .012,
            'honey_lamp' if i % 2 else 'amber_lamp', segments=1)
        star(card, 'Pressed wood wish emblem', (0, -.057, z-top-.167), .060, 'caramel')
    anchor(root, 'WishTreeApproach', (0, -1.85, 0), '大树正面交互位置')
