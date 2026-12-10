"""Blender mesh primitives for the starlight asset pack."""

import math

import bpy
from mathutils import Vector

from build_star_kite import soft_corners
from build_star_whale import linear, material, mesh, node


def clay(name, color, *, glow=0, roughness=.56, alpha=1, gradient=False):
    return material(name, color, alpha=alpha, roughness=roughness, glow=glow, colored=gradient)


def round_box(parent, name, center, size, radius, mat, *, segments=3):
    half = Vector(size) / 2
    vertices = [(x * half.x, y * half.y, z * half.z) for z in (-1, 1)
                for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    faces = [(3, 2, 1, 0), (4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
    obj = mesh(parent, name, vertices, faces, mat, smooth=True)
    obj.location = center
    bevel = obj.modifiers.new("Round edges", "BEVEL")
    bevel.width = min(radius, min(half) * .97)
    bevel.segments = segments
    normals = obj.modifiers.new("Support flat faces", "WEIGHTED_NORMAL")
    normals.keep_sharp = True
    return obj


def rounded_rectangle(width, height, radius, steps=5):
    points = []
    for quarter, (x, y) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for j in range(steps + 1):
            angle = (quarter + j / steps) * math.pi / 2
            points.append((x * (width / 2 - radius) + radius * math.cos(angle),
                           y * (height / 2 - radius) + radius * math.sin(angle)))
    return points


def star_outline(radius, *, inner=.55, rays=5, turn=0):
    return soft_corners([
        (r * math.cos(a), r * math.sin(a)) for i in range(2 * rays)
        for a in [math.pi / 2 + turn + math.pi * i / rays]
        for r in [radius * (inner if i % 2 else 1)]
    ], radius=.23, steps=2)


def relief(parent, name, origin, outline, thickness, bevel, mat, *, plane="floor", bevel_steps=2):
    """Extrude a rounded outline with a small, constant-width edge bevel."""
    points = [Vector(p) for p in outline]
    pairs = list(zip(points, points[1:] + points[:1]))
    if sum(a.x * b.y - a.y * b.x for a, b in pairs) < 0:
        points.reverse()
    count = len(points)
    normals = []
    for i, corner in enumerate(points):
        a = (corner - points[i - 1]).normalized()
        b = (points[(i + 1) % count] - corner).normalized()
        before, after = Vector((-a.y, a.x)), Vector((-b.y, b.x))
        bisector = (before + after).normalized()
        normals.append(bisector / max(.40, bisector.dot(after)))

    bevel = min(thickness * .49, bevel)
    middle = .2929 * bevel
    half = thickness / 2
    profile = [(-half, bevel), (-half + bevel, 0), (half - bevel, 0), (half, bevel)]
    if bevel_steps == 2:
        profile.insert(1, (-half + middle, middle))
        profile.insert(-1, (half - middle, middle))
    verts = []
    for z, inset in profile:
        for point, normal in zip(points, normals):
            x, y = point + normal * inset
            verts.append((x, y, z) if plane == "floor" else (x, -z, y) if plane == "front" else (-x, z, y))
    faces = [tuple(reversed(range(count)))]
    for i in range(len(profile) - 1):
        base = i * count
        for j in range(count):
            k = (j + 1) % count
            faces.append((base + j, base + k, base + k + count, base + j + count))
    faces.append(tuple(range((len(profile) - 1) * count, len(profile) * count)))
    obj = mesh(parent, name, verts, faces, mat, smooth=True)
    obj.data.polygons[0].use_smooth = False
    obj.data.polygons[-1].use_smooth = False
    obj.location = origin
    return obj


def star(parent, name, center, radius, mat, *, plane="floor", turn=0, rays=5):
    outline = star_outline(radius, turn=turn, rays=rays)
    return relief(parent, name, center, outline, radius * .26, radius * .053, mat, plane=plane, bevel_steps=1)


def sweep(parent, name, points, dimensions, mat, *, sides=10, guide=(0, 0, 1), closed=False, power=1):
    """Lay a rounded cross-section along a path."""
    points = list(map(Vector, points))
    guide = Vector(guide)
    count = len(points)
    vertices, faces = [], []
    for i, point in enumerate(points):
        before = points[i - 1] if i or closed else point
        after = points[(i + 1) % count] if i + 1 < count or closed else point
        tangent = (after - before).normalized()
        right = guide.cross(tangent).normalized()
        up = tangent.cross(right)
        a, b = dimensions(i) if callable(dimensions) else dimensions
        for j in range(sides):
            angle = math.tau * j / sides
            x, y = math.cos(angle), math.sin(angle)
            vertices.append(point + right * (a * math.copysign(abs(x) ** power, x))
                            + up * (b * math.copysign(abs(y) ** power, y)))
    for i in range(count if closed else count - 1):
        low, high = i * sides, ((i + 1) % count) * sides
        for j in range(sides):
            k = (j + 1) % sides
            faces.append((low + j, low + k, high + k, high + j))
    if not closed:
        faces.extend((tuple(reversed(range(sides))), tuple(range((count - 1) * sides, count * sides))))
    return mesh(parent, name, vertices, faces, mat, smooth=True)


def lens(parent, name, center, size, mat, *, sides=16, rings=6):
    from build_star_whale import loft, steps

    x, y, z = center
    a, b, c = size

    def point(phase, angle):
        ring = math.sin(phase)
        return (x + a * ring * math.cos(angle), y - b * math.cos(phase), z + c * ring * math.sin(angle))

    return loft(parent, name, mat, steps(0, math.pi, rings), point, sides=sides)


def decal(parent, name, center, width, height, path, *, rear=False, glow=.2, radius=.04):
    mat = clay(name, "FFFFFF", glow=glow, roughness=.68)
    surface = mat.node_tree.nodes.get("Principled BSDF")
    image = mat.node_tree.nodes.new("ShaderNodeTexImage")
    image.image = bpy.data.images.load(str(path), check_existing=True)
    image.image.pack()
    mapping = mat.node_tree.nodes.new("ShaderNodeUVMap")
    mapping.uv_map = "Artwork"
    mat.node_tree.links.new(mapping.outputs["UV"], image.inputs["Vector"])
    mat.node_tree.links.new(image.outputs["Color"], surface.inputs["Base Color"])
    if glow:
        mat.node_tree.links.new(image.outputs["Color"], surface.inputs["Emission Color"])
    side = -1 if rear else 1
    x, y, z = center
    outline = rounded_rectangle(width, height, radius)
    vertices = [(x + u * side, y, z + v) for u, v in outline]
    obj = mesh(parent, name, vertices, [tuple(range(len(outline)))], mat)
    uv = obj.data.uv_layers.new(name="Artwork")
    for loop, (u, v) in zip(uv.data, outline):
        loop.uv = (.5 + u / width, .5 + v / height)
    return obj
