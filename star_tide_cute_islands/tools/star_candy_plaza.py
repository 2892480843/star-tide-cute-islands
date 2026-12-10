"""The clay star-cat fountain and six-light street garland."""

from math import cos, pi, sin, tau

from star_candy_geometry import (
    anchor, ball, box, ear, lantern, lathe, node, smile, spline, star, tube,
)


def star_cat_fountain(root):
    lathe(root, 'Cream stone fountain foundation', (0, 0, 0), [(0, 2.39), (.052, 2.68),
          (.111, 2.83), (.198, 2.91), (.306, 2.891), (.403, 2.74), (.459, 2.63)], 'cream', sides=54)
    lathe(root, 'Round lower fountain basin', (0, 0, 0), [(.212, 2.59), (.38, 2.775), (.533, 2.899),
          (.668, 2.971), (.758, 2.934), (.787, 2.836), (.711, 2.738), (.533, 2.682), (.367, 2.514)],
          'milk', sides=58, flutes=(12, .011))
    lathe(root, 'Pool of blue mint water', (0, 0, 0), [(.438, 2.55), (.548, 2.708)], 'water', sides=48)
    lathe(root, 'Rounded fluted cream pedestal', (0, 0, 0), [(.37, .68), (.465, .79), (.60, .77), (.71, .60),
          (.93, .389), (1.205, .375), (1.383, .61), (1.434, .74)], 'cream', sides=28, flutes=(10, .046))
    lathe(root, 'Curved middle tier basin', (0, 0, 0), [(1.214, .77), (1.30, 1.10), (1.392, 1.478),
          (1.544, 1.688), (1.644, 1.698), (1.686, 1.624), (1.625, 1.527), (1.463, 1.349),
          (1.389, 1.021)], 'cream', sides=42, flutes=(10, .013))
    lathe(root, 'Blue water in middle tier', (0, 0, 0), [(1.408, 1.211), (1.565, 1.561)], 'water', sides=36)
    lathe(root, 'Upper tier curved cream pedestal', (0, 0, 0), [(1.43, .59), (1.546, .61), (1.678, .40),
          (1.927, .31), (2.16, .487), (2.254, .571)], 'cream', sides=24, flutes=(8, .036))
    lathe(root, 'Cream cat statue dish', (0, 0, 0), [(2.175, .52), (2.214, .785), (2.273, 1.015),
          (2.373, 1.090), (2.474, 1.072), (2.494, .993), (2.406, .918), (2.31, .783)],
          'milk', sides=34)
    lathe(root, 'Blue mint water in top tier', (0, 0, 0), [(2.315, .82), (2.416, .998)], 'water', sides=28)
    angles = [tau * i / 50 for i in range(50)]
    tube(root, 'Small gold stone border', [(2.958 * (1 + .011 * cos(12*a)) * cos(a),
         2.958 * (1 + .011 * cos(12*a)) * sin(a), .716) for a in angles], .037, 'biscuit',
         sides=6, guide=(0, 0, 1), closed=True)
    for n, (r0, z0, r1, z1, freq, width) in enumerate(((1.031, 2.461, 1.279, 1.591, 6, .054),
                                                        (1.664, 1.652, 2.279, .557, 8, .071))):
        for i in range(freq):
            a = tau * (i + .033 + .19 * n) / freq
            c, s = cos(a), sin(a)
            points = []
            for j in range(9):
                t = j / 8
                r = r0 + (r1 - r0) * (1 - (1 - t) ** 1.5)
                zz = z0 + .108 * sin(pi * t) + (z1 - z0) * t ** 1.82
                points.append((r * c, r * s, zz))
            tube(root, 'Translucent blue mint falling water', points, (width * .79, width),
                 'water', sides=6, guide=(-s, c, 0))
            if i % 2 == 0:
                ball(root, 'Gentle drop at pool edge', (r1*c, r1*s, z1 + .039),
                     (.104, .104, .079), 'water', sides=8, stacks=4)
    cat = node('Star cat fountain sculpture', root, (0, 0, 2.42))
    ball(cat, 'Ivory cat statue body', (0, .03, .362), (.47, .401, .498), 'cream', sides=17, stacks=8)
    for side in (-1, 1):
        ball(cat, 'Kitten stone foot', (side * .249, -.245, .125), (.229, .252, .141), 'milk', sides=12, stacks=6)
        ball(cat, 'Raised round statue paw', (side * .359, -.301, .508), (.176, .218, .192), 'cream', sides=12, stacks=6)
        ear(cat, 'Statue pointed ear', (side * .389, -.044, 1.193), .34, .42, 'cream', 'icing', tilt=side * .26)
    tube(cat, 'Stone kitten curl tail', spline([(.227, .29, .217), (.604, .255, .268), (.714, .124, .423),
         (.701, .057, .553), (.646, .033, .608)], 3), .104, 'cream', sides=8)
    ball(cat, 'Round smiling cat statue face', (0, -.05, .921), (.574, .45, .46), 'cream', sides=21, stacks=11)
    smile(cat, (0, -.492, .883), .572, eye='caramel', cheeks='blush', nose='peach')
    star(cat, 'Cat-held glowing amber star', (0, -.521, .505), .386, 'amber_lamp', sculpted=True)
    anchor(root, 'FountainCenter', (0, 0, 0), '喷泉地面中心')
    anchor(root, 'FountainCatStar', (0, -.521, 2.925), '猫像手中星星中心')


def street_garland(root):
    for x in (-3.29, 3.29):
        lathe(root, 'Soft rounded caramel lamp post', (x, 0, 0), [(0, .217), (.063, .268), (.219, .250),
              (.294, .165), (.503, .112), (2.842, .11), (3.149, .151), (3.243, .133)], 'caramel', sides=9)
        box(root, 'Ivory post foot trim', (x, 0, .158), (.484, .463, .115), .053, 'biscuit', segments=1)
        star(root, 'Lamp post golden crest', (x, 0, 3.325), .198, 'honey_lamp')
    span = 3.20

    def cable_z(x):
        return 2.315 + .744 * (x / span) ** 2

    tube(root, 'Drooping street light cord', [(span * (j / 8 - 1), 0, cable_z(span * (j / 8 - 1)))
         for j in range(17)], .031, 'wood', sides=6)
    for i in range(6):
        x = (i - 2.5) * 1.003
        z = cable_z(x)
        tube(root, 'Short hanging lamp loop', [(x, 0, z + .021), (x, 0, z - .171)], .022, 'gold', sides=5)
        lantern(root, 'Little round street light', (x, 0, z - .311), .385,
                'amber_lamp' if i % 2 == 0 else 'pink_lamp')
    anchor(root, 'GarlandPostLeft', (-3.29, 0, 0), '左侧灯柱落点')
    anchor(root, 'GarlandPostRight', (3.29, 0, 0), '右侧灯柱落点')
