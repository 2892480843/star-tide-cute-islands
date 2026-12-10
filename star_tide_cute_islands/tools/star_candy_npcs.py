"""Rounded, costumed island NPC models with named pose pivots."""

from math import cos, pi, sin, tau

from star_candy_geometry import (
    anchor, ball, box, crescent, cutout, cylinder, ear, lathe, mesh, pigment,
    smile, spline, star, torus, tube,
)


def apron(root, cloth, strap, badge='honey_lamp', *, width=1):
    outline = [(-.32, -.44), (.32, -.44), (.46, -.30), (.392, -.06),
               (.285, .117), (.254, .365), (-.254, .365), (-.288, .117), (-.392, -.06), (-.46, -.30)]
    panel = cutout(root, 'Soft little apron', (0, -.36, .79), [(x * width, z) for x, z in outline], .149,
                   cloth, roundness=.36, steps=1)
    for v in panel.data.vertices:
        v.co.y += .29 * v.co.x * v.co.x + .07 * (v.co.z / .44) ** 2
    for side in (-1, 1):
        tube(root, 'Apron shoulder tie', spline([(side * .204, -.341, 1.127), (side * .229, -.241, 1.252),
             (side * .238, -.039, 1.362), (side * .247, .171, 1.296)], 2), .029, strap, sides=6)
    box(root, 'Stitched apron pocket', (0, -.434, .644), (.337, .067, .225), .026, strap, segments=1)
    star(root, 'Apron pocket star pin', (0, -.481, .672), .086, badge)


def body(root, coat, feet, *, build='standing'):
    seal = build == 'seal'
    ball(root, 'Round clay torso', (0, .051, .754 if not seal else .703),
         (.565 if not seal else .683, .428 if not seal else .518, .614 if not seal else .648), coat, sides=16, stacks=9)
    for side in (-1, 1):
        arm = anchor(root, f'{root.name}_Arm_{"L" if side < 0 else "R"}', (side * .405, -.009, 1.015), '手臂转轴')
        ball(arm, 'Rounded animal arm', (side * .146, -.042, -.124),
             (.199, .193, .341 if not seal else .382), coat, sides=12, stacks=6, tilt=-side * (.51 if not seal else .86))
        ball(arm, 'Pastel paw', (side * .245, -.123, -.320), (.150, .165, .119), feet, sides=10, stacks=5)
        ball(root, 'Stubby animal foot', (side * .292, -.085, .159), (.241, .302, .159), feet,
             sides=12, stacks=6, yaw=side * .13)
    return anchor(root, root.name + '_Head', (0, -.088, 1.694), '头部转轴')


def chef_cat(root):
    head = body(root, 'cream', 'milk')
    ball(head, 'Big cream cat head', (0, 0, 0), (.719, .550, .60), 'cream', sides=22, stacks=12)
    for side in (-1, 1):
        ear(head, 'Chef cat ear', (side * .546, -.039, .395), .423, .573, 'cream', 'blush', tilt=side * .316)
    ball(head, 'Cream cat cheeks', (0, -.400, -.138), (.507, .178, .259), 'milk', sides=17, stacks=8)
    smile(head, (0, -.560, -.112), .716, nose='berry', whiskers=True)
    tube(root, 'Cat soft tail', spline([(.19, .312, .428), (.40, .50, .49), (.69, .54, .59),
         (.85, .51, .805), (.82, .45, 1.02)], 4), lambda i: (.129 - i * .0045, .111 - i * .0038), 'cream', sides=9)
    ball(root, 'Cat tail end', (.82, .45, 1.02), (.072, .072, .118), 'cream', sides=9, stacks=5, tilt=-.24)
    cylinder(head, 'Chef hat soft band', (0, .04, .557), .355, .217, 'milk', sides=18)
    for x, y, z, scale in ((-.197, -.1, .719, .253), (.208, -.087, .743, .25),
                           (.008, .180, .736, .265), (-.036, -.057, .851, .275)):
        ball(head, 'Cream souffle chef toque puff', (x, y, z), (scale, scale * .96, scale * .87), 'milk', sides=13, stacks=7)
    box(head, 'Strawberry hat ribbon', (0, -.306, .548), (.406, .052, .079), .024, 'rose', segments=1)
    star(head, 'Chef toque gold star', (0, -.347, .645), .135, 'honey_lamp')
    apron(root, 'peach', 'berry')


def farm_rabbit(root):
    head = body(root, 'blush', 'icing')
    ball(head, 'Lop rabbit head', (0, .012, 0), (.695, .533, .588), 'blush', sides=20, stacks=11)
    for side in (-1, 1):
        ball(head, 'Floppy lop rabbit ear', (side * .623, -.003, -.025), (.207, .215, .604),
             'rose', sides=14, stacks=8, tilt=-side * .264, pitch=.15)
        ball(head, 'Floppy ear soft insert', (side * .69, -.189, -.087), (.109, .045, .361),
             'icing', sides=12, stacks=5, tilt=-side * .243, pitch=.13)
    ball(head, 'Rabbit bright muzzle', (0, -.419, -.145), (.441, .149, .253), 'icing', sides=15, stacks=8)
    smile(head, (0, -.560, -.111), .68, nose='berry', cheeks='rose')
    hat = anchor(head, 'RabbitStrawHat', (.072, .055, .468), '农场云兔草帽')
    hat.rotation_euler.y = -.19
    lathe(hat, 'Woven straw brim', (0, 0, 0), [(-.057, .52), (-.019, .753), (.067, .774),
          (.104, .668), (.109, .478)], 'biscuit', sides=18, flutes=(6, .023))
    lathe(hat, 'Crown of straw hat', (0, 0, 0), [(.057, .457), (.167, .45), (.319, .372), (.362, .269)], 'butter', sides=19)
    torus(hat, 'Lavender straw hat tie', (0, 0, .111), .445, .042, 'lavender', sides=18, section=5)
    star(hat, 'Straw hat side star', (-.293, -.343, .167), .166, 'honey_lamp')
    basket = anchor(root, 'RabbitHarvestBasket', (.185, .449, .611), '云兔背篓')
    basket.rotation_euler.x = .18
    lathe(basket, 'Open caramel wicker basket', (0, 0, 0), [(-.116, .238), (-.068, .301), (.366, .407),
          (.45, .403), (.442, .351), (.328, .326), (.007, .228)], 'caramel', sides=16, stretch=(1.12, .74))
    for z, r in ((.02, .307), (.16, .344), (.29, .376), (.43, .413)):
        torus(basket, 'Basket strip of wicker', (0, 0, z), r, .024, 'biscuit', sides=11, section=4, stretch=(1.13, .77))
    for x in (-.167, .19):
        ball(basket, 'Basket harvest sweet berry', (x, 0, .428), (.161, .137, .187),
             'rose' if x < 0 else 'peach', sides=10, stacks=6)
        star(basket, 'Berry tip', (x, -.021, .592), .077, 'honey_lamp', front=False)
    apron(root, 'cream', 'lavender')


def sailor_seal(root):
    head = body(root, 'pale_blue', 'ice', build='seal')
    head.location.z = 1.588
    ball(head, 'Round pale blue seal head', (0, .011, 0), (.721, .565, .601), 'pale_blue', sides=22, stacks=11)
    ball(head, 'Cream seal muzzle', (0, -.451, -.165), (.471, .146, .249), 'cream', sides=18, stacks=8)
    smile(head, (0, -.592, -.119), .723, nose='night', eye='indigo', cheeks='rose')
    for side in (-1, 1):
        for j in range(3):
            ball(head, 'Seal whisker freckle', (side * (.141 + j * .063), -.581, -.197 - .029 * (j % 2)),
                 (.017, .013, .015), 'lavender', sides=7, stacks=3)
        ball(root, 'Wide rear swimming tail flipper', (side * .226, .54, .20), (.294, .341, .116),
             'ice', sides=12, stacks=6, yaw=-side * .57)
    cap = anchor(head, 'SailorCap', (.049, -.017, .526), '海豹船长水手帽')
    cap.rotation_euler.y = .205
    lathe(cap, 'Indigo sailors cap trim', (0, 0, 0), [(-.069, .42), (-.019, .47), (.086, .485),
          (.106, .451)], 'night', sides=22, stretch=(1.15, .86))
    lathe(cap, 'White round sailors cap', (0, 0, 0), [(.024, .437), (.127, .532), (.208, .515),
          (.295, .405), (.319, .29)], 'milk', sides=23, stretch=(1.06, .89))
    star(cap, 'Gold captain cap emblem', (0, -.449, .16), .177, 'gold', sculpted=True)
    apron(root, 'night', 'cyan', width=1.09)
    cutout(root, 'Sailor peach neckerchief', (0, -.376, 1.18),
           [(-.39, .061), (.39, .061), (.151, -.131), (.045, -.082), (-.075, -.174), (-.212, -.050)],
           .103, 'peach', roundness=.36)


def park_fox(root):
    head = body(root, 'orange', 'cream')
    ball(head, 'Fox wide peach-orange head', (0, 0, 0), (.713, .528, .568), 'orange', sides=22, stacks=11)
    for side in (-1, 1):
        ear(head, 'Tall soft fox ear', (side * .533, -.031, .415), .463, .676, 'orange', 'cream', tilt=.332 * side)
        ball(head, 'Cream fox cheek patch', (side * .238, -.363, -.203), (.358, .222, .283),
             'cream', sides=14, stacks=8, yaw=.213 * side)
    smile(head, (0, -.557, -.127), .711, nose='ink', whiskers=False)
    tail = tube(root, 'Large fox brush', spline([(.23, .347, .40), (.51, .505, .422), (.839, .481, .486),
                (1.110, .376, .661), (1.222, .225, .977), (1.187, .128, 1.155)], 3),
                lambda i: (.072 + .218 * sin(pi * i / 15) ** .98, .071 + .198 * sin(pi * i / 15)), 'orange', sides=13)
    tail.data.materials.append(pigment('cream'))
    for face in tail.data.polygons:
        if 10 * 13 <= face.index < 15 * 13 or face.index == len(tail.data.polygons) - 1:
            face.material_index = 1
    hat = anchor(head, 'FoxStarTopHat', (.085, .022, .539), '狐狸园长的星星礼帽')
    hat.rotation_euler.y = .21
    cylinder(hat, 'Purple top hat brim', (0, 0, 0), .505, .128, 'night', sides=23, stretch=(1.10, .82))
    lathe(hat, 'Royal purple top hat crown', (0, 0, 0), [(.034, .354), (.09, .366), (.39, .398),
          (.482, .387), (.515, .328)], 'violet', sides=21, stretch=(1, .86))
    torus(hat, 'Peach theatrical hat ribbon', (0, 0, .107), .373, .041, 'peach', sides=21, section=6, stretch=(1, .87))
    star(hat, 'Director star hat ornament', (0, -.337, .263), .218, 'amber_lamp')
    apron(root, 'lilac', 'violet')


def owl_priest(root):
    head = body(root, 'lavender', 'biscuit')
    ball(head, 'Round lilac owl head', (0, .007, 0), (.727, .533, .600), 'lavender', sides=20, stacks=11)
    for side in (-1, 1):
        tuft = cutout(head, 'Owl downy ear tuft', (side * .48, -.006, .435),
                      [(-.224, -.18), (.261, -.16), (.196, .318), (-.088, .211)], .196, 'violet', roundness=.42, steps=1)
        tuft.rotation_euler.y = .32 * side
        ball(head, 'Cream owl eye disc', (side * .254, -.367, -.014), (.369, .212, .359),
             'cream', sides=14, stacks=8, yaw=side * .24)
    smile(head, (0, -.592, -.088), .707, eye='night', cheeks='peach')
    cutout(head, 'Rounded gold owl beak', (0, -.588, -.11),
           [(-.105, .04), (0, .113), (.105, .04), (.057, -.06), (0, -.118), (-.053, -.058)], .132, 'gold', roundness=.41)
    crescent(head, 'Little moon brow mark', (0, -.485, .353), .149, 'honey_lamp', turn=-.52)
    apron(root, 'cream', 'lavender', width=.93)
    sides, rows = 22, 5
    rings = []
    for j in range(rows):
        t = j / (rows - 1)
        rings.append([((.703 - .314 * t) * cos(a), (.532 - .219 * t) * sin(a) + .068,
                       .38 + .987 * t + .063 * (1 - t) * cos(6 * a))
                      for a in (-.56 + (pi + 1.12) * k / sides for k in range(sides + 1))])
    faces = [(i * (sides+1) + j, i * (sides+1) + j+1, (i+1) * (sides+1) + j+1, (i+1) * (sides+1) + j)
             for i in range(rows - 1) for j in range(sides)]
    cloak = mesh(root, 'Indigo starry cloak', [p for ring in rings for p in ring], faces, pigment('night'), smooth=True)
    cloak.modifiers.new('Clay cloth thickness', 'SOLIDIFY').thickness = .038
    for j in (0, -1):
        tube(root, 'Cloak gold embroidery', rings[j], .034, 'gold', sides=5, guide=(0, 0, 1))
    for side in (-1, 1):
        edge = [ring[0 if side > 0 else -1] for ring in rings]
        tube(root, 'Gold trimmed cape opening', edge, .026, 'gold', sides=6)
        star(root, 'Star cloak fastener', (side * .281, -.244, 1.269), .118, 'honey_lamp', turn=.24 * side)
    for x, y, z, r in ((-.49, .27, .70, .163), (.48, .345, .78, .155), (.32, .433, .905, .108),
                       (-.29, .38, 1.04, .14), (0, .49, .683, .206), (.176, .37, 1.124, .109)):
        badge = star(root, 'Gold constellation on cloak', (0, 0, 0), r, 'honey_lamp', turn=2*x)
        badge.location, badge.rotation_euler.z = (x, y, z), pi - 1.10 * x
