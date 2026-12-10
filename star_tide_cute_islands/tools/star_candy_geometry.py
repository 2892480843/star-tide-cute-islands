"""Shared clay palette and low-poly construction for the star candy models."""

from math import cos, pi, sin, tau

import bpy
from build_star_kite import soft_corners
from build_star_whale import cubic, loft
from starlight_asset_geometry import clay, linear, mesh, node, relief, round_box, sweep


# The cyan shades stay on the blue side of cyan, including shadows and glass.
PALETTE = {
    'cream': 'FFF0DB', 'milk': 'FFF6EE', 'icing': 'FFE1EB',
    'peach': 'F6A091', 'rose': 'E97FA8', 'berry': 'CE567C', 'blush': 'FFBECE',
    'orange': 'EAA05E', 'biscuit': 'E8AD78', 'caramel': 'BE805D', 'wood': 'A26559',
    'soil': '704452', 'soil_light': '9A645E', 'gold': 'F3B55F', 'butter': 'FFD490',
    'ice': 'A1DDF0', 'cyan': '77C4E6', 'sky': '6499D2', 'pale_blue': 'D6E9FF',
    'lilac': 'C4ACEE', 'lavender': '9F8BCD', 'violet': '7663AC', 'night': '504679',
    'indigo': '3D3B63', 'ink': '49314F', 'plum': '78548B',
}
LIGHTS = {
    'amber_lamp': ('FFC16D', 2.15), 'honey_lamp': ('FFE1A2', 1.18),
    'pink_lamp': ('FFA0BE', 1.62), 'blue_lamp': ('8DE2FF', 1.38),
    'key_light': ('FFF0DB', .22),
}
GLASS = {
    'window': ('BFE0FF', .22, .04), 'water': ('9ADCF5', .57, .20),
    'crystal_pink': ('FF9BC1', .63, .36), 'crystal_blue': ('9CDBF7', .61, .32),
}


def pigment(key):
    name = 'Star Candy / ' + key.replace('_', ' ').title()
    stored = bpy.data.materials.get(name)
    if stored is not None:
        return stored
    if key in LIGHTS:
        color, glow = LIGHTS[key]
        return clay(name, color, glow=glow, roughness=.53)
    if key in GLASS:
        color, alpha, glow = GLASS[key]
        return clay(name, color, alpha=alpha, glow=glow, roughness=.28)
    color = PALETTE[key]
    mat = clay(name, color, roughness=.72, gradient=True)
    mat['clay_pigment'] = color
    return mat


def glaze(obj):
    """Bake the hand-painted color wash into vertex colors for the GLB."""
    data = obj.data
    colors = {i: linear(mat['clay_pigment']) for i, mat in enumerate(data.materials) if 'clay_pigment' in mat}
    if not colors:
        return
    if len(colors) != len(data.materials):
        raise ValueError(f'Mixed painted and glass materials on {obj.name}')
    coords = [vertex.co for vertex in data.vertices]
    low = [min(v[i] for v in coords) for i in range(3)]
    span = [max(max(v[i] for v in coords) - low[i], .0001) for i in range(3)]
    layer = data.color_attributes.new(name='CloudColors', type='FLOAT_COLOR', domain='CORNER')
    data.color_attributes.active_color = layer
    for polygon in data.polygons:
        red, green, blue = colors[polygon.material_index]
        for loop_index in polygon.loop_indices:
            u, v, w = ((coords[data.loops[loop_index].vertex_index][i] - low[i]) / span[i] for i in range(3))
            wash = .85 + .17 * w + .022 * sin(8 * u + 3 * w) * cos(5 * v + 4 * w)
            layer.data[loop_index].color = (
                min(1, red * (wash + .015 * w)), min(1, green * wash),
                min(1, blue * (wash + .031 * (1 - w))), 1,
            )


def anchor(parent, name, center, purpose):
    obj = node(name, parent, center)
    obj.empty_display_size = .16
    obj['purpose'] = purpose
    return obj


def box(parent, name, center, size, radius, key, *, segments=2, yaw=0, tilt=0):
    obj = round_box(parent, name, center, size, radius, pigment(key), segments=segments)
    obj.rotation_euler = (0, tilt, yaw)
    return obj


def ball(parent, name, center, size, key, *, sides=16, stacks=8, tilt=0, pitch=0, yaw=0, lobes=0):
    rx, ry, rz = size

    def point(theta, phi):
        section = sin(theta)
        bump = 1 + .085 * section * cos(lobes * phi) if lobes else 1
        return (rx * section * cos(phi) * bump, ry * section * sin(phi) * bump, -rz * cos(theta))

    obj = loft(parent, name, pigment(key), [pi * j / stacks for j in range(stacks + 1)],
               point, sides=sides, reverse=True)
    obj.location = center
    obj.rotation_euler = (pitch, tilt, yaw)
    return obj


def shell(parent, name, rings, key, *, capped=True, closed=False):
    """Connect radial sections in profile order. Sections may turn inward to form bowls."""
    sides = len(rings[0])
    faces = []
    for i in range(len(rings) if closed else len(rings) - 1):
        a, b = i * sides, ((i + 1) % len(rings)) * sides
        for j in range(sides):
            k = (j + 1) % sides
            faces.append((a + j, a + k, b + k, b + j))
    if capped and not closed:
        faces.extend((tuple(reversed(range(sides))), tuple(range((len(rings) - 1) * sides, len(rings) * sides))))
    return mesh(parent, name, [point for ring in rings for point in ring], faces, pigment(key), smooth=True)


def lathe(parent, name, center, profile, key, *, sides=24, stretch=(1, 1), flutes=(0, 0), capped=True):
    freq, amount = flutes
    rings = []
    for z, radius in profile:
        ring = []
        for i in range(sides):
            a = tau * i / sides
            r = radius * (1 + amount * cos(a * freq))
            ring.append((stretch[0] * r * cos(a), stretch[1] * r * sin(a), z))
        rings.append(ring)
    obj = shell(parent, name, rings, key, capped=capped)
    obj.location = center
    return obj


def cylinder(parent, name, center, radius, height, key, *, sides=16, bevel=None, stretch=(1, 1)):
    bevel = bevel or min(radius * .20, height * .21)
    h = height / 2
    return lathe(parent, name, center, [(-h, radius - bevel), (-h + bevel * .28, radius - bevel * .30),
                 (-h + bevel, radius), (h - bevel, radius), (h - bevel * .28, radius - bevel * .30),
                 (h, radius - bevel)], key, sides=sides, stretch=stretch)


def torus(parent, name, center, radius, wire, key, *, sides=32, section=8, stretch=(1, 1), front=False):
    a, b = stretch
    points = [(center[0] + a * radius * cos(tau * j / sides),
               center[1] if front else center[1] + b * radius * sin(tau * j / sides),
               center[2] + b * radius * sin(tau * j / sides) if front else center[2]) for j in range(sides)]
    return sweep(parent, name, points, (wire, wire), pigment(key), sides=section,
                 guide=(0, 1, 0) if front else (0, 0, 1), closed=True)


def tube(parent, name, points, radius, key, *, sides=8, guide=(0, 1, 0), closed=False):
    section = (radius, radius) if isinstance(radius, (float, int)) else radius
    return sweep(parent, name, points, section, pigment(key), sides=sides, guide=guide, closed=closed)


def spline(points, steps=3):
    path = []
    for i, (a, b) in enumerate(zip(points, points[1:])):
        prev, nxt = points[max(i - 1, 0)], points[min(i + 2, len(points) - 1)]
        for j in range(steps):
            path.append(tuple(cubic(p, x, y, n, j / steps) for p, x, y, n in zip(prev, a, b, nxt)))
    path.append(points[-1])
    return path


def cutout(parent, name, center, outline, thick, key, *, bevel=None, front=True, roundness=.25, steps=2):
    outline = soft_corners(outline, radius=roundness, steps=steps) if roundness else outline
    return relief(parent, name, center, outline, thick, bevel or thick * .25, pigment(key),
                  plane='front' if front else 'floor', bevel_steps=1)


def star_outline(radius, inner=.57, turn=0, *, trim=.23, steps=2):
    corners = []
    for i in range(10):
        angle = pi / 2 + turn + i * pi / 5
        r = radius * (inner if i % 2 else 1)
        corners.append((r * cos(angle), r * sin(angle)))
    return soft_corners(corners, radius=trim, steps=steps)


def star(parent, name, center, radius, key, *, turn=0, front=True, sculpted=False):
    outline = star_outline(radius, turn=turn, steps=2 if sculpted else 1)
    if sculpted:
        return cutout(parent, name, center, outline, radius * .31, key, roundness=0, front=front)
    return pillow(parent, name, center, outline, radius * .24, key, front=front)


def pillow(parent, name, center, outline, puff, key, *, front=True):
    x, y, z = center
    verts = [(x + u, y, z + v) if front else (x + u, y + v, z) for u, v in outline]
    verts += [(x, y - puff, z), (x, y + puff, z)] if front else [(x, y, z + puff), (x, y, z - puff)]
    sides = len(outline)
    faces = [(sides, i, (i + 1) % sides) for i in range(sides)]
    faces += [(sides + 1, (i + 1) % sides, i) for i in range(sides)]
    return mesh(parent, name, verts, faces, pigment(key), smooth=True)


def ear(parent, name, center, width, height, outer, inner, *, tilt=0):
    outline = [(-.50 * width, -.40 * height), (.55 * width, -.36 * height),
               (.19 * width, .63 * height), (-.09 * width, .55 * height)]
    attach = node(name, parent, center)
    attach.rotation_euler.y = tilt
    cutout(attach, name + ' clay', (0, 0, 0), outline, width * .58, outer, roundness=.37)
    cutout(attach, name + ' inset', (0, -.29 * width, .025 * height),
           [(x * .56, z * .65) for x, z in outline], width * .115, inner, roundness=.38)
    return attach


def smile(parent, center, size, *, eye='ink', cheeks='blush', nose=None, whiskers=False):
    """Place a little expression on a nearly frontal, rounded face."""
    x, y, z = center
    for sign in (-1, 1):
        u = x + sign * .33 * size
        tube(parent, 'Smiling eye', spline([(u + a * size, y + abs(a) * size * .11, z + b * size)
             for a, b in ((-.117, .095), (-.06, .17), (0, .19), (.062, .17), (.117, .095))], 2),
             .030 * size, eye, sides=6)
        ball(parent, 'Pressed blush', (x + sign * .46 * size, y + .067 * size, z - .07 * size),
             (.118 * size, .026 * size, .059 * size), cheeks, sides=10, stacks=4, yaw=sign * .26)
        if whiskers:
            for k in (-1, 1):
                tube(parent, 'Painted whisker', [(x + sign * a * size, y + b * size, z + k * (a - .44) * size)
                     for a, b in ((.54, .085), (.66, .14), (.75, .22))], .014 * size, eye, sides=5)
    if nose:
        ball(parent, 'Button nose', (x, y - .043 * size, z - .018 * size),
             (.065 * size, .033 * size, .043 * size), nose, sides=10, stacks=5)
        coords = ((-.145, -.11), (-.095, -.17), (-.043, -.17), (0, -.11), (.043, -.17), (.095, -.17), (.145, -.11))
    else:
        coords = ((-.13, -.09), (-.082, -.155), (0, -.176), (.082, -.155), (.13, -.09))
    tube(parent, 'Little smile', spline([(x + a * size, y - .017 * size, z + b * size) for a, b in coords], 2),
         .022 * size, eye, sides=6)


def cloud(parent, name, center, scale, key='cream', *, deep=1):
    x, y, z = center
    for dx, dy, dz, sx, sy, sz in (
        (0, .05, .14, .55, .36, .36), (-.53, 0, 0, .38, .32, .25),
        (.51, .02, .015, .38, .30, .25), (-.25, -.12, -.04, .42, .34, .23),
        (.21, -.16, -.052, .42, .35, .22),
    ):
        ball(parent, name, (x + dx * scale, y + dy * scale * deep, z + dz * scale),
             (sx * scale, sy * scale * deep, sz * scale), key, sides=12, stacks=6)


def crescent(parent, name, center, size, key, *, turn=0):
    outline = []
    for i in range(21):
        a = 1.13 + (tau - 2.26) * i / 20
        outline.append((size * cos(a), size * sin(a)))
    for i in range(1, 16):
        t = i / 16
        outline.append((size * (.427 - .83 * sin(pi * t) ** 1.1), size * (-.904 + 1.808 * t)))
    c, s = cos(turn), sin(turn)
    return cutout(parent, name, center, [(c*x - s*y, s*x + c*y) for x, y in outline],
                  size * .29, key, roundness=0)


def lantern(parent, name, center, size, light):
    x, y, z = center
    lathe(parent, name + ' glass', (x, y, z), [(size * a, size * b) for a, b in
          ((-.37, .23), (-.23, .44), (.04, .50), (.30, .34), (.38, .24))], light, sides=10)
    for sign in (-1, 1):
        lathe(parent, name + ' brass cap', (x, y, z + sign * size * .375),
              [(-.068 * size, .232 * size), (0, .281 * size), (.068 * size, .228 * size)], 'gold', sides=10)
