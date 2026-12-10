"""Build the Star Sea catch and Pet Playground model packs in Blender."""

import argparse
import json
import math
import random
import struct
import sys
import tempfile
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_starlight_scenery import activate, png_texture, rounded_outline, studio


MODELS = Path(__file__).resolve().parents[1] / "art/models"
FRONT = Vector((0, -1, 0))
UP = Vector((0, 0, 1))
TAU = math.tau


def rgb(value):
    return np.array([int(value[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def linear(value):
    return tuple(c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4 for c in rgb(value))


def blend(a, b, weight):
    return a + (b - a) * np.clip(weight, 0, 1)[..., None]


def ramp(value, low, high):
    weight = np.clip((value - low) / (high - low), 0, 1)
    return weight ** 2 * (3 - 2 * weight)


def brush(u, v):
    return (.014 * np.sin(TAU * (9 * u + 2 * v + .19 * np.sin(TAU * v)))
            + .008 * np.sin(TAU * (37 * u + 9 * v))
            + .004 * np.sin(TAU * (113 * u - 71 * v)))[..., None]


def paint_image(folder, name, paint, width=512, height=512):
    u, v = np.meshgrid((np.arange(width) + .5) / width, 1 - (np.arange(height) + .5) / height)
    pixels = (np.clip(paint(u, v), 0, 1) * 255 + .5).astype(np.uint8)
    if pixels.shape[2] == 3:
        pixels = np.dstack((pixels, np.full((height, width), 255, dtype=np.uint8)))
    return png_texture(folder, name, pixels)


def material(name, tint, roughness=.54, *, image=None, alpha=1, glow=0, metal=0, coat=0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    rgba = (*linear(tint), alpha)
    mat.diffuse_color = rgba
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Alpha"].default_value = alpha
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Coat Weight"].default_value = coat
    bsdf.inputs["Coat Roughness"].default_value = .37
    if alpha < 1:
        mat.surface_render_method = 'BLENDED'
        mat.use_backface_culling = True
    if glow:
        bsdf.inputs["Emission Color"].default_value = (*linear(tint), 1)
        bsdf.inputs["Emission Strength"].default_value = glow
        mat.cycles.emission_sampling = 'NONE'
    if image:
        node = mat.node_tree.nodes.new("ShaderNodeTexImage")
        node.image = image
        mat.node_tree.links.new(node.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def painted(folder, name, tint, paint, roughness=.54, *, alpha=1, glow=0, coat=0, size=512):
    image = paint_image(folder, name, paint, size, size)
    return material(name, tint, roughness, image=image, alpha=alpha, glow=glow, coat=coat)


def collection(name):
    layer = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(layer)
    return layer


def group(name, layer, parent=None, position=(0, 0, 0)):
    obj = bpy.data.objects.new(name, None)
    layer.objects.link(obj)
    obj.parent = parent
    obj.location = position
    obj.empty_display_size = .17
    return obj


def mesh(parent, name, coords, faces, mat, uv=None, flat=()):
    verts = list(map(Vector, coords))
    # All modeled shells are closed. Their signed volume determines winding.
    volume = sum(verts[face[0]].dot(verts[face[j]].cross(verts[face[j + 1]]))
                 for face in faces for j in range(1, len(face) - 1))
    flip = volume < 0
    data = bpy.data.meshes.new(name)
    data.from_pydata(verts, [], [face[::-1] for face in faces] if flip else faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    parent.users_collection[0].objects.link(obj)
    obj.parent = parent
    data.materials.append(mat)
    for poly in data.polygons:
        poly.use_smooth = poly.index not in flat
    if uv:
        layer = data.uv_layers.new(name="Hand painted")
        for polygon, corners in zip(data.polygons, uv):
            for index, coord in zip(polygon.loop_indices, corners[::-1] if flip else corners):
                layer.data[index].uv = coord
    return obj


def ring_mesh(parent, name, rings, mat, *, positions=None, cyclic=False, planar_uv=None):
    sides = max(map(len, rings))
    verts, indices, faces, uvs = [], [], [], []
    for ring in rings:
        indices.append(tuple(range(len(verts), len(verts) + len(ring))))
        verts.extend(ring)

    def face(vertices, coords):
        faces.append(vertices)
        uvs.append([planar_uv(verts[i]) for i in vertices] if planar_uv else coords)

    positions = positions if positions is not None else [i / (len(rings) - 1) for i in range(len(rings))]
    for i in range(len(rings) if cyclic else len(rings) - 1):
        k = (i + 1) % len(rings)
        start, end = indices[i], indices[k]
        v, w = positions[i], positions[k] if k else 1
        for j in range(sides):
            side = (j + 1) % sides
            left, right = j / sides, (j + 1) / sides
            middle = (left + right) / 2
            if len(start) == 1:
                face((start[0], end[j], end[side]), ((middle, v), (left, w), (right, w)))
            elif len(end) == 1:
                face((start[j], end[0], start[side]), ((left, v), (middle, w), (right, v)))
            else:
                face((start[j], end[j], end[side], start[side]),
                     ((left, v), (left, w), (right, w), (right, v)))
    caps = []
    if not cyclic:
        for i, direction in ((0, 1), (-1, -1)):
            if len(indices[i]) > 1:
                caps.append(len(faces))
                face(indices[i][::direction], tuple((j / sides, positions[i]) for j in range(sides)))
    return mesh(parent, name, verts, faces, mat, uv=uvs, flat=caps)


def steps(count):
    return [i / count for i in range(count + 1)]


def sphere(parent, name, center, radii, mat, *, sides=16, stacks=8, axes=None):
    origin, scale = Vector(center), Vector(radii)
    axes = axes if axes is not None else Matrix.Identity(3)
    rings = []
    for i, t in enumerate(steps(stacks)):
        radius = math.sin(math.pi * t)
        z = -math.cos(math.pi * t)
        count = sides if i not in (0, stacks) else 1
        rings.append([origin + axes @ Vector((scale.x * radius * math.cos(a),
                                             scale.y * radius * math.sin(a), scale.z * z))
                      for a in (TAU * j / count for j in range(count))])
    return ring_mesh(parent, name, rings, mat)


def interpolated(values, cuts):
    rows = [Vector(value) for value in values]
    result = []
    for i, (b, c) in enumerate(zip(rows, rows[1:])):
        a = rows[max(0, i - 1)]
        d = rows[min(len(rows) - 1, i + 2)]
        for j in range(cuts):
            t = j / cuts
            result.append(b + .5 * ((c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2
                                     + (3 * b - a - 3 * c + d) * t ** 3))
    return [*result, rows[-1]]


def sweep(parent, name, samples, mat, *, sides=10, axis=(0, 1, 0), cyclic=False):
    path = [Vector(sample[:3]) for sample in samples]
    ref = Vector(axis)
    rings = []
    for i, (point, sample) in enumerate(zip(path, samples)):
        previous = path[(i - 1) % len(path)] if cyclic else path[max(0, i - 1)]
        following = path[(i + 1) % len(path)] if cyclic else path[min(len(path) - 1, i + 1)]
        tangent = (following - previous).normalized()
        across = ref - tangent * ref.dot(tangent)
        if across.length < .0001:
            alternate = min((Vector((1, 0, 0)), Vector((0, 1, 0)), UP),
                            key=lambda v: abs(v.dot(tangent)))
            across = alternate - tangent * alternate.dot(tangent)
        across.normalize()
        up = tangent.cross(across)
        width = max(0, sample[3])
        height = max(0, sample[-1])
        count = sides if width > 1e-5 and height > 1e-5 else 1
        rings.append([point + width * math.cos(a) * across + height * math.sin(a) * up
                      for a in (TAU * j / count for j in range(count))])
    return ring_mesh(parent, name, rings, mat, cyclic=cyclic)


def basis(normal):
    normal = Vector(normal).normalized()
    across = UP.cross(normal).normalized()
    return across, normal.cross(across)


def pillow(parent, name, center, outline, thickness, mat, *, normal=FRONT, axis_u=None, rings=6):
    center, normal = Vector(center), Vector(normal).normalized()
    if axis_u is None:
        across, up = basis(normal)
    else:
        across = Vector(axis_u).normalized()
        up = normal.cross(across)
    points = [u * across + v * up for u, v in outline]
    spans = [(min(p[i] for p in outline), max(p[i] for p in outline)) for i in (0, 1)]

    def planar_uv(point):
        local = point - center
        return tuple((local.dot(axis) - lo) / (hi - lo) for axis, (lo, hi) in zip((across, up), spans))

    surface = []
    for i, phase in enumerate(steps(rings)):
        depth = -math.cos(math.pi * phase) * thickness
        radial = math.sin(math.pi * phase)
        ring = points if i not in (0, rings) else (Vector((0, 0, 0)),)
        surface.append([center + depth * normal + radial * p for p in ring])
    return ring_mesh(parent, name, surface, mat, planar_uv=planar_uv)


def star_outline(radius, *, inner=.56, turn=0, detail=2):
    points = [(r * math.cos(a), r * math.sin(a)) for i in range(10)
              for r, a in [(radius * (inner if i % 2 else 1), math.pi / 2 + turn + i * math.pi / 5)]]
    return rounded_outline(points, trim=.27, steps=detail)


def star(parent, name, center, radius, mat, *, normal=FRONT, turn=0, thickness=None, detail=1):
    return pillow(parent, name, center, star_outline(radius, turn=turn, detail=detail),
                  thickness or radius * .27, mat, normal=normal, axis_u=(1, 0, 0) if normal == UP else None,
                  rings=4)


def fin(parent, name, center, outline, mat, *, thickness=.07, normal=FRONT, axis_u=None, origin=None):
    points = [Vector(point) for point in outline]
    if origin is not None:
        du, dv = origin
        across, up = basis(normal) if axis_u is None else (Vector(axis_u), Vector(normal).cross(Vector(axis_u)))
        center = Vector(center) + du * across + dv * up
        points = [point - Vector(origin) for point in points]
    return pillow(parent, name, center, rounded_outline(points, trim=.32, steps=1),
                  thickness, mat, normal=normal, axis_u=axis_u, rings=4)


def circle(rx, rz, sides):
    return [(rx * math.cos(TAU * i / sides), rz * math.sin(TAU * i / sides)) for i in range(sides)]


def oval(parent, name, center, rx, rz, depth, mat, *, normal=FRONT, sides=14, rings=4):
    return pillow(parent, name, center, circle(rx, rz, sides), depth, mat,
                  normal=normal, rings=rings)


def ellipsoid_point(center, radii, yaw, pitch=0):
    gains = Vector((math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), math.sin(pitch)))
    location = Vector(center) + Vector([a * b for a, b in zip(radii, gains)])
    normal = Vector([a / b for a, b in zip(gains, radii)]).normalized()
    return location, normal


def eye(parent, center, normal, radius, palette):
    oval(parent, "Glossy painted eye", Vector(center) + normal * .014, radius, radius * 1.11,
         radius * .34, palette["eye"], normal=normal, sides=16, rings=4)


def bean_mouth(parent, center, normal, width, palette, *, pucker=False):
    center = Vector(center)
    across, up = basis(normal)
    if pucker:
        oval(parent, "Puckered peach lips", center, width, width * .76, width * .43,
             palette["lip"], normal=normal)
        oval(parent, "Bean mouth", center + normal * width * .39, width * .59, width * .44,
             width * .15, palette["ink"], normal=normal, sides=12)
    else:
        contour = [(width * x, width * y) for x, y in ((-1, .23), (-.63, .32), (-.09, .16),
                   (.59, .36), (1, .28), (.79, -.28), (.35, -.62), (-.2, -.64), (-.74, -.38))]
        pillow(parent, "Open bean smile", center + normal * .009,
               rounded_outline(contour, trim=.39, steps=1), width * .28, palette["ink"], normal=normal, rings=4)
        oval(parent, "Peach tongue", center - up * width * .30 + normal * width * .255,
             width * .44, width * .17, width * .071, palette["lip"], normal=normal, sides=10, rings=4)


def cheeks(parent, point, normal, radius, palette):
    oval(parent, "Soft painted cheek", Vector(point) + normal * .008, radius, radius * .59,
         radius * .13, palette["blush"], normal=normal, sides=14)


def round_face(parent, center, radii, yaw, size, palette, *, pucker=False, pitch=.12, spread=.37):
    for sign in (-1, 1):
        point, normal = ellipsoid_point(center, radii, yaw + sign * spread, pitch)
        eye(parent, point, normal, size, palette)
        point, normal = ellipsoid_point(center, radii, yaw + sign * (spread + .16), pitch - .38)
        cheeks(parent, point, normal, size * .69, palette)
    point, normal = ellipsoid_point(center, radii, yaw, pitch - .39)
    bean_mouth(parent, point, normal, size * .71, palette, pucker=pucker)


def lathe(parent, name, center, profile, mat, *, sides=20, aspect=1):
    center = Vector(center)
    rings = [[center + Vector((r * math.cos(a), aspect * r * math.sin(a), z))
              for a in (TAU * j / (sides if r else 1) for j in range(sides if r else 1))]
             for z, r in profile]
    return ring_mesh(parent, name, rings, mat)


def eye_paint(u, v):
    x, y = 2 * u - 1, 2 * v - 1
    radius = np.hypot(x, y)
    iris = blend(rgb("C88068"), rgb("4A284D"), ramp(y, -.74, .18))
    iris = blend(iris, rgb("30213A"), ramp(radius, .86, .99))
    pupil = np.hypot((x + .033) * 1.06, (y - .13) * .94)
    paint = blend(rgb("261A37"), iris, ramp(pupil, .58, .66))
    reflected = 1 - ramp(np.hypot((x + .34) / 1.17, y - .39), .23, .255)
    paint = blend(paint, rgb("FFF6E9"), reflected)
    pearl = 1 - ramp(np.hypot(x - .28, y + .05), .079, .107)
    return blend(paint, rgb("FFDAD9"), pearl)


def blush_paint(u, v):
    radius = np.hypot(2 * u - 1, 2 * v - 1)
    return blend(rgb("F17B99"), rgb("FBC1AB"), ramp(radius, .13, 1))


def pearl_paint(u, v, low, high):
    theta = TAU * u
    light = ramp(v + .075 * np.sin(2 * theta + v * 7), .1, .96)
    return blend(rgb(low), rgb(high), light) + brush(u, v)


def dust(pixels, u, v, *, seed, count, regions, tone="FFF6DC"):
    rng = random.Random(seed)
    glints = np.zeros_like(u)
    for _ in range(count):
        lo, hi, bottom, top = rng.choice(regions)
        a, b = rng.uniform(lo, hi), rng.uniform(bottom, top)
        du, dv = np.abs((u - a + .5) % 1 - .5), np.abs(v - b)
        scale = rng.uniform(.0019, .0046)
        point = np.exp(-((du / scale) ** 2 + (dv / (scale * 1.6)) ** 2))
        if rng.random() < .12:
            point = np.maximum(point, .88 * np.exp(-((du / (scale * .55)) ** 2 + (dv / (scale * 3.1)) ** 2)))
            point = np.maximum(point, .88 * np.exp(-((du / (scale * 2.55)) ** 2 + (dv / (scale * .65)) ** 2)))
        glints = np.maximum(glints, point * rng.uniform(.52, .98))
    return blend(pixels, rgb(tone), glints)


def jelly_paint(u, v):
    paint = pearl_paint(u, v, "D95885", "FFC592")
    edge = np.exp(-((v - .39 - .012 * np.cos(TAU * 8 * u)) / .105) ** 2)
    paint = blend(paint, rgb("FFDDAB"), edge * .7)
    ribbon = np.exp(-((v - .78 + .04 * np.sin(TAU * (u + .15))) / .145) ** 2)
    paint = blend(paint, rgb("FFAD98"), .3 * ribbon)
    return dust(paint, u, v, seed=8, count=30, regions=((0, 1, .44, .84),))


def puffer_paint(u, v):
    paint = pearl_paint(u, v, "FFE1B4", "FFC366")
    zigzag = .035 * np.cos(TAU * 3 * u + v * 9)
    paint = blend(paint, rgb("ED87AB"), .68 * ramp(v + zigzag, .49, .98))
    paint = blend(paint, rgb("FFF3C7"), 1 - ramp(v + zigzag, .27, .48))
    return dust(paint, u, v, seed=28, count=80, regions=((0, 1, .34, .85),))


def koi_paint(u, v):
    top = .5 + .5 * np.cos(TAU * u)
    paint = blend(rgb("EEDDF3"), rgb("FFF6DB"), ramp(top, .06, .61)) + brush(u, v) * .52
    spots = np.zeros_like(u)
    for a, b, w, h in ((.94, .22, .12, .105), (.12, .39, .126, .10), (.83, .46, .086, .12),
                      (.965, .63, .12, .125), (.15, .76, .09, .071), (.79, .78, .071, .075),
                      (.87, .355, .03, .034), (.69, .58, .023, .027), (.19, .55, .035, .048),
                      (.98, .855, .07, .065)):
        dx = (u - a + .5) % 1 - .5
        dy = v - b
        curl = np.arctan2(dy / h, dx / w)
        edge = np.hypot(dx / w, dy / h) + .14 * np.cos(3 * curl + b * 8) + .075 * np.sin(5 * curl)
        spots = np.maximum(spots, 1 - ramp(edge, .85, .99))
    gold = blend(rgb("D68440"), rgb("FCD58A"), .45 + .36 * top + .1 * np.sin(TAU * (5 * u - 2 * v)))
    paint = blend(paint, gold, spots)
    row = np.floor(v * 16)
    cell_u = (u * 18 + row * .5) % 1 - .5
    scallop = abs(v * 16 % 1 - (.26 + .68 * cell_u ** 2))
    scales = (1 - ramp(scallop, .018, .078)) * ramp(v, .38, .57) * (1 - ramp(v, .81, .96))
    return blend(paint, rgb("DCA984"), scales * .24)


def whale_paint(u, v):
    top = np.cos(TAU * u)
    sky = blend(rgb("423984"), rgb("6465C5"), ramp(top, -.3, .91))
    z = (np.abs(u - .5) - .255) * 2.95
    x = (v - .46) * 1.9
    radius = np.hypot(x, z)
    angle = np.arctan2(z, x)
    fan = np.exp(-1.83 * radius ** 2)
    wave = 2 * angle - 12.8 * radius + .44 * np.sin(11 * x + 9 * z)
    arm = np.exp(-np.sin(wave / 2) ** 2 * 8) * fan
    mist = fan * (.28 + .12 * np.sin(15 * v + 29 * z) + .10 * np.sin(22 * v - 16 * z))
    sky = blend(sky, rgb("A973E5"), mist + .74 * arm)
    sky = blend(sky, rgb("9CDBF7"), .64 * arm * ramp(np.sin(wave / 2 + .91), .58, .99))
    sky = blend(sky, rgb("F8AFFF"), .54 * np.exp(-radius ** 2 * 34))
    sky = dust(sky, u, v, seed=52, count=112, regions=((0, .365, .12, .94), (.635, 1, .10, .96)))
    belly = blend(rgb("C6C6EF"), rgb("F9E9E7"), ramp(-top, .6, .95))
    pleat = .5 + .5 * np.sin(TAU * (8.5 * u + .23 * np.sin(8 * v)))
    belly = blend(belly, rgb("E0C9E5"), .24 * pleat ** 10 * (1 - ramp(v, .62, .87)))
    return blend(sky, belly, 1 - ramp(top + .09 * np.cos(8 * v), -.59, -.42)) + brush(u, v)


def rainbow_paint(u, v):
    shift = .07 * np.sin(TAU * (.48 * u + .1)) - .03
    t = np.clip(v + shift, 0, 1)
    colors = ["777EDB", "A590ED", "E394D6", "FB9DA3", "FDC68E", "FFE6A1"]
    paint = blend(rgb(colors[0]), rgb(colors[1]), ramp(t, .14, .23))
    for i, color in enumerate(colors[2:], 2):
        edge = i / len(colors)
        paint = blend(paint, rgb(color), ramp(t, edge - .027, edge + .027))
    strokes = (.5 + .5 * np.cos(TAU * (6 * v + .23 * u))) ** 8
    return blend(paint, rgb("FFF9E5"), .12 * strokes) + brush(u, v)


def fabric_paint(u, v):
    x, y = 2 * u - 1, 2 * v - 1
    roundness = np.hypot(x * .85, y * .7)
    tone = .5 + .30 * y - .16 * roundness + .055 * np.sin(12 * x + .7 * np.cos(8 * y))
    paint = blend(rgb("D36886"), rgb("FFADAE"), tone + .25)
    noise = .007 * np.sin(TAU * (101 * u + 123 * v)) * np.cos(TAU * (84 * u - 137 * v))
    return paint + noise[..., None] + brush(u, v) * .56


def wood_paint(u, v, *, light=False):
    wave = v + .15 * np.sin(TAU * (.7 * u + .3 * v)) + .036 * np.sin(TAU * (1.9 * u + 2.8 * v))
    bands = .5 + .29 * np.sin(TAU * 8 * wave) + .21 * np.sin(TAU * (21 * wave - .4 * u))
    knot = np.exp(-((u - .64) / .16) ** 2 - ((v - .43) / .14) ** 2)
    grain = .52 + .28 * bands + .07 * knot * np.cos(54 * np.hypot(u - .64, 2 * (v - .43)))
    grain += .045 * np.sin(TAU * (57 * wave + .25 * np.cos(TAU * u)))
    low, high = ("79492D", "D69560") if light else ("643623", "C57D4A")
    return blend(rgb(low), rgb(high), grain) + brush(u, v) * .36


def yarn_paint(u, v, honey):
    theta, phi = TAU * u, math.pi * v
    x, y, z = np.sin(phi) * np.cos(theta), np.sin(phi) * np.sin(theta), -np.cos(phi)
    first = .77 * x + .51 * y + .38 * z
    second = -.42 * x + .34 * y + .84 * z
    patch = ramp(.4 * x - .82 * y + .31 * z + .17 * np.sin(4 * x), -.19, -.166)
    strand1 = .5 + .5 * np.cos(TAU * (11 * first + .23 * np.sin(6 * second)))
    strand2 = .5 + .5 * np.cos(TAU * (12 * second + .13 * np.sin(7 * first)))
    strand = strand1 * patch + strand2 * (1 - patch)
    twist = np.sin(TAU * (100 * u + 91 * v + .3 * np.cos(TAU * 12 * first)))
    tone = .34 + .45 * strand ** .44 + .093 * twist + .08 * patch
    low, high = ("BC713D", "F9C379") if honey else ("BF8645", "FFE2A1")
    return blend(rgb(low), rgb(high), tone) + brush(u, v) * .52


def rope_paint(u, v):
    ridge = .5 + .5 * np.cos(TAU * (31 * v + 1.03 * u) + .2 * np.sin(TAU * 2 * u))
    fibers = np.sin(TAU * (121 * v + 8 * u)) * .045
    return blend(rgb("B69071"), rgb("F2DBB9"), .27 + .6 * ridge ** .7 + fibers)


def palette(folder, sea=True):
    if not sea:
        return {
            "wood": painted(folder, "Caramel | painted wood", "B47855", wood_paint, .77),
            "wood_light": painted(folder, "Honey | painted wood", "C88D64", lambda u, v: wood_paint(u, v, light=True), .79),
            "cream": material("Matte whipped cream", "F7E7CF", .84),
            "cream_dark": material("Biscuit clay", "DBAC88", .78),
            "icing": material("Peach piping", "FFD1BC", .8),
            "rose": material("Guava felt", "E8A2A8", .88),
            "fabric": painted(folder, "Peach pink hand-painted cushion", "F6A2AD", fabric_paint, .87),
            "sisal": painted(folder, "Braided vanilla sisal", "E7D1AC", rope_paint, .85),
            "gold": material("Satin honey brass", "E9AA4C", .44, metal=.61),
            "lightgold": material("Soft butter gold", "F5CB81", .63, metal=.16),
            "dark": material("Bell recess", "5D343D", .89),
            "yarn_01": painted(folder, "Golden wool", "E8A959", lambda u, v: yarn_paint(u, v, True), .89, size=768),
            "yarn_02": painted(folder, "Vanilla gold wool", "F4CC83", lambda u, v: yarn_paint(u, v, False), .89, size=768),
        }
    return {
        "eye": painted(folder, "Painted glossy plum eyes", "38213F", eye_paint, .35, coat=.18, size=192),
        "blush": painted(folder, "Peach watercolor blush", "F7A3A3", blush_paint, .71, size=96),
        "ink": material("Plum bean mouth", "59283F", .57),
        "lip": material("Rose jelly lips and tongue", "F2849E", .43, coat=.12),
        "star": painted(folder, "Hand-painted honey glaze", "FFC457",
                        lambda u, v: pearl_paint(u, v, "E79B36", "FFDB73"), .49, coat=.25),
        "cream": material("Vanilla pearl", "FFF0CB", .55),
        "goldglow": material("Apricot starlight", "FFD079", .43, glow=.66),
        "starlamp": material("Glowing star lantern", "FFF2A5", .38, glow=2.15, coat=.15),
        "amber": material("Caramel jelly fin", "F9A45E", .53, coat=.18),
        "coral": material("Coral pink soft clay", "EA7E8E", .57, coat=.1),
        "jelly": painted(folder, "Translucent peach bell", "F6A297", jelly_paint, .37, alpha=.73, glow=.105, coat=.21),
        "jelly_pink": material("Peach rose gummy", "F585A7", .36, alpha=.86, glow=.12, coat=.2),
        "jelly_gold": material("Apricot gummy", "FFB977", .36, alpha=.84, glow=.14, coat=.24),
        "jelly_rim": material("Softly lit jelly rim", "FFE0A8", .47, glow=.53),
        "seahorse": painted(folder, "Candy-rose clay", "F494B3",
                            lambda u, v: pearl_paint(u, v, "B762CE", "FF93B8"), .56, coat=.16),
        "candy": painted(folder, "Pink sugar | painted candy bands", "EA93B6", candy_paint, .52, coat=.17),
        "aqua": painted(folder, "Ice cyan fin", "8ADAE9",
                        lambda u, v: pearl_paint(u, v, "488ACE", "8CDEEF"), .46, coat=.22),
        "aqua_light": material("Icy cyan piping", "BBE9F4", .54, glow=.12),
        "puffer": painted(folder, "Apricot-lilac dumpling", "F6B384", puffer_paint, .52, glow=.085, coat=.18),
        "spine": material("Custard foam spine", "FFDD99", .56, glow=.13),
        "puffer_fin": material("Lilac jelly fin", "B596E2", .48, coat=.23),
        "koi": painted(folder, "Moon koi gold patches over porcelain", "FFF1DB", koi_paint, .49, coat=.20, size=768),
        "koi_fin": painted(folder, "Ivory | moonlight membrane", "E3D8F8",
                           lambda u, v: pearl_paint(u, v, "ABA6E6", "FFF3D6"), .4, alpha=.86, coat=.22),
        "koi_vein": material("Gold-edged pearly ribbon", "F3D8AE", .45, glow=.18),
        "ocean": painted(folder, "Blue spun sugar", "73B6E7",
                         lambda u, v: pearl_paint(u, v, "5F71C3", "83D5F4"), .48, coat=.22),
        "rainbow": painted(folder, "Hand-painted rainbow fan", "F4A3BC", rainbow_paint, .51, coat=.2),
        "gold": material("Rounded antique gold", "DA9854", .46, metal=.56),
        "pale_gold": material("Polished light gold", "F6C876", .43, metal=.4),
        "wood": painted(folder, "Caramel | painted oak", "AE704D", wood_paint, .72),
        "wood_light": painted(folder, "Honey | painted oak", "C88D64", lambda u, v: wood_paint(u, v, light=True), .72),
        "rope": painted(folder, "Honey-biscuit twine", "E1BD8C", rope_paint, .85),
        "whale": painted(folder, "Painted blue-violet galaxy", "6250B0", whale_paint, .47, glow=.075, coat=.23, size=768),
        "whale_fin": painted(folder, "Violet fin with nebula dust", "9275DC",
                             lambda u, v: dust(pearl_paint(u, v, "5446AE", "BA9CEF"), u, v, seed=31,
                                               count=63, regions=((.08, .91, .09, .91),)), .45, coat=.23),
    }


def candy_paint(u, v):
    paint = pearl_paint(u, v, "A861C6", "F79AB2")
    belly = np.exp(-(((u - .5 + .5) % 1 - .5) / .287) ** 6)
    bands = .5 + .5 * np.cos(TAU * (6.3 * v + .12 * np.sin(TAU * u)))
    milk = .76 * ramp(bands, .44, .77) * belly * ramp(v, .04, .16) * (1 - ramp(v, .60, .72))
    return blend(paint, rgb("FFE4BD"), milk)


FAN = [(-.25, .015), (.12, .19), (.34, .39), (.61, .49), (.76, .36),
       (.68, .21), (.76, .18), (.83, -.02), (.68, -.15), (.70, -.31),
       (.50, -.38), (.31, -.27), (.10, -.12)]
FLIPPER = [(-.25, .16), (-.04, .28), (.29, .26), (.57, .11), (.60, -.11),
           (.36, -.25), (.04, -.20), (-.24, -.065)]


def star_fish(root, p):
    pillow(root, "Pillowy five-point honey body", (0, 0, 0), star_outline(1.16, inner=.66, turn=.11, detail=3),
           .52, p["star"], rings=8)
    fin(root, "Apricot fan tail", (.89, .18, -.075), FAN, p["amber"], thickness=.135, origin=(.31, .04))
    fin(root, "Left flipper", (-.77, -.035, -.30),
        [(-x, z - .20 * x) for x, z in FLIPPER], p["amber"], thickness=.075)
    fin(root, "Right flipper", (.53, -.325, -.31), [(x, z - .32 * x) for x, z in FLIPPER],
        p["amber"], thickness=.093)
    for sign in (-1, 1):
        eye(root, (sign * .286, -.488, .13), Vector((sign * .17, -.98, .02)), .177, p)
        cheeks(root, (sign * .485, -.444, -.089), Vector((sign * .28, -.96, 0)), .112, p)
    bean_mouth(root, (0, -.517, -.122), FRONT, .145, p)
    star(root, "Tiny star shine", (-.245, -.450, .55), .128, p["cream"], turn=.20, thickness=.023)
    oval(root, "Cream paint fleck", (.01, -.477, .51), .024, .032, .009, p["cream"], sides=8, rings=4)
    sweep(root, "Painted tail leading edge", interpolated([(.97, .06, -.02, 0),
          (1.20, .072, .13, .019), (1.41, .092, .27, .021), (1.51, .151, .34, 0)], 2),
          p["goldglow"], sides=5)


def peach_jelly(root, p):
    profile = [(0, -.29), (.28, -.25), (.56, -.285), (.75, -.395), (.89, -.355), (.97, -.23),
               (.985, -.10), (.95, .08), (.87, .275), (.74, .45), (.54, .61), (.28, .73), (0, .755)]

    def bell(radius, z, a):
        scallop = .065 * math.exp(-((z + .32) / .14) ** 2) * math.cos(8 * a + .2)
        width = radius * (1 + scallop * .72 + .035 * math.cos(2 * a))
        return (width * math.cos(a), .80 * width * math.sin(a), z + scallop * radius)

    sections = [[bell(r, z, TAU * j / count) for j in range(count)]
                for r, z in profile for count in [28 if r else 1]]
    ring_mesh(root, "Semi-transparent scalloped peach bell", sections, p["jelly"])
    rim = [(*bell(.945, -.291, TAU * j / 36), .022, .018) for j in range(36)]
    sweep(root, "Luminous gelatin hem", rim, p["jelly_rim"], sides=5, axis=UP, cyclic=True)
    seed = star(root, "Little star visible inside the bell", (-.07, -.145, .352), .21, p["starlamp"], turn=-.18)
    seed.rotation_euler.z = .13
    for name, stroke, mat in (
        ("Rose tentacle, left", [(-.55, -.155, -.23, .16), (-.64, -.14, -.54, .165), (-.82, -.06, -.73, .143),
                                (-.91, -.01, -.94, .122), (-.78, -.055, -1.08, .105), (-.61, -.11, -.982, .072),
                                (-.59, -.135, -.893, 0)], "jelly_pink"),
        ("Apricot tentacle, middle", [(0, -.20, -.24, .18), (-.06, -.23, -.55, .163),
                                      (.08, -.28, -.84, .129), (.03, -.29, -1.10, .131),
                                      (-.16, -.31, -1.22, .117), (-.296, -.35, -1.123, .074),
                                      (-.281, -.38, -1.03, 0)], "jelly_gold"),
        ("Rose tentacle, right", [(.47, .13, -.24, .178), (.55, .09, -.55, .16), (.725, .03, -.74, .148),
                                 (.87, -.012, -.966, .126), (.73, -.07, -1.10, .10), (.596, -.12, -1.027, .069),
                                 (.594, -.15, -.936, 0)], "jelly_pink"),
        ("Small tentacle behind", [(-.21, .43, -.24, .126), (-.19, .44, -.49, .11), (.0, .46, -.72, .078),
                                   (.19, .37, -.83, .06), (.25, .33, -.73, 0)], "jelly_gold"),
    ):
        sweep(root, name, interpolated(stroke, 2 if name.startswith("Small") else 3), p[mat], sides=7)
    for sign in (-1, 1):
        eye(root, (sign * .295, -.729, .047), Vector((sign * .23, -.972, .01)), .139, p)
        cheeks(root, (sign * .486, -.671, -.125), Vector((sign * .45, -.883, -.01)), .110, p)
    bean_mouth(root, (0, -.793, -.124), FRONT, .113, p)


def candy_seahorse(root, p):
    center, size = (-.235, -.006, .69), (.56, .43, .55)
    sphere(root, "Candy-pink head", center, size, p["seahorse"], sides=22, stacks=11)
    neck = [( .04, .03,  .76, .215, .25), (.094, .026, .49, .205, .223),
            (.068, .022, .285, .253, .297), (-.015, .023, .038, .289, .365),
            (.094, .015, -.211, .245, .318), (.33, .008, -.387, .183, .202)]
    curl = []
    for t in steps(21):
        angle = 1.21 - 6.9 * t
        radius = .52 * (1 - .83 * t)
        thickness = .16 * (1 - .91 * t) ** .88 if t < 1 else 0
        curl.append((.274 + radius * math.cos(angle), .012 + .088 * t,
                     -.913 + radius * math.sin(angle), thickness * .86, thickness))
    sweep(root, "Candy-striped belly with continuous curled tail", [*interpolated(neck, 2), *curl],
          p["candy"], sides=12)
    # The short raised snout and curved neck keep the seahorse silhouette readable.
    muzzle = [(-.49, -.064, .647, .23, .228), (-.65, -.105, .582, .198, .177),
              (-.83, -.185, .570, .129, .118), (-.908, -.220, .589, .078, .086),
              (-.952, -.237, .595, 0, 0)]
    sweep(root, "Rounded curved snout", interpolated(muzzle, 2), p["seahorse"], sides=11)
    bean_mouth(root, (-.906, -.241, .593), Vector((-.82, -.57, .06)).normalized(), .105, p, pucker=True)
    for yaw in (-.61, -2.12):
        point, normal = ellipsoid_point(center, size, yaw, .14)
        eye(root, point, normal, .153, p)
        point, normal = ellipsoid_point(center, size, yaw + .29 * (-1 if yaw < -1.5 else 1), -.28)
        cheeks(root, point, normal, .087, p)
    fin(root, "Scalloped ice-cyan dorsal fin", (.304, .126, .095),
        [(-.104, .38), (.204, .42), (.37, .32), (.36, .20), (.48, .155), (.50, .018),
         (.39, -.095), (.348, -.238), (.173, -.31), (-.08, -.147)],
        p["aqua"], thickness=.09, origin=(.21, .06))
    for sign in (-1, 1):
        fin(root, "Side petal fin", (.16, sign * .23, .249), [(x * .55, z * .70) for x, z in FLIPPER],
            p["aqua"], thickness=.075)
    crest = [(-.46, .056, 1.075), (-.23, .061, 1.238), (-.04, .060, 1.188), (.137, .063, 1.062),
             (.237, .067, .897), (.273, .079, .740)]
    for i, position in enumerate(crest):
        radius = (.112, .139, .143, .133, .119, .093)[i]
        sphere(root, "Round blue crest", position, (radius, .130, radius * 1.12), p["aqua"], sides=8, stacks=4)


def glow_puffer(root, p):
    center, size = (0, 0, 0), (.886, .775, .817)
    sphere(root, "Inflated apricot dumpling", center, size, p["puffer"], sides=24, stacks=13)
    round_face(root, center, size, -.51, .158, p, pucker=True, pitch=.15, spread=.37)
    fin(root, "Short lilac propeller tail", (.86, .18, .025), [(x * .69, z * .83) for x, z in FAN],
        p["puffer_fin"], thickness=.105, origin=(.23, .01))
    for sign in (-1, 1):
        fin(root, "Little lilac swim fin", (.39, sign * .59, -.24),
            [(x * .59, z * .62 - x * .19) for x, z in FLIPPER], p["puffer_fin"], thickness=.082)
    placements = [(yaw, pitch) for pitch, yaws in ((.87, (-1.60, -.89, -.10, .67, 1.52, 2.39, 3.04)),
                                                   (.32, (.51, 1.39, 2.36, -2.64, -1.87)),
                                                   (-.47, (.62, 1.44, 2.65, -2.68, -1.63))) for yaw in yaws]
    for i, (yaw, pitch) in enumerate(placements):
        tip, normal = ellipsoid_point(center, size, yaw, pitch)
        base = tip - normal * .050
        length = .17 + .065 * (.5 + .5 * math.sin(i * 2.3))
        outline = [(0, .084), (.43, .085), (.83, .042), (1, 0)]
        sweep(root, "Soft custard spike", [(*(base + normal * length * fraction), radius)
                                           for fraction, radius in outline], p["spine"], sides=6, axis=UP)
    for yaw, pitch, size_star in ((.31, .38, .114), (-1.54, .52, .087), (.54, -.1, .062)):
        point, normal = ellipsoid_point(center, size, yaw, pitch)
        star(root, "Shining sugar star", point + normal * .012, size_star, p["goldglow"],
             normal=normal, thickness=.028, turn=yaw)


def body_section(rows, x):
    for i, (left, right) in enumerate(zip(rows, rows[1:])):
        if x <= right[0]:
            prior, following = rows[max(0, i - 1)], rows[min(len(rows) - 1, i + 2)]
            t = min(1, max(0, (x - left[0]) / (right[0] - left[0])))
            before, after = (right[0] - left[0]) / (right[0] - prior[0]), (right[0] - left[0]) / (following[0] - left[0])
            return tuple((2 * t ** 3 - 3 * t ** 2 + 1) * b + (t ** 3 - 2 * t ** 2 + t) * (c - a) * before
                         + (-2 * t ** 3 + 3 * t ** 2) * c + (t ** 3 - t ** 2) * (d - b) * after
                         for a, b, c, d in zip(prior[1:], left[1:], right[1:], following[1:]))
    return rows[-1][1:]


def body_point(rows, x, angle):
    y, z, width, height = body_section(rows, x)
    return Vector((x, y + width * math.sin(angle), z + height * math.cos(angle)))


def body_surface(rows, x, angle):
    pos = body_point(rows, x, angle)
    along = body_point(rows, x + .001, angle) - body_point(rows, x - .001, angle)
    around = body_point(rows, x, angle + .001) - body_point(rows, x, angle - .001)
    return pos, along.cross(around).normalized()


def fish_body(root, name, rows, mat, *, sides=24, detail=2):
    stations = [a[0] + (b[0] - a[0]) * i / detail for a, b in zip(rows, rows[1:]) for i in range(detail)]
    stations.append(rows[-1][0])
    rings = [[body_point(rows, x, TAU * j / count) for j in range(count)] for i, x in enumerate(stations)
             for count in [1 if i in (0, len(stations) - 1) else sides]]
    values = [(x - stations[0]) / (stations[-1] - stations[0]) for x in stations]
    return ring_mesh(root, name, rings, mat, positions=values)


def moon_koi(root, p):
    rows = [(-1.13, -.24, .19, 0, 0), (-1.03, -.207, .204, .275, .294),
            (-.80, -.115, .228, .437, .478), (-.44, -.022, .231, .478, .499),
            (-.05, .095, .231, .388, .406), (.36, .182, .12, .283, .288),
            (.70, .197, -.103, .155, .195), (.99, .102, -.319, .108, .128),
            (1.19, .064, -.366, 0, 0)]
    fish_body(root, "Cream porcelain body painted with gold blotches", rows, p["koi"], sides=22)
    fin(root, "Long flowing upper tail veil", (1.235, .046, -.235),
        [(-.32, -.17), (.09, -.11), (.28, .061), (.57, .39), (.88, .51), (1.04, .401),
         (.85, .28), (.87, .16), (.68, .018), (.44, -.126), (.10, -.22), (-.26, -.25)],
        p["koi_fin"], thickness=.085, origin=(.30, .028))
    fin(root, "Long flowing lower tail veil", (1.251, .010, -.387),
        [(-.27, .095), (.05, -.03), (.23, -.13), (.51, -.428), (.81, -.47), (.67, -.66),
         (.42, -.62), (.16, -.44), (.18, -.57), (.024, -.491), (-.122, -.296), (-.228, -.039)],
        p["koi_fin"], thickness=.089, origin=(.20, -.25))
    for points in (
        [(1.034, .013, -.314, 0), (1.39, -.019, -.258, .018), (1.732, -.003, -.062, .018),
         (2.023, .033, .119, .013), (2.213, .039, .199, 0)],
        [(1.055, -.04, -.363, 0), (1.387, -.067, -.54, .015), (1.616, -.074, -.752, .016),
         (1.881, -.011, -.906, .013), (2.042, .014, -.876, 0)],
    ):
        sweep(root, "Golden paint on the flowing veil", interpolated(points, 2), p["koi_vein"], sides=5)
    fin(root, "Cream dorsal sail", (.102, .11, .536),
        [(-.527, -.09), (-.28, .214), (-.076, .272), (.17, .136), (.43, -.08), (.53, -.209), (-.14, -.16)],
        p["koi_fin"], thickness=.057)
    for sign in (-1, 1):
        point, normal = body_surface(rows, -.925, sign * 1.14)
        eye(root, point, normal, .137, p)
        point, normal = body_surface(rows, -.754, sign * 1.85)
        cheeks(root, point, normal, .104, p)
        fin(root, "Long pearl pectoral fin", (-.33, sign * .397, .001),
            [(-.27, .169), (-.05, .148), (.17, .051), (.47, -.241), (.4, -.323), (.081, -.255), (-.15, -.067)],
            p["koi_fin"], thickness=.063)
        sweep(root, "Tiny koi whisker", interpolated([(-1.045, -.24 + sign * .119, .096, .024),
              (-1.137, -.24 + sign * .201, .023, .025), (-1.259, -.24 + sign * .236, .035, .018),
              (-1.316, -.24 + sign * .250, .088, 0)], 2), p["koi_vein"], sides=6)
    bean_mouth(root, (-1.123, -.253, .093), Vector((-.966, -.21, -.15)).normalized(), .102, p)
    point, normal = body_surface(rows, -.875, -.495)
    star(root, "Gilded forehead mark", point + normal * .010, .115, p["goldglow"], normal=normal, turn=.31, thickness=.024)


def rainbow_lanternfish(root, p):
    center, size = (-.07, 0, -.255), (.849, .685, .724)
    sphere(root, "Blue sugar lanternfish body", center, size, p["ocean"], sides=24, stacks=12)
    round_face(root, center, size, -.48, .158, p, pitch=.10)
    fin(root, "Rainbow tail fan", (.732, .151, -.205), [(x * .98, z * 1.36) for x, z in FAN],
        p["rainbow"], thickness=.125, origin=(.31, .076))
    fin(root, "Tall scalloped rainbow sail", (.21, .15, .350),
        [(-.311, -.18), (-.11, .30), (.023, .45), (.211, .41), (.209, .22),
         (.374, .238), (.465, .118), (.41, .01), (.491, -.039), (.490, -.161), (.252, -.23)],
        p["rainbow"], thickness=.084, origin=(.10, .025))
    for sign in (-1, 1):
        fin(root, "Rainbow swimming fan", (.26, sign * .558, -.428),
            [(x * .73, z * .84 - x * .24) for x, z in FLIPPER], p["rainbow"], thickness=.084)
    lure = [(-.43, -.177, .352, .093), (-.385, -.204, .597, .077), (-.462, -.264, .829, .062),
            (-.638, -.345, .982, .053), (-.862, -.415, .995, .051), (-1.015, -.466, .87, .044),
            (-1.031, -.507, .734, .036), (-1.047, -.522, .660, .026)]
    sweep(root, "Curled lantern fishing rod", interpolated(lure, 2), p["pale_gold"], sides=8)
    star(root, "Amber rim of the suspended little star", (-1.048, -.526, .52), .212, p["gold"], turn=-.11)
    star(root, "Emitting little star light", (-1.048, -.584, .52), .172, p["starlamp"], turn=-.11)
    for yaw, pitch, size_star in ((.40, .21, .090), (.55, .42, .056), (-1.72, .24, .065)):
        point, normal = ellipsoid_point(center, size, yaw, pitch)
        star(root, "Star freckles", point + .01 * normal, size_star, p["aqua_light"], normal=normal,
             turn=yaw * .8, thickness=.019)


def rounded_box(parent, name, center, size, bevel, mat, *, segments=3):
    coords = [tuple(center[i] + sign[i] * size[i] / 2 for i in range(3)) for sign in
              ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1),
               (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    faces = [(3, 2, 1, 0), (4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
    obj = mesh(parent, name, coords, faces, mat)
    rounding = obj.modifiers.new("Hand-rounded clay edges", 'BEVEL')
    rounding.width = min(bevel, .45 * min(size))
    rounding.segments = segments
    activate(obj)
    bpy.ops.object.modifier_apply(modifier=rounding.name)
    normals = obj.modifiers.new("Smooth broad surfaces", 'WEIGHTED_NORMAL')
    normals.weight = 40
    bpy.ops.object.modifier_apply(modifier=normals.name)
    uv = obj.data.uv_layers.new(name="Painted grain")
    for poly in obj.data.polygons:
        side = max(range(3), key=lambda i: abs(poly.normal[i]))
        across, up = ((1, 2), (0, 2), (0, 1))[side]
        for loop in poly.loop_indices:
            co = obj.data.vertices[obj.data.loops[loop].vertex_index].co
            uv.data[loop].uv = ((co[across] - center[across]) / size[across] + .5,
                                (co[up] - center[up]) / size[up] + .5)
    return obj


def lid_arch(angle, offset=0):
    return (-(.672 + offset) * math.cos(angle), .798 + (.574 + offset) * math.sin(angle))


def sunken_chest(root, p):
    rounded_box(root, "Round caramel oak chest", (0, 0, .396), (2.06, 1.34, .79), .165, p["wood"])
    rounded_box(root, "Thin lid shadow seam", (0, 0, .779), (2.035, 1.348, .098), .043, p["ink"], segments=2)
    arch_points = [lid_arch(a) for a in (math.pi * t for t in steps(16))]
    arch_points.extend(((.645, .754), (-.645, .754)))
    sections = []
    for x, factor in ((-1.055, .915), (-1.014, .981), (-.925, 1), (.925, 1), (1.014, .981), (1.055, .915)):
        sections.append([(x, y * factor, .774 + (z - .774) * factor) for y, z in arch_points])
    ring_mesh(root, "Barrel lid with rounded edges", sections, p["wood_light"],
              planar_uv=lambda point: (.5 + point[0] / 2.11,
                                       math.atan2((point[2] - .798) / .574, -point[1] / .672) / math.pi))
    for x in (-.699, .699):
        for sign in (-1, 1):
            rounded_box(root, "Gold binding plate", (x, sign * .661, .429), (.14, .052, .649),
                        .022, p["gold"], segments=1)
        track = []
        for t in steps(12):
            angle = math.pi * t
            y, z = lid_arch(angle, .011)
            # Beveled rectangular profile, long edge follows the barrel lid.
            track.append([(x + u, y - w * math.cos(angle), z + w * math.sin(angle))
                          for u, w in ((-.079, -.018), (.079, -.018), (.084, -.007), (.084, .017),
                                       (.064, .028), (-.064, .028), (-.084, .017), (-.084, -.007))])
        ring_mesh(root, "Gold strap across the curved lid", track, p["gold"])
    for z, span in ((.266, .565), (.518, .561)):
        for sign in (-1, 1):
            sweep(root, "Front plank join", [(-span, sign * .667, z, 0), (-span + .07, sign * .673, z, .012),
                  (span - .07, sign * .673, z, .012), (span, sign * .667, z, 0)], p["ink"], sides=5)
    for at in (.225, .405, .605, .794):
        y, z = lid_arch(math.pi * at, .003)
        sweep(root, "Lid plank join", [(-.665, y, z, 0), (-.60, y, z, .009), (.60, y, z, .009),
                                      (.665, y, z, 0)], p["ink"], sides=5)
    rounded_box(root, "Lock mounting plate", (0, -.686, .771), (.355, .085, .374), .071, p["gold"], segments=1)
    shackle = [( .138 * math.cos(a), -.770, .623 + .211 * math.sin(a), .040)
               for a in (math.pi * t for t in steps(10))]
    sweep(root, "Round padlock shackle", shackle, p["pale_gold"], sides=8)
    rounded_box(root, "Puffy golden padlock", (0, -.796, .575), (.326, .149, .265), .075, p["pale_gold"], segments=2)
    oval(root, "Round keyhole", (0, -.871, .602), .039, .040, .006, p["ink"], sides=10)
    oval(root, "Keyhole stem", (0, -.872, .554), .020, .040, .006, p["ink"], sides=8)
    tie_path = [(.385 + .058 * math.sin(math.pi * t), *lid_arch(math.pi * t, .041), .034)
                for t in steps(17)]
    trail = [(.385, -.713, .815, .034), (.365, -.722, .730, .036), (.376, -.724, .614, .034),
             (.468, -.736, .550, .039),
             (.507, -.784, .514, .043), (.428, -.806, .483, .035), (.370, -.765, .458, .020),
             (.424, -.735, .422, 0)]
    sweep(root, "Twine loop over the lid", tie_path, p["rope"], sides=7, axis=(1, 0, 0))
    sweep(root, "Twine knot holding the sea star", interpolated(trail, 2), p["rope"], sides=7)
    star(root, "Coral sea star tied to the chest", (.493, -.774, .405), .242, p["coral"], turn=-.23,
         thickness=.082, detail=2)
    star(root, "Gold center of the sea star", (.493, -.854, .406), .065, p["cream"],
         turn=-.23, thickness=.012)


def crown(root, p, center):
    cx, cy, cz = center
    sections = []
    for radius, h, slope in ((.255, .012, 0), (.29, .042, 0), (.316, .177, .45),
                              (.315, .221, 1), (.288, .219, 1), (.239, .051, .0)):
        ring = []
        for i in range(25):
            angle = TAU * i / 25
            peak = (.5 + .5 * math.cos(5 * (angle + math.pi / 2))) ** 2.5
            z = cz + h + slope * .18 * peak
            ring.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle), z))
        sections.append(ring)
    ring_mesh(root, "Five rounded points of the little gold crown", sections, p["pale_gold"], cyclic=True)
    star(root, "Light on the crown", (cx - .012, cy - .315, cz + .136), .116, p["starlamp"], thickness=.022)


def galaxy_whale(root, p):
    rows = [(-1.371, -.129, -.034, 0, 0), (-1.273, -.108, -.014, .376, .394),
            (-1.077, -.079, .009, .664, .677), (-.74, -.046, .042, .806, .806),
            (-.25, -.009, .073, .846, .795), (.26, .015, .105, .702, .663), (.73, .044, .147, .487, .454),
            (1.08, .089, .242, .307, .306), (1.419, .158, .449, .219, .249),
            (1.664, .204, .613, .164, .171), (1.785, .229, .655, 0, 0)]
    fish_body(root, "Round whale body with hand-painted galaxy and vanilla belly", rows, p["whale"], sides=20)
    fin(root, "Near crescent fluke", (1.678, .067, .679),
        [(-.22, -.13), (.063, -.178), (.247, -.124), (.47, .025), (.64, .212),
         (.63, .405), (.463, .33), (.308, .266), (.076, .096), (-.184, .103)],
        p["whale_fin"], thickness=.110, normal=Vector((.27, -.81, .52)).normalized(), origin=(.217, .087))
    fin(root, "Far crescent fluke", (1.636, .270, .744),
        [(-.20, -.105), (-.085, .181), (-.20, .416), (-.37, .561), (-.35, .69),
         (-.151, .641), (.088, .50), (.265, .253), (.271, .030), (.128, -.111)],
        p["whale_fin"], thickness=.099, normal=Vector((-.146, -.685, .714)).normalized(), origin=(.035, .202))
    for sign in (-1, 1):
        point, normal = body_surface(rows, -1.15, sign * 1.29)
        eye(root, point + normal * .008, normal, .151, p)
        point, normal = body_surface(rows, -.974, sign * 1.73)
        cheeks(root, point, normal, .135, p)
        fin(root, "Rounded purple whale flipper", (-.388, sign * .671, -.449),
            [(-.276, .210), (.068, .204), (.326, .056), (.573, -.226), (.520, -.378),
             (.30, -.391), (.050, -.199), (-.146, -.013)],
            p["whale_fin"], thickness=.118, normal=Vector((.09, -.984, .149)).normalized(),
            origin=(.132, -.069))
    point, normal = body_surface(rows, -1.320, -2.62)
    bean_mouth(root, point, normal, .137, p)
    crown(root, p, (-.64, -.046, .824))
    for x, a in ((-.49, -1.10), (.37, 1.10)):
        pos, normal = body_surface(rows, x, a)
        star(root, "Golden star over the nebula", pos + .009 * normal, .098, p["goldglow"],
             turn=.39, normal=normal, thickness=.019)


def closed_outline(points, cuts):
    expanded = [points[-1], *points, points[0], points[1]]
    return interpolated(expanded, cuts)[cuts:cuts * (len(points) + 1)]


def cloud_cushion(root, p):
    outline = closed_outline([(-.99, -.54), (-1.23, -.365), (-1.348, -.121), (-1.278, .133),
              (-1.07, .335), (-.84, .343), (-.758, .307), (-.745, .536), (-.574, .744),
              (-.326, .824), (-.073, .771), (.123, .566), (.31, .643), (.523, .587),
              (.70, .431), (.745, .296), (.951, .338), (1.172, .23), (1.312, .033),
              (1.315, -.211), (1.163, -.438), (.916, -.573), (.54, -.603),
              (.096, -.625), (-.42, -.626), (-.758, -.615)], 2)
    pillow(root, "Deep peach-pink cloud cushion", (0, 0, .355), outline, .355, p["fabric"],
           normal=UP, axis_u=(1, 0, 0))
    seam = [(.925 * x, .925 * y, .456, .017) for x, y in outline]
    sweep(root, "Hand-sewn tonal cloud piping", seam, p["icing"], sides=5, axis=UP, cyclic=True)
    star(root, "Soft embroidered vanilla star", (-.19, -.058, .691), .158, p["icing"], normal=UP,
         turn=-.24, thickness=.016)
    for points in ([(-.76, -.283, .624, 0), (-.712, -.260, .636, .011), (-.673, -.232, .645, 0)],
                   [(-.66, -.325, .624, 0), (-.606, -.298, .639, .011), (-.567, -.271, .650, 0)]):
        sweep(root, "Little diagonal fabric stitches", points, p["icing"], sides=5)


def deck(parent, name, center, outline, profile, mat):
    x, y, z = center
    rings = [[(x + u * size, y + v * size, z + height) for u, v in outline] for height, size in profile]
    return ring_mesh(parent, name, rings, mat,
                     planar_uv=lambda point: (.5 + (point[0] - x) / 2.4, .5 + (point[1] - y) / 2.4))


def star_cat_tree(root, p):
    oval_foot = [(x, .78 * y) for x, y in circle(.9, .9, 24)]
    deck(root, "Caramel pedestal", (0, 0, 0), oval_foot,
         [(0, .91), (.025, .986), (.134, 1), (.174, .924)], p["wood"])
    deck(root, "Soft cream foot mat", (0, 0, .151), oval_foot,
         [(0, .91), (.049, .965), (.13, .92), (.144, .87)], p["cream"])
    sweep(root, "Broad caramel trunk", [(-.294, .093, .227, .207, .212), (-.304, .10, .297, .222, .222),
          (-.325, .107, .506, .185, .184), (-.336, .126, 1.05, .160, .165),
          (-.319, .141, 1.621, .150, .158), (-.297, .153, 2.116, .181, .182)],
          p["wood_light"], sides=14)
    lathe(root, "Vanilla sisal scratch column", (.40, -.18, 0),
          [(.247, .179), (.293, .191), (.355, .175), (.932, .156), (1.0, .166), (1.033, .15)],
          p["sisal"], sides=14)
    step_outline = [(.90 * x, .77 * y) for x, y in circle(.605, .605, 18)]
    deck(root, "Caramel lower step", (.383, -.205, .984), step_outline,
         [(0, .861), (.028, .987), (.111, 1), (.154, .909)], p["wood_light"])
    deck(root, "Cream stepping cushion", (.383, -.205, 1.096), step_outline,
         [(0, .89), (.044, .943), (.106, .88), (.118, .82)], p["cream"])
    star(root, "Peach patch on the lower step", (.538, -.415, 1.209), .129, p["rose"],
         normal=UP, turn=.40, thickness=.012)
    top_outline = star_outline(.83, inner=.68, turn=.53, detail=2)
    deck(root, "Five-point caramel perch", (-.296, .148, 2.058), top_outline,
         [(0, .870), (.047, .990), (.173, 1.0), (.223, .932)], p["wood"])
    deck(root, "Thick five-point whipped cream cushion", (-.296, .148, 2.218), top_outline,
         [(0, .927), (.062, .969), (.163, .923), (.192, .828)], p["cream"])
    sweep(root, "Hanging string for the felt star toy", [(-.68, -.306, 2.166, .022), (-.702, -.325, 1.975, .019),
          (-.724, -.346, 1.821, .017), (-.744, -.359, 1.701, .016)], p["cream_dark"], sides=6)
    star(root, "Dangling felt star toy", (-.744, -.359, 1.601), .181, p["lightgold"], turn=.22)


def bell_yarn(root, p, version):
    radius = .292 if version == 1 else .253
    sphere(root, "Warm gold hand-painted wound wool", (0, 0, 0), (radius, radius, radius * .982),
           p[f"yarn_0{version}"], sides=22, stacks=11)
    q = -1 if version == 1 else 1
    anchor, normal = ellipsoid_point((0, 0, 0), (radius, radius, radius * .982), .29 * q, .40)
    center = anchor + normal * .006
    across, up = basis(normal)
    rotation = Matrix((across, -normal, up)).transposed()
    sphere(root, "Inset satin gold jingle bell", center, (.097, .062, .093), p["gold"],
           sides=12, stacks=5, axes=rotation)
    line = [center + across * (t * .068) + up * (-.035 - .013 * t ** 2)
            + normal * (.017 + .037 * (1 - t ** 2)) for t in (-1, -.65, -.32, 0, .32, .65, 1)]
    sweep(root, "Dark crescent in the bell", [(*point, radius) for point, radius in zip(
          line, (0, .010, .011, .011, .011, .010, 0))], p["dark"], sides=5)
    oval(root, "Tiny golden bell tab", center + up * .081 + normal * .007, .037, .029,
         .021, p["lightgold"], normal=normal, sides=10)


SEA_ASSETS = (
    ("fish_star", "小星鱼", star_fish, (-.21, -1, .24), "DBBFD9"),
    ("fish_peach_jelly", "蜜桃水母", peach_jelly, (-.14, -1, .19), "C2B8DF"),
    ("fish_candy_seahorse", "糖果海马", candy_seahorse, (-.43, -1, .15), "D5CCE7"),
    ("fish_glow_puffer", "荧光团子豚", glow_puffer, (-.25, -1, .23), "D8BDDB"),
    ("fish_moon_koi", "月光锦鲤", moon_koi, (-.52, -1, .28), "B8BBDF"),
    ("fish_rainbow_lantern", "彩虹灯笼鱼", rainbow_lanternfish, (-.24, -1, .20), "D6C5E1"),
    ("fish_sunken_chest", "沉星宝箱", sunken_chest, (-.50, -1, .45), "C3BAD9"),
    ("fish_galaxy_whale", "银河胖胖鲸", galaxy_whale, (-.58, -1, .28), "B0AED4"),
)


def scene_named(label, initial=None):
    scene = initial if initial else bpy.data.scenes.new(label)
    scene.name = label
    scene.unit_settings.system = 'METRIC'
    scene.render.image_settings.color_mode = 'RGB'
    bpy.context.window.scene = scene
    return scene


def triangle_count(parts):
    result = 0
    for obj in parts:
        obj.data.calc_loop_triangles()
        result += len(obj.data.loop_triangles)
    return result


def points_in_world(parts):
    bpy.context.view_layer.update()
    return [obj.matrix_world @ vertex.co for obj in parts for vertex in obj.data.vertices]


def binary_triangle_count(path):
    with path.open("rb") as src:
        magic, version, length = struct.unpack("<4sII", src.read(12))
        if magic != b'glTF' or version != 2 or length != path.stat().st_size:
            raise ValueError(f"Invalid GLB export: {path}")
        size, kind = struct.unpack("<I4s", src.read(8))
        if kind != b"JSON":
            raise ValueError(f"No GLB JSON chunk: {path}")
        data = json.loads(src.read(size))
    total = 0
    pending = list(data["scenes"][data.get("scene", 0)]["nodes"])
    while pending:
        node = data["nodes"][pending.pop()]
        pending.extend(node.get("children", []))
        if "mesh" not in node:
            continue
        for primitive in data["meshes"][node["mesh"]]["primitives"]:
            if primitive.get("mode", 4) != 4:
                raise ValueError(f"Expected triangle mesh in {path}")
            count = data["accessors"][primitive["indices"]]["count"]
            if count % 3:
                raise ValueError(f"Invalid triangle index count in {path}")
            total += count // 3
    return total


def export_asset(directory, key, label, roots, limit):
    objects = [obj for root in roots for obj in [root, *root.children_recursive]]
    parts = [obj for obj in objects if obj.type == 'MESH']
    expected = triangle_count(parts)
    for obj in parts:
        if any(tri.area <= 1e-10 for tri in obj.data.loop_triangles):
            raise ValueError(f"{key}: mesh {obj.name} contains a zero-area triangle")
    if not 0 < expected <= limit:
        detail = sorted([(triangle_count([obj]), obj.name) for obj in parts], reverse=True)
        raise ValueError(f"{key}: {expected} triangles exceeds {limit}. {detail}")
    if len(roots) == 1:
        root = roots[0]
        root["asset_name"], root["triangle_count"] = label, expected
    points = points_in_world(parts)
    glb = directory / f"{key}.glb"
    activate(*objects)
    result = bpy.ops.export_scene.gltf(filepath=str(glb), export_format='GLB', use_selection=True,
                                      use_active_scene=True, export_extras=True, export_animations=False,
                                      export_yup=True)
    if result != {'FINISHED'}:
        raise ValueError(f"GLB export failed: {glb}")
    actual = binary_triangle_count(glb)
    if actual != expected:
        raise ValueError(f"{glb}: expected {expected} triangles, exported {actual}")
    dimensions = [round(max(v[i] for v in points) - min(v[i] for v in points), 4) for i in (0, 1, 2)]
    print(f"VERIFIED {key}: {actual} / {limit} triangles", flush=True)
    return {"file": glb.name, "name": label, "triangles": actual, "limit": limit,
            "blender_width_depth_height_m": dimensions}


def setup_studio(scene, parts, camera, resolution, backdrop, practicals, samples, *, floating=False):
    bounds = points_in_world(parts)
    center, rotation, span = studio(scene, bounds, camera, resolution, backdrop, practicals, samples)
    scene.view_settings.view_transform = "Khronos PBR Neutral"
    scene.view_settings.exposure = -1.22
    if floating:
        floor = next(obj for obj in scene.objects if obj.name.startswith("Product backdrop"))
        floor.location.z -= span * .084
    bpy.ops.object.select_all(action="DESELECT")
    return center, rotation, span


def save_pack(scene, view, directory, name, report):
    bpy.context.window.scene = scene
    center, rotation, span = view
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                space = area.spaces.active
                space.shading.color_type = 'MATERIAL'
                space.overlay.show_floor = space.overlay.show_axis_x = space.overlay.show_axis_y = False
                space.overlay.show_extras = False
                space.region_3d.view_perspective = 'ORTHO'
                space.region_3d.view_rotation = rotation
                space.region_3d.view_location = center
                space.region_3d.view_distance = span * 1.8
    bpy.ops.wm.save_as_mainfile(filepath=str(directory / f"{name}.blend"), compress=True)
    (directory / "mesh_report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n",
                                                 encoding="utf-8")


def render_scene(scene, name, destination):
    bpy.context.window.scene = scene
    scene.render.filepath = str(destination / f"{name}.png")
    bpy.ops.render.render(write_still=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    return bpy.context.scene


def build_sea(directory, folder, renders, size, samples):
    initial = reset()
    p = palette(folder)
    report, scenes = [], []
    for key, label, build, camera, backdrop in SEA_ASSETS:
        scene = scene_named(label, initial if not scenes else None)
        root = group(key, collection(label))
        build(root, p)
        report.append(export_asset(directory, key, label, [root], 2500))
        practicals = {
            "fish_rainbow_lantern": [(-.99, -.68, .56, "FFD78D", 4.5)],
            "fish_peach_jelly": [(-.07, -.28, .34, "FFB087", 2)],
            "fish_glow_puffer": [(.25, -.89, .22, "F7B6CD", 1.6)],
        }
        view = setup_studio(scene, root.children_recursive, camera, (size, round(size * .84)), backdrop,
                            practicals.get(key, []), samples, floating=key != "fish_sunken_chest")
        scenes.append((scene, view, key))

    save_pack(scenes[0][0], scenes[0][1], directory, "star_sea_catches", report)
    if renders:
        for scene, _, key in scenes:
            render_scene(scene, key, renders)


def build_playground(directory, folder, renders, size, samples):
    scene = scene_named("萌宠乐园", reset())
    p = palette(folder, sea=False)
    specs = (
        ("cloud_cushion", "蜜桃粉云朵软垫", cloud_cushion, (-1.43, -.088, 0), -.15),
        ("star_cat_tree", "焦糖木星星猫爬架", star_cat_tree, (1.12, .31, 0), -.10),
        ("gold_bell_yarn_01", "蜜金铃铛毛线球", lambda root, p: bell_yarn(root, p, 1), (.19, -1.0, 0), -.19),
        ("gold_bell_yarn_02", "奶金铃铛毛线球", lambda root, p: bell_yarn(root, p, 2), (.96, -.952, 0), -.26),
    )
    roots, report = [], []
    for key, label, build, layout, yaw in specs:
        root = group(key, collection(label))
        build(root, p)
        report.append(export_asset(directory, key, label, [root], 5000))
        points = points_in_world(root.children_recursive)
        root.location = (layout[0], layout[1], layout[2] - min(point.z for point in points))
        root.rotation_euler.z = yaw
        roots.append(root)
    report.append(export_asset(directory, "pet_playground", "萌宠乐园摆件全套", roots, 5000))
    parts = [obj for root in roots for obj in root.children_recursive]
    view = setup_studio(scene, parts, (-.18, -1, .82), (size * 2, round(size * 1.18)),
                        "E4D2C9", [], samples)
    save_pack(scene, view, directory, "pet_playground", report)
    if renders:
        render_scene(scene, "pet_playground", renders)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=MODELS)
    parser.add_argument("--render", type=Path)
    parser.add_argument("--samples", type=int, default=26)
    parser.add_argument("--size", type=int, default=640)
    filter_group = parser.add_mutually_exclusive_group()
    filter_group.add_argument("--sea-only", action="store_true")
    filter_group.add_argument("--playground-only", action="store_true")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    if args.render:
        args.render.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="star-tide-painted-") as scratch:
        folder = Path(scratch)
        if not args.playground_only:
            sea = args.out / "star_sea_catches"
            sea.mkdir(parents=True, exist_ok=True)
            build_sea(sea, folder, args.render, args.size, args.samples)
        if not args.sea_only:
            pet = args.out / "pet_playground"
            pet.mkdir(parents=True, exist_ok=True)
            build_playground(pet, folder, args.render, args.size, args.samples)


if __name__ == "__main__":
    main()
