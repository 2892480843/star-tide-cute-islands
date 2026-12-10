"""Mesh construction for the eight placeable Star Tide terrain pieces."""

from functools import lru_cache
from math import cos, copysign, hypot, pi, sin, tau

import bmesh

import build_starlight_scenery as scenery
from build_star_kite import combine_by_material
from build_star_whale import loft, mix
from star_candy_geometry import anchor, spline, star_outline
from starlight_asset_geometry import clay, linear, mesh, node, sweep


PIGMENTS = {
    'cream': ('FFF0D8', 'E5CCBD'),
    'moon': ('FFF9ED', 'ECD8C9'),
    'peach': ('F9BBB0', 'DA9894'),
    'periwinkle': ('C6CFF2', '9999CC'),
    'lavender': ('BFC0EB', '8586BC'),
    'mint': ('ABE2D9', '80B8BD'),
    'celadon': ('85C7C5', '519591'),
    'wood': ('CA895E', '985638'),
    'honey': ('F9C586', 'CA9052'),
    'amber': ('E7A95E', 'B97A48'),
    'foam': ('FFF6E6', 'CFE4E9'),
    'grout': ('D7B5A2', 'BD958B'),
}


@lru_cache(maxsize=None)
def pigment(key):
    name = 'Terrain / ' + key.title()
    if key == 'starlight':
        return clay(name, 'FFD182', roughness=.58, glow=1.42)
    if key == 'pearl':
        return clay(name, 'FFE3AC', roughness=.48, glow=1.04)
    if key == 'water':
        return clay(name, '87DAD4', roughness=.25, alpha=.59, glow=.15, gradient=True)
    if key == 'crystal':
        return clay(name, 'B7ADF7', roughness=.30, alpha=.79, glow=.16)
    if key == 'ice':
        return clay(name, 'A6DFF1', roughness=.31, alpha=.81, glow=.15)
    return clay(name, PIGMENTS[key][0], roughness=.76, gradient=True)


def clay_wash(obj, light, shade, *, z_range=None):
    """Store the color wash on mesh vertices so it travels with the GLB."""
    points = obj.data.vertices
    low, high = z_range or (min(v.co.z for v in points), max(v.co.z for v in points))
    color = obj.data.color_attributes.get('CloudColors')
    if color is None:
        color = obj.data.color_attributes.new(name='CloudColors', type='FLOAT_COLOR', domain='POINT')
    top, bottom = linear(light), linear(shade)
    width = max(high - low, .001)
    for vert in points:
        x, y, z = vert.co
        height = max(0., min(1., (z - low) / width))
        wash = max(0., min(1., .16 + .83 * height ** .66 + .026 * sin(3.4 * x + 2.1 * y + z)))
        color.data[vert.index].color = (*mix(bottom, top, wash), 1.)
    return obj


def wash(obj, key):
    return clay_wash(obj, *PIGMENTS[key]) if key in PIGMENTS else obj


def radial(parent, name, center, profile, key, *, sides=32, stretch=(1., 1.), ripple=0., band_keys=None):
    """Spin a profile and keep the walking surface flat-shaded."""
    vertices = []
    for z, radius in profile:
        for i in range(sides):
            a = tau * i / sides
            r = radius * (1. + ripple * (.63 * cos(3. * a - .43) + .37 * sin(5. * a + .76)))
            vertices.append((stretch[0] * r * cos(a), stretch[1] * r * sin(a), z))
    faces = [tuple(reversed(range(sides)))]
    for j in range(len(profile) - 1):
        for i in range(sides):
            a, b = j * sides + i, j * sides + (i + 1) % sides
            faces.append((a, b, b + sides, a + sides))
    faces.append(tuple(range(len(vertices) - sides, len(vertices))))
    obj = mesh(parent, name, vertices, faces, pigment(key), smooth=True)
    obj.location = center
    obj.data.polygons[0].use_smooth = False
    obj.data.polygons[-1].use_smooth = False
    if band_keys is None:
        return wash(obj, key)
    colors = obj.data.color_attributes.new(name='CloudColors', type='FLOAT_COLOR', domain='CORNER')
    palette = {k: tuple(map(linear, PIGMENTS[k])) for k in set(band_keys)}
    for face in obj.data.polygons:
        band = 0 if face.index == 0 else 1 + (face.index - 1) // sides
        light, shade = palette[band_keys[band]]
        for index in face.loop_indices:
            vert_index = obj.data.loops[index].vertex_index
            ring, azimuth = divmod(vert_index, sides)
            dab = .025 * sin(3. * tau * azimuth / sides) + .013 * cos(7. * tau * azimuth / sides)
            weight = .44 + .46 * ring / (len(profile) - 1) + dab
            colors.data[index].color = (*mix(shade, light, weight), 1.)
    return obj


def pebble(parent, name, center, size, key, *, yaw=0., sides=12, stacks=6, soft=.83):
    rx, ry, rz = size

    def section(phase, a):
        rim = sin(phase) ** soft
        d = 1. + rim * (.049 * sin(3. * a + yaw) + .024 * cos(5. * a + phase))
        z = -cos(phase)
        return (d * rx * rim * cos(a), d * ry * rim * sin(a), rz * copysign(abs(z) ** soft, z))

    obj = loft(parent, name, pigment(key), [pi * j / stacks for j in range(stacks + 1)],
               section, sides=sides, reverse=True)
    obj.location = center
    obj.rotation_euler.z = yaw
    return wash(obj, key)


def strand(parent, name, points, radii, key, *, sides=6, guide=(0, 1, 0), closed=False):
    obj = sweep(parent, name, points, radii, pigment(key), sides=sides, guide=guide, closed=closed)
    return wash(obj, key)


def puff_mark(parent, name, center, outline, height, key, *, front=True):
    """A rounded embossed mark with a low vertex count."""
    x, y, z = center
    if front:
        points = [(x + a, y, z + b) for a, b in outline] + [(x, y - height, z), (x, y + height, z)]
    else:
        points = [(x + a, y + b, z) for a, b in outline] + [(x, y, z + height), (x, y, z - height)]
    end = len(outline)
    faces = [(end, j, (j + 1) % end) for j in range(end)]
    faces += [(end + 1, (j + 1) % end, j) for j in range(end)]
    return wash(mesh(parent, name, points, faces, pigment(key), smooth=True), key)


def star_mark(parent, name, center, radius, key, *, turn=0., floor=False, height=None):
    return puff_mark(parent, name, center, star_outline(radius, turn=turn, trim=.21, steps=1),
                     radius * .19 if height is None else height, key, front=not floor)


def leaf(parent, center, length, key, angle):
    points = [(-.43, -.12), (-.16, -.29), (.27, -.17), (.58, .0), (.26, .20), (-.11, .25)]
    outline = [(length * (x * cos(angle) - y * sin(angle)), length * (x * sin(angle) + y * cos(angle)))
               for x, y in points]
    return puff_mark(parent, 'Folded grass leaf', center, outline, .10 * length, key)


def star_grass(parent, x, y, z, height, radius, lean, *, tiny=False, key='starlight'):
    tip = (x + lean * height, y - .08 * height, z + height)
    stem = [(x, y, z), (x + lean * height * .23, y + .07 * height, z + height * .53), tip]
    r = min(.024, height * .095)
    strand(parent, 'Curving star stalk', stem, lambda i: (r * (1. - i * .23), r * (.83 - i * .17)),
           'celadon', sides=5)
    stem_x, stem_y, stem_z = stem[1]
    direction = -1 if lean > 0 else 1
    leaf(parent, (stem_x + direction * height * .19, stem_y - .013, stem_z - .15 * height),
         height * .58, 'mint', .38 if direction > 0 else 2.74)
    if not tiny:
        leaf(parent, (stem_x - direction * height * .19, stem_y, stem_z - .27 * height),
             height * .62, 'celadon', 2.50 if direction > 0 else .63)
    star_mark(parent, 'Warm gold star flower', tip, radius, key, turn=lean * .83)


def crop_square(corners, limit):
    """Clip each paving square to the same faceted circle used at the rim."""
    for a, b in zip(limit, limit[1:] + limit[:1]):
        if not corners:
            break
        dx, dy = b[0] - a[0], b[1] - a[1]
        previous, clipped = corners[-1], []
        distance = dx * (previous[1] - a[1]) - dy * (previous[0] - a[0])
        for current in corners:
            next_distance = dx * (current[1] - a[1]) - dy * (current[0] - a[0])
            if (distance >= 0) != (next_distance >= 0):
                amount = distance / (distance - next_distance)
                clipped.append(tuple(x + amount * (y - x) for x, y in zip(previous, current)))
            if next_distance >= 0:
                clipped.append(current)
            previous, distance = current, next_distance
        corners = clipped
    return corners


def checker_tiles(root):
    sides, radius, span, seam = 48, 2.64, .847, .012
    limit = [(radius * cos(tau * i / sides), radius * sin(tau * i / sides)) for i in range(sides)]
    buffers = {'moon': ([], []), 'peach': ([], [])}
    for row in range(7):
        for col in range(7):
            x0, y0 = (col - 3.5) * span + seam, (row - 3.5) * span + seam
            x1, y1 = x0 + span - 2 * seam, y0 + span - 2 * seam
            corners = crop_square([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], limit)
            if len(corners) < 3:
                continue
            vertices, faces = buffers['moon' if (row + col) % 2 == 0 else 'peach']
            start, n = len(vertices), len(corners)
            cx = sum(x for x, _ in corners) / n
            cy = sum(y for _, y in corners) / n
            vertices.extend((x, y, .052) for x, y in corners)
            vertices.extend((.980 * x + .020 * cx, .980 * y + .020 * cy, .063) for x, y in corners)
            faces.extend((start + j, start + (j + 1) % n,
                          start + n + (j + 1) % n, start + n + j) for j in range(n))
            faces.append(tuple(range(start + n, start + 2 * n)))
    for key, (vertices, faces) in buffers.items():
        obj = mesh(root, key.title() + ' checker tiles', vertices, faces, pigment(key), smooth=True)
        for face in obj.data.polygons:
            if all(vertices[index][2] > .06 for index in face.vertices):
                face.use_smooth = False
        wash(obj, key)


def follow_rim(obj):
    for vert in obj.data.vertices:
        radius = hypot(vert.co.x, vert.co.y)
        vert.co.z -= .14 * max(0., radius - 2.76)
    obj.data.update()


def plaza(root):
    radial(root, 'Low continuous paving base', (0, 0, 0),
           [(0., 3.031), (.052, 2.86)], 'grout', sides=40)
    checker_tiles(root)
    sections, cuts = 10, 4
    cross = [(3.048, .012), (3.021, .024), (2.940, .049), (2.830, .070),
             (2.670, .074), (2.615, .052)]
    for i in range(sections):
        angle = tau * i / sections
        length = tau / sections - .009
        vertices, faces = [], []
        for j in range(cuts + 1):
            a = angle + length * (j / cuts - .5)
            for radius, z in cross:
                dz = -.007 if j in (0, cuts) and z > .02 else 0.
                vertices.append((radius * cos(a), radius * sin(a), z + dz))
        n = len(cross)
        for j in range(cuts):
            for k in range(n):
                a, b = n * j + k, n * j + (k + 1) % n
                faces.append((a, a + n, b + n, b))
        faces.extend((tuple(range(n)), tuple(reversed(range(cuts * n, (cuts + 1) * n)))))
        stone = mesh(root, 'Rounded amber rim', vertices, faces, pigment('amber'), smooth=True)
        wash(stone, 'amber' if i % 3 else 'honey')
        if i in (1, 3, 6, 9):
            point = (2.768 * cos(angle), 2.768 * sin(angle), .076)
            badge = star_mark(root, 'Star embossed in rim stone', point, .121, 'moon',
                              floor=True, turn=angle - pi / 2, height=.010)
            follow_rim(badge)

    outer, inner = scenery.moon_edges(.172, .137, .067, 10)
    outline = [tuple(point) for point in outer] + [tuple(point) for point in inner[-2:0:-1]]
    cx, cy, z = 0., -2.756, .078
    a = -.55
    vertices = [(cx + x * cos(a) - y * sin(a), cy + x * sin(a) + y * cos(a), z) for x, y in outline]
    moon = mesh(root, 'Cream crescent inlay', vertices, [tuple(range(len(vertices)))], pigment('moon'))
    follow_rim(moon)
    clay_wash(moon, 'FFF9ED', 'FFF2E6')


def stepping_stones(root):
    tiles = ((-.96, -.30, .65, .49, .033, 'moon', -.49),
             (.02, .28, .64, .56, .038, 'periwinkle', .35),
             (1.01, -.11, .65, .47, .034, 'cream', -.60))
    for i, (x, y, rx, ry, height, key, angle) in enumerate(tiles, 1):
        tile = radial(root, f'Stepping stone {i}', (x, y, 0),
                      [(0., .95), (.010, 1.), (height * 1.44, .89), (height * 1.73, .80),
                       (height * 1.77, .69)], key, stretch=(rx, ry), ripple=.087, sides=28)
        tile.rotation_euler.z = angle
    flowers = node('Grout star grass', root)
    for i, (x, y, h, r, lean) in enumerate(((-.40, -.35, .122, .067, -.22), (-.29, -.32, .102, .047, .31),
                                            (.48, -.30, .122, .062, .22), (.35, -.39, .090, .047, -.26),
                                            (.65, .43, .109, .059, .16))):
        star_grass(flowers, x, y, .005, h, r, lean, tiny=True, key='starlight' if i % 2 == 0 else 'pearl')
    combine_by_material(flowers)
    anchor(root, 'PathLeft', (-1.61, -.30, 0), 'Align an adjoining path module')
    anchor(root, 'PathRight', (1.64, -.11, 0), 'Align an adjoining path module')


def arc(radius, angle, height, datum):
    return radius * sin(angle), datum - radius * cos(angle), height


def puffs(root, name, lobes, budget, voxel, shade, light, *, ground=False):
    obj = scenery.fused_puffs(root, name, lobes, budget, voxel, (shade, light), ground=ground)
    # Voxel remeshing and decimation can leave small fragments near the joins.
    obj.data.validate(clean_customdata=False)
    topology = bmesh.new()
    try:
        topology.from_mesh(obj.data)
        remaining, body = set(topology.verts), set()
        while remaining:
            vertex = remaining.pop()
            frontier, component = [vertex], {vertex}
            while frontier:
                vertex = frontier.pop()
                for edge in vertex.link_edges:
                    neighbor = edge.other_vert(vertex)
                    if neighbor in remaining:
                        remaining.remove(neighbor)
                        component.add(neighbor)
                        frontier.append(neighbor)
            if len(component) > len(body):
                body = component
        fragments = [vertex for vertex in topology.verts if vertex not in body]
        if fragments:
            bmesh.ops.delete(topology, geom=fragments, context='VERTS')
            topology.to_mesh(obj.data)
            obj.data.update()
        if not body or any(not edge.is_manifold for edge in topology.edges):
            raise ValueError(f'{name} must be a closed sculpted mesh')
    finally:
        topology.free()
    return obj


def cliff(root):
    datum = 4.6
    for i, (angle, rx, z, rz) in enumerate(((-.65, .51, -.29, .31), (-.39, .65, -.28, .33),
                                            (-.13, .66, -.25, .31), (.14, .66, -.27, .32),
                                            (.40, .63, -.26, .32), (.65, .55, -.25, .28))):
        pebble(root, 'Upper rolled cliff stone', arc(4.62, angle, z, datum), (rx, .51, rz),
               'periwinkle' if i in (0, 2, 4) else 'moon', yaw=angle + .09 * sin(i), sides=12, stacks=5, soft=.65)
    for i, angle in enumerate((-.58, -.29, -.01, .28, .57)):
        pebble(root, 'Lower scalloped cliff stone', arc(4.73, angle, -.79 + .05 * sin(i), datum),
               (.69, .52, .35 + .04 * cos(i)), 'lavender' if i % 2 == 0 else 'cream',
               yaw=angle, sides=10, stacks=5, soft=.67)
    clouds = [(arc(4.72 + .14 * sin(i), a, -1.26 + .095 * cos(i * 1.8), datum),
               (.64 + .07 * cos(i), .60, .42 + .09 * sin(i)))
              for i, a in enumerate((-.68, -.46, -.24, -.02, .19, .41, .63))]
    clouds.extend((arc(5.07, a, -1.54 + .12 * sin(i * 1.5), datum), (.59, .48, .37))
                  for i, a in enumerate((-.52, -.27, -.04, .20, .46)))
    puffs(root, 'Fused marshmallow ledge', clouds, 702, .037, 'ACA9D7', 'FFF5EB')

    for i, (angle, height, sign) in enumerate(((-.50, 1.42, -1), (-.04, 1.81, 1), (.48, 1.51, -1))):
        top = -.65
        bends = ((5.10, .00, .00), (5.52, .02, .25), (5.83, -.03, .53), (5.85, .02, .79), (5.70, .05, 1.))
        path = [arc(radius, angle + sign * offset, top - height * distance, datum)
                for radius, offset, distance in bends]
        strand(root, 'Hanging honey-gold vine', spline(path, 2), lambda j: (.031 - .0021*j, .025 - .0017*j),
               'honey', sides=5)
        x, y, z = path[1]
        leaf(root, (x + sign * .076, y - .026, z - .016), .202, 'honey', .48 if sign > 0 else 2.72)
        x, y, z = path[2]
        star_mark(root, 'Small star on vine', (x, y - .018, z), .089, 'pearl', turn=.35 * sign)
        star_mark(root, 'Hanging star lantern', path[-1], .16 if i == 1 else .124, 'starlight', turn=-.29 * sign)
    anchor(root, 'CliffRim', (0, 0, 0), 'Match the cliff top and turn +Z toward the drop')
    anchor(root, 'RimLeft', arc(datum, -.75, 0, datum), 'Left edge of the reference cliff arc')
    anchor(root, 'RimRight', arc(datum, .75, 0, datum), 'Right edge of the reference cliff arc')


def fence(root):
    datum, reach = 3.43, .522
    for i in range(5):
        angle = reach * (i / 2 - 1)
        x, y, _ = arc(datum, angle, 0, datum)
        radial(root, 'Caramel post with cream cap', (x, y, 0),
               [(0., .137), (.032, .171), (.104, .155), (.159, .118), (.465, .109),
                (.511, .150), (.567, .161), (.605, .129), (.623, .084)], 'wood', sides=10,
               band_keys=('cream', 'cream', 'cream', 'honey', 'wood', 'wood', 'cream', 'cream', 'cream', 'moon'))
        pebble(root, 'Glowing pearl finial', (x, y, .643), (.083, .083, .086), 'pearl', sides=10, stacks=5, soft=1.)
    for j, (z, key) in enumerate(((.234, 'cream'), (.420, 'wood'))):
        points = [arc(datum, reach * (i / 8 - 1), z + .018 * cos(2 * pi * i / 4) * j, datum)
                  for i in range(17)]
        strand(root, 'Curved glazed rail' if j == 0 else 'Caramel top rail', points,
               (.078, .063 if j == 0 else .084), key, guide=(0, 0, 1), sides=7)
    for i in range(4):
        a = reach * ((i + .5) / 2 - 1)
        star = star_mark(root, 'Ivory flowerbed badge', (0, 0, 0), .105, 'moon', turn=.14 * (-1) ** i)
        star.location = arc(datum + .084, a, .390, datum)
        star.rotation_euler.z = a
    anchor(root, 'FenceLeft', arc(datum, -reach, 0, datum), 'Left post center at ground level')
    anchor(root, 'FenceRight', arc(datum, reach, 0, datum), 'Right post center at ground level')


def cake(root):
    radial(root, 'Lower peach terrace', (0, 0, 0),
           [(0., 4.05), (.020, 4.108), (.061, 4.059), (.116, 3.940), (.144, 3.825),
            (.149, 3.719), (.149, 3.639)], 'cream', sides=60,
           band_keys=('cream', 'cream', 'cream', 'cream', 'moon', 'moon', 'peach', 'peach'))
    radial(root, 'Upper mint terrace', (0, 0, 0),
           [(.148, 2.978), (.167, 3.035), (.208, 2.989), (.262, 2.880), (.293, 2.765),
            (.299, 2.662), (.299, 2.584)], 'cream', sides=56,
           band_keys=('cream', 'cream', 'cream', 'cream', 'moon', 'moon', 'mint', 'mint'))
    flowers = node('Terrace edge star grass', root)
    for i, angle in enumerate((-.68, .65, 1.66, 2.96)):
        for j, (offset, radius, h, r, lean) in enumerate(((-.065, 3.740, .155, .076, -.36),
                                                          (.0, 3.665, .219, .092, .12),
                                                          (.065, 3.766, .132, .061, .31))):
            a = angle + offset
            star_grass(flowers, radius * sin(a), -radius * cos(a), .141, h, r, lean, tiny=True,
                       key='pearl' if (i + j) % 2 else 'starlight')
    combine_by_material(flowers)
    anchor(root, 'PlantingSurface', (0, 0, .299), 'Center of the upper terrace at finished height')


def shrub_cluster(root):
    puffs(root, 'Peach shrub', [((-.45, .09, .52), (.62, .52, .53)), ((-.70, .03, .75), (.36, .39, .36)),
          ((-.26, .16, .86), (.40, .39, .42)), ((-.36, -.23, .57), (.38, .36, .39)),
          ((-.64, .39, .49), (.43, .38, .45))], 524, .025, 'D186A0', 'FFC7AD', ground=True)
    puffs(root, 'Mint shrub', [((.43, .14, .44), (.57, .53, .46)), ((.54, .10, .70), (.38, .40, .38)),
          ((.14, .27, .65), (.34, .36, .36)), ((.78, .15, .45), (.36, .35, .35)),
          ((.36, -.26, .33), (.41, .33, .34))], 492, .024, '76ACBB', 'B1E3D3', ground=True)
    flowers = node('Star grass cluster', root)
    for i, (x, y, z, h, radius, lean) in enumerate(((-.47, -.47, .018, .43, .119, -.23),
                                                     (-.20, -.52, .016, .60, .133, -.15),
                                                     (.05, -.56, .024, .45, .114, .22),
                                                     (.30, -.45, .018, .68, .139, .34),
                                                     (.56, -.38, .025, .37, .085, .32))):
        star_grass(flowers, x, y, z, h, radius, lean, key='starlight' if i in (1, 3, 4) else 'pearl')
    combine_by_material(flowers)
    for i, (x, y, z, shape, key) in enumerate(((-.68, -.54, .105, (.245, .161, .106), 'cream'),
            (-.03, -.69, .112, (.220, .170, .112), 'lavender'), (.64, -.44, .088, (.185, .130, .087), 'periwinkle'))):
        pebble(root, f'Small pebble {i + 1}', (x, y, z), shape, key, yaw=i * -.66, sides=10, stacks=4)


def pond(root):
    water = radial(root, 'Translucent mint-glass pool', (0, 0, 0),
                   [(0., 2.10), (.031, 2.31), (.097, 2.50), (.153, 2.503), (.191, 2.415),
                    (.205, 2.268)], 'water', sides=40, stretch=(1., .86), ripple=.029)
    clay_wash(water, '93DDD1', '4A96B7', z_range=(0., .24))
    for i, (radius, width, samples) in enumerate(((.753, .039, 30), (1.361, .037, 36), (1.993, .034, 42))):
        points = []
        for j in range(samples):
            a = tau * j / samples
            r = radius + .030 * sin(5 * a + i) + .036 * cos(3 * a + i * .94)
            points.append((r * cos(a), .86 * r * sin(a), .214 + .011 * cos(5 * a + i)))
        strand(root, 'Cream raised ripple ' + str(i + 1), points,
               lambda j: (width * (1. + .46 * sin(j * tau / samples * 3. + i)), .027 + .013 * cos(j * tau / samples * 3.)),
               'foam', sides=5, guide=(0, 0, 1), closed=True)

    foam = []
    for i in range(9):
        a = tau * i / 9
        puff = .214 + .029 * sin(3. * a + .61)
        foam.append(((.437 * cos(a), .386 * sin(a), .268 + .045 * sin(a)),
                     (puff, .208, .149 + .071 * (.5 + .5 * sin(a)))))
    foam.extend([((-.23, .29, .439), (.198, .162, .248)), ((.18, .32, .395), (.255, .180, .213)),
                 ((.37, .10, .377), (.172, .171, .196))])
    puffs(root, 'Fused waterfall foam crown', foam, 470, .021, 'BBCFEA', 'FFFAF2')
    for i, (x, y, z, r) in enumerate(((-.44, .25, .587, .092), (-.12, .28, .740, .067),
                                      (.27, .26, .680, .079), (.53, -.19, .464, .053))):
        pebble(root, 'Flying foam drop', (x, y, z), (r, r * .89, r * 1.25),
               'moon' if i % 2 else 'foam', sides=8, stacks=4)

    for i, (x, y, size) in enumerate(((-2.27, -.36, .33), (-2.03, -.84, .25), (-1.71, -1.31, .212),
                                       (1.78, -1.26, .254), (2.16, -.91, .335), (2.40, -.48, .277),
                                       (1.15, 1.65, .224))):
        pebble(root, 'Lilac bank pebble', (x, y, size * .55), (size, .67 * size, size * .58),
               'periwinkle' if i % 2 else 'lavender', yaw=.51 * i, sides=10, stacks=4)
    for i, (x, y, r, h, lean) in enumerate(((2.19, -.73, .124, .462, -.21), (2.42, -.60, .099, .347, .28),
                                            (2.03, -.93, .079, .259, -.37), (-2.09, -.69, .10, .328, -.21),
                                            (1.17, 1.78, .081, .279, .25))):
        crystal = radial(root, 'Little shoreline crystal', (x, y, .091),
                         [(0., r * .68), (h * .24, r), (h * .79, r * .85), (h, r * .25)],
                         'ice' if i in (1, 3) else 'crystal', sides=6)
        crystal.rotation_euler = (.12 * cos(i), lean, i * .52)
        for face in crystal.data.polygons:
            face.use_smooth = False
    anchor(root, 'FallImpact', (0, 0, .205), 'Aim the waterfall at the center of the foam crown')


def cloud_bed(root):
    lobes = [((x, y, z), (rx, ry, rz)) for x, y, z, rx, ry, rz in (
        (0, 1, 2.7, 30, 23, 6.9), (-26, -1, 3.0, 22, 19, 7.4), (27, 3, 2.8, 25, 20, 7.7),
        (-43, -2, 4.5, 15, 13, 7.0), (46, -4, 4.2, 15.5, 14, 7.0),
        (-30, -18, 6.2, 16, 14, 8.8), (-13, -19, 4.8, 15.5, 15, 8.3),
        (6, -23, 3.7, 17, 13.8, 7.5), (25, -19, 7.2, 17, 14, 10.1), (41, -16, 3.9, 14.8, 11, 6.5),
        (-40, 14, 5.3, 16, 15, 8.7), (-24, 20, 9.4, 17, 16, 11.4),
        (-7, 16, 15.1, 18, 18, 13.6), (17, 22, 7.9, 18, 16, 9.0),
        (37, 15, 10.4, 20, 17, 12.2), (-23, -3, 11.2, 15.8, 15, 11.1),
        (-5, -1, 8.3, 15, 14, 9.4), (14, 0, 12.4, 17, 15.5, 13.3), (34, 0, 8.5, 15, 13.8, 10.1),
    )]
    cloud = puffs(root, 'Continuous cloud sea mesh', lobes, 3420, .54, '746494', 'FFF2E4')
    high = max(v.co.z for v in cloud.data.vertices)
    low = min(v.co.z for v in cloud.data.vertices)
    bottom, middle, top = map(linear, ('615D96', 'BBB9EA', 'FFF3E6'))
    colors = cloud.data.color_attributes['Clay Color']
    for vert in cloud.data.vertices:
        x, y, z = vert.co
        w = (z - low) / (high - low)
        shade = mix(bottom, middle, min(1., (w + .09) / .51))
        highlight = max(0., min(1., 1.45 * (w - .27) + .10 * sin(.13 * x + .11 * y)))
        colors.data[vert.index].color = (*mix(shade, top, highlight), 1.)
        vert.co.z -= high
    cloud.data.update()
    anchor(root, 'CloudTop', (0, 0, 0), 'Reference height of the highest puff')
