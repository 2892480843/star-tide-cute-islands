"""Build and optionally preview the observatory's wearable kite in Blender."""

import argparse
import json
import math
import random
import struct
import sys
import tempfile
import zlib
from collections import defaultdict
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
MATERIAL = {}
TRIANGLE_LIMIT = 4000


def srgb(color):
    return tuple(int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))


def linear(value):
    return value / 12.92 if value < .04045 else ((value + .055) / 1.055) ** 2.4


def clamp(value):
    return max(0., min(1., value))


def paper_texture(path):
    w, h = 256, 192
    shadow, light = srgb("59B5D8"), srgb("D3F4FA")
    rng = random.Random(167)
    rows = bytearray()
    for py in range(h):
        rows.append(0)
        v = 1 - py / (h - 1)
        for px in range(w):
            u = px / (w - 1)
            edge = abs(u - .5) * 2
            grain = .023 * math.sin(163 * v + 3 * math.sin(21 * u)) + rng.uniform(-.020, .020)
            wash = .67 * v + .22 * (1 - edge) + .055 * math.sin(19 * v - 8 * u)
            tint = clamp(.10 + wash + grain)
            rows.extend(round(255 * (low + (high - low) * tint)) for low, high in zip(shadow, light))

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    path.write_bytes(b"\x89PNG\r\n\x1a\n"
                     + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


def paint(name, color, *, glow=0, roughness=.72, texture=None):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    material.use_backface_culling = False
    shader = material.node_tree.nodes.get("Principled BSDF")
    tint = (*map(linear, srgb(color)), 1)
    material.diffuse_color = tint
    shader.inputs["Base Color"].default_value = tint
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Specular IOR Level"].default_value = .28
    if glow:
        shader.inputs["Emission Color"].default_value = tint
        shader.inputs["Emission Strength"].default_value = glow
    if texture:
        image = material.node_tree.nodes.new("ShaderNodeTexImage")
        image.image = bpy.data.images.load(str(texture))
        image.image.pack()
        material.node_tree.links.new(image.outputs["Color"], shader.inputs["Base Color"])
    MATERIAL[name] = material


def empty(name, parent=None, location=(0, 0, 0)):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent, node.location = parent, location
    return node


def mesh(parent, name, vertices, faces, material, *, uv=None, smooth=True):
    geometry = bpy.data.meshes.new(name)
    geometry.from_pydata(vertices, [], faces)
    geometry.update()
    node = bpy.data.objects.new(name, geometry)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    geometry.materials.append(MATERIAL[material])
    if uv:
        layer = geometry.uv_layers.new(name="Paper wash")
        for loop in geometry.loops:
            layer.data[loop.index].uv = uv[loop.vertex_index]
    for face in geometry.polygons:
        face.use_smooth = smooth
    return node


def soft_corners(corners, radius=.18, steps=4):
    result = []
    vertices = list(map(Vector, corners))
    for i, corner in enumerate(vertices):
        before = corner.lerp(vertices[i - 1], radius)
        after = corner.lerp(vertices[(i + 1) % len(vertices)], radius)
        for j in range(steps + 1):
            t = j / steps
            result.append((1 - t) ** 2 * before + 2 * t * (1 - t) * corner + t ** 2 * after)
    return result


def paper_height(x, y):
    ridge = .132 * math.exp(-2.8 * x * x) * math.sin(math.pi * clamp((y + .76) / 1.76))
    return ridge - .105 * (abs(x) / 1.42) ** 1.7 + .047 * y + .04 * max(0, y) ** 2


def on_paper(x, y, height=0):
    return Vector((x, y, paper_height(x, y) + height))


def tube(parent, name, points, radius, material, *, sides=6, closed=False):
    points = list(map(Vector, points))
    count = len(points)
    vertices, faces = [], []
    for i, point in enumerate(points):
        before = points[i - 1] if closed or i > 0 else point
        after = points[(i + 1) % count] if closed or i < count - 1 else point
        axis = (after - before).normalized()
        right = axis.cross(Vector((0, 0, 1))).normalized()
        up = right.cross(axis)
        for j in range(sides):
            angle = math.tau * j / sides
            vertices.append(point + radius * (right * math.cos(angle) + up * math.sin(angle)))
    for i in range(count if closed else count - 1):
        for j in range(sides):
            a, b = sides * i, sides * ((i + 1) % count)
            k = (j + 1) % sides
            faces.append((a + j, b + j, b + k, a + k))
    if not closed:
        faces.extend((tuple(range(sides)), tuple(reversed(range((count - 1) * sides, count * sides)))))
    mesh(parent, name, vertices, faces, material)


def make_sail(parent):
    half = [(0, 1.08), (-.29, .91), (-.67, .57), (-1.38, .23), (-1.46, .11),
            (-1.34, -.025), (-.93, -.205), (-.53, -.40), (-.17, -.71), (0, -.80)]
    outline = soft_corners(half + [(-x, y) for x, y in reversed(half[1:-1])], radius=.21, steps=2)
    count = len(outline)
    vertices = [on_paper(0, .13)]
    faces = [(0, i + 1, (i + 1) % count + 1) for i in range(count)]
    for ring, scale in enumerate((.24, .49, .72, .89, 1.)):
        for i, (x, y) in enumerate(outline):
            vertices.append(on_paper(x * scale, .13 + (y - .13) * scale))
            if ring:
                start = 1 + (ring - 1) * count
                j = (i + 1) % count
                faces.append((start + i, start + count + i, start + count + j, start + j))
    uv = [(.5 + px / 2.96, (py + .83) / 1.94) for px, py, _ in vertices]
    mesh(parent, "Celadon paper sail", vertices, faces, "Silk paper", uv=uv)
    tube(parent, "Gold binding", [on_paper(x, y, .009) for x, y in outline], .019, "Honey thread", closed=True)

    for side in (-1, 1):
        hem = [on_paper(.92 * x, .13 + .90 * (y - .13), .005) for x, y in outline if x * side > 0]
        tube(parent, "Woven hem", hem, .008, "Porcelain light", sides=4)
        coordinates = [(side * (1.34 * t), .09 + .19 * math.sin(math.pi * t) + .15 * t) for t in (i / 17 for i in range(18))]
        tube(parent, "Wing spar", [on_paper(x, y, -.013) for x, y in coordinates], .014, "Honey thread", sides=5)
    tube(parent, "Central spine", [on_paper(0, -.78 + .115 * i, -.016) for i in range(17)], .026, "Honey thread")
    empty("KiteNose", parent, on_paper(0, 1.065))


def star(parent, name, center, radius, material, *, rotate=0, puff=.03, rays=5):
    outline = soft_corners([
        (radius * ratio * math.cos(a), radius * ratio * math.sin(a))
        for i in range(2 * rays)
        for a, ratio in [(math.pi / 2 + rotate + i * math.pi / rays, 1 if i % 2 == 0 else .49)]
    ], radius=.26, steps=2)
    center = Vector(center)
    vertices = [center + Vector((0, 0, puff)), center - Vector((0, 0, .009))]
    vertices.extend(center + Vector((x, y, .003)) for x, y in outline)
    faces = []
    for i in range(len(outline)):
        a, b = 2 + i, 2 + (i + 1) % len(outline)
        faces.extend(((0, a, b), (1, b, a)))
    mesh(parent, name, vertices, faces, material)


def patch(parent, name, x, y, z, rx, ry, material):
    vertices = [(x, y, z + .006)] + [
        (x + rx * math.cos(math.tau * i / 12), y + ry * math.sin(math.tau * i / 12), z)
        for i in range(12)
    ]
    faces = [(0, i + 1, (i + 1) % 12 + 1) for i in range(12)]
    mesh(parent, name, vertices, faces, material)


def decorate(parent):
    crest = on_paper(0, .22, .045)
    star(parent, "Starlight crest", crest, .30, "Starlight gold", rotate=.06, puff=.059)
    for side in (-1, 1):
        patch(parent, "Sleepy star eye", side * .061, .22, crest.z + .057, .019, .026, "Storm ink")
        patch(parent, "Peach blush", side * .104, .175, crest.z + .049, .029, .014, "Peach light")
    mouth = [Vector((math.sin(a) * .022, .175 - math.cos(a) * .013, crest.z + .055)) for a in (-1., -.5, 0, .5, 1.)]
    tube(parent, "Kite smile", mouth, .0065, "Storm ink", sides=5)

    # Subtle embroidery follows the lantern constellation across the wing panels.
    constellations = (
        [(-1.11, .135), (-.89, .245), (-.65, .20), (-.49, .37)],
        [(.42, -.137), (.59, -.038), (.82, .018), (1.02, .19), (1.19, .15)],
    )
    for points in constellations:
        tube(parent, "Constellation thread", [on_paper(x, y, .012) for x, y in points], .007, "Porcelain light", sides=5)
        for i, (x, y) in enumerate(points):
            star(parent, "Embroidered glint", on_paper(x, y, .016), .057 if i in (0, 2) else .031,
                 "Starlight gold" if i in (0, 2) else "Porcelain light", puff=.011, rays=4)
    for x, y, r in ((-.16, .61, .037), (.12, .69, .045), (-.25, -.36, .040), (.14, -.52, .031),
                    (.33, .48, .025), (-.62, .02, .020), (.53, .26, .031)):
        star(parent, "Faint glint", on_paper(x, y, .012), r, "Porcelain light", puff=.006, rays=4)


def make_ribbon(parent, side):
    label = "Left" if side < 0 else "Right"
    pivot = empty("Ribbon" + label, parent, on_paper(side * .10, -.65, .028))
    verts, faces, border = [], [], []
    steps = 20
    for i in range(steps + 1):
        t = i / steps
        x = side * (.35 * t + .128 * math.sin(math.tau * t) * math.sin(math.pi * t) + .093 * t ** 2)
        y = -(1.24 if side < 0 else 1.10) * t
        z = .059 * math.sin(math.tau * (t - .16) + side * .8) * t + .048 * t
        width = .058 + .113 * math.sin(math.pi * t) ** .7 - .033 * t
        twist = .42 * math.sin(math.tau * t + side * .29)
        for j in (-1, 0, 1):
            verts.append((x + j * width * .5 * math.cos(twist), y,
                          z + j * width * .5 * math.sin(twist) + (.008 if j == 0 else 0)))
        border.append(verts[-1 if side < 0 else -3])
        if i:
            for j in range(2):
                k = (i - 1) * 3 + j
                faces.append((k, k + 3, k + 4, k + 1))
    mesh(pivot, "Waving gold silk", verts, faces, "Ribbon gold")
    tube(pivot, "Light catching edge", border, .007, "Honey thread", sides=5)
    star(pivot, "Tail charm", Vector(verts[-2]) + Vector((0, -.025, .016)), .075,
         "Starlight gold", puff=.019, rotate=side * .16)
    empty("Stardust" + label, pivot, verts[-2])


def combine_by_material(root):
    groups = defaultdict(list)
    for node in root.children_recursive:
        if node.type == "MESH":
            groups[(node.parent, node.data.materials[0])].append(node)
    for (parent, material), objects in groups.items():
        if len(objects) == 1:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objects[0]
        bpy.ops.object.join()
        bpy.context.object.name = f"{parent.name} {material.name}"


def triangle_count(path):
    with path.open("rb") as stream:
        stream.seek(12)
        json_size, tag = struct.unpack("<I4s", stream.read(8))
        assert tag == b"JSON", "GLB JSON chunk is missing"
        gltf = json.loads(stream.read(json_size))
    return sum(gltf["accessors"][primitive["indices"]]["count"] // 3
               for mesh_data in gltf["meshes"] for primitive in mesh_data["primitives"])


def render_preview(path):
    scene = bpy.context.scene
    scene.world = bpy.data.worlds.new("Twilight")
    scene.world.use_nodes = True
    background = scene.world.node_tree.nodes.get("Background")
    background.inputs["Color"].default_value = (.047, .072, .14, 1)
    background.inputs["Strength"].default_value = .72
    focus = Vector((0, -.28, 0))

    def aim(obj, location):
        obj.location = location
        obj.rotation_euler = (focus - obj.location).to_track_quat("-Z", "Y").to_euler()

    for name, pos, power, size, color in (
        ("Warm key", (1.2, 1.0, 4), 340, 4, (1, .86, .71)),
        ("Sky fill", (-3, -.9, 2.5), 280, 3, (.58, .76, 1)),
        ("Rim", (.9, -3, 2.1), 220, 2.6, (.66, .78, 1)),
    ):
        light = bpy.data.lights.new(name, "AREA")
        light.energy, light.shape, light.size, light.color = power, "DISK", size, color
        obj = bpy.data.objects.new(name, light)
        scene.collection.objects.link(obj)
        aim(obj, pos)
    camera = bpy.data.cameras.new("Kite preview")
    camera.type, camera.ortho_scale = "ORTHO", 4.30
    scene.camera = bpy.data.objects.new("Kite preview", camera)
    scene.collection.objects.link(scene.camera)
    aim(scene.camera, (2.10, -2.65, 6.5))
    scene.render.engine = "CYCLES"
    scene.cycles.samples, scene.cycles.use_denoising = 24, True
    scene.view_settings.view_transform = "AgX"
    scene.render.resolution_x, scene.render.resolution_y = 960, 870
    scene.render.resolution_percentage = 100
    scene.render.filepath = str(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "art/models/observatory/starlight_kite.glb")
    parser.add_argument("--preview", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with tempfile.TemporaryDirectory() as directory:
        texture = Path(directory) / "starlight-paper.png"
        paper_texture(texture)
        paint("Silk paper", "88CCE3", glow=.13, texture=texture)
    paint("Honey thread", "FFCF7A", glow=.28, roughness=.52)
    paint("Porcelain light", "FFF1C9", glow=.32)
    paint("Starlight gold", "FFD26B", glow=.43, roughness=.49)
    paint("Ribbon gold", "ECA647", glow=.15, roughness=.62)
    paint("Peach light", "EF9D70", glow=.14)
    paint("Storm ink", "584064", roughness=.85)

    kite = empty("StarlightKiteDesign")
    make_sail(kite)
    decorate(kite)
    for side in (-1, 1):
        make_ribbon(kite, side)
    combine_by_material(kite)

    args.out.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(args.out), export_format="GLB", export_animations=False,
                              export_apply=True, export_extras=False)
    count = triangle_count(args.out)
    if not 0 < count < TRIANGLE_LIMIT:
        raise SystemExit(f"Kite triangle budget exceeded: {count} of {TRIANGLE_LIMIT}")
    print(f"Starlight kite: {count} triangles")
    if args.preview:
        render_preview(args.preview)


if __name__ == "__main__":
    main()
