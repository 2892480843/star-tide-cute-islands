"""Farm props, the star-sea cave, and the candy-striped balloon."""

from math import cos, pi, sin, tau
from random import Random

from star_candy_geometry import (
    anchor, ball, box, cloud, crescent, cutout, cylinder, lantern, lathe, node,
    pigment, shell, smile, spline, star, torus, tube,
)
from starlight_asset_geometry import rounded_rectangle


def plant_leaf(root, center, size, tilt, key):
    leaf = cutout(root, 'Soft sculpted leaf', center,
                  [(0, -.51 * size), (.39 * size, -.17 * size), (.31 * size, .25 * size),
                   (0, .62 * size), (-.31 * size, .24 * size), (-.36 * size, -.19 * size)],
                  .16 * size, key, roundness=.38)
    leaf.rotation_euler.y = tilt
    return leaf


def farm_plot(root):
    box(root, 'Rounded cocoa soil block', (0, 0, .171), (2.88, 2.66, .342), .164, 'soil', segments=3)
    for x in (-1.405, 1.405):
        box(root, 'Warm caramel side timber', (x, 0, .247), (.257, 2.67, .366), .117, 'caramel')
    for y in (-1.287, 1.287):
        box(root, 'Warm caramel end timber', (0, y, .247), (2.90, .253, .366), .117, 'biscuit')
    for x in (-1.4, 1.4):
        for y in (-1.288, 1.288):
            box(root, 'Patch corner peg', (x, y, .342), (.381, .375, .25), .115, 'wood')
            star(root, 'Brass timber peg', (x, y, .469), .114, 'gold', front=False)
    for i in (-1, 0, 1):
        ball(root, 'Soft raised furrow', (.760 * i, 0, .328), (.413, 1.144, .141),
             'soil_light' if i == 0 else 'soil', sides=16, stacks=6)
    for x, y, size in ((-.96, -.51, .102), (-.38, .69, .077), (.33, -.91, .083), (.85, .39, .122), (.98, .78, .068)):
        star(root, 'Stardust fleck in topsoil', (x, y, .429), size, 'honey_lamp', front=False, turn=x)
    anchor(root, 'PlantCenter', (0, 0, .469), '作物种植点')


def starberries(root):
    lathe(root, 'Sugar root clump', (0, 0, 0), [(0, .23), (.06, .35), (.18, .31), (.24, .13)], 'soil', sides=14)
    for i, (x, y, z, s) in enumerate(((-.48, .05, .91, .364), (.02, .205, 1.235, .397), (.47, -.08, .68, .352))):
        points = spline([(0, .025, .18), (x * .36, y + .14, z * .58), (x, y + .04, z + s * .62)], 4)
        tube(root, 'Berry stalk', points, .045, 'violet', sides=7)
        fruit = lathe(root, 'Peach pink starberry', (x, y, z), [(-.47*s, .20*s), (-.26*s, .63*s),
                      (.04*s, .97*s), (.35*s, .98*s), (.59*s, .73*s), (.62*s, .36*s)],
                      ('berry', 'rose', 'peach')[i], sides=14, stretch=(1, .86))
        fruit.rotation_euler.y = -.21 * (i - 1)
        star(root, 'Glowing berry star core', (x + (.037 if i == 0 else 0), y - .286, z + .069),
             s * .88, 'pink_lamp', turn=.23 * (i - 1))
        for j in (-1, 0, 1):
            star(root, 'Cream fruit seed', (x + j * s * .37, y - .19, z - .099 - abs(j) * .03),
                 .047, 'honey_lamp', turn=j)
        plant_leaf(root, (x + .12, y, z + .254), .31, .61, 'ice')
    for sign in (-1, 1):
        plant_leaf(root, (.345 * sign, -.032, .318), .59, sign * 1.06, 'lilac')


def star_pumpkin(root):
    ball(root, 'Eight padded pumpkin lobes', (0, .024, .533), (.733, .647, .527),
         'gold', sides=36, stacks=12, lobes=8)
    tube(root, 'Rounded caramel stalk', [(0, .05, .975), (-.04, .054, 1.068),
         (-.095, .058, 1.155), (-.175, .045, 1.189)], .095, 'caramel', sides=9)
    plant_leaf(root, (.23, .051, 1.085), .46, 1.02, 'ice')
    tube(root, 'Curly pumpkin vine', spline([(.04, -.09, .975), (.19, -.19, 1.021), (.39, -.22, 1.101),
         (.47, -.20, 1.001), (.40, -.19, .94), (.329, -.17, 1.007)], 3), .033, 'violet', sides=6)
    for i, (x, z, scale) in enumerate(((-.45, .266, .32), (-.19, .209, .34), (.11, .213, .35), (.42, .276, .31))):
        ball(root, 'Cloud dimple', (x, -.458 - .03 * (i in (1, 2)), z),
             (scale, .208, scale * .53), 'cream', sides=12, stacks=6)
    star(root, 'Golden pumpkin starlight', (0, -.683, .663), .284, 'honey_lamp', sculpted=True)
    star(root, 'Side star freckle', (-.42, -.499, .682), .107, 'butter', turn=-.25)


def golden_sunflower(root):
    tube(root, 'Sunflower stalk', spline([(0, .04, .03), (.08, .064, .46), (.04, .066, .88),
         (0, .04, 1.47)], 3), .086, 'caramel', sides=8)
    cylinder(root, 'Sunflower soil base', (0, 0, .067), .295, .132, 'soil', sides=12)
    plant_leaf(root, (-.305, .026, .57), .63, -.94, 'cyan')
    plant_leaf(root, (.303, .067, .82), .51, 1.02, 'lilac')
    for i in range(12):
        a = tau * i / 12
        s = 1 if i % 2 == 0 else .91
        ball(root, 'Golden butter petal', (.525 * sin(a), .035, 1.47 + .525 * cos(a)),
             (.193 * s, .124, .321 * s), 'butter' if i % 2 == 0 else 'gold', sides=10, stacks=5 - i % 2, tilt=a)
    ball(root, 'Cocoa round flower center', (0, -.015, 1.47), (.464, .173, .451), 'orange', sides=18, stacks=8)
    ball(root, 'Soft happy seed disk', (0, -.152, 1.47), (.390, .080, .376), 'butter', sides=16, stacks=7)
    smile(root, (0, -.231, 1.47), .66, eye='wood', cheeks='peach')
    for x, z in ((-.23, 1.72), (-.12, 1.762), (.236, 1.682), (.22, 1.232), (.093, 1.235), (-.11, 1.246)):
        ball(root, 'Sunflower dimple', (x, -.214, z), (.021, .012, .023), 'caramel', sides=7, stacks=3)


def pet_nest(root):
    box(root, 'Biscuity nest foundation', (0, .04, .13), (2.24, 1.65, .26), .124, 'biscuit')
    cloud(root, 'Pink cloud cushion', (0, -.09, .338), 1.09, 'icing', deep=1.5)
    box(root, 'Soft landing on cushion', (0, -.16, .419), (1.46, .83, .216), .105, 'blush')
    for side in (-1, 1):
        tube(root, 'Curved caramel canopy post', spline([(side * .92, .39, .185), (side * .92, .45, .78),
             (side * .86, .46, 1.31), (side * .68, .46, 1.54)], 3), .086, 'caramel', sides=8)
    curve = spline([(-1.135, .03, 1.414), (-.87, -.05, 1.57), (-.49, -.15, 1.74), (0, -.19, 1.81),
                    (.49, -.15, 1.74), (.87, -.05, 1.57), (1.135, .03, 1.414)], 3)
    tube(root, 'Gold moon canopy beam', curve, (.096, .14), 'gold', sides=8, guide=(0, 1, 0))
    crescent(root, 'Glowing little moon', (.013, -.239, 1.84), .411, 'amber_lamp', turn=.19)
    star(root, 'Moon companion star', (.267, -.266, 1.919), .162, 'honey_lamp')
    for x, z in ((-.73, 1.49), (.72, 1.50), (-1.02, 1.394), (1.03, 1.394)):
        tube(root, 'Short golden star string', [(x, -.118, z), (x, -.122, z - .21)], .017, 'gold', sides=5)
        star(root, 'Canopy drop star', (x, -.123, z - .25), .127, 'honey_lamp', turn=.32 * x)
    anchor(root, 'NestCushion', (0, -.15, .53), '宠物坐卧点')


def rock(root, name, center, radii, key, *, seed=0, tilt=0, sides=12, levels=7):
    rng = Random(seed)
    rx, ry, height = radii
    azimuth = [rng.uniform(.88, 1.11) for _ in range(sides)]
    rings = []
    for i in range(levels):
        t = i / (levels - 1)
        z = height * (2 * t - 1)
        r = (.35 + .65 * sin(pi * t) ** .61) * rng.uniform(.91, 1.07)
        rings.append([(rx * r * azimuth[j] * cos(tau * j / sides + .18 * sin(3 * t)),
                       ry * r * azimuth[j] * sin(tau * j / sides + .18 * sin(3 * t)),
                       z + height * .053 * sin(2 * tau * j / sides + seed)) for j in range(sides)])
    obj = shell(root, name, rings, key)
    obj.location, obj.rotation_euler.y = center, tilt
    return obj


def crystal(root, center, h, radius, key, *, tilt=0, pitch=0, yaw=0):
    outline = []
    for j in range(6):
        a = tau * j / 6
        here = (cos(a), sin(a))
        for side in (-1, 1):
            there = (cos(a + side * tau / 6), sin(a + side * tau / 6))
            outline.append((.89 * here[0] + .11 * there[0], .89 * here[1] + .11 * there[1]))
    rings = [[(u * radius * r + x * radius, v * radius * r, z * h) for u, v in outline]
             for z, r, x in ((0, .75, -.11), (.08, .97, -.09), (.66, 1, .02),
                              (.77, .90, .06), (.978, .21, .28), (1.0, .118, .30))]
    obj = shell(root, 'Rounded star crystal', rings, key)
    obj.location, obj.rotation_euler = center, (pitch, tilt, yaw)
    # Broad faces retain a little definition from the chamfer along each ridge.
    for face in obj.data.polygons:
        face.use_smooth = face.index < 12 or face.index >= 36 or face.index % 2 == 0
    return obj


def star_crystals(root):
    rock(root, 'Cushion stone for crystals', (0, 0, .165), (1.05, .748, .16), 'violet', seed=12, sides=14, levels=5)
    for x, y, z, h, r, t, p, key in (
        (-.51, .05, .19, 1.24, .225, -.39, -.09, 'crystal_pink'), (.02, .16, .21, 1.87, .32, .09, -.14, 'crystal_blue'),
        (.42, .03, .19, 1.36, .259, .39, .10, 'crystal_pink'), (-.37, -.32, .17, .786, .225, -.31, .24, 'crystal_blue'),
        (.15, -.36, .164, 1.11, .222, .129, .219, 'crystal_pink'), (.53, -.18, .16, .65, .17, .495, .251, 'crystal_blue'),
    ):
        crystal(root, (x, y, z), h, r, key, tilt=t, pitch=p, yaw=x)
    for x, y, r, key in ((-.69, -.37, .171, 'blue_lamp'), (.54, -.462, .17, 'pink_lamp'), (.017, -.621, .145, 'honey_lamp')):
        star(root, 'Little geode flake', (x, y, .181), r, key, front=False, turn=x)


def cave_arch(root):
    for side in (-1, 1):
        for i, (x, z, rx, rz, tilt, key) in enumerate((
            (2.63, .55, 1.12, .55, -.20, 'night'), (2.48, 1.28, .94, .89, .15, 'violet'),
            (2.34, 2.34, .90, 1.03, -.14, 'lavender'), (1.95, 3.49, .96, 1.04, -.39, 'violet'),
            (1.27, 4.38, 1.12, .72, -.36, 'night'), (.59, 4.85, 1.07, .61, -.31, 'lavender'),
        )):
            rock(root, 'Sculpted blue violet cavern block', (side * x, .08 + .14 * sin(i), z),
                 (rx, .94 + .17 * sin(i), rz), key, seed=17 + i + side * 3,
                 tilt=side * tilt, levels=9, sides=16)
            if i in (1, 2, 3, 4):
                rock(root, 'Soft lilac front stone', (side * (x + .18), -.69, z + .08),
                     (rx * .73, .39, rz * .56), 'lilac' if i % 2 else 'sky', seed=38 + i + side * 4,
                     tilt=side * tilt, sides=12)
        for i, (dx, y, z, h, r, tilt, pitch) in enumerate((
            (3.03, -.83, .32, 1.77, .34, .29, .22), (3.46, -.73, .21, 1.14, .285, .55, .29),
            (2.65, -1.11, .21, 1.07, .26, -.13, .31), (2.26, -1.09, .143, .71, .183, -.42, .17),
            (2.90, .59, 1.1, 1.24, .23, .38, -.22),
        )):
            crystal(root, (side * dx, y, z), h, r, 'crystal_blue' if (i + side) % 3 else 'crystal_pink',
                    tilt=side * tilt, pitch=pitch, yaw=.19 * i)
        for x, y, z, r in ((2.54, -1.36, 1.36, .146), (2.1, -.85, 3.48, .19),
                            (1.31, -.75, 4.64, .135), (.62, -.78, 4.70, .115)):
            star(root, 'Starlight grain in rock', (side * x, y, z), r, 'honey_lamp', turn=side * .33)
    rock(root, 'Violet crown key stone', (0, -.16, 4.96), (.722, 1.00, .71), 'violet', seed=17, sides=16, levels=9)
    crystal(root, (.61, .28, 4.99), 1.16, .36, 'crystal_blue', tilt=.48, pitch=-.21, yaw=.43)
    crystal(root, (.16, -.72, 4.88), .79, .242, 'crystal_pink', tilt=-.25, pitch=.35, yaw=.17)
    anchor(root, 'CaveThreshold', (0, 0, 0), '洞窟拱门通道中心')


def bounce_mushroom(root):
    lathe(root, 'Lilac mushroom foot', (0, 0, 0), [(0, .62), (.058, .82), (.151, .86),
          (.224, .705), (.355, .51), (.65, .43), (.974, .55), (1.14, .57)], 'lavender', sides=20)
    lathe(root, 'Puffy vanilla mushroom stem', (0, 0, 0), [(.092, .485), (.163, .63),
          (.277, .676), (.507, .528), (.872, .499), (1.015, .661)], 'cream', sides=20)
    lathe(root, 'Amber gilled underskirt', (0, 0, 0), [(.852, .49), (.872, .97), (.938, 1.244),
          (1.027, 1.443), (1.118, 1.505), (1.207, 1.42)], 'butter', sides=24, flutes=(12, .039))
    lathe(root, 'Fluffy peach mushroom cap', (0, 0, 0), [(1.068, 1.22), (1.12, 1.475), (1.239, 1.56),
          (1.403, 1.538), (1.599, 1.367), (1.715, 1.157), (1.807, .835), (1.847, .49)],
          'peach', sides=30, flutes=(10, .024))
    torus(root, 'Amber halo under the bouncing cap', (0, 0, 1.148), 1.499, .072, 'amber_lamp', sides=34, section=7)
    for i in range(7):
        a = tau * i / 7
        ball(root, 'Cream button spot', (1.056 * cos(a), 1.056 * sin(a), 1.756),
             (.162 + .038 * (i % 2), .173, .043), 'milk', sides=9, stacks=4)
    star(root, 'Bounce pad star applique', (0, 0, 1.855), .524, 'honey_lamp', front=False, sculpted=True)
    anchor(root, 'MushroomBounceTop', (0, 0, 1.946), '蘑菇踏面中心')


def hot_air_balloon(root):
    gores, resolution = 12, 6
    sides = gores * resolution
    profile = [(4.45, .83), (4.51, .97), (4.76, 1.13), (5.34, 1.48), (6.12, 2.10),
               (6.93, 2.83), (7.82, 3.57), (8.67, 4.09), (9.50, 4.32), (10.14, 4.30),
               (10.80, 4.21), (11.38, 3.92), (11.94, 3.42), (12.46, 2.77), (12.88, 1.97),
               (13.13, 1.13), (13.26, .52), (13.28, .16)]
    rings = []
    for z, r in profile:
        rings.append([(r * (1 - .030 * cos(gores * a)) * cos(a), r * (1 - .030 * cos(gores * a)) * sin(a), z)
                      for a in (tau * j / sides for j in range(sides))])
    envelope = shell(root, 'Twelve stitched candy envelope gores', rings, 'peach')
    for key in ('cream', 'ice'):
        envelope.data.materials.append(pigment(key))
    for face in envelope.data.polygons:
        face.material_index = (face.index % sides) // resolution % 3
    for i in range(gores):
        a = tau * (i + .5) / gores
        rotate = a + pi / 2
        badge = node('Envelope star inlay', root, (4.43 * cos(a), 4.43 * sin(a), 9.60))
        badge.rotation_euler.z = rotate
        star(badge, 'Inlaid amber balloon star', (0, 0, 0), .547, 'amber_lamp', turn=.15 * cos(i), sculpted=True)
        for offset, z, r, s in ((.115, 10.26, 4.417, .175), (-.108, 9.08, 4.34, .155)):
            a2 = a + offset
            sparkle = node('Embroidery gold fleck', root, (r * cos(a2), r * sin(a2), z))
            sparkle.rotation_euler.z = a2 + pi / 2
            star(sparkle, 'Gore companion sparkle', (0, 0, 0), s, 'honey_lamp', turn=offset * 3)
    cylinder(root, 'Balloon crown button', (0, 0, 13.259), .33, .133, 'butter', sides=16)
    torus(root, 'Balloon throat collar', (0, 0, 4.49), .918, .082, 'gold', sides=30, section=7)

    outline = rounded_rectangle(3.80, 2.88, .74, steps=6)
    basket_rings = []
    for z, f in ((0, .68), (.055, .77), (.153, .92), (.293, 1.0), (.602, 1.044),
                 (.929, 1.025), (1.14, 1.04), (1.267, .981), (1.25, .91), (1.09, .88),
                 (.773, .843), (.33, .78), (.183, .72)):
        basket_rings.append([(x * f, y * f, z + .064 * sin(i * tau / 7) * min(z * 1.7, 1))
                             for i, (x, y) in enumerate(outline)])
    shell(root, 'Hollow woven cloud basket', basket_rings, 'caramel')
    for band in range(5):
        z = .33 + band * .175
        tube(root, 'Interlaced caramel reed', [(x * 1.038, y * 1.038, z + .053 * sin(i * tau / 7 + pi * band))
             for i, (x, y) in enumerate(outline)], .057, 'biscuit' if band % 2 == 0 else 'wood',
             sides=6, guide=(0, 0, 1), closed=True)
    tube(root, 'Cushioned cream basket rim', [(x, y, 1.237 + .064 * sin(i * tau / 7))
         for i, (x, y) in enumerate(outline)], .109, 'cream', sides=8, guide=(0, 0, 1), closed=True)
    for x in (-1.39, 1.39):
        for y in (-.985, .985):
            top = (x * .42, y * .42, 4.53)
            tube(root, 'Hull suspension rope', [(x, y, 1.133), (x * .82, y * .82, 2.72), top],
                 .054, 'wood', sides=7)
            box(root, 'Leather suspension patch', (x, y, 1.078), (.21, .24, .468), .098, 'biscuit', segments=1)
            lx, ly = x * 1.174, y * 1.198
            tube(root, 'Basket lantern bracket', [(x, y, 1.28), (lx, ly, 1.24), (lx, ly, 1.09)], .033, 'gold', sides=6)
            lantern(root, 'Corner lantern', (lx, ly, .896), .49, 'amber_lamp')
    for y in (-.92, .92):
        box(root, 'Basket inner bench', (0, y, .51), (2.7, .46, .16), .074, 'biscuit')
    cylinder(root, 'Burner housing', (0, 0, 3.932), .397, .28, 'gold', sides=16)
    ball(root, 'Burner pilot glow', (0, 0, 4.115), (.238, .238, .19), 'amber_lamp', sides=12, stacks=6)
    anchor(root, 'BasketPassenger', (0, 0, .204), '吊篮内部乘客落点')
    anchor(root, 'BalloonCenter', (0, 0, 9.5), '气囊中心')
