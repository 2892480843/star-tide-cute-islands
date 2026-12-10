"""Coaster components, floor piano and bumper-car arena."""

from math import cos, pi, sin, tau

from build_star_kite import soft_corners
from star_candy_geometry import (
    anchor, ball, box, cylinder, ear, lathe, mesh, pigment, smile, spline, star, torus, tube,
)


TRACK_GAUGE = 1.30
RAIL_TOP = .88


def straight_track(root, length, sleepers):
    for i in range(sleepers):
        y = length * (.06 + .88 * i / (sleepers - 1) - .5)
        box(root, 'Biscuit sleeper', (0, y, .61), (2.25, .28, .18), .085, 'caramel', segments=1)
        for x in (-TRACK_GAUGE / 2, TRACK_GAUGE / 2):
            box(root, 'Seat for rail', (x, y, .704), (.30, .29, .084), .037, 'violet', segments=1)
    for x in (-TRACK_GAUGE / 2, TRACK_GAUGE / 2):
        box(root, 'Lavender steel rail', (x, 0, RAIL_TOP - .082), (.17, length, .164), .052, 'night')
        box(root, 'Brushed rail crown', (x, 0, RAIL_TOP - .013), (.116, length, .026), .012, 'pale_blue', segments=1)


def station(root):
    straight_track(root, 11.9, 13)
    for y in (-4.25, -1.45, 1.45, 4.25):
        box(root, 'Track pier', (0, y, .28), (1.78, .54, .55), .14, 'lavender')
    box(root, 'Station foundation', (-2.90, 0, .28), (4.0, 10.72, .56), .25, 'biscuit', segments=3)
    box(root, 'Cream platform', (-2.90, 0, .84), (3.90, 10.52, .92), .21, 'cream', segments=3)
    box(root, 'Pink boarding nosing', (-1.03, 0, 1.19), (.27, 10.34, .26), .10, 'rose')
    for i in range(12):
        box(root, 'Round platform floor tile', (-2.90, (i - 5.5) * .855, 1.298),
            (3.49, .831, .088), .041, 'milk' if i % 3 != 1 else 'cream', segments=1)
    for i in range(4):
        box(root, 'Entrance step', (-2.76, -5.55 - (3 - i) * .42, .167 * (i + 1)),
            (2.97, .87, .334 * (i + 1)), .12, 'biscuit' if i % 2 else 'cream')
    for x in (-4.66, 1.22):
        for y in (-4.74, 0, 4.74):
            foot = 1.29 if x < 0 else 0
            box(root, 'Column plinth', (x, y, foot + .17), (.68, .69, .34), .15, 'peach')
            box(root, 'Ivory column', (x, y, (4.58 + foot) / 2), (.36, .37, 4.58 - foot), .12, 'cream')
            box(root, 'Column crown', (x, y, 4.48), (.61, .59, .27), .12, 'icing')
            cylinder(root, 'Caramel column cuff', (x, y, foot + .46), .251, .11, 'biscuit', sides=12)

    def roof_z(x):
        return 4.60 + .91 * max(0, sin(pi * (x + 5.12) / 6.84)) ** 1.08

    xs = [-5.12 + 6.84 * i / 20 for i in range(21)]
    for i in range(14):
        mid = .766 * (i - 6.5)
        verts = [(x, mid + dy, roof_z(x) + lift) for x in xs
                 for dy, lift in ((-.387, -.09), (.387, -.09), (.387, .02), (.18, .105),
                                  (-.18, .105), (-.387, .02))]
        faces = [(a * 6 + b, a * 6 + (b + 1) % 6, (a + 1) * 6 + (b + 1) % 6, (a + 1) * 6 + b)
                 for a in range(20) for b in range(6)]
        faces.extend((tuple(reversed(range(6))), tuple(range(120, 126))))
        mesh(root, 'Peach awning panel', verts, faces, pigment(('peach', 'icing', 'peach', 'cream')[i % 4]), smooth=True)
    for y in (-5.46, 5.46):
        tube(root, 'Rolled cream canopy edge', [(x, y, roof_z(x) - .016) for x in xs], .126, 'cream')
        tube(root, 'Fine gold canopy piping', [(x, y * 1.011, roof_z(x) - .145) for x in xs], .047, 'gold', sides=6)
    for x in (-5.1, 1.70):
        tube(root, 'Round canopy gutter', [(x, -5.40, 4.61), (x, 5.40, 4.61)], .148, 'blush', guide=(0, 0, 1))
    for side in (-1, 1):
        y = side * 5.46
        for i, x in enumerate((-4.81, -4.22, -3.63, -3.04, -2.45, -1.86, -1.27, -.68, -.09, .50, 1.09, 1.55)):
            drop = .30 + .15 * (i % 3)
            z = roof_z(x) - drop
            tube(root, 'Brass star cord', [(x, y, z + .10), (x, y, roof_z(x) - .10)], .014, 'gold', sides=5)
            star(root, 'Hanging station star', (x, y, z), .181 + .021 * (i % 3), 'amber_lamp', turn=.13 * sin(i))
    for y in (-3.78, -2.82, -1.86, -.88, .88, 1.86, 2.82, 3.78):
        tube(root, 'Side star drop', [(1.68, y, 4.56), (1.68, y, 4.33)], .017, 'gold', sides=5)
        bulb = star(root, 'Side canopy star', (0, 0, 0), .17, 'honey_lamp')
        bulb.location = (1.68, y, 4.20)
        bulb.rotation_euler.z = pi / 2
    for y in (-3.92, -2.62, -1.32, 1.32, 2.62, 3.92):
        box(root, 'Rounded waiting fence spindle', (-4.58, y, 1.67), (.16, .18, .72), .06, 'biscuit')
    for y in (-2.64, 2.64):
        box(root, 'Biscuit waiting rail', (-4.58, y, 2.01), (.23, 3.05, .17), .078, 'caramel')
    for dy in (-.69, .69):
        box(root, 'Bench foot', (-4.08, dy, 1.56), (.42, .21, .48), .08, 'caramel')
    box(root, 'Queue bench cushion', (-4.08, 0, 1.83), (.66, 1.98, .24), .11, 'rose')
    box(root, 'Queue bench backrest', (-4.42, 0, 2.10), (.23, 1.98, .45), .11, 'icing')
    box(root, 'Boarding emblem plaque', (-1.71, -5.49, 5.13), (1.48, .25, .54), .12, 'berry')
    for i in (-1, 0, 1):
        star(root, 'Boarding emblem', (-1.71 + .43 * i, -5.64, 5.13), .208 if i == 0 else .127, 'honey_lamp')
    anchor(root, 'StationTrackIn', (0, -5.95, RAIL_TOP), '轨道入口，原点高度为轨顶')
    anchor(root, 'StationTrackOut', (0, 5.95, RAIL_TOP), '轨道出口，原点高度为轨顶')
    anchor(root, 'PlatformBoarding', (-2.76, -3.2, 1.342), '站台登车与回站落点')


def coaster_train(root):
    for i, (y, key) in enumerate(((-2.35, 'rose'), (0, 'cyan'), (2.35, 'peach'))):
        car = anchor(root, ('Car_Lead', 'Car_Middle', 'Car_Tail')[i], (0, y, 0), '车厢独立转轴')
        box(car, 'Rounded car body', (0, 0, .543), (1.95, 2.19, .50), .229, key)
        box(car, 'Cream running board', (0, 0, .427), (1.83, 2.02, .17), .08, 'cream', segments=1)
        for side in (-1, 1):
            for wy in (-.68, .68):
                wheel = lathe(car, 'Liquorice rail wheel', (side * .65, wy, .22),
                              [(-.084, .163), (-.062, .218), (.051, .22), (.092, .17),
                               (.111, .088)], 'night', sides=10)
                wheel.rotation_euler.y = side * pi / 2
                wheel.data.materials.append(pigment('gold'))
                for face in list(wheel.data.polygons)[30:40] + [wheel.data.polygons[-1]]:
                    face.material_index = 1
            box(car, 'Car side shell', (side * .845, .09, .88), (.244, 1.68, .47), .112, key)
            box(car, 'Vanilla side rim', (side * .859, .095, 1.085), (.22, 1.67, .125), .06, 'icing', segments=1)
            charm = star(car, 'Side star badge', (0, 0, 0), .21, 'honey_lamp')
            charm.rotation_euler.z = side * pi / 2
            charm.location = (side * .974, -.13, .80)
        box(car, 'Seat cushion', (0, .20, .72), (1.42, .88, .23), .109, 'cream')
        box(car, 'Seat back', (0, .69, 1.04), (1.47, .40, .75), .187, key)
        box(car, 'Seat back inner cushion', (0, .481, 1.05), (1.20, .15, .51), .068, 'icing', segments=1)
        tube(car, 'Car safety bar', [(-.75, -.53, .96), (-.53, -.61, 1.13), (0, -.63, 1.17),
             (.53, -.61, 1.13), (.75, -.53, .96)], .064, 'biscuit', sides=7)
        anchor(car, ('Seat_Lead', 'Seat_Middle', 'Seat_Tail')[i], (0, .06, .835), '乘客坐垫位置，面朝车头')
        if i == 0:
            ball(car, 'Cat engine head', (0, -1.075, 1.17), (.78, .43, .60), 'blush', sides=18, stacks=8)
            ball(car, 'Vanilla face panel', (0, -1.365, 1.14), (.620, .17, .411), 'cream', sides=16, stacks=7)
            for side in (-1, 1):
                ear(car, 'Engine cat ear', (side * .51, -1.08, 1.69), .48, .61,
                    'rose', 'icing', tilt=side * .29)
            smile(car, (0, -1.526, 1.15), .70, nose='berry')
            star(car, 'Headlight forehead star', (0, -1.489, 1.44), .143, 'amber_lamp')
        else:
            box(car, 'Curved nose bumper', (0, -.95, .847), (1.41, .26, .37), .118, key, segments=1)
            star(car, 'Front carriage medallion', (0, -1.096, .855), .18, 'honey_lamp')
    for y in (-1.175, 1.175):
        box(root, 'Articulated caramel coupler', (0, y, .462), (.25, .39, .159), .07, 'wood', segments=1)
    anchor(root, 'TrainRailContact', (0, 0, 0), '车轮接触轨顶，对齐站台或星门轨道锚点')
    anchor(root, 'TrainForward', (0, -3.93, 0), '车头方向')


def coaster_star_gate(root):
    straight_track(root, 6.7, 8)
    for y in (-2.50, -.72, .72, 2.50):
        box(root, 'Track span footing', (0, y, .278), (1.77, .54, .55), .17, 'lavender')
    radii = (4.65, 2.48, 4.65, 2.55, 4.65, 3.36, 4.65, 2.55, 4.65, 2.48)
    outline = soft_corners([(r * cos(pi / 2 + i * pi / 5), r * sin(pi / 2 + i * pi / 5))
                            for i, r in enumerate(radii)], radius=.14, steps=3)
    for side in (-1, 1):
        box(root, 'Star bridge foot', (side * 2.70, 0, .19), (1.43, 1.21, .38), .18, 'caramel')
        box(root, 'Star bridge icing plinth', (side * 2.70, 0, .39), (1.22, 1.04, .24), .113, 'cream')
    tube(root, 'Giant five point amber star', [(x, 0, 3.78 + z) for x, z in outline], (.265, .358),
         'gold', sides=10, closed=True)
    for y in (-.32, .32):
        tube(root, 'Continuous amber star light', [(x, y, 3.78 + z) for x, z in outline], .132,
             'amber_lamp', sides=8, closed=True)
    for x, z, radius in ((0, 8.04, .30), (-4.21, 5.12, .24), (4.21, 5.12, .24),
                         (-2.70, .57, .19), (2.70, .57, .19)):
        star(root, 'Star tip bevel jewel', (x, -.433, z), radius, 'honey_lamp', sculpted=True)
    anchor(root, 'StarGateTrackIn', (0, -3.35, RAIL_TOP), '星门轨道入口，轨顶离地 0.88 米')
    anchor(root, 'StarGateTrackOut', (0, 3.35, RAIL_TOP), '星门轨道出口')
    anchor(root, 'StarGateCenter', (0, 0, RAIL_TOP), '穿越中心')


def floor_piano(root):
    box(root, 'Lavender piano plinth', (0, -.02, .151), (10.15, 3.80, .302), .145, 'lavender', segments=3)
    box(root, 'Blushing piano trim', (0, .025, .30), (9.97, 3.73, .155), .074, 'peach')
    box(root, 'Seam between keys', (0, -.30, .382), (9.67, 3.00, .172), .080, 'indigo')
    whites = ('E3', 'F3', 'G3', 'A3', 'B3', 'C4', 'D4', 'E4', 'F4')
    blacks = {1: 'Fs3', 2: 'Gs3', 3: 'As3', 5: 'Cs4', 6: 'Ds4'}
    for i, note in enumerate(whites):
        x = (i - 4) * 1.04
        key = anchor(root, 'Key_' + note, (x, 1.12, .461), '白键转轴，向下按压')
        box(key, 'Moon white key', (0, -1.37, .058), (.994, 2.77, .25), .118, 'key_light', segments=3)
        box(key, 'Soft ivory key front', (0, -2.60, .021), (.86, .258, .173), .08, 'cream')
        if i in (0, 4, 8):
            star(key, 'Subtle key marker', (0, -2.47, .188), .115, 'butter', front=False)
        if i in blacks:
            key = anchor(root, 'Key_' + blacks[i], (x + .52, 1.19, .59), '蓝紫黑键转轴，向下按压')
            box(key, 'Night violet key', (0, -.49, .092), (.639, 1.34, .236), .114, 'night', segments=3)
            box(key, 'Indigo key cap', (0, -.51, .204), (.558, 1.22, .084), .040, 'violet')
    box(root, 'Golden clef mounting beam', (0, 1.55, .49), (9.72, .57, .44), .19, 'cream', segments=3)
    for x in (-3.78, -2.35, 2.35, 3.78):
        star(root, 'Note rail inset star', (x, 1.255, .52), .155, 'honey_lamp')
    box(root, 'Clef foot', (0, 1.52, .74), (2.03, .78, .289), .138, 'rose')
    # The two strokes meet behind the stem to preserve the silhouette of a treble clef.
    clef = [(-.48, .95), (-.43, .76), (-.09, .74), (.19, .91), (.26, 1.30),
            (.12, 2.12), (-.04, 2.88), (.01, 3.51), (.22, 3.98), (.44, 4.04),
            (.55, 3.70), (.39, 3.33), (.02, 2.96), (-.53, 2.47), (-.73, 2.01),
            (-.67, 1.67), (-.37, 1.45), (.03, 1.38), (.43, 1.52), (.61, 1.84),
            (.51, 2.16), (.23, 2.28), (-.04, 2.18), (-.16, 1.99), (-.08, 1.81)]
    for y, r, key, name in ((1.51, .143, 'gold', 'Gold treble clef'), (1.401, .102, 'amber_lamp', 'Lit treble clef face')):
        tube(root, name, spline([(x, y, z) for x, z in clef], 4), r, key, sides=9)
    ball(root, 'Clef rounded lower tip', (-.48, 1.49, .965), (.23, .18, .21), 'amber_lamp', sides=13, stacks=7)
    for x, z, r in ((-.97, 2.91, .224), (.98, 2.92, .187), (1.18, 3.20, .112)):
        star(root, 'Clef starlight finial', (x, 1.47, z), r, 'honey_lamp')


def bumper_car(root):
    box(root, 'Cloud bumper dark undertray', (0, 0, .37), (2.04, 2.43, .32), .155, 'night')
    for x in (-.98, .98):
        for y in (-.71, .71):
            wheel = lathe(root, 'Round liquorice tyre', (x, y, .294),
                          [(-.162, .22), (-.119, .286), (.119, .29), (.16, .23)], 'indigo', sides=14)
            wheel.rotation_euler.y = pi / 2
            out = 1 if x > 0 else -1
            hub = lathe(root, 'Cream wheel cap', (x + out * .141, y, .294),
                        [(-.04, .131), (-.019, .174), (.019, .174), (.04, .131)], 'cream', sides=12)
            hub.rotation_euler.y = pi / 2
    torus(root, 'Flexible cloud bumper belt', (0, 0, .445), 1.03, .138, 'cyan',
          stretch=(1.02, 1.17), sides=26, section=7)
    box(root, 'Pink cloud seat tub', (0, 0, .676), (1.95, 2.36, .65), .308, 'rose', segments=3)
    for side in (-1, 1):
        for y, z, r in ((-.76, .65, .43), (-.17, .72, .49), (.45, .70, .43), (.89, .64, .34)):
            ball(root, 'Cloud skirt puff', (side * .92, y, z), (r * .83, r * 1.04, r * .73),
                 'ice' if y in (-.76, .45) else 'blush', sides=12, stacks=6)
    box(root, 'Bumper car seat', (0, .29, .875), (1.10, .97, .215), .102, 'cream')
    box(root, 'Cloud padded headrest', (0, .74, 1.16), (1.22, .39, .81), .19, 'icing', segments=3)
    box(root, 'Car dash', (0, -.60, 1.00), (1.43, .51, .42), .195, 'peach', segments=3)
    tube(root, 'Steering column', [(0, -.46, .96), (0, -.30, 1.31)], .073, 'caramel', sides=7)
    steering = torus(root, 'Marshmallow steering wheel', (0, 0, 0), .239, .042, 'violet', sides=18, section=6)
    steering.location, steering.rotation_euler.x = (0, -.30, 1.33), .59
    box(root, 'Soft front shock mount', (0, -1.154, .627), (.776, .362, .577), .166, 'rose')
    torus(root, 'Illuminated star impact ring', (0, -1.377, .666), .373, .075, 'pink_lamp',
          sides=22, section=7, front=True, stretch=(1.18, .98))
    star(root, 'Impact ring star', (0, -1.391, .661), .365, 'amber_lamp', sculpted=True)
    for x in (-.61, .61):
        ball(root, 'Soft headlight', (x, -1.10, .889), (.152, .075, .126), 'honey_lamp', sides=10, stacks=5)
    anchor(root, 'BumperDriverSeat', (0, .23, .987), '座位中心，面朝发光星星')


def bumper_fence(root):
    count, radius = 12, 5.55
    colors = ('peach', 'ice', 'lilac')
    gap = .67
    post_angles = [-pi / 2 - gap / 2] + [-pi / 2 + gap / 2 + i * (tau - gap) / (count - 1) for i in range(count - 1)]
    for i, a in enumerate(post_angles):
        x, y = radius * cos(a), radius * sin(a)
        cylinder(root, 'Fence biscuit post foot', (x, y, .124), .35, .248, 'biscuit', sides=12)
        box(root, 'Candy fence post', (x, y, .554), (.37, .37, .91), .133, 'cream', yaw=a)
        lens = star(root, 'Post neon star', (0, 0, 0), .247, ('amber_lamp', 'pink_lamp', 'blue_lamp')[i % 3])
        lens.location, lens.rotation_euler.z = (x, y, 1.178), a + pi / 2
        if i == 0:
            continue
        end = post_angles[i + 1] if i + 1 < count else post_angles[0] + tau
        angle = [a + j * (end - a) / 7 for j in range(8)]
        for z, section, key in ((.295, (.124, .116), 'butter'), (.647, (.173, .145), colors[i % 3]),
                                (.697, (.061, .084), ('pink_lamp', 'blue_lamp', 'honey_lamp')[i % 3])):
            tube(root, 'Curved arena rail', [(radius * cos(t), radius * sin(t), z) for t in angle],
                 section, key, sides=7, guide=(0, 0, 1))
    anchor(root, 'ArenaCenter', (0, 0, 0), '围栏圆心，场地内半径约 5.3 米')
    anchor(root, 'ArenaEntry', (0, -5.55, 0), '围栏入口中央')
