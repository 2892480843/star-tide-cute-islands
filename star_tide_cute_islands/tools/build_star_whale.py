"""Build the stargazing altar's articulated cloud whale with Blender."""

import argparse
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
BODY = (
    (-18.8, .15, 0, 0), (-17.0, .1, 1.55, 1.20), (-14.4, .1, 2.85, 2.12),
    (-10.3, .14, 5.13, 3.60), (-5.1, .30, 7.31, 5.20), (.4, .53, 8.68, 6.53),
    (5.1, .57, 8.88, 6.64), (9.4, .30, 8.04, 5.73), (12.7, -.04, 6.39, 4.35),
    (15.1, -.38, 4.07, 2.73), (16.18, -.56, 2.18, 1.42), (16.65, -.58, 0, 0),
)


def linear(hex_color):
    channels = [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4 for c in channels)


def material(name, hex_color, *, alpha=1, roughness=.57, glow=0, colored=False):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    color = (*linear(hex_color), alpha)
    mat.diffuse_color = color
    surface = mat.node_tree.nodes.get("Principled BSDF")
    surface.inputs["Base Color"].default_value = color
    surface.inputs["Alpha"].default_value = alpha
    surface.inputs["Roughness"].default_value = roughness
    if colored:
        gradient = mat.node_tree.nodes.new("ShaderNodeVertexColor")
        gradient.layer_name = "CloudColors"
        mat.node_tree.links.new(gradient.outputs["Color"], surface.inputs["Base Color"])
    if glow:
        surface.inputs["Emission Color"].default_value = color
        surface.inputs["Emission Strength"].default_value = glow
    if alpha < 1:
        mat.surface_render_method = "BLENDED"
        mat.use_backface_culling = True
    return mat


def node(name, parent=None, position=(0, 0, 0)):
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    obj.location = position
    return obj


def mesh(parent, name, vertices, faces, mat, *, smooth=False, colors=None):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    data.materials.append(mat)
    for face in data.polygons:
        face.use_smooth = smooth
    if colors:
        layer = data.color_attributes.new(name="CloudColors", type="FLOAT_COLOR", domain="POINT")
        for i, color in enumerate(colors):
            layer.data[i].color = (*color, 1)
    return obj


def mix(a, b, factor):
    return tuple(x + (y - x) * factor for x, y in zip(a, b))


def cubic(a, b, c, d, t):
    return b + .5 * t * ((c - a) + t * ((2 * a - 5 * b + 4 * c - d) + t * (3 * (b - c) + d - a)))


def profile_at(rows, axis):
    for i, (left, right) in enumerate(zip(rows, rows[1:])):
        if axis <= right[0]:
            before, after = rows[max(0, i - 1)], rows[min(len(rows) - 1, i + 2)]
            t = max(0, (axis - left[0]) / (right[0] - left[0]))
            return tuple(cubic(a, b, c, d, t) for a, b, c, d in zip(before[1:], left[1:], right[1:], after[1:]))
    return rows[-1][1:]


def body_point(y, angle, raised=0):
    z, width, height = profile_at(BODY, y)
    return ((width + raised) * math.cos(angle), y, z + (height + raised) * math.sin(angle))


def connect(rings, faces, reverse=False):
    for left, right in zip(rings, rings[1:]):
        sides = max(len(left), len(right))
        for j in range(sides):
            k = (j + 1) % sides
            if len(left) == 1:
                face = (left[0], right[j], right[k])
            elif len(right) == 1:
                face = (left[j], right[0], left[k])
            else:
                face = (left[j], right[j], right[k], left[k])
            faces.append(face[::-1] if reverse else face)


def loft(parent, name, mat, stations, point_at, *, sides=24, shades=None, reverse=False):
    vertices, faces, rings, colors = [], [], [], []
    for i, axis in enumerate(stations):
        count = 1 if i in (0, len(stations) - 1) else sides
        ring = []
        for j in range(count):
            angle = j * math.tau / count
            ring.append(len(vertices))
            vertices.append(point_at(axis, angle))
            if shades:
                colors.append(shades(axis, math.sin(angle)))
        rings.append(ring)
    connect(rings, faces, reverse)
    return mesh(parent, name, vertices, faces, mat, smooth=True, colors=colors)


def steps(low, high, count):
    return [low + (high - low) * i / count for i in range(count + 1)]


def cloud_shade(y, vertical):
    belly, milk = linear("7D92DF"), linear("E0F8FF")
    flank, rim = linear("5393DE"), linear("93CEF7")
    if vertical < -.12:
        weight = max(0, min(1, (-vertical - .12 + .07 * math.sin(y * .32)) * 1.38))
        return mix(flank, mix(belly, milk, .58), weight)
    return mix(flank, rim, min(1, vertical * 1.15 + .14 * (1 + math.cos(y * .43))))


def lobe(parent, name, rows, mat, *, mirrored=False):
    def position(x, angle):
        y, z, width, height = profile_at(rows, x)
        side = -x if mirrored else x
        return (side, y + width * math.cos(angle), z + height * math.sin(angle))

    return loft(parent, name, mat, steps(rows[0][0], rows[-1][0], 7), position,
                sides=14, reverse=not mirrored)


def ellipsoid(parent, name, center, radius, mat, count=5):
    x, y, z = center
    sx, sy, sz = radius

    def surface(phase, angle):
        r = math.sin(phase)
        return (x + sx * r * math.cos(angle), y - sy * math.cos(phase), z + sz * r * math.sin(angle))

    return loft(parent, name, mat, steps(0, math.pi, count), surface, sides=10)


def face_patch(parent, name, mat, y, angle, width, height, *, raised=.105, star=False):
    verts = [body_point(y, angle, raised)]
    count = 8 if star else 18
    for i in range(count):
        theta = math.tau * i / count
        r = .30 if star and i % 2 else 1
        verts.append(body_point(y + width * r * math.cos(theta), angle + height * r * math.sin(theta), raised))
    faces = [(0, i + 1, (i + 1) % count + 1) for i in range(count)]
    return mesh(parent, name, verts, faces, mat)


def smile(parent, mat):
    curve = bpy.data.curves.new("Happy smile", "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u, curve.bevel_resolution, curve.bevel_depth = 4, 1, .165
    curve.use_fill_caps = True
    spline = curve.splines.new("BEZIER")
    spline.bezier_points.add(10)
    for i, point in enumerate(spline.bezier_points):
        t = i / 5 - 1
        x, z = t * 4.45, -2.25 + 1.31 * t * t
        low, high = 10.3, BODY[-1][0] - .001
        for _ in range(20):
            y = (low + high) / 2
            mid, rx, rz = profile_at(BODY, y)
            if (x / rx) ** 2 + ((z - mid) / rz) ** 2 < 1:
                low = y
            else:
                high = y
        point.co = (x, low + .144, z)
        point.handle_left_type = point.handle_right_type = "AUTO"
        point.radius = 1 - .35 * t * t
    obj = bpy.data.objects.new("Happy smile", curve)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    curve.materials.append(mat)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")


def whale():
    body = material("Translucent blue cloud", "FFFFFF", alpha=.76, roughness=.48, glow=.13, colored=True)
    flipper = material("Lilac translucent fins", "9FAFF2", alpha=.77, roughness=.44, glow=.16)
    soft_lilac = material("Silvery cloud fringe", "B0C7FF", alpha=.85, glow=.37)
    cloud = material("Moonlit cloud foam", "DDE8FF", roughness=.9, glow=.31)
    pink = material("Strawberry cheeks", "F99EBC", roughness=.62, glow=.18)
    plum = material("Blueberry ink", "282443", roughness=.39)
    white = material("Warm starlight", "FFF2DB", roughness=.46, glow=.62)
    gold = material("Milled star gold", "FFD376", roughness=.47, glow=.5)

    root = node("StarCloudWhale")
    loft(root, "Sculpted opal body", body, steps(BODY[0][0], BODY[-1][0], 28), body_point,
         sides=32, shades=cloud_shade)
    tail = node("Tail", root, (0, -14.8, .08))
    tail_rows = ((-9.55, 1.35, 0, 0), (-8.1, 1.09, 2.68, .94), (-5.7, .66, 2.48, 1.20),
                 (-3.0, .39, 1.77, 1.37), (-.8, .20, 2.05, 1.59), (1.5, .21, 0, 0))

    def peduncle(y, angle):
        z, width, height = profile_at(tail_rows, y)
        return (width * math.cos(angle), y, z + height * math.sin(angle))

    loft(tail, "Tail stem", flipper, steps(-9.55, 1.5, 9), peduncle, sides=14)
    fluke = ((0, -7.53, .96, 2.38, .97), (2.4, -8.1, 1.12, 3.30, 1.11),
             (5.3, -8.4, 1.54, 3.45, 1.07), (8.6, -9.14, 2.10, 2.43, .75),
             (11.5, -10.5, 3.16, 1.40, .44), (13.95, -12.70, 4.22, 0, 0))
    fin = ((-.8, 0, 0, 0, 0), (.9, -.11, -.25, 3.04, 1.15), (3.0, -.91, -1.31, 3.05, 1.02),
           (5.6, -2.59, -2.31, 2.12, .75), (8.4, -4.10, -2.84, 1.25, .52), (9.7, -5.65, -2.45, 0, 0))
    for side in (-1, 1):
        mirrored = side < 0
        lobe(tail, "Tail fluke", fluke, flipper, mirrored=mirrored)
        flipper_arm = node("Fin_L" if mirrored else "Fin_R", root, (side * 6.79, .18, -2.66))
        lobe(flipper_arm, "Pectoral fin", fin, flipper, mirrored=mirrored)

        eye = math.pi - .18 if mirrored else .18
        cheek = math.pi + .16 if mirrored else -.16
        face_patch(root, "Bright oval eye", plum, 12.57, eye, 1.02, .221, raised=.23)
        face_patch(root, "Eye catchlight", white, 12.88, eye + side * .071, .31, .072, raised=.31)
        face_patch(root, "Eye pinlight", white, 12.15, eye - side * .063, .16, .035, raised=.309)
        face_patch(root, "Rosy cheek", pink, 10.63, cheek, 1.46, .134, raised=.17)
        for i, (y, height, radius) in enumerate(((6.8, .38, .78), (3.21, .58, .53), (1.0, .42, .35), (-1.7, .51, .44))):
            angle = math.pi - height if mirrored else height
            face_patch(root, "Constellation fleck", gold if i == 0 else white, y, angle,
                       radius, radius / 6.2, raised=.18, star=True)

    smile(root, plum)
    for pos, radii in (
        ((-1.54, 7.36, 6.32), (1.35, 1.69, 1.08)), ((-.19, 7.13, 6.92), (1.8, 1.66, 1.25)),
        ((1.39, 6.9, 6.45), (1.29, 1.52, .97)), ((.09, 6.54, 8.24), (1.16, 1.09, 1.18)),
        ((-1.03, 5.69, 9.46), (.80, .73, .76)), ((.7, 5.62, 9.86), (.67, .67, .81)),
    ):
        ellipsoid(root, "Cloud spout", pos, radii, cloud)
    for pos, scale, mat in (
        ((-1.7, 4.88, 11.3), .54, soft_lilac), ((1.59, 5.7, 11.02), .41, pink),
        ((.19, 4.64, 12.45), .49, white), ((2.35, 4.15, 12.19), .31, gold),
    ):
        ellipsoid(root, "Spout glint", pos, (scale, scale, scale), mat, 3)

    batch(root)
    return root


def batch(root):
    for cluster in (root, *[obj for obj in root.children_recursive if obj.type == "EMPTY"]):
        pieces = [obj for obj in cluster.children if obj.type == "MESH"]
        if len(pieces) < 2:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for obj in pieces:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = pieces[0]
        bpy.ops.object.join()
        pieces[0].name = cluster.name + "_Mesh"


def aim(obj, center):
    obj.rotation_euler = (Vector(center) - obj.location).to_track_quat("-Z", "Y").to_euler()


def preview(path):
    scene = bpy.context.scene
    scene.world = bpy.data.worlds.new("Indigo sky")
    scene.world.use_nodes = True
    scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.084, .064, .23, 1)
    scene.world.node_tree.nodes["Background"].inputs[1].default_value = .55
    for location, power, color in (
        ((10, 16, 24), 5500, (1.0, .80, .74)), ((-14, -3, 17), 6800, (.48, .67, 1.0)),
        ((-12, 13, -5), 3000, (.75, .81, 1.0)),
    ):
        bpy.ops.object.light_add(type="AREA", location=location)
        light = bpy.context.object
        light.data.energy, light.data.shape, light.data.size, light.data.color = power, "DISK", 14, color
        aim(light, (0, 0, 1))
    bpy.ops.object.camera_add(location=(49, 35, 24))
    camera = bpy.context.object
    camera.data.type, camera.data.ortho_scale = "ORTHO", 59
    aim(camera, (0, -4.5, 1.8))
    scene.camera = camera
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 20
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = 1100, 730
    scene.render.resolution_percentage = 100
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "art/models/observatory/star_cloud_whale.glb")
    parser.add_argument("--preview", type=Path)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    whale()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(args.out), export_format="GLB", export_yup=True, export_texcoords=False)
    if args.preview:
        preview(args.preview)


if __name__ == "__main__":
    main()
