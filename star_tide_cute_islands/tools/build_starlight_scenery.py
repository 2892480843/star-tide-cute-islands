"""Build the Star Tide scenery GLBs and editable Blender scenes in metres."""

import argparse
import json
import math
import random
import struct
import sys
import tempfile
import zlib
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Quaternion, Vector


PI, TAU = math.pi, math.tau
ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "art/models/starlight_scenery"
MATERIALS = {}


def linear_color(hex_color):
    srgb = [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4 for c in srgb)


def material(name, color, roughness=.75, glow=0, texture=None, alpha=False, painted=False):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    tint = (*linear_color(color), 1)
    mat.diffuse_color = tint
    shader.inputs["Base Color"].default_value = tint
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Emission Color"].default_value = tint
    shader.inputs["Emission Strength"].default_value = glow
    if glow:
        mat.cycles.emission_sampling = 'NONE'
    if painted:
        layer = mat.node_tree.nodes.new("ShaderNodeVertexColor")
        layer.layer_name = "Clay Color"
        mat.node_tree.links.new(layer.outputs["Color"], shader.inputs["Base Color"])
    if texture:
        image = mat.node_tree.nodes.new("ShaderNodeTexImage")
        image.image = texture
        mat.node_tree.links.new(image.outputs["Color"], shader.inputs["Base Color"])
        if glow:
            mat.node_tree.links.new(image.outputs["Color"], shader.inputs["Emission Color"])
        if alpha:
            mat.surface_render_method = 'BLENDED'
            mat.node_tree.links.new(image.outputs["Alpha"], shader.inputs["Alpha"])
    MATERIALS[name] = mat
    return mat


def palette():
    for name, shade, roughness, emission in (
        ("Cream porcelain", "FFF1DC", .78, 0),
        ("Warm ivory", "F5DECA", .79, 0),
        ("Blush stone", "E4C0BF", .83, 0),
        ("Biscuit shadow", "C89C8A", .78, 0),
        ("Caramel wood", "BC7A58", .73, 0),
        ("Honey wood", "D69567", .72, 0),
        ("Dark caramel", "985941", .79, 0),
        ("Almond clay", "F1B785", .76, 0),
        ("Peach clay", "EF9EAD", .78, 0),
        ("Rose clay", "D884A1", .76, 0),
        ("Peach silk", "FFB9C1", .82, 0),
        ("Periwinkle piping", "A2A0CD", .76, 0),
        ("Celadon blue", "84BDCE", .63, 0),
        ("Dusky celadon", "578DA6", .73, 0),
        ("Pale celadon", "B9DEE5", .69, 0),
        ("Starlight gold", "FFC46D", .64, 1.08),
        ("Honey gold", "F7B45F", .66, .27),
        ("Warm lantern paper", "FFB253", .77, 1.35),
        ("Lantern ribs", "FBD597", .74, .54),
        ("Vanilla light", "FFF1CF", .76, 1.15),
        ("Peach light", "FFA8C8", .75, 1.42),
        ("Lilac light", "DBB6F3", .71, .63),
        ("Cocoa ink", "6A414C", .84, 0),
    ):
        material(name, shade, roughness, emission)
    material("Painted clay", "F7C7AE", .79, painted=True)
    material("Painted roof glaze", "84BDCE", .66, painted=True)
    material("Painted crystal", "A1DAE3", .34, painted=True)


def empty(name, parent=None, position=(0, 0, 0)):
    obj = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = parent
    obj.location = position
    obj.empty_display_size = .19
    return obj


def mesh(parent, name, vertices, faces, clay, *, smooth=True, orient=True, uv=None):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    if orient:
        bm = bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(data)
        bm.free()
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = parent
    data.materials.append(MATERIALS[clay])
    for polygon in data.polygons:
        polygon.use_smooth = smooth
    if uv is not None:
        layer = data.uv_layers.new(name="Artwork")
        for loop in data.loops:
            layer.data[loop.index].uv = uv[loop.vertex_index]
    return obj


def activate(*objects):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]


def apply_modifier(obj, modifier):
    activate(obj)
    bpy.ops.object.modifier_apply(modifier=modifier.name)


def soften(obj, radius, segments=2):
    bevel = obj.modifiers.new("Rounded clay edges", 'BEVEL')
    bevel.width, bevel.segments = radius, segments
    bevel.limit_method, bevel.angle_limit = 'ANGLE', .24
    apply_modifier(obj, bevel)
    weighted = obj.modifiers.new("Broad surface normals", 'WEIGHTED_NORMAL')
    weighted.weight = 40
    apply_modifier(obj, weighted)
    return obj


def join_parts(name, objects):
    activate(*objects)
    if len(objects) > 1:
        bpy.ops.object.join()
    parts = bpy.context.object
    parts.name = name
    parts.data.name = name
    return parts


def box(parent, name, center, size, clay, radius=.08, segments=2, tilt=0):
    c = Vector(center)
    rotation = Quaternion((0, 1, 0), tilt)
    corners = [(x, y, z) for z in (-1, 1) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    vertices = [c + rotation @ Vector(tuple(s * d / 2 for s, d in zip(corner, size))) for corner in corners]
    faces = [(3, 2, 1, 0), (4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
    return soften(mesh(parent, name, vertices, faces, clay), radius, segments)


def ring_faces(num_rings, count, *, capped=True):
    faces = [(i * count + j, i * count + (j + 1) % count,
              (i + 1) * count + (j + 1) % count, (i + 1) * count + j)
             for i in range(num_rings - 1) for j in range(count)]
    if capped:
        faces.extend((tuple(reversed(range(count))), tuple(range((num_rings - 1) * count, num_rings * count))))
    return faces


def tube(parent, name, points, radius, clay, sides=8):
    path = list(map(Vector, points))
    vertices = []
    across = Vector((0, 1, 0))
    for i, point in enumerate(path):
        direction = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        lateral = across - direction * across.dot(direction)
        if lateral.length < .001:
            lateral = direction.cross(Vector((1, 0, 0)))
        across = lateral.normalized()
        up = direction.cross(across)
        size = radius[i] if isinstance(radius, list) else radius
        for j in range(sides):
            angle = TAU * j / sides
            vertices.append(point + size * (across * math.cos(angle) + up * math.sin(angle)))
    return mesh(parent, name, vertices, ring_faces(len(path), sides), clay)


def lathe(parent, name, center, profile, clay, sides=16):
    x, y, z = center
    vertices = [(x + r * math.cos(a), y + r * math.sin(a), z + height)
                for height, r in profile for a in (TAU * j / sides for j in range(sides))]
    return mesh(parent, name, vertices, ring_faces(len(profile), sides), clay)


def ball(parent, name, position, radii, clay, sides=16, stacks=10, flutes=0):
    x, y, z = position
    rx, ry, rz = radii
    vertices = [(x, y, z + rz)]
    for i in range(1, stacks):
        theta = PI * i / stacks
        for j in range(sides):
            phi = TAU * j / sides
            flute = 1 + .037 * math.cos(phi * flutes) * math.sin(theta) if flutes else 1
            vertices.append((x + rx * math.sin(theta) * math.cos(phi) * flute,
                             y + ry * math.sin(theta) * math.sin(phi) * flute,
                             z + rz * math.cos(theta)))
    faces = [tuple(index + 1 for index in face) for face in ring_faces(stacks - 1, sides, capped=False)]
    vertices.append((x, y, z - rz))
    end = len(vertices) - 1
    faces.extend((0, j + 1, (j + 1) % sides + 1) for j in range(sides))
    faces.extend((end, end - sides + (j + 1) % sides, end - sides + j) for j in range(sides))
    return mesh(parent, name, vertices, faces, clay)


def rounded_outline(corners, trim=.27, steps=2):
    corners = list(map(Vector, corners))
    outline = []
    for i, corner in enumerate(corners):
        a = corner.lerp(corners[i - 1], trim)
        b = corner.lerp(corners[(i + 1) % len(corners)], trim)
        for j in range(steps + 1):
            t = j / steps
            outline.append((1 - t) ** 2 * a + 2 * t * (1 - t) * corner + t ** 2 * b)
    return outline


def outline_star(radius, points=5, turn=0, detail=2):
    corners = []
    for i in range(points * 2):
        angle = PI / 2 + turn + i * PI / points
        size = radius if i % 2 == 0 else radius * (.48 if points == 5 else .29)
        corners.append((size * math.cos(angle), size * math.sin(angle)))
    return rounded_outline(corners, trim=.32, steps=detail)


def in_plane(position, yaw=0, flat=False):
    center = Vector(position)
    across = Vector((math.cos(yaw), math.sin(yaw), 0))
    up = Vector((-math.sin(yaw), math.cos(yaw), 0)) if flat else Vector((0, 0, 1))
    return center, across, up, across.cross(up)


def pillowed(parent, name, outline, position, puff, clay, yaw=0):
    center, x, y, depth = in_plane(position, yaw)
    vertices = [center + u * x + v * y for u, v in outline]
    count = len(vertices)
    vertices += [center + puff * depth, center - puff * depth]
    faces = [(count, i, (i + 1) % count) for i in range(count)]
    faces.extend((count + 1, (i + 1) % count, i) for i in range(count))
    return mesh(parent, name, vertices, faces, clay)


def star(parent, name, position, radius, clay="Starlight gold", *, yaw=0, turn=0, points=5, detail=2):
    return pillowed(parent, name, outline_star(radius, points, turn, detail), position, radius * .32, clay, yaw)


def leaf(parent, name, position, radius, clay, turn=0, yaw=0):
    c, s = math.cos(turn), math.sin(turn)
    outline = rounded_outline([(0, -.78), (.37, -.22), (.23, .25), (.02, .81), (-.31, .19), (-.42, -.24)],
                              trim=.29, steps=1)
    shape = [(radius * (u * c - v * s), radius * (u * s + v * c)) for u, v in outline]
    return pillowed(parent, name, shape, position, radius * .15, clay, yaw)


def cloud_charm(parent, name, position, radius, yaw=0):
    angles = [(-1, -.32), (-1.12, -.02), (-.91, .30), (-.61, .38), (-.45, .70),
              (-.06, .78), (.22, .56), (.5, .62), (.79, .40), (.82, .20), (1.09, .06),
              (1.04, -.34), (.61, -.45), (-.58, -.46)]
    outline = rounded_outline([(radius * u, radius * v) for u, v in angles], trim=.52, steps=1)
    return pillowed(parent, name, outline, position, radius * .28, "Peach silk", yaw)


def colorize(obj, paint_vertex):
    color = obj.data.color_attributes.new(name="Clay Color", type='FLOAT_COLOR', domain='POINT')
    for vert in obj.data.vertices:
        color.data[vert.index].color = (*paint_vertex(*vert.co), 1)


def mix(a, b, t):
    t = min(1, max(0, t))
    return tuple(u + (v - u) * t for u, v in zip(a, b))


def png_texture(folder, name, pixels):
    height, width, _ = pixels.shape
    rows = b"".join(b"\x00" + row.tobytes() for row in pixels)

    def chunk(tag, payload):
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", zlib.crc32(tag + payload))

    path = folder / f"{name}.png"
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(rows, 8)) + chunk(b"IEND", b""))
    image = bpy.data.images.load(str(path))
    image.pack()
    return image


def nebula_texture(folder):
    x, z = np.meshgrid(np.linspace(-1.23, 1.23, 448), np.linspace(3.89, .035, 640))
    px, pz = x, (z - 1.94) * .73
    u, v = .92 * px + .39 * pz, -.39 * px + .92 * pz
    r = np.sqrt(u * u + (v * 1.53) ** 2)
    a = np.arctan2(v * 1.53, u)
    wave = a - 4.2 * r + .21 * np.sin(10 * u + 5 * v)
    arm = np.exp(-np.sin(wave) ** 2 * 8) * np.exp(-1.21 * r * r)
    vapor = .5 + .3 * np.sin(4 * u - 3 * v + np.sin(4 * v)) + .19 * np.sin(11 * v + 4 * u)
    core = np.exp(-r * r * 8)
    blush = np.clip(.27 * vapor + .52 * arm + .63 * core, 0, 1)
    edge = np.clip((1 - np.hypot(x / 1.23, np.maximum(0, z - 2.66) / 1.23)) / .17, 0, 1)
    edge *= np.clip((z - .035) / .21, 0, 1)
    color = np.dstack(tuple(lo + (hi - lo) * blush for lo, hi in zip((129, 88, 198), (252, 168, 223))))
    alpha = (.32 + .27 * vapor + .26 * arm + .22 * core) * edge
    rng = random.Random(26)
    stars = np.zeros_like(x)
    for i in range(111):
        sx, sz = rng.uniform(-1.2, 1.2), rng.uniform(.09, 3.84)
        sigma = rng.uniform(.0045, .010)
        sparkle = np.exp(-((x - sx) ** 2 + (z - sz) ** 2) / sigma ** 2)
        if i % 16 == 0:
            dx, dz = abs(x - sx), abs(z - sz)
            sparkle += np.exp(-((dx / .018 + dz / .062) ** 1.48) * 4)
            sparkle += np.exp(-((dx / .044 + dz / .013) ** 1.48) * 4)
        stars = np.maximum(stars, sparkle)
    stars *= edge
    color = color * (1 - stars[:, :, None]) + stars[:, :, None] * (255, 241, 237)
    alpha = np.maximum(alpha, stars * .91)
    pixels = np.dstack((color, alpha * 255)).clip(0, 255).astype(np.uint8)
    return png_texture(folder, "painted_nebula", pixels)


def flagstone_texture(folder):
    x, y = np.meshgrid(np.linspace(-3, 3, 480), np.linspace(5, -5, 800))
    pigment = np.stack([np.full_like(x, value) for value in (210, 176, 162)], axis=-1)
    rng = random.Random(109)
    for row in range(8):
        cy = -4.375 + 1.25 * row
        for col in range(6):
            cx = -3.75 + col * 1.50 + (.75 if row in (1, 3, 4, 6) else 0)
            dx = np.abs(x - cx) - .72 + .088
            dy = np.abs(y - cy) - .604 + .088
            d = np.hypot(np.maximum(dx, 0), np.maximum(dy, 0)) + np.minimum(np.maximum(dx, dy), 0) - .088
            filled = np.clip(.3 - d * 74, 0, 1)
            shift = rng.uniform(-8, 6)
            edge = -13 * np.exp(-35 * abs(d)) + 3.9 * np.sin(3 * x + 2.1 * y) + 2.3 * np.cos(7 * y - 2 * x)
            tone = np.dstack(tuple(c + shift + edge for c in (251, 233, 211)))
            pigment = pigment * (1 - filled[:, :, None]) + tone * filled[:, :, None]
    pixels = np.dstack((pigment, np.full_like(x, 255))).clip(0, 255).astype(np.uint8)
    return png_texture(folder, "cream_flagstone_paint", pixels)


def arch_path(radius, spring, bottom, depth, steps=32):
    return [(-radius, depth, bottom)] + [
        (radius * math.cos(a), depth, spring + radius * math.sin(a))
        for a in (PI - PI * i / steps for i in range(steps + 1))
    ] + [(radius, depth, bottom)]


def arch_shell(parent, name, inner, outer, spring, bottom, depth, clay):
    profile = ((outer, -depth * .41), (outer - .05, -depth / 2), (inner + .05, -depth / 2),
               (inner, -depth * .41), (inner, depth * .41), (inner + .05, depth / 2),
               (outer - .05, depth / 2), (outer, depth * .41))
    stations = [PI] + [PI * (1 - i / 20) for i in range(21)] + [0]
    vertices = []
    for i, a in enumerate(stations):
        for r, y in profile:
            z = bottom if i in (0, len(stations) - 1) else spring + r * math.sin(a)
            vertices.append((r * math.cos(a), y, z))
    return mesh(parent, name, vertices, ring_faces(len(stations), len(profile)), clay)


def arch_block(parent, start, end, index):
    depth = 1.00 if index == 3 else .88
    section = ((.391, -.39), (.307, -.5), (-.309, -.5), (-.39, -.39),
               (-.39, .39), (-.309, .5), (.307, .5), (.391, .39))
    vertices = []
    for t, scale in ((0, .87), (.14, 1), (.37, 1), (.63, 1), (.86, 1), (1, .87)):
        a = start + (end - start) * t
        for dr, y in section:
            r = 1.59 + dr * scale
            vertices.append((r * math.cos(a), y * depth * scale, 2.66 + r * math.sin(a)))
    clay = ("Cream porcelain", "Warm ivory", "Cream porcelain")[index % 3]
    return mesh(parent, "Rounded arch stone", vertices, ring_faces(6, len(section)), clay)


def portal(root, folder):
    root["clear_opening_m"] = 2.4
    stones = [arch_shell(root, "Continuous arch core", 1.245, 1.865, 2.66, .19, .68, "Blush stone")]
    threshold = box(root, "PortalThreshold_Mesh", (0, 0, .056), (3.92, 1.24, .112), "Warm ivory", .055, 3)
    threshold["suggested_collision"] = "optional static threshold"
    for side in (-1, 1):
        x = side * 1.59
        stones.extend([
            box(root, "Molded portal foot", (x, 0, .19), (1.14, 1.24, .38), "Cream porcelain", .151, 3),
            box(root, "Blush footing band", (x, 0, .36), (1.02, 1.08, .18), "Blush stone", .072),
            box(root, "Cream portal pier", (x, 0, 1.38), (.78, .92, 2.04), "Cream porcelain", .15),
            box(root, "Upper pier block", (x, 0, 2.44), (.90, 1.02, .48), "Warm ivory", .097),
        ])
    stones += [arch_block(root, PI * i / 7 + .012, PI * (i + 1) / 7 - .012, i) for i in range(7)]
    join_parts("PortalStone_Mesh", stones)

    material("Nebula silk", "DEB5EC", .88, .96, nebula_texture(folder), alpha=True)
    outline = arch_path(1.23, 2.66, .035, 0, steps=30)
    uv = [(x / 2.46 + .5, (z - .035) / 3.855) for x, _, z in outline]
    veil = mesh(root, "GalaxyVeil_Mesh", outline, [tuple(reversed(range(len(outline))))],
                "Nebula silk", smooth=False, orient=False, uv=uv)
    veil["suggested_collision"] = "none"
    rims = [tube(root, "Opal rim", arch_path(1.224, 2.66, .20, depth, steps=24), .029, "Lilac light", 5)
            for depth in (-.37, .37)]
    join_parts("OpalRims_Mesh", rims)

    garland = []
    for side in (-1, 1):
        vine = []
        for i in range(42):
            t = i / 41
            if t < .62:
                travel = t / .62
                cx, cz = 1.59, .34 + 2.32 * travel
                nx, nz = 1, 0
            else:
                a = 1.09 * (t - .62) / .38
                cx, cz = 1.59 * math.cos(a), 2.66 + 1.59 * math.sin(a)
                nx, nz = math.cos(a), math.sin(a)
            helicity = TAU * 1.72 * t + side * .21 + .48
            front = -.526 - .061 * math.sin(helicity)
            offset = (.295 - .058 * t) * math.cos(helicity)
            if t < .13:
                bend = 1 - t / .13
                offset += .19 * bend
                front += .67 * bend ** 2
            if t > .87:
                front += .36 * ((t - .87) / .13) ** 2
            vine.append((side * (cx + offset * nx), front, cz + offset * nz))
        garland.append(tube(root, "Gold winding vine", vine, [.045 - .021 * i / 41 for i in range(42)],
                            "Starlight gold", 5))
        for i in (6, 12, 21, 27, 34, 39):
            x, y, z = vine[i]
            tip = (x + side * (.16 if i % 2 else -.11), y + math.copysign(.087, y), z + .125)
            garland.append(tube(root, "Vine sprig", [(x, y, z), (x * .7 + tip[0] * .3, tip[1], z + .066), tip],
                                .017, "Honey gold", 5))
            garland.append(leaf(root, "Gold vine leaf", tip, .144, "Honey gold", turn=-side * .55,
                               yaw=.25 * side))
        for j, (x, y, z, radius) in enumerate(((1.79, -.53, .78, .16), (1.46, -.53, 1.59, .19),
                                                (1.85, -.52, 2.58, .15), (1.39, -.50, 3.46, .14),
                                                (1.84, .52, 1.75, .17), (1.37, .49, 3.48, .14))):
            garland.append(star(root, "Puffy vine star", (x * side, y, z), radius, yaw=side * .21,
                                turn=(j - 1) * .21, detail=1))
    join_parts("GoldVines_Mesh", garland)

    crown = [lathe(root, "Cream jewel seat", (0, 0, 4.47),
                   [(0, .38), (.09, .46), (.17, .45), (.25, .35)], "Cream porcelain", 18),
             lathe(root, "Honey bezel", (0, 0, 4.65),
                   [(0, .30), (.045, .42), (.102, .42), (.15, .365)], "Honey gold", 20)]
    for side in (-1, 1):
        crown.append(leaf(root, "Jewel seat petal", (.335 * side, -.17, 4.71), .255, "Blush stone",
                          turn=-side * .57))
    crown.append(star(root, "Keystone star", (0, -.514, 4.26), .225, "Honey gold", turn=.04))
    join_parts("JewelSetting_Mesh", crown)
    spinner = empty("CrystalPivot", root, (0, 0, 4.958))
    spinner["loop"] = True
    sphere = ball(spinner, "MintGlassCrystal_Mesh", (0, 0, 0), (.422, .422, .422), "Painted crystal", 22, 13)
    low, high = linear_color("50A4BD"), linear_color("B9E9EA")

    def crystal_paint(x, y, z):
        theta = math.atan2(y, x)
        marbling = math.exp(-abs(math.sin(3.40 * theta - 12.5 * z + 1.1 * math.sin(4 * theta))) * 5.1)
        pearl = math.exp(-((x + .17) ** 2 + (y + .30) ** 2 + (z - .19) ** 2) / .033)
        return mix(low, high, .18 + .30 * (z / .422 + 1) + .22 * marbling + .30 * pearl)

    colorize(sphere, crystal_paint)
    for loc, size, yaw in (((-.15, -.374, .12), .060, -.33), ((.19, -.350, -.15), .039, .49),
                           ((.12, .365, .19), .056, 2.76)):
        star(spinner, "Crystal gleam", loc, size, "Vanilla light", yaw=yaw, points=4, detail=1)
    bpy.context.preferences.edit.keyframe_new_interpolation_type = 'LINEAR'
    spinner.rotation_mode = 'QUATERNION'
    lean = Quaternion((0, 1, 0), math.radians(14))
    for i in range(9):
        spinner.rotation_quaternion = lean @ Quaternion((0, 0, 1), TAU * i / 8)
        spinner.keyframe_insert(data_path="rotation_quaternion", frame=i * 45)
    spinner.animation_data.action.name = "CrystalOrbit_12s"
    return [(0, -.44, 2.02, "EBA8E2", 34), (0, .39, 2.50, "BFA5FF", 24)]


def bridge_deck(root, folder):
    material("Painted flagstones", "FFF0DD", .83, texture=flagstone_texture(folder))
    cross = [(-2.85, 0), (2.85, 0), (2.942, -.025), (2.983, -.077), (3, -.145),
             (3, -.331), (2.959, -.420), (2.85, -.455), (-2.85, -.455),
             (-2.959, -.420), (-3, -.331), (-3, -.145), (-2.983, -.077), (-2.942, -.025)]
    vertices = [(x, y, z) for y in (-5, 5) for x, z in cross]
    uv = [(x / 6 + .5, y / 10 + .5) for x, y, _ in vertices]
    deck = mesh(root, "BridgeDeck_Mesh", vertices, ring_faces(2, len(cross)), "Cream porcelain", uv=uv)
    deck.data.materials.append(MATERIALS["Painted flagstones"])
    deck.data.materials.append(MATERIALS["Warm ivory"])
    for face in deck.data.polygons:
        heights = [deck.data.vertices[v].co.z for v in face.vertices]
        if min(heights) >= -.0001:
            face.material_index, face.use_smooth = 1, False
        elif max(heights) < -.30:
            face.material_index = 2
        if len(face.vertices) > 4:
            face.use_smooth = False
    deck["suggested_collision"] = "static walkable deck"


def roof_height(x, y):
    span = min(1, abs(x) / 2.98)
    curl = min(1, abs(y) / 5)
    return 5.70 - 1.23 * (1 - (1 - span) ** 2.15) + .29 * span ** 6 + .21 * curl ** 5 * (6 - 5 * curl)


def bridge_roof(root):
    rows, cols = 9, 21
    grid = [(-2.98 + 5.96 * j / (cols - 1), -5 + 10 * i / (rows - 1))
            for i in range(rows) for j in range(cols)]
    vertices = [(x, y, roof_height(x, y) - depth) for depth in (0, .185) for x, y in grid]
    upper = [(i * cols + j, i * cols + j + 1, (i + 1) * cols + j + 1, (i + 1) * cols + j)
             for i in range(rows - 1) for j in range(cols - 1)]
    size = len(grid)
    faces = upper + [tuple(v + size for v in reversed(face)) for face in upper]
    boundary = (list(range(cols)) + [i * cols - 1 for i in range(2, rows + 1)]
                + [(rows - 1) * cols + j for j in reversed(range(cols - 1))]
                + [i * cols for i in reversed(range(1, rows - 1))])
    for i, a in enumerate(boundary):
        b = boundary[(i + 1) % len(boundary)]
        faces.append((a, a + size, b + size, b))
    shell = mesh(root, "Thick curved roof bed", vertices, faces, "Painted roof glaze")
    roof_shadow, roof_light = linear_color("5786A3"), linear_color("9DD5DF")

    def roof_wash(x, y, z):
        upper = (z - roof_height(x, y) + .185) / .185
        return mix(roof_shadow, roof_light, .12 + .43 * upper + .08 * math.sin(2.6 * y + x))

    colorize(shell, roof_wash)
    tiles = []
    for side in (-1, 1):
        for i in range(24):
            y = -5 + 10 * (i + .5) / 24
            radius = .143 + .006 * math.sin(i * 3.21)
            vertices = []
            for t in (0, .16, .36, .55, .75, .92, 1):
                x = side * (.045 + 2.899 * t)
                for j in range(6):
                    angle = j * PI / 5
                    point_y = y + radius * math.cos(angle)
                    z = roof_height(x, point_y) - .020 + (.146 + .034 * t) * math.sin(angle)
                    vertices.append((x, point_y, z))
            tile = mesh(root, "Soft barrel tile", vertices, ring_faces(7, 6), "Painted roof glaze")
            dark = linear_color("74ACC3" if i % 3 else "6FA9C2")
            light = linear_color("B8DDE2" if i % 3 else "A8D7E0")

            def glaze(x, y, z):
                cap = max(0, abs(x) / 2.945 - .85) * 1.1
                stripe = min(.17, abs(math.sin(7.7 * x)) * .14)
                return mix(dark, light, .19 + (z - roof_height(x, y)) * 2.42 + cap + stripe)

            colorize(tile, glaze)
            tiles.append(tile)
    join_parts("CeladonRoof_Mesh", [shell] + tiles)
    crest_path = [(0, y, roof_height(0, y) + .017) for y in np.linspace(-5, 5, 15)]
    crest = tube(root, "Pale celadon ridge", crest_path, .128, "Pale celadon", 8)
    for vertex in crest.data.vertices:
        vertex.co.y = max(-5, min(5, vertex.co.y))
    edge = [crest]
    for y in (-4.875, 4.875):
        edge.append(tube(root, "Scalloped fascia", [(x, y, roof_height(x, y) - .150)
                                                    for x in np.linspace(-2.86, 2.86, 17)], .092, "Dusky celadon", 7))
        edge.append(tube(root, "Pale roof binding", [(x, y, roof_height(x, y) - .097)
                                                    for x in np.linspace(-2.77, 2.77, 17)], .039, "Pale celadon", 5))
    join_parts("RoofTrim_Mesh", edge)


def bridge_colonnade(root):
    posts, rails = [], []
    spacing = (-4.57, 0, 4.57)
    for side in (-1, 1):
        x = side * 2.54
        for y in spacing:
            post = lathe(root, "Turned caramel post", (x, y, 0),
                         [(0, .315), (.057, .359), (.183, .353), (.249, .256), (.336, .231),
                          (.57, .209), (3.82, .205), (4.03, .239), (4.15, .305), (4.38, .319), (4.46, .252)],
                         "Painted clay", 12)
            post.data.materials.append(MATERIALS["Cream porcelain"])
            for face in post.data.polygons:
                if face.center.z < .249:
                    face.material_index = 1
            dark, bright = linear_color("AD6A4F"), linear_color("DD9A65")
            colorize(post, lambda px, py, z: mix(dark, bright, .38 + .12 * math.sin(34 * px + 15 * py + .55 * z)
                                                 + .19 * math.exp(-25 * (z - 4.16) ** 2)))
            posts.append(post)
            brackets = [(x - side * .034, y, 3.92), (x - side * .23, y, 4.17),
                        (x - side * .52, y, 4.35), (x - side * .77, y, 4.43)]
            posts.append(tube(root, "Carved capital bracket", brackets, [.13, .165, .147, .105], "Honey wood"))
        for start, end in zip(spacing, spacing[1:]):
            for lower, radius in ((.41, .061), (.93, .102)):
                path = [(x + side * .18 * math.sin(PI * t), start + (end - start) * t,
                         lower + (.10 if lower > .5 else .035) * math.sin(PI * t)) for t in np.linspace(0, 1, 9)]
                rails.append(tube(root, "Curved wood guard rail", path, radius, "Caramel wood", 7))
            for k in range(1, 6):
                t = k / 6
                rails.append(lathe(root, "Rounded rail spindle", (x + side * .18 * math.sin(PI * t),
                                                                   start + (end - start) * t, 0),
                                   [(.43, .052), (.58, .077), (.80, .067), (1.00, .046)], "Honey wood", 6))
        posts.append(tube(root, "Caramel eave beam", [(x, -4.93, 4.40), (x, 0, 4.40), (x, 4.93, 4.40)],
                          .145, "Dark caramel", 8))
    for y in (-4.57, 0, 4.57):
        posts.append(tube(root, "Interior bent rafter", [(x, y, roof_height(x, y) - .27)
                                                        for x in np.linspace(-2.55, 2.55, 13)],
                          .101, "Caramel wood", 7))
    join_parts("Colonnade_Mesh", posts)
    join_parts("SideRails_Mesh", rails)["suggested_collision"] = "static side guard rails"


def bridge_lanterns(root):
    lights, pendants, fill_lights = [], [], []
    for side in (-1, 1):
        for end in (-1, 1):
            x, y, z = side * 1.97, end * 3.50, 4.05
            lights.append(ball(root, "Round amber paper lantern", (x, y, z), (.385, .379, .332),
                               "Warm lantern paper", 24, 8, flutes=8))
            for i in range(6):
                a = TAU * (i + .125) / 6
                points = [(x + .391 * math.cos(a) * math.sin(t), y + .388 * math.sin(a) * math.sin(t),
                           z + .337 * math.cos(t)) for t in np.linspace(.26, PI - .26, 5)]
                lights.append(tube(root, "Paper lantern rib", points, .011, "Lantern ribs", 4))
            for offset in (-.305, .306):
                lights.append(lathe(root, "Honey paper rim", (x, y, z + offset),
                                    [(-.026, .122), (-.014, .149), (.025, .149), (.040, .111)], "Honey gold", 8))
            lights.append(tube(root, "Lantern suspension", [(x, y, 4.36), (x, y, roof_height(x, y) - .17)],
                               .023, "Dark caramel", 5))
            lights.append(tube(root, "Peach lantern tassel", [(x, y, 3.755), (x, y, 3.66),
                                                              (x + .024 * side, y, 3.55)],
                               [.023, .036, .024], "Peach clay", 6))
            px, py = side * 1.17, end * 4.05
            pendants.append(tube(root, "Cloud charm tie", [(px, py, 4.09), (px, py, roof_height(px, py) - .18)],
                                 .015, "Honey gold", 5))
            pendants.append(cloud_charm(root, "Peach cloud charm", (px, py, 4.04), .211,
                                        yaw=end * .19))
            fill_lights.append((x, y, z - .03, "FFB15F", 28))
    join_parts("AmberLanterns_Mesh", lights)["lantern_count"] = 4
    join_parts("PeachCloudCharms_Mesh", pendants)["charm_count"] = 4
    return fill_lights


def bridge(root, folder):
    root["length_m"], root["width_m"] = 10.0, 6.0
    root["snap_axis_gltf"] = "Z"
    empty("Snap_Z_Plus_5m", root, (0, -5, 0)).rotation_euler.z = PI
    empty("Snap_Z_Minus_5m", root, (0, 5, 0))
    bridge_deck(root, folder)
    bridge_colonnade(root)
    bridge_roof(root)
    return bridge_lanterns(root)


def moon_edges(radius, inner, shift, samples):
    hit = (radius * radius - inner * inner + shift * shift) / (2 * shift)
    outer_angle = math.acos(hit / radius)
    inner_angle = math.acos((hit - shift) / inner)
    arcs = []
    for r, center, start in ((radius, 0, outer_angle), (inner, shift, inner_angle)):
        arcs.append([(center + r * math.cos(t), r * math.sin(t))
                     for t in np.linspace(start, TAU - start, samples)])
    return arcs


def flat_shape(parent, name, position, outline, clay):
    x, y, z = position
    vertices = [(x + u, y + v, z) for u, v in outline]
    area = sum(vertices[i][0] * vertices[i - 1][1] - vertices[i][1] * vertices[i - 1][0]
               for i in range(len(vertices)))
    loop = tuple(range(len(vertices)))
    return mesh(parent, name, vertices, [loop if area < 0 else tuple(reversed(loop))],
                clay, smooth=False, orient=False)


def arc_mark(parent, name, radius, width, start, end, sides, clay):
    vertices = []
    for i in range(sides + 1):
        a = start + (end - start) * i / sides
        taper = .47 if i in (0, sides) else 1
        vertices.extend((r * math.cos(a), r * math.sin(a), .0045)
                        for r in (radius - width * taper / 2, radius + width * taper / 2))
    faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(sides)]
    return mesh(parent, name, vertices, faces, clay, smooth=False, orient=False)


def ellipse(rx, ry, count, angle=0):
    c, s = math.cos(angle), math.sin(angle)
    return [(a * c - b * s, a * s + b * c) for a, b in
            ((rx * math.cos(TAU * i / count), ry * math.sin(TAU * i / count)) for i in range(count))]


def rune_halo(folder):
    x, y = np.meshgrid(np.linspace(-2.28, 2.28, 448), np.linspace(2.28, -2.28, 448))
    r = np.hypot(x, y)
    gold = .40 * np.exp(-((r - 1.84) / .124) ** 2) + .22 * np.exp(-((np.hypot(x + .33, y) - .69) / .14) ** 2)
    pink = .32 * np.exp(-((r - 1.55) / .142) ** 2) + .45 * np.exp(-((x - .57) / .38) ** 2 - ((y - .12) / .42) ** 2)
    tint = np.clip(pink / (gold + pink + .001), 0, 1)
    colors = np.dstack(tuple(a + (b - a) * tint for a, b in zip((255, 175, 83), (255, 120, 178))))
    pixels = np.dstack((colors, 255 * np.clip(gold + pink, 0, 1))).astype(np.uint8)
    return png_texture(folder, "starlight_rune_halo", pixels)


def rune(root, folder):
    root["suggested_collision"] = "none; use a separate gameplay trigger"
    material("Soft rune halo", "FFBAA0", .86, 1.20, rune_halo(folder), alpha=True)
    mesh(root, "RuneHalo_Mesh", [(-2.28, -2.28, .002), (2.28, -2.28, .002), (2.28, 2.28, .002), (-2.28, 2.28, .002)],
         [(0, 1, 2, 3)], "Soft rune halo", smooth=False, orient=False, uv=[(0, 0), (1, 0), (1, 1), (0, 1)])
    strokes = []
    for i in range(4):
        start = .087 + i * PI / 2
        strokes += [arc_mark(root, "Honey outer circle", 1.84, .046, start, start + 1.40, 27, "Starlight gold"),
                    arc_mark(root, "Peach inner circle", 1.55, .030, start + .13, start + 1.27, 21, "Peach light")]
        a = i * PI / 2
        strokes.append(flat_shape(root, "Cardinal sparkle", (1.837 * math.cos(a), 1.837 * math.sin(a), .0045),
                                  outline_star(.154, points=4, turn=a, detail=1), "Vanilla light"))
    outside, inside = moon_edges(.805, .749, .356, 31)
    outline = outside + inside[-2:0:-1]
    strokes.append(flat_shape(root, "Gold crescent", (-.258, .028, .0045), outline, "Starlight gold"))
    strokes.append(flat_shape(root, "Crescent centre gleam", (-.90, .19, .0047),
                              outline_star(.185, points=4, turn=.16), "Vanilla light"))
    for px, py, size, angle in ((.63, .205, 1.0, -.28), (.39, -.80, .53, .19)):
        c, s = math.cos(angle), math.sin(angle)

        def stamp(name, x, y, shape):
            points = [(size * ((x + a) * c - (y + b) * s), size * ((x + a) * s + (y + b) * c)) for a, b in shape]
            strokes.append(flat_shape(root, name, (px, py, .0045), points, "Peach light"))

        pad = rounded_outline([(0, -.21), (-.22, -.22), (-.30, -.058), (-.16, .111), (0, .187),
                               (.16, .111), (.30, -.058), (.22, -.22)], trim=.46, steps=2)
        stamp("Cat paw pad", 0, 0, pad)
        for tx, ty, rotation in ((-.29, .17, .55), (-.11, .33, .12), (.10, .33, -.12), (.28, .17, -.55)):
            stamp("Cat paw toe", tx, ty, ellipse(.076, .110, 12, rotation))
    for x, y, size in ((-.49, 1.10, .18), (.49, 1.13, .107), (-.94, -.803, .118),
                       (1.12, -.53, .133), (.011, -1.208, .08), (1.19, .806, .081)):
        strokes.append(flat_shape(root, "Small rune sparkle", (x, y, .0045),
                                  outline_star(size, points=4, detail=1), "Starlight gold"))
    join_parts("StarMoonAndPawStrokes_Mesh", strokes)
    return []


def fused_puffs(root, name, puffs, detail, voxel, palette_colors, ground=False):
    lobes = [ball(root, "Clay puff", center, radii, "Painted clay", 22, 14) for center, radii in puffs]
    obj = join_parts(name, lobes)
    remesh = obj.modifiers.new("Fuse overlapping puffs", 'REMESH')
    remesh.mode, remesh.voxel_size, remesh.use_smooth_shade = 'VOXEL', voxel, True
    apply_modifier(obj, remesh)
    polish = obj.modifiers.new("Round the joins", 'SMOOTH')
    polish.factor, polish.iterations = .69, 9
    apply_modifier(obj, polish)
    obj.data.calc_loop_triangles()
    decimate = obj.modifiers.new("Game mesh budget", 'DECIMATE')
    decimate.ratio = detail / len(obj.data.loop_triangles)
    decimate.use_collapse_triangulate = True
    apply_modifier(obj, decimate)

    floor = min(v.co.z for v in obj.data.vertices)
    ceiling = max(v.co.z for v in obj.data.vertices)
    if ground:
        for v in obj.data.vertices:
            v.co.z -= floor
        ceiling, floor = ceiling - floor, 0
    shadow, light = map(linear_color, palette_colors)

    def wash(x, y, z):
        height = min(1, max(0, (z - floor) / (ceiling - floor)))
        return mix(shadow, light, .15 + .85 * height ** .63 + .04 * math.sin(4.9 * x + 2.3 * y + z))

    colorize(obj, wash)
    return obj


def tree(root, folder):
    bark = [tube(root, "Tapered caramel trunk",
                 [(0, 0, 0), (0, 0, .11), (-.06, -.036, .33), (-.17, -.02, .83), (-.14, .033, 1.48),
                  (.03, .075, 2.07), (.19, .12, 2.76), (.12, .15, 3.36)],
                 [.45, .44, .355, .28, .239, .216, .169, .082], "Painted clay", 12)]
    shade, warm = linear_color("A6654E"), linear_color("E2A77B")
    colorize(bark[0], lambda x, y, z: mix(shade, warm, .42 + .11 * math.sin(18 * x - 5 * y + 2.6 * z)
                                         + .25 * z / 3.36))
    for offset in (-.32, 1.76, 3.54):
        c, s = math.cos(offset), math.sin(offset)
        bark.append(tube(root, "Round tree root", [(.66 * c, .66 * s, .058), (.49 * c, .49 * s, .095),
                                                   (.29 * c, .29 * s, .147), (0, 0, .30)],
                         [.042, .092, .16, .174], "Caramel wood", 7))
    for points in ([(0, 0, 1.94), (-.38, .06, 2.25), (-.73, .11, 2.63), (-1.02, .13, 2.97)],
                   [(.15, .11, 2.37), (.48, .04, 2.59), (.74, -.05, 2.95), (1, -.12, 3.25)],
                   [(.08, .1, 2.21), (.12, .42, 2.49), (.03, .72, 2.78)]):
        radius = [.174 - .116 * i / (len(points) - 1) for i in range(len(points))]
        bark.append(tube(root, "Tapered star tree branch", points, radius, "Honey wood", 7))
    join_parts("CaramelTrunk_Mesh", bark)
    fused_puffs(root, "BlueMintCanopy_Mesh", [
        ((-.66, .02, 3.27), (.97, .84, .80)), ((-1.23, .02, 3.12), (.55, .62, .57)),
        ((-.73, .12, 3.92), (.61, .66, .67)), ((-.12, .34, 3.78), (.65, .64, .80)),
        ((-.57, -.52, 3.37), (.65, .51, .60)), ((-.83, .53, 3.32), (.63, .62, .59)),
    ], 388, .062, ("7DB6C8", "C9EAE5"))
    fused_puffs(root, "PeachCanopy_Mesh", [
        ((.73, 0, 3.26), (.83, .79, .78)), ((.96, -.16, 3.77), (.60, .60, .66)),
        ((1.36, .10, 3.20), (.54, .54, .54)), ((.65, -.59, 3.33), (.54, .47, .48)),
        ((.71, .54, 3.20), (.56, .49, .54)),
    ], 368, .061, ("D78EAF", "FFD6CB"))
    lights, wires = [], []
    positions = [(-1.48, -.38, 2.62, 3.06, .132), (-1.12, -.63, 2.31, 3.09, .168),
                 (-.63, -.88, 2.61, 3.12, .119), (-.23, -.69, 2.91, 3.27, .112),
                 (.39, -.66, 2.37, 3.04, .170), (.78, -.92, 2.67, 3.26, .127),
                 (1.43, -.31, 2.59, 3.18, .148), (-1.04, .66, 2.47, 3.19, .145),
                 (-.24, .73, 2.32, 3.19, .144), (1.07, .61, 2.47, 3.09, .148)]
    for i, (x, y, z, upper, size) in enumerate(positions):
        wires.append(tube(root, "Star light thread", [(x, y * .83, upper), (x + .027, y, z + size * .69)],
                          .012, "Honey gold", 4))
        lights.append(star(root, "Hanging starlight bulb", (x, y, z), size,
                           "Vanilla light" if i in (2, 5, 8) else "Starlight gold",
                           turn=.20 * math.sin(i), yaw=.21 * math.cos(i + 1), detail=1))
    join_parts("StarlightBulbs_Mesh", wires + lights)
    return [(-.55, -.72, 2.61, "FFD090", 12), (.73, .14, 2.51, "FFC288", 9)]


def flowers(root, folder):
    stems, blooms = [], []
    heads = [(-.46, -.13, .48, .169), (-.25, .13, .77, .177), (.09, .23, .93, .215),
             (.32, -.24, .49, .176), (.55, .13, .67, .169), (-.03, -.29, .49, .132)]
    for i, (x, y, z, radius) in enumerate(heads):
        stem_path = [(x * .72, y * .84, .018), (x * .71, y, z * .37), (x * .92, y + .013, z * .73), (x, y, z)]
        stems.append(tube(root, "Taffy stalk", stem_path, [.037, .037, .026, .020],
                          "Honey wood" if i % 2 else "Almond clay", 6))
        side = 1 if i % 2 else -1
        stems.append(leaf(root, "Peach sprout leaf", (x * .80 + side * .074, y - .030, .17 + .03 * (i % 3)),
                          .156, "Peach clay" if i % 3 else "Warm ivory", turn=-side * .59, yaw=-.29 * side))
        stems.append(leaf(root, "Bud leaf", (x * .68 - side * .058, y - .015, .092), .104,
                          "Almond clay" if i % 2 else "Peach silk", turn=side * .69, yaw=side * .61))
        blooms.append(star(root, "Puff star flower", (x, y, z), radius,
                           "Vanilla light" if i in (0, 2, 4) else "Starlight gold",
                           yaw=.42 * math.sin(i - 1), turn=.38 * math.cos(i)))
    for x, y in ((-.49, .06), (-.13, .27), (.18, -.13), (.50, -.03), (-.25, -.24)):
        stems.append(ball(root, "Button sprout", (x, y, .034), (.083, .067, .034), "Warm ivory", 8, 4))
    join_parts("FlowerStalks_Mesh", stems)
    join_parts("LuminousStarFlowers_Mesh", blooms)
    return [(0, -.35, .54, "FFD092", 2)]


def cloud(root, folder):
    fused_puffs(root, "MarshmallowPuffs_Mesh", [
        ((0, 0, .55), (1.13, .76, .54)), ((-1.01, .04, .56), (.64, .64, .53)),
        ((1.07, .06, .57), (.67, .63, .58)), ((-.62, .26, .99), (.76, .64, .74)),
        ((.29, .17, 1.13), (.79, .72, .80)), ((.69, -.53, .55), (.60, .49, .49)),
        ((-.56, -.49, .42), (.56, .48, .39)), ((-.10, .64, .71), (.73, .49, .53)),
    ], 1420, .048, ("B7A1CB", "FFF2E2"), ground=True)
    return []


def crescent_lamp_frame(root, position):
    center, x, y, depth = in_plane(position)
    outside, inside = moon_edges(.636, .560, .341, 18)

    def point(pair):
        return center + x * pair[0] + y * pair[1]

    rings = []
    for i in range(1, len(outside) - 1):
        a, b = point(outside[i]), point(inside[i])
        middle = a.lerp(b, .49)
        volume = .106 * math.sin(PI * i / 17) ** .58
        rings.extend((a, middle + depth * volume, b, middle - depth * volume))
    faces = ring_faces(len(outside) - 2, 4, capped=False)
    rings += [point(outside[0]), point(outside[-1])]
    start, end = len(rings) - 2, len(rings) - 1
    faces.extend((start, j, (j + 1) % 4) for j in range(4))
    faces.extend((end, start - 4 + (j + 1) % 4, start - 4 + j) for j in range(4))
    crescent = mesh(root, "Caramel wooden crescent", rings, faces, "Honey wood")
    glaze = []
    for i in range(2, len(outside) - 2):
        centerline = point(outside[i]).lerp(point(inside[i]), .38)
        glaze.append(centerline + depth * .108 * math.sin(PI * i / 17) ** .58)
    trim = tube(root, "Crescent gold inlay", glaze, .021, "Honey gold", 5)
    return crescent, trim, tuple(point(outside[0]))


def lamp(root, folder):
    root["light_color_srgb"] = "#FFB568"
    post = lathe(root, "Wooden lamppost with porcelain foot", (-.43, 0, 0),
                 [(0, .32), (.05, .37), (.16, .368), (.24, .277), (.33, .192), (.52, .145),
                  (1.86, .124), (2.11, .144), (2.24, .185), (2.40, .146)], "Caramel wood", 12)
    post.data.materials.append(MATERIALS["Warm ivory"])
    post.data.materials.append(MATERIALS["Honey gold"])
    for face in post.data.polygons:
        if face.center.z < .24:
            face.material_index = 1
        elif .24 < face.center.z < .33:
            face.material_index = 2
    moon, inlay, tip = crescent_lamp_frame(root, (-.025, 0, 2.58))
    cap = star(root, "Star finial", (tip[0], tip[1], tip[2] + .042), .126, "Honey gold", turn=-.18, detail=1)
    join_parts("WoodenMoonLamp_Mesh", [post, moon, inlay, cap])

    x, y, z = tip[0] + .024, 0, 2.49
    lantern = [tube(root, "Cat lantern cord", [(tip[0], 0, tip[2]), (x, y, 2.75)], .023, "Dark caramel", 5),
               ball(root, "Amber cat lantern", (x, y, z), (.274, .221, .228), "Warm lantern paper", 16, 8, flutes=4),
               lathe(root, "Lantern tail rim", (x, y, z - .244), [(0, .054), (.034, .101), (.057, .094)],
                     "Honey gold", 9)]
    for side in (-1, 1):
        ear = rounded_outline([(-.092, -.052), (.069, -.058), (.049 * side, .144)], trim=.33, steps=2)
        lantern.append(pillowed(root, "Rounded cat ear", ear, (x + side * .162, y - .036, z + .168),
                                .072, "Warm lantern paper"))
        facing = [(.62 * a, .65 * b) for a, b in ear]
        lantern.append(pillowed(root, "Peach ear inner", facing, (x + side * .163, y - .092, z + .188),
                                .017, "Peach clay"))
        face_y = -.208
        eye = [(x + side * .088 + .039 * t, face_y + .012 * abs(t), z + .020 - .023 * (1 - t * t))
               for t in (-1, -.5, 0, .5, 1)]
        lantern.append(tube(root, "Sleeping cat eye", eye, .0105, "Cocoa ink", 4))
        lantern.append(pillowed(root, "Peach cat cheek", ellipse(.039, .019, 10, side * .10),
                                (x + side * .146, -.191, z - .051), .013, "Peach clay"))
    lantern.append(pillowed(root, "Cat button nose", ellipse(.023, .013, 9), (x, -.223, z - .045), .008, "Cocoa ink"))
    join_parts("CatLantern_Mesh", lantern)
    return [(x, -.23, z - .03, "FFC07D", 11)]


def bench(root, folder):
    root["visual_seat_count"] = 2
    frame = [box(root, "Solid rounded seat", (0, 0, .458), (1.91, .685, .152), "Caramel wood", .072),
             box(root, "Soft caramel backrest", (0, .306, .88), (1.75, .152, .303), "Honey wood", .069)]
    for side in (-1, 1):
        px = .748 * side
        frame.append(box(root, "Wide rolled bench foot", (px, .026, .067), (.23, .662, .134), "Warm ivory", .065))
        frame.append(tube(root, "Rounded back upright", [(px, .22, .117), (px, .237, .41), (px, .33, .68),
                                                          (px, .339, .937)], [.091, .082, .074, .054], "Dark caramel", 7))
        frame.append(tube(root, "Rolled armrest and front leg", [(px, -.213, .118), (px, -.241, .44),
                                                                 (px, -.252, .596), (px, -.208, .677),
                                                                 (px, -.09, .706), (px, .214, .709)],
                          [.083, .074, .068, .073, .074, .067], "Caramel wood", 7))
    join_parts("LoveseatFrame_Mesh", frame)
    box(root, "PeachSeatCushion_Mesh", (0, -.053, .557), (1.544, .549, .111), "Peach silk", .053, 2)
    star(root, "BackrestStar_Mesh", (0, .220, .899), .109, "Warm ivory", turn=.11, detail=1)
    return []


ASSETS = (
    ("star_gate_portal", "星门传送碑", portal, (1, 6000), (.48, -1.71, .51), (760, 620), "77648D"),
    ("sugar_cloud_lantern_bridge", "糖云灯笼廊桥", bridge, (8000, 14000), (1.31, -1.79, .83), (1056, 620), "899DB9"),
    ("star_moon_floor_rune", "星月魔法阵", rune, (1, 1000), (0, -.41, 1.47), (600, 436), "514461"),
    ("starlight_tree", "奇幻星光树", tree, (1, 2000), (.48, -1.64, .33), (600, 436), "917DAA"),
    ("starflower_cluster", "星星花草丛", flowers, (1, 2000), (.20, -1.66, .76), (600, 436), "9A7991"),
    ("marshmallow_cloud_cluster", "棉花糖云朵簇", cloud, (1, 2000), (.39, -1.66, .72), (600, 436), "8594B8"),
    ("cat_moon_streetlamp", "星月猫灯路灯", lamp, (1, 2000), (.28, -1.70, .33), (600, 436), "6D668F"),
    ("caramel_loveseat", "圆角双人长椅", bench, (1, 2000), (.89, -1.55, .73), (600, 436), "9A829D"),
)


def stage_light(collection, name, kind, position, shade, power, size, target=None):
    data = bpy.data.lights.new(name, kind)
    data.energy = power
    data.color = linear_color(shade)
    if kind == 'AREA':
        data.shape, data.size = 'DISK', size
    else:
        data.shadow_soft_size = size
    obj = bpy.data.objects.new(name, data)
    collection.objects.link(obj)
    obj.location = position
    if target is not None:
        obj.rotation_euler = (target - obj.location).to_track_quat('-Z', 'Y').to_euler()
    return obj


def compositor(scene):
    group = bpy.data.node_groups.new(f"{scene.name} soft glow", 'CompositorNodeTree')
    scene.compositing_node_group = group
    group.interface.new_socket(name="Image", in_out='OUTPUT', socket_type='NodeSocketColor')
    layers = group.nodes.new('CompositorNodeRLayers')
    glare = group.nodes.new('CompositorNodeGlare')
    glare.location.x = 240
    glare.inputs["Type"].default_value = 'Fog Glow'
    glare.inputs["Threshold"].default_value = .70
    glare.inputs["Strength"].default_value = .43
    glare.inputs["Size"].default_value = .32
    output = group.nodes.new('NodeGroupOutput')
    output.location.x = 470
    group.links.new(layers.outputs["Image"], glare.inputs["Image"])
    group.links.new(glare.outputs["Image"], output.inputs["Image"])


def studio(scene, vertices, angle, resolution, color, local_lights, samples):
    minimum = Vector(tuple(min(v[i] for v in vertices) for i in range(3)))
    maximum = Vector(tuple(max(v[i] for v in vertices) for i in range(3)))
    center = (minimum + maximum) * .5
    span = max(maximum - minimum)
    direction = Vector(angle).normalized()
    rotation = (-direction).to_track_quat('-Z', 'Y')
    right, up = rotation @ Vector((1, 0, 0)), rotation @ Vector((0, 1, 0))
    screen_x, screen_y = [right.dot(v - center) for v in vertices], [up.dot(v - center) for v in vertices]
    width, height = max(screen_x) - min(screen_x), max(screen_y) - min(screen_y)
    center += right * ((max(screen_x) + min(screen_x)) * .5) + up * ((max(screen_y) + min(screen_y)) * .5)
    collection = bpy.data.collections.new("Preview studio")
    scene.collection.children.link(collection)
    collection.hide_select = True
    lens = bpy.data.cameras.new("Product camera")
    lens.type, lens.sensor_fit = 'ORTHO', 'HORIZONTAL'
    lens.ortho_scale = max(width, height * resolution[0] / resolution[1]) * 1.155
    camera = bpy.data.objects.new("Product camera", lens)
    collection.objects.link(camera)
    camera.location, camera.rotation_euler = center + direction * (span * 3.5), rotation.to_euler()
    scene.camera = camera
    floor_height = minimum.z - .009
    if minimum.z < -.2:
        floor_height -= .055
    floor_mat = material(f"Backdrop · {scene.name}", color, .94)
    extent = span * 45
    data = bpy.data.meshes.new("Product backdrop")
    data.from_pydata([(-extent, -extent, floor_height), (extent, -extent, floor_height),
                      (extent, extent, floor_height), (-extent, extent, floor_height)], [], [(0, 1, 2, 3)])
    floor = bpy.data.objects.new("Product backdrop", data)
    collection.objects.link(floor)
    data.materials.append(floor_mat)
    scene.world = bpy.data.worlds.new("Warm pearl sky")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes["Background"].inputs["Color"].default_value = (*linear_color("DBD7F3"), 1)
    scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = .41

    for label, offset, tint, intensity, size in (
        ("Peach key", (-.64, -.69, 1.03), "FFE1CB", 69, .74),
        ("Blue fill", (.80, -.39, .56), "D9EBFF", 32, .91),
        ("Warm rim", (-.13, .72, .89), "FFDCC7", 105, .65),
    ):
        stage_light(collection, label, 'AREA', center + Vector(offset) * span, tint, intensity * span ** 2,
                    size * span, center)
    for i, (*pos, tint, power) in enumerate(local_lights):
        stage_light(collection, f"Practical glow {i + 1}", 'POINT', pos, tint, power, .21)

    scene.render.engine = 'CYCLES'
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_min_samples = 8
    scene.cycles.adaptive_threshold = .045
    scene.cycles.max_bounces = 5
    scene.cycles.transparent_max_bounces = 8
    scene.render.resolution_x, scene.render.resolution_y = resolution
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.view_settings.view_transform = 'AgX'
    scene.view_settings.look = 'AgX - Medium High Contrast'
    scene.view_settings.exposure = -.37
    compositor(scene)
    for obj in collection.objects:
        obj.hide_set(True)
    return center, rotation, span


def build_assets(folder, out, samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    initial_scene = bpy.context.scene
    palette()
    results = []
    for key, label, make, budget, angle, size, background in ASSETS:
        scene = bpy.data.scenes.new(label)
        bpy.context.window.scene = scene
        scene.unit_settings.system = 'METRIC'
        scene.unit_settings.scale_length = 1
        scene.render.fps = 30
        scene.frame_start = 0
        scene.frame_end = 360 if key == "star_gate_portal" else 1
        root = empty(key)
        root["asset_name"] = label
        root["units"] = "metres"
        practicals = make(root, folder)
        scene.frame_set(0)
        bpy.context.view_layer.update()

        parts = [obj for obj in root.children_recursive if obj.type == 'MESH']
        mesh_triangles = {}
        vertices = []
        for obj in parts:
            obj.data.calc_loop_triangles()
            mesh_triangles[obj.name] = len(obj.data.loop_triangles)
            vertices.extend(obj.matrix_world @ vertex.co for vertex in obj.data.vertices)
        triangles = sum(mesh_triangles.values())
        if not budget[0] <= triangles <= budget[1]:
            raise ValueError(f"{key}: {triangles} triangles outside {budget}: {mesh_triangles}")
        root["triangle_count"] = triangles

        activate(root, *root.children_recursive)
        bpy.ops.export_scene.gltf(filepath=str(out / f"{key}.glb"), export_format='GLB',
                                  use_active_scene=True, use_selection=True, export_extras=True,
                                  export_animations=key == "star_gate_portal", export_animation_mode='ACTIONS',
                                  export_frame_step=3, export_yup=True)
        dimensions = [max(v[i] for v in vertices) - min(v[i] for v in vertices) for i in (0, 1, 2)]
        print(f"{key}: {triangles} triangles, dimensions {dimensions}", flush=True)
        result = dict(key=key, label=label, triangles=triangles, width=dimensions[0],
                      length=dimensions[1], height=dimensions[2])
        center, rotation, span = studio(scene, vertices, angle, size, background, practicals, samples)
        results.append((scene, result, center, rotation, span))

    first, _, center, rotation, span = results[0]
    bpy.context.window.scene = first
    bpy.data.scenes.remove(initial_scene)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                view = area.spaces.active
                view.shading.color_type = 'MATERIAL'
                view.overlay.show_floor = view.overlay.show_axis_x = view.overlay.show_axis_y = False
                view.region_3d.view_perspective = 'ORTHO'
                view.region_3d.view_location = center
                view.region_3d.view_rotation = rotation
                view.region_3d.view_distance = span * 1.98
    bpy.ops.wm.save_as_mainfile(filepath=str(out / "starlight_scenery.blend"), compress=True)
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=OUTPUT)
    parser.add_argument("--render", type=Path, help="Write studio renders and statistics to this directory")
    parser.add_argument("--samples", type=int, default=36)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    args.out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="star-tide-scenery-") as temp:
        results = build_assets(Path(temp), args.out, args.samples)
        if args.render:
            args.render.mkdir(parents=True, exist_ok=True)
            (args.render / "assets.json").write_text(json.dumps([result for _, result, *_ in results],
                                                               indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            for scene, result, *_ in results:
                bpy.context.window.scene = scene
                scene.frame_set(44 if result["key"] == "star_gate_portal" else 0)
                scene.render.filepath = str((args.render / f"{result['key']}.png").resolve())
                bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
