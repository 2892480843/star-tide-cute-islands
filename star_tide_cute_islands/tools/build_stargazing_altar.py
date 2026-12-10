"""Build the Observatory's painted clay model and an optional studio render."""

import argparse
import math
import random
import struct
import sys
import tempfile
import zlib
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
TAU = math.tau
DECK = .84
SLOT_RADIUS = 5.04
MATERIALS = {}
GLAZES = (
    ("Lantern", "A5573F", "FFB46B", "FFE2A0"),
    ("Wings", "4B6BB4", "91CBFA", "D3EAFF"),
    ("Chime", "7152A1", "BC9AF0", "EAD4FF"),
    ("Tide", "4965AC", "83CFFF", "C2EDFF"),
    ("Comet", "A94C76", "F49FBA", "FFCFDB"),
)


def rgb(value):
    return [int(value[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def linear(channel):
    return channel / 12.92 if channel <= .04045 else ((channel + .055) / 1.055) ** 2.4


def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


def image_map(directory, name, size, pixels):
    data = bytearray()
    for y in range(size):
        data.append(0)
        for x in range(size):
            data.extend(round(255 * min(1, max(0, c))) for c in pixels((x + .5) / size, 1 - (y + .5) / size))
    path = directory / (name + ".png")
    header = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(data)) + chunk(b"IEND", b""))
    image = bpy.data.images.load(str(path))
    image.pack()
    return image


def brushwork(low, high, seed, ceramic):
    a, b = rgb(low), rgb(high)
    rng = random.Random(seed)

    def shade(u, v):
        sweep = math.sin(TAU * (5 * u + .45 * v) + .68 * math.sin(TAU * 2 * v))
        fine = math.sin(TAU * (19 * u + 2 * v) + 1.8 * math.sin(TAU * 3 * v))
        weight = .47 + .26 * v + .10 * sweep + .035 * fine + rng.uniform(-.025, .025)
        if ceramic:
            shine = max(0, 1 - abs(u - .33 - .08 * math.sin(TAU * v)) * 6)
            weight += .18 * shine * math.sin(math.pi * v)
        return [x + (y - x) * weight for x, y in zip(a, b)]

    return shade


def disk_paint(emission):
    a, b = rgb("9E5528"), rgb("FFD083")
    ivory, flame = rgb("FFF0B6"), rgb("FFBB59")
    stars = ((-.62, .24), (-.44, .46), (-.25, .34), (-.12, .51), (.43, -.35), (.55, -.13), (.69, -.21),
             (.24, .59), (.34, .43), (-.45, -.52), (-.29, -.42), (-.27, -.64))
    links = ((0, 1), (1, 2), (2, 3), (4, 5), (5, 6), (7, 8), (9, 10), (10, 11))

    def shade(u, v):
        x, y = 2 * u - 1, 2 * v - 1
        radius = math.hypot(x, y)
        angle = math.atan2(y, x)
        ripple = .055 * math.sin(47 * radius + 4 * math.sin(angle * 5)) + .04 * math.sin(19 * x + 36 * y)
        weight = .29 + .54 * max(0, 1 - radius) + ripple
        base = [p + (q - p) * weight for p, q in zip(a, b)]
        lines = min(abs(radius - ring) for ring in (.34, .73, .78, .92, .96))
        if .80 < radius < .91:
            tick = abs(math.sin(24 * angle)) if radius > .865 else abs(math.sin(12 * angle))
            lines = min(lines, tick * .087)
        if .43 < radius < .72:
            for px, py in stars:
                lines = min(lines, math.hypot(x - px, y - py) - .011)
            for i, j in links:
                px, py = stars[i]
                qx, qy = stars[j]
                dx, dy = qx - px, qy - py
                t = min(1, max(0, ((x - px) * dx + (y - py) * dy) / (dx * dx + dy * dy)))
                lines = min(lines, math.hypot(x - px - t * dx, y - py - t * dy) + .003)
        glow = max(0, 1 - lines / .024) ** 2
        ink = min(1, max(0, 1 - lines / .011))
        if emission:
            return [c * (.27 + .24 * max(0, 1 - radius) + .82 * glow) for c in flame]
        return [min(1, p + .17 * g * glow + (q - p) * ink) for p, g, q in zip(base, flame, ivory)]

    return shade


def paint(name, tint, roughness, *, texture=None, metal=0, emission=None, glow=0):
    color = (*map(linear, rgb(tint)), 1)
    material = bpy.data.materials.new(name)
    material.diffuse_color = color
    material.use_nodes = True
    nodes = material.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Emission Color"].default_value = color
    bsdf.inputs["Emission Strength"].default_value = glow
    for image, socket in ((texture, "Base Color"), (emission, "Emission Color")):
        if image:
            node = nodes.new("ShaderNodeTexImage")
            node.image = image
            material.node_tree.links.new(node.outputs["Color"], bsdf.inputs[socket])
    MATERIALS[name] = material


def palette(directory):
    for i, (name, low, high, roughness, metal, ceramic) in enumerate((
        ("Ivory", "E7C8B1", "FFF7E9", .68, 0, False),
        ("Porcelain", "D7B1BD", "F9E3CB", .71, 0, False),
        ("Bronze", "8E5347", "D69860", .62, .12, False),
        ("Gold", "C17C44", "FFDB90", .48, .10, False),
        ("Champagne", "E7AD61", "FFE8B1", .57, .06, False),
        ("NightEnamel", "514772", "9483AB", .49, 0, True),
    )):
        image = image_map(directory, name, 128, brushwork(low, high, 17 + i, ceramic))
        paint(name, high, roughness, texture=image, metal=metal)
    for i, (name, low, middle, light) in enumerate(GLAZES):
        texture = image_map(directory, name, 128, brushwork(low, middle, 9 + i, True))
        paint(name, middle, .36, texture=texture, glow=.06)
        paint(name + "Lit", light, .43, glow=.72)
    paint("Pearl", "FFF1CB", .54, glow=.16)
    paint("Starlight", "FFDA8E", .51, glow=1.05)
    paint("Ink", "55396D", .78)
    color = image_map(directory, "StarChartPaint", 448, disk_paint(False))
    light = image_map(directory, "StarChartGlow", 448, disk_paint(True))
    paint("StarChart", "DE9E59", .58, texture=color, emission=light, glow=.79)


def group(parent, name, location=(0, 0, 0)):
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.parent, obj.location = parent, location
    return obj


def mesh(parent, name, vertices, faces, material, loc, *, uv=None):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.parent, obj.location = parent, loc
    data.materials.append(MATERIALS[material])
    layer = data.uv_layers.new(name="Paint")
    for polygon in data.polygons:
        polygon.use_smooth = len(polygon.vertices) == 4
        coordinates = [uv[data.loops[i].vertex_index] for i in polygon.loop_indices] if uv else None
        if coordinates:
            wraps = max(u for u, _ in coordinates) - min(u for u, _ in coordinates) > .75
            for i, (u, v) in zip(polygon.loop_indices, coordinates):
                layer.data[i].uv = (u + 1 if wraps and u < .25 else u, v)
    return obj


def lathe(parent, name, loc, profile, material, steps=32, *, planar=False, scallop=0):
    vertices, uv, rings, faces = [], [], [], []
    radius = max(r for r, _ in profile)
    height = profile[-1][1] - profile[0][1]
    for r, z in profile:
        ring = []
        for i in range(steps if r else 1):
            t = TAU * i / steps
            curve = r * (1 + scallop * math.cos(8 * t))
            x, y = curve * math.cos(t), curve * math.sin(t)
            ring.append(len(vertices))
            vertices.append((x, y, z))
            uv.append((.5 + x / (2 * radius), .5 + y / (2 * radius)) if planar else (i / steps, (z - profile[0][1]) / height))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(steps):
            j = (i + 1) % steps
            if len(a) == 1:
                faces.append((a[0], b[j], b[i]))
            elif len(b) == 1:
                faces.append((a[i], a[j], b[0]))
            else:
                faces.append((a[i], a[j], b[j], b[i]))
    obj = mesh(parent, name, vertices, faces, material, loc, uv=None if planar else uv)
    if planar:
        for loop in obj.data.loops:
            obj.data.uv_layers.active.data[loop.index].uv = uv[loop.vertex_index]
    return obj


def cushion(parent, name, radius, bottom, top, material, sides, loc=(0, 0, 0)):
    h = top - bottom
    rounded = min(.17, h * .57, radius * .25)
    return lathe(parent, name, loc, [
        (0, bottom), (radius - rounded, bottom), (radius - .25 * rounded, bottom + h * .15),
        (radius, bottom + h * .35), (radius, top - h * .31), (radius - .25 * rounded, top - h * .11),
        (radius - rounded, top), (0, top),
    ], material, sides)


def torus(parent, name, loc, radius, width, depth, material, major=64, minor=8):
    vertices, uv, faces = [], [], []
    for i in range(major):
        a = TAU * i / major
        ca, sa = math.cos(a), math.sin(a)
        for j in range(minor):
            b = TAU * j / minor
            r = radius + width * math.cos(b)
            vertices.append((r * ca, r * sa, depth * math.sin(b)))
            uv.append((i / major, j / minor))
            faces.append((i * minor + j, (i + 1) % major * minor + j,
                          (i + 1) % major * minor + (j + 1) % minor, i * minor + (j + 1) % minor))
    return mesh(parent, name, vertices, faces, material, loc, uv=uv)


def medallion(parent, name, loc, outline, height, material):
    count = len(outline)
    vertices = [(0, 0, -height)]
    for scale, z in ((.71, -.86 * height), (1, 0), (.76, .83 * height)):
        vertices.extend((x * scale, y * scale, z) for x, y in outline)
    vertices.append((0, 0, height))
    faces = []
    for i in range(count):
        j = (i + 1) % count
        faces.append((0, 1 + j, 1 + i))
        for ring in range(2):
            a = 1 + count * ring
            faces.append((a + i, a + j, a + count + j, a + count + i))
        faces.append((1 + 2 * count + i, 1 + 2 * count + j, len(vertices) - 1))
    r = max(math.hypot(x, y) for x, y in outline)
    return mesh(parent, name, vertices, faces, material, loc, uv=[(.5 + x / (2*r), .5 + y / (2*r)) for x, y, _ in vertices])


def sparkle(parent, name, loc, radius, material, *, points=4, depth=None, twist=0):
    outline = []
    for i in range(2 * points):
        a = math.pi / 2 + i * math.pi / points + twist
        r = radius if i % 2 == 0 else radius * (.50 if points == 5 else .35)
        outline.append((r * math.cos(a), r * math.sin(a)))
    if radius < .16:
        return medallion(parent, name, loc, outline, depth or radius * .26, material)
    rounded = []
    for i, (x, y) in enumerate(outline):
        for j in (i - 1, (i + 1) % len(outline)):
            other = outline[j]
            rounded.append((.88 * x + .12 * other[0], .88 * y + .12 * other[1]))
    return medallion(parent, name, loc, rounded, depth or radius * .26, material)


def poly_ribbon(parent, name, path, width, material):
    vertices, faces = [], []
    for i, center in enumerate(path):
        origin = Vector(center)
        tangent = Vector(path[min(i + 1, len(path) - 1)]) - Vector(path[max(0, i - 1)])
        side = Vector((-tangent.y, tangent.x, 0)).normalized() * width
        vertices.extend((tuple(origin - side), tuple(origin + side)))
        if i:
            a = 2 * i
            faces.append((a - 2, a, a + 1, a - 1))
    return mesh(parent, name, vertices, faces, material, (0, 0, 0))


def stage(root):
    stairs = group(root, "Stairs")
    ornament = group(root, "StepOrnament")
    for i, radius in enumerate((7.55, 6.90, 6.25), 1):
        top = DECK * i / 3
        cushion(stairs, f"Step_{i}", radius, top - .33, top, "Ivory", 72)
        torus(ornament, f"GoldEdge_{i}", (0, 0, top - .17), radius - .012, .035, .048, "Gold", 64, 5)
    for i in range(30):
        a = TAU * i / 30
        center = (6.13 * math.cos(a), 6.13 * math.sin(a), DECK + .006)
        sparkle(ornament, "InlaidTile", center, .104, "Gold", depth=.014, twist=a)
    for i in range(10):
        a = TAU * (i + .5) / 10
        accent = group(ornament, "CloudChasing", (7.05 * math.cos(a), 7.05 * math.sin(a), .285))
        accent.rotation_euler.z = a - math.pi / 2
        for sign in (-1, 1):
            path = [(sign * (.13 + .42*t), .056 * math.sin(math.pi * t), .005) for t in (0, .15, .35, .60, .80, 1)]
            poly_ribbon(accent, "PaintedCloud", path, .022, "Bronze")
        sparkle(accent, "CloudPearl", (0, 0, 0), .095, "Champagne", depth=.026)
    chart = group(root, "StarDial", (0, 0, DECK))
    cushion(chart, "SetInBronze", 4.02, -.065, .015, "Bronze", 80)
    lathe(chart, "PaintedStarMap", (0, 0, 0), [(0, -.025), (3.86, -.025), (3.91, .002), (3.86, .018), (0, .018)],
          "StarChart", 80, planar=True)
    torus(chart, "FineGoldBead", (0, 0, .012), 3.93, .040, .019, "Champagne", 80, 6)
    sparkle(chart, "WindRose", (0, 0, .020), 1.47, "Starlight", depth=.015)
    sparkle(chart, "WindRosePearl", (0, 0, .027), .63, "Pearl", depth=.021, twist=math.pi / 4)
    for i in range(8):
        a = TAU * i / 8
        sparkle(chart, "CompassJewel", (2.78*math.cos(a), 2.78*math.sin(a), .027), .125, "Starlight", depth=.014, twist=a)


def badge(parent, index):
    if index == 1:
        cushion(parent, "LanternBody", .24, 0, .084, "Champagne", 16)
        torus(parent, "LanternHandle", (0, .225, .058), .092, .022, .018, "Pearl", 12, 5)
        sparkle(parent, "LanternStar", (0, -.014, .096), .138, "Starlight", depth=.024)
    elif index == 2:
        for sign in (-1, 1):
            points = [(.02, -.22), (.28, -.10), (.34, .20), (.19, .14), (.18, .08), (.07, .12)]
            outline = [(sign*x, y) for x, y in (points if sign == 1 else reversed(points))]
            medallion(parent, "JumpWing", (0, 0, .052), outline, .032, "Pearl")
        sparkle(parent, "WingStar", (0, -.013, .096), .128, "Starlight", depth=.027)
    elif index == 3:
        outline = [(-.25, -.19), (.25, -.19), (.23, -.08), (.16, .10), (.13, .21), (0, .25),
                   (-.13, .21), (-.16, .10), (-.23, -.08)]
        medallion(parent, "BellGold", (0, .022, .059), outline, .040, "Champagne")
        sparkle(parent, "BellTongue", (0, -.202, .048), .095, "Starlight", depth=.026)
    elif index == 4:
        a = [i / 12 * math.pi for i in range(13)]
        shape = [(math.cos(t) * .27, math.sin(t) * .33 - .12) for t in a] + [(-.12, -.21), (.12, -.21)]
        medallion(parent, "Shell", (0, 0, .042), shape, .042, "Champagne")
        sparkle(parent, "PearlInShell", (0, -.044, .086), .158, "Pearl", depth=.026)
    else:
        for y in (-.14, .01):
            poly_ribbon(parent, "CometTrail", [(-.29, y, .051), (-.03, y + .075, .055), (.17, y + .146, .064)], .033, "Champagne")
        sparkle(parent, "RacingComet", (.105, .111, .074), .193, "Starlight", points=5, twist=-.39)


def pedestal(root, index, glaze):
    angle = math.radians(-90) + (index - .5) * TAU / 5
    x, y = SLOT_RADIUS * math.cos(angle), SLOT_RADIUS * math.sin(angle)
    base = group(root, f"Slot_{index:02d}", (x, y, DECK))
    base.rotation_euler.z = angle + math.pi / 2
    body = group(base, "Pedestal")
    cushion(body, "PorcelainFoot", .89, -.019, .175, "Porcelain", 20)
    lathe(body, "CarvedBronze", (0, 0, 0), [
        (0,.10), (.70,.10), (.78,.17), (.75,.23), (.54,.31), (.45,.43), (.46,.56), (.62,.65),
        (.70,.74), (.70,.81), (.63,.865), (0,.865),
    ], "Bronze", 20, scallop=.027)
    lathe(body, "GlazedShoulder", (0, 0, 0), [
        (0,.37), (.47,.37), (.489,.42), (.442,.50), (.461,.57), (.548,.64), (.545,.673), (0,.673),
    ], glaze, 20, scallop=.033)
    torus(body, "BronzeFillet", (0, 0, .815), .67, .033, .027, "Champagne", 20, 5)
    cushion(body, "EnamelSocket", .57, .824, .902, glaze, 20)
    for i in range(5):
        a = TAU * i / 5
        sparkle(body, "SocketStud", (.579 * math.cos(a), .579 * math.sin(a), .879), .075, "Gold", depth=.019, twist=a)
    glyph = group(base, "Seal", (0, -.083, .915))
    glyph.rotation_euler.x = math.radians(20)
    badge(glyph, index)
    group(base, f"Socket_{index:02d}", (0, 0, 1.09))
    lit = group(base, f"Lit_{index:02d}")
    torus(lit, "SocketHalo", (0, 0, .933), .547, .041, .032, glaze + "Lit", 20, 5)
    cushion(lit, "AwakenedGem", .193, 1.081, 1.156, glaze + "Lit", 12)
    sparkle(lit, "AwakenedStar", (0, 0, 1.26), .206, "Starlight", points=5)
    return body, lit


def armillary(root):
    assembly = group(root, "Armillary", (0, 0, 5.82))
    for index, (radius, rotation) in enumerate((
        (3.66, (70, 8, 27)), (3.22, (59, -31, 126)), (2.70, (28, 12, 3)),
    ), 1):
        ring = group(assembly, f"Orbit_{index:02d}")
        ring.rotation_euler = tuple(map(math.radians, rotation))
        torus(ring, "CastGoldRing", (0, 0, 0), radius, .224 if index == 1 else .169, .152, "Gold", 64, 8)
        torus(ring, "RingLight", (0, 0, .134), radius, .046, .027, "Champagne", 64, 5)
        if index == 1:
            for i in range(12):
                a = TAU * i / 12
                loc = (radius * math.cos(a), radius * math.sin(a), .172)
                sparkle(ring, "GiltSector", loc, .106 if i % 3 else .185, "Pearl", depth=.026, twist=a)
    center = group(assembly, "NorthStar")
    center.rotation_euler = (math.radians(74), 0, math.radians(-11))
    sparkle(center, "CastStar", (0, 0, 0), 1.15, "Gold", points=5, depth=.32)
    sparkle(center, "SugarGlaze", (0, 0, .222), .89, "Starlight", points=5, depth=.16)
    sparkle(center, "SugarGlazeBack", (0, 0, -.222), .89, "Champagne", points=5, depth=.16)
    for i, (x, y, z, r) in enumerate(((-3.85,-1.28,6.73,.43), (-2.77,2.42,7.94,.28), (-4.18,1.79,4.51,.24),
                                     (3.81, .57, 7.06,.44), (2.92, 2.14, 4.20,.28), (2.78,-1.98,8.86,.25),
                                     (-.66,-.83,9.31,.21), (3.97,-2.12,5.08,.32)), 1):
        star = sparkle(assembly, f"FloatingStar_{i:02d}", (x, y, z - 5.82), r, "Starlight" if i % 2 else "Champagne", points=5)
        star.rotation_euler = (math.radians(52 + 8 * i), .11, .37 * i)


def merge_group(parent, name, *, descendants=True):
    objects = [obj for obj in (parent.children_recursive if descendants else parent.children) if obj.type == "MESH"]
    if not objects:
        return
    active = objects[0]
    if len(objects) > 1:
        bpy.ops.object.select_all(action="DESELECT")
        for item in objects:
            item.select_set(True)
        bpy.context.view_layer.objects.active = active
        bpy.ops.object.join()
    active.name = name


def aim(obj, point):
    obj.rotation_euler = (Vector(point) - obj.location).to_track_quat("-Z", "Y").to_euler()


def studio(path):
    paint("Backdrop", "7875A1", .92)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -.059))
    bpy.context.object.data.materials.append(MATERIALS["Backdrop"])
    for location, target, power, size, color in (
        ((-6, -10, 14), (0, 0, 2), 3050, 10, (1, .79, .65)),
        ((8, -3, 11), (0, 0, 4), 2190, 9, (.66, .82, 1)),
        ((-2, 8, 11), (0, 0, 3), 3000, 8, (.90, .71, 1)),
    ):
        bpy.ops.object.light_add(type="AREA", location=location)
        lamp = bpy.context.object
        lamp.data.energy, lamp.data.shape, lamp.data.size, lamp.data.color = power, "DISK", size, color
        aim(lamp, target)
    bpy.ops.object.camera_add(location=(9.9, -23.2, 17.4))
    camera = bpy.context.object
    camera.data.type, camera.data.ortho_scale = "ORTHO", 17.8
    aim(camera, (0, 0, 3.02))
    scene = bpy.context.scene
    scene.camera = camera
    scene.world = bpy.data.worlds.new("Lavender ambient")
    scene.world.color = (.28, .27, .31)
    scene.render.engine = "CYCLES"
    scene.cycles.samples, scene.cycles.use_denoising = 28, True
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.resolution_x, scene.render.resolution_y = 1240, 1040
    scene.render.resolution_percentage = 100
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "art/models/observatory/stargazing_altar.glb")
    parser.add_argument("--preview", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as directory:
        palette(Path(directory))
    root = group(None, "Observatory")
    stage(root)
    for i, (name, _, _, _) in enumerate(GLAZES, 1):
        body, lit = pedestal(root, i, name)
        merge_group(body, f"GlazedPedestal_{i:02d}")
        merge_group(lit, f"GlowingSeal_{i:02d}")
    armillary(root)
    merge_group(bpy.data.objects["StepOrnament"], "CarvedStepInlay")
    merge_group(bpy.data.objects["StarDial"], "StarDisc")
    for i in range(1, 4):
        merge_group(bpy.data.objects[f"Orbit_{i:02d}"], f"GildedOrbit_{i:02d}")
    merge_group(bpy.data.objects["NorthStar"], "StarCore")
    triangles = sum(len(face.vertices) - 2 for obj in root.children_recursive if obj.type == "MESH" for face in obj.data.polygons)
    print(f"Observatory triangles: {triangles}", flush=True)
    if not 18000 <= triangles <= 28000:
        raise SystemExit("Observatory is outside the 18,000–28,000 triangle budget")
    bpy.ops.export_scene.gltf(filepath=str(args.out), export_format="GLB", export_animations=False, export_apply=True)
    if args.preview:
        args.preview.parent.mkdir(parents=True, exist_ok=True)
        studio(args.preview)


if __name__ == "__main__":
    main()
