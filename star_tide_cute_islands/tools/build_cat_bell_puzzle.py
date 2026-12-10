"""Build the west-island puzzle's painted GLB with Blender's Python runtime."""

import argparse
import json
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
COLORS = ("rose", "sky", "mint", "lemon", "lilac")
MAT = {}
ORIGIN = (-145, -7)
GARDEN = (-163 - ORIGIN[0], 13.5 - ORIGIN[1], 0)


def linear(c):
    return c / 12.92 if c < .04045 else ((c + .055) / 1.055) ** 2.4


def rgb(hex_color):
    return [int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


def painted_map(path, low, high, style):
    width, height = 192, 128
    shade, light = rgb(low), rgb(high)
    noise = random.Random(19)
    scanlines = bytearray()
    for y in range(height):
        scanlines.append(0)
        v = 1 - y / (height - 1)
        for x in range(width):
            u = x / (width - 1)
            value = .19 + .62 * v + .08 * math.sin(TAU * (u + .06))
            value += .06 * math.sin(41 * v + 9 * u) * math.sin(11 * u - 3 * v)
            if style == "wood":
                grain = math.sin(56 * u + 1.9 * math.sin(9 * v) + .9 * math.sin(22 * v + 4 * u))
                value += .16 * grain ** 5
            else:
                brush = math.sin(72 * v + 4 * math.sin(10 * u) + 13 * u)
                value += .055 * brush ** 3 + .055 * noise.uniform(-1, 1)
            if style == "glaze":
                streak = math.exp(-((u - .30 - .06 * math.sin(4 * v)) / .09) ** 2)
                value += .20 * streak * math.sin(math.pi * v) ** 2
            value = max(0, min(1, value))
            scanlines.extend(round(255 * (a + (b - a) * value)) for a, b in zip(shade, light))
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(scanlines, 9))
        + chunk(b"IEND", b"")
    )


def paint(name, tint, highlight=None, *, style="paint", roughness=.83, glow=0, alpha=1, maps):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    node = material.node_tree.nodes.get("Principled BSDF")
    color = (*map(linear, rgb(tint)), alpha)
    material.diffuse_color = color
    node.inputs["Base Color"].default_value = color
    node.inputs["Roughness"].default_value = roughness
    node.inputs["Specular IOR Level"].default_value = .31
    node.inputs["Alpha"].default_value = alpha
    if highlight:
        path = maps / (name + ".png")
        painted_map(path, tint, highlight, style)
        texture = material.node_tree.nodes.new("ShaderNodeTexImage")
        texture.image = bpy.data.images.load(str(path))
        texture.image.pack()
        material.node_tree.links.new(texture.outputs["Color"], node.inputs["Base Color"])
    if glow:
        node.inputs["Emission Color"].default_value = color
        node.inputs["Emission Strength"].default_value = glow
    if alpha < 1:
        material.surface_render_method = "BLENDED"
    MAT[name] = material


def palette(maps):
    for name, low, high in (
        ("rose", "D94F8D", "FFB3C8"), ("sky", "417BCC", "AAE7FB"),
        ("mint", "26A99F", "AFF8D9"), ("lemon", "E8933E", "FFE698"),
        ("lilac", "805DBE", "E6C6FF"),
    ):
        paint(name, low, high, style="glaze", roughness=.44, maps=maps)
    for name, low, high in (
        ("cedar", "8B5545", "DBA16E"), ("bread", "C88559", "F7CA91"),
        ("slate", "776296", "BFADD6"), ("stone", "A593BC", "E7DDF1"),
        ("porcelain", "D8ABC0", "FFF0D3"), ("gold", "C87A3C", "FFE5A2"),
        ("grass", "A49AD5", "EFE1FD"), ("cliff", "615180", "B8A0C7"),
        ("plum", "744571", "A97FB4"), ("ribbon", "B66FA6", "FFE4E6"),
    ):
        paint(name, low, high, style="wood" if name in ("cedar", "bread") else "paint", maps=maps)
    for name, color, glow in (
        ("ink", "593458", 0), ("icing", "FFF5DF", .11), ("blush", "FF9BAF", 0),
        ("honey", "FFDB75", .48), ("pearl", "FFF2BE", .36), ("aqua", "83FFE0", .62),
        ("fault", "FF5B76", .72), ("light", "C7FFF0", .62), ("blueLight", "A9DFF8", .20),
        ("bridgePink", "F9A5C6", .24), ("bridgeGold", "FFDA91", .24),
        ("bridgeMint", "9AF4CD", .26), ("bridgeBlue", "A9DDF9", .26),
        ("bridgeLilac", "D8BCFA", .25),
    ):
        paint(name, color, glow=glow, maps=maps)
    paint("veil", "64E9CA", roughness=.78, glow=.5, alpha=.43, maps=maps)
    paint("veilStripe", "A0FFE0", glow=.6, alpha=.37, maps=maps)


def empty(parent, name, loc=(0, 0, 0)):
    ob = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(ob)
    ob.parent, ob.location = parent, loc
    return ob


def mesh(parent, name, verts, faces, mat, *, loc=(0, 0, 0), smooth=False, uvs=None):
    geometry = bpy.data.meshes.new(name)
    geometry.from_pydata(verts, [], faces)
    geometry.update()
    ob = bpy.data.objects.new(name, geometry)
    bpy.context.collection.objects.link(ob)
    ob.parent, ob.location = parent, loc
    geometry.materials.append(MAT[mat])
    if uvs is None:
        xs, ys, zs = zip(*verts)
        axis = ys if max(xs) - min(xs) < max(ys) - min(ys) else xs
        width, height = max(max(axis) - min(axis), .01), max(max(zs) - min(zs), .01)
        uvs = [((x - min(axis)) / width, (z - min(zs)) / height) for x, z in zip(axis, zs)]
    layer = geometry.uv_layers.new(name="Brushwork")
    for poly in geometry.polygons:
        poly.use_smooth = smooth and len(poly.vertices) <= 4
        for index in poly.loop_indices:
            layer.data[index].uv = uvs[geometry.loops[index].vertex_index]
    return ob


def lathe(parent, name, loc, profile, material, sides=24, oval=1):
    vertices, rings, uvs = [], [], []
    low, high = min(z for _, z in profile), max(z for _, z in profile)
    for radius, height in profile:
        count = sides if radius else 1
        ring = []
        for j in range(count):
            a = TAU * j / sides
            ring.append(len(vertices))
            vertices.append((radius * math.cos(a), radius * math.sin(a) * oval, height))
            uvs.append((.5 + .49 * math.cos(a + .65), (height - low) / (high - low)))
        rings.append(ring)
    faces = []
    for a, b in zip(rings, rings[1:]):
        for j in range(sides):
            k = (j + 1) % sides
            if len(a) == 1:
                faces.append((a[0], b[k], b[j]))
            elif len(b) == 1:
                faces.append((a[j], a[k], b[0]))
            else:
                faces.append((a[j], a[k], b[k], b[j]))
    return mesh(parent, name, vertices, faces, material, loc=loc, smooth=True, uvs=uvs)


def ellipsoid(parent, name, loc, scale, material, sides=9, levels=5):
    sx, sy, sz = scale
    angles = [math.pi * i / levels for i in range(1, levels)]
    ob = lathe(parent, name, loc, [(0, -sz), *((math.sin(a), -sz * math.cos(a)) for a in angles),
                                  (0, sz)], material, sides, sy)
    for v in ob.data.vertices:
        v.co.x *= sx
    return ob


def rounded(points, cut=.2, steps=1):
    out = []
    for i, point in enumerate(points):
        a, b, c = Vector(points[i - 1]), Vector(point), Vector(points[(i + 1) % len(points)])
        p, q = b.lerp(a, cut), b.lerp(c, cut)
        for j in range(steps + 1):
            t = j / steps
            out.append(tuple((1 - t) ** 2 * p + (2 * t * (1 - t)) * b + t * t * q))
    return out


def outline_star(r, inner=.56, vertices=5):
    return [(r * (1 if i % 2 == 0 else inner) * math.sin(-i * math.pi / vertices),
             r * (1 if i % 2 == 0 else inner) * math.cos(-i * math.pi / vertices))
            for i in range(vertices * 2)]


def cameo(parent, name, loc, outline, depth, material, *, flat=False, bevel=.13, cut=.20):
    """Beveled silhouette in the XZ plane, or laid flat in XY."""
    contour = rounded(outline, cut) if cut else outline
    # Use CCW loops when viewed from the front or above.
    area = sum(u * contour[(i + 1) % len(contour)][1] - v * contour[(i + 1) % len(contour)][0]
               for i, (u, v) in enumerate(contour))
    if area < 0:
        contour.reverse()
    n = len(contour)
    radius = max(max(abs(u), abs(v)) for u, v in contour)
    vertices, uvs = [], []
    rings = [(1 - bevel, -depth / 2), (1 - bevel, depth / 2)]
    if bevel:
        rings.insert(1, (1, 0))
    for factor, w in rings:
        for u, v in contour:
            vertices.append((u * factor, v * factor, w) if flat else (u * factor, -w, v * factor))
            uvs.append((.5 + u / (2 * radius), .5 + v / (2 * radius)))
    faces = [tuple(reversed(range(n)))]
    for ring in range(len(rings) - 1):
        for j in range(n):
            k, o = (j + 1) % n, ring * n
            faces.append((o + j, o + k, o + k + n, o + j + n))
    faces.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
    return mesh(parent, name, vertices, faces, material, loc=loc, smooth=True, uvs=uvs)


def star(parent, name, loc, r, mat, depth=.12, *, flat=False, points=5):
    bevel = .19 if points == 5 and r >= .35 else 0
    return cameo(parent, name, loc, outline_star(r, .59 if points == 5 else .29, points),
                 depth, mat, flat=flat, bevel=bevel, cut=.28 if r >= .64 else 0)


def soft_box(parent, name, loc, size, mat, radius=.20):
    x, y, z = (n / 2 for n in size)
    corners = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z),
               (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]
    faces = [(3, 2, 1, 0), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7)]
    ob = mesh(parent, name, corners, faces, mat, loc=loc)
    bevel = ob.modifiers.new("Rounded edges", "BEVEL")
    bevel.width, bevel.segments = radius, 2
    normal = ob.modifiers.new("Soft corners", "WEIGHTED_NORMAL")
    normal.keep_sharp = True
    return ob


def stroke(parent, name, coords, radius, mat, sides=6):
    path = list(map(Vector, coords))
    vertices, uvs = [], []
    for i, pt in enumerate(path):
        tangent = (path[min(i + 1, len(path) - 1)] - path[max(0, i - 1)]).normalized()
        up = Vector((0, 0, 1)) if abs(tangent.z) < .95 else Vector((0, 1, 0))
        cross = up.cross(tangent).normalized()
        other = tangent.cross(cross)
        for j in range(sides):
            a = TAU * j / sides
            vertices.append(tuple(pt + radius * (math.cos(a) * cross + math.sin(a) * other)))
            uvs.append((.5 + .49 * math.cos(a), i / (len(path) - 1)))
    faces = [tuple(reversed(range(sides)))]
    for i in range(len(path) - 1):
        for j in range(sides):
            k = (j + 1) % sides
            o = i * sides
            faces.append((o + j, o + k, o + k + sides, o + j + sides))
    faces.append(tuple(range(len(vertices) - sides, len(vertices))))
    return mesh(parent, name, vertices, faces, mat, smooth=True, uvs=uvs)


def face(parent, y, z, scale=1, expression=0):
    for side in (-1, 1):
        x = side * scale
        if expression % 3 == 1:
            ellipsoid(parent, "Seed eye", (.29 * x, y, z + .02 * scale),
                      (.062 * scale, .037, .102 * scale), "ink", 8, 4)
            ellipsoid(parent, "Eye catchlight", (.275 * x, y - .03, z + .055 * scale),
                      (.018 * scale, .012, .025 * scale), "icing", 7, 3)
        else:
            stroke(parent, "Smile eye", [(x * (.20 + .047 * j), y,
                                         z + .079 * scale * math.sin(j * math.pi / 4))
                                        for j in range(5)], .026 * scale, "ink", 5)
        ellipsoid(parent, "Blush", (.54 * x, y + .055, z - .13 * scale),
                  (.135 * scale, .045, .063 * scale), "blush", 8, 4)
    stroke(parent, "Kitten mouth",
           [(scale * u, y - .02, z + scale * v) for u, v in
            ((-.13, -.13), (-.07, -.18), (0, -.13), (.07, -.18), (.13, -.13))],
           .025 * scale, "ink", 5)


def bell(root, index, color, loc):
    station = empty(root, f"Bell_{index}", loc)
    lathe(station, "Cake stone foot", (0, 0, 0),
          [(0, .025), (1.55, .025), (1.68, .12), (1.62, .26), (1.4, .30), (0, .30)],
          "stone", 14, .78)
    for side in (-1, 1):
        x = 1.37 * side
        outline = [(x, .18, .27), (x * 1.05, .18, 1.02), (x * 1.08, .20, 2.85),
                   (x * 1.04, .18, 3.73), (x * .81, .14, 4.23), (x * .49, .08, 4.46)]
        stroke(station, "Turned cedar", outline, .205, "cedar", 8)
        ellipsoid(station, "Pedestal joint", (x, .18, .37), (.30, .31, .25), "bread", 8, 4)
        ellipsoid(station, "Sugar cap", (x * .49, .08, 4.46), (.234, .234, .234), "bread", 8, 4)
        stroke(station, "Brushed end-grain", [(a, b - .19, c) for a, b, c in outline[1:]],
               .019, "bread", 5)
    stroke(station, "Arch crown", [(-.69, .08, 4.46), (-.33, .02, 4.55), (0, 0, 4.57),
                                   (.33, .02, 4.55), (.69, .08, 4.46)], .19, "bread", 10)
    star(station, "Frame keepsake", (0, -.24, 4.56), .29, "gold")
    strike = empty(station, f"BellStrike_{index}", (0, -.83, 0))
    star(strike, "Strike stone", (0, -.31, .045), .43, color, .085, flat=True)
    pivot = empty(station, f"BellSwing_{index}", (0, 0, 4.38))
    stroke(pivot, "Twisted cord", [(0, 0, .05), (-.06, 0, -.21), (0, 0, -.52)], .058, "gold")
    lathe(pivot, "Hollow candy ceramic", (0, 0, -2.32),
          [(0, .19), (.66, .13), (.87, .00), (.94, -.16), (1.015, -.16),
           (1.07, -.07), (1.055, .06), (.94, .20), (.81, .37), (.79, .73),
           (.70, 1.14), (.55, 1.38), (.34, 1.57), (0, 1.64)],
          color, 18, .88)
    lathe(pivot, "Biscuit piping", (0, 0, -2.32),
          [(1.005, -.166), (1.025, -.166), (1.081, -.08), (1.072, .025), (1.035, .06)],
          "gold", 14, .88)
    for side in (-1, 1):
        x = side * .59
        ear = [(-.28, -.14), (-.23, .15), (-.07, .48), (.07, .59), (.19, .49),
               (.27, .18), (.29, -.15), (.02, -.22)]
        cameo(pivot, "Cookie ear", (x, 0, -1.075),
              [(side * u, v) for u, v in ear], .45, color, bevel=.21)
        cameo(pivot, "Ear icing", (x, -.24, -1.02),
              [(side * u * .59, v * .59) for u, v in ear], .10, "porcelain")
    face(pivot, -.74, -1.73, .93, index)
    star(pivot, "Forehead dusting", (0, -.59, -1.33), .17, "icing", .045, points=4)
    stroke(pivot, "Clapper cord", [(0, 0, -2.2), (0, 0, -2.75)], .046, "gold")
    star(pivot, "Suspended star clapper", (0, 0, -2.77), .34, "gold", .22)
    good = empty(station, f"BellResonance_{index}", (0, -.95, 3.41))
    star(good, "Resonance center", (0, 0, .04), .27, "light", .09)
    star(good, "Resonance glint", (.68, -.04, .32), .16, "pearl", .075, points=4)
    bad = empty(station, f"BellError_{index}", (0, -.95, 3.41))
    for x in (-.52, .52):
        star(bad, "Red warning glint", (x, 0, .10), .29, "fault", .09, points=4)


def stele(root):
    marker = empty(root, "OrderStele", (24, -3.4, 0))
    soft_box(marker, "Carved plinth", (0, 0, .17), (5.3, 1.43, .33), "slate", .16)
    shape = [(-2.62, -.93), (-2.75, .31), (-2.36, .82), (-2.09, 1.36), (-1.82, 1.54),
             (-1.36, 1.03), (0, 1.16), (1.36, 1.03), (1.82, 1.54), (2.09, 1.36),
             (2.36, .82), (2.75, .31), (2.62, -.93)]
    cameo(marker, "Cat shaped carved slate", (0, 0, 1.31), shape, .61, "stone", bevel=.09)
    soft_box(marker, "Recessed inscription", (0, -.303, 1.47), (4.57, .19, .99), "slate", .085)
    for i, color in enumerate(COLORS):
        x = (i - 2) * .88
        ellipsoid(marker, "Chamfered socket", (x, -.41, 1.47), (.337, .074, .337), "plum", 12, 4)
        ellipsoid(marker, "Enamel note", (x, -.47, 1.47), (.268, .090, .268), color, 12, 4)
        star(marker, "Carved glint", (x - .071, -.56, 1.55), .079, "icing", .019, points=4)
        if i < len(COLORS) - 1:
            stroke(marker, "Order chevron", [(x+.41, -.415, 1.57), (x+.50, -.43, 1.47),
                                             (x+.41, -.415, 1.37)], .027, "icing", 5)
    star(marker, "Stone crest", (0, -.36, 2.19), .29, "gold", .11)
    face(marker, -.31, .75, .52)


def gate_and_garden(root):
    gate = empty(root, "Gate", GARDEN)
    for sign in (-1, 1):
        x = 2.73 * sign
        lathe(gate, "Mint post carved base", (x, 0, 0),
              [(0, .01), (.78, .01), (.80, .23), (.64, .45), (.45, .53), (.36, .86),
               (.37, 2.75), (.48, 3.22), (.53, 3.41), (0, 3.43)], "stone", 14)
        soft_box(gate, "Post inlaid stripe", (x, -.361, 1.83), (.22, .13, 2.55), "mint", .055)
        star(gate, "Post finial", (x, -.55, 2.78), .32, "gold")
    arch = [(-2.74, 0, 3.03), (-2.56, 0, 3.65), (-1.88, 0, 4.25), (-1.0, 0, 4.56),
            (0, 0, 4.63), (1.0, 0, 4.56), (1.88, 0, 4.25), (2.56, 0, 3.65), (2.74, 0, 3.03)]
    stroke(gate, "Stone arch", arch, .31, "porcelain", 10)
    stroke(gate, "Mint inlay", [(x, -.295, z) for x, _, z in arch], .105, "mint")
    star(gate, "Arch seal", (0, -.37, 4.60), .47, "gold", .20)
    curtain = empty(gate, "Curtain")
    mesh(curtain, "Translucent mint sheet",
         [(-2.48, 0, .03), (2.48, 0, .03), *[(x *.92, 0, z-.12) for x, _, z in reversed(arch)]],
         [tuple(range(11))], "veil")
    for j in range(7):
        x = (j - 3) * .66
        height = 4.3 - .17 * x*x
        mesh(curtain, "Veil brush streak", [(x-.13, -.03, .10), (x+.04, -.03, .20),
             (x+.18, -.03, height), (x+.01, -.03, height-.18)], [(0, 1, 2, 3)], "veilStripe")
    for x, z, size in ((-.9, 1.18, .16), (1.4, 2.69, .16), (-1.76, 3.41, .21), (.26, 2.18, .46)):
        star(curtain, "Curtain mote", (x, -.075, z), size, "aqua", .06, points=4)
    fence = empty(root, "GardenWalls", GARDEN)
    for side in (-1, 1):
        x = 5.55 * side
        soft_box(fence, "Garden wall", (x, 8.15, 1.24), (.76, 16.2, 2.62), "stone", .28)
        stroke(fence, "Wall icing cap", [(x, y, 2.60 + .15 * math.cos(y)) for y in
                                        (0, 1.4, 3.8, 6.5, 8, 11.3, 14.8, 16.3)], .29, "porcelain")
        for y in (.12, 4.3, 8.2, 12.4, 16.2):
            ellipsoid(fence, "Fence bead", (x, y, 2.68), (.42, .61, .41), "lilac", 8, 4)
        for y, x_offset in ((0, 4.12), (16.23, 4.06)):
            soft_box(fence, "Gate flank", (side * x_offset, y, 1.21), (3.08, .73, 2.51), "stone", .24)
            stroke(fence, "Flank icing", [(side * x0, y, h) for x0, h in
                   ((2.55, 2.50), (3.26, 2.68), (4.24, 2.70), (5.15, 2.58), (5.59, 2.56))],
                   .245, "porcelain")
            star(fence, "Garden seal", (side * 4.21, y - .38, 1.74), .40, "lilac", .084)


def planet(parent, index, x):
    ball = empty(parent, f"Ball_{index}", (x, 4.22, 1.04))
    material, glow = ("lemon", "honey") if index == 1 else ("mint", "aqua")
    ellipsoid(ball, "Starlight glaze", (0, 0, 0), (1.04, 1.04, 1.04), material, 24, 10)
    for sign in (-1, 1):
        badge = star(ball, "Raised star constellation", (0, sign * .916, 0), .69, glow, .24)
        if sign == 1:
            badge.rotation_euler.z = math.pi
        for x0, z0, r in ((-.66, .35, .15), (.67, -.24, .11)):
            y = sign * math.sqrt(1.04 ** 2 - x0 ** 2 - z0 ** 2)
            star(ball, "Starlight fleck", (x0, y, z0), r, "pearl", .053, points=4)
    face(ball, -1.047, .02, .61, 1)
    for elevation in (-.70, .72):
        ring = math.sqrt(1.04 ** 2 - elevation ** 2)
        stroke(ball, "Painted orbit", [(ring * math.cos(j*.32), ring * math.sin(j*.32),
                                        elevation + .092 * math.sin(j*.5)) for j in range(13)],
               .030, "pearl", 5)


def plate(parent, index, x):
    plate_root = empty(parent, f"Plate_{index}", (x, 11.8, 0))
    star(plate_root, "Stone pressure socket", (0, 0, .116), 1.77, "slate", .23, flat=True)
    star(plate_root, "Chamfered gold edge", (0, 0, .22), 1.58, "gold", .18, flat=True)
    tread = empty(plate_root, f"PlateTread_{index}", (0, 0, .254))
    star(tread, "Lavender inlay", (0, 0, .043), 1.38, "plum", .18, flat=True)
    star(tread, "Carved star", (0, 0, .13), .81, "stone", .041, flat=True)
    on = empty(tread, f"PlateLit_{index}")
    star(on, "Mint starglow", (0, 0, .13), 1.32, "aqua", .102, flat=True)
    star(on, "Bright pressure mark", (0, 0, .19), .81, "pearl", .059, flat=True)


def bridge_and_islet(root):
    x, y, _ = GARDEN
    bridge = empty(root, "Bridge", (x, y + 16.04, 0))
    width, length = 4.9, 14.2
    lanes = ("bridgePink", "bridgeGold", "bridgeMint", "bridgeBlue", "bridgeLilac")
    for i, color in enumerate(lanes):
        left, right = (i - 2.5) * width / 5, (i - 1.5) * width / 5
        vertices = []
        for j in range(15):
            t = j / 14
            v, rise = t * length, .07 + .16 * math.sin(math.pi * t)
            taper = .90 + .10 * math.sin(math.pi * t)
            vertices.extend(((left * taper, v, rise), (right * taper, v, rise),
                             (left * taper, v, rise-.22), (right * taper, v, rise-.22)))
        faces = [(0, 1, 3, 2), (56, 58, 59, 57)]
        for j in range(14):
            n = 4*j
            faces.extend(((n, n+1, n+5, n+4), (n+2, n+6, n+7, n+3),
                          (n, n+4, n+6, n+2), (n+1, n+3, n+7, n+5)))
        mesh(bridge, "Rainbow ribbon", vertices, faces, color)
    for sign in (-1, 1):
        stroke(bridge, "Pearl hem", [(sign * (2.21 + .24 * math.sin(j*math.pi/14)), j*length/14,
                                      .22 + .15 * math.sin(j*math.pi/14)) for j in range(15)], .10, "light")
        for j in (0, 3, 7, 11, 14):
            v = j / 14
            px, py = sign * (2.19 + .24 * math.sin(v*math.pi)), v * length
            ellipsoid(bridge, "Cloud bead", (px, py, .30), (.19, .23, .15), "icing", 8, 3)
            star(bridge, "Bridge lantern", (px, py, .64), .26, "pearl", .13, points=4)
    for j in (2, 5, 9, 12):
        v = j / 14
        star(bridge, "Inlaid star", (0, v*length, .09 + .16*math.sin(v*math.pi)), .32, "icing", .04,
             flat=True, points=4)
    landing = empty(root, "ChestIslet", (x, y + 33, 0))
    lathe(landing, "Layered sugar cliff", (0, 0, 0),
          [(0, -4.86), (1.23, -4.67), (2.55, -3.86), (3.98, -2.25), (4.53, -1.23),
           (4.81, -.82), (4.67, -.55), (4.2, -.24), (0, -.24)], "cliff", 30, 1.04)
    terrace = empty(landing, "TerraceWalk")
    lathe(terrace, "Marshmallow terrace", (0, 0, 0),
          [(0, -.56), (4.68, -.56), (4.84, -.39), (4.81, -.21), (4.51, -.065), (0, -.065)],
          "grass", 32, 1.04)
    for i in range(6):
        a = i * TAU / 6 + .27
        ellipsoid(landing, "Cliff icing cloud",
                  (4.42 * math.cos(a), 4.44 * math.sin(a), -.87 - .12 * (i % 2)),
                  (.92, .78, .43), "porcelain", 10, 4)
    for i in range(5):
        a = .23 + i * math.pi / 4.5
        star(landing, "Terrace candy star", (3.6 * math.cos(a), 3.6 * math.sin(a), .035),
             .24 + .10 * (i % 2), "bridgeLilac", .12, flat=True)
    chest(landing)


def chest(landing):
    chest_root = empty(landing, "Treasure", (0, .5, 0))
    lathe(chest_root, "Star well pedestal", (0, 0, 0),
          [(0, -.063), (1.85, -.063), (2.02, -.013), (2.02, .12), (1.87, .23),
           (0, .23)], "porcelain", 22, .77)
    for x in (-1.05, 1.05):
        for y in (-.75, .75):
            ellipsoid(chest_root, "Candy feet", (x, y, .33), (.29, .31, .24), "gold")
    soft_box(chest_root, "Treasure box shell", (0, 0, .87), (2.90, 1.97, 1.17), "plum", .24)
    soft_box(chest_root, "Painted front panel", (0, -.94, .86), (2.55, .20, .80), "rose", .10)
    for x in (-1.19, 1.19):
        soft_box(chest_root, "Pie crust joint", (x, -.91, .87), (.24, .20, 1.03), "gold", .095)
        star(chest_root, "Chest brass screw", (x, -1.036, .65), .115, "pearl", .045, points=4)
    soft_box(chest_root, "Cinnamon lining", (0, 0, 1.42), (2.76, 1.83, .16), "cedar", .078)
    for sign in (-1, 1):
        soft_box(chest_root, "Rim front and back", (0, sign * .86, 1.53), (2.64, .20, .18), "gold", .083)
        soft_box(chest_root, "Rim ends", (sign * 1.235, 0, 1.53), (.20, 1.78, .18), "gold", .083)
    hinge = empty(chest_root, "Lid", (0, .91, 1.54))
    soft_box(hinge, "Rounded candy lid", (0, -.91, .32), (2.90, 2.02, .79), "rose", .377)
    soft_box(hinge, "Honey lid seam", (0, -.91, .008), (2.91, 2.02, .17), "gold", .079)
    for sign in (-1, 1):
        x = 1.02 * sign
        cameo(hinge, "Cat ear on the lid", (x, -.97, .68),
              [(-.31, -.09), (-.21, .17), (-.04, .49), (.11, .53), (.24, .27), (.31, -.08)],
              .48, "rose", bevel=.23)
        cameo(hinge, "Chest ear icing", (x, -1.23, .72),
              [(-.17, -.03), (-.09, .15), (.02, .32), (.14, .22), (.17, -.03)], .075, "porcelain")
    face(hinge, -1.91, .37, .96)
    star(hinge, "Star clasp", (0, -1.94, -.025), .39, "gold", .20)
    star(hinge, "Clasp highlight", (0, -2.056, -.025), .24, "pearl", .063)
    loot = empty(chest_root, "Reward", (0, -.12, 1.71))
    star(loot, "Starcrest cut gold", (0, 0, 0), .57, "gold", .22)
    star(loot, "Starcrest mint center", (0, -.12, 0), .34, "aqua", .12)
    for a, b in ((-.72, .31), (.80, .43), (.46, -.28)):
        star(loot, "Prize glint", (a, 0, b), .145, "pearl", .065, points=4)


def group_meshes(root):
    """Batch static parts per pivot; moving children retain their original hierarchy."""
    bpy.context.view_layer.update()
    for group in [root, *(ob for ob in root.children_recursive if ob.type == "EMPTY")]:
        pieces = [ob for ob in group.children if ob.type == "MESH"]
        if not pieces:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for piece in pieces:
            piece.select_set(True)
            bpy.context.view_layer.objects.active = piece
            for modifier in list(piece.modifiers):
                bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.context.view_layer.objects.active = pieces[0]
        if len(pieces) > 1:
            bpy.ops.object.join()
        pieces[0].name = group.name + "_Mesh"


def read_triangle_count(path):
    with path.open("rb") as stream:
        header = stream.read(20)
        table = json.loads(stream.read(struct.unpack_from("<I", header, 12)[0]))
    return sum(table["accessors"][primitive["indices"]]["count"] // 3
               for mesh_data in table["meshes"] for primitive in mesh_data["primitives"])


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def preview(root, path):
    """Render the playable props together, at their exported scale, on a studio sweep."""
    highlights = [
        ("Bell_1", (-6.6, .05, 0)), ("Bell_2", (-3.3, .30, 0)), ("Bell_3", (0, .42, 0)),
        ("Bell_4", (3.3, .30, 0)), ("Bell_5", (6.6, .05, 0)),
        ("OrderStele", (-6.5, -4.15, 0)), ("Gate", (7.0, 5.2, 0)),
        ("ChestIslet", (6.45, -5.00, .065)),
    ]
    for name, position in highlights:
        bpy.data.objects[name].location = position
    bpy.data.objects["GardenWalls"].hide_render = True
    for ob in bpy.data.objects["GardenWalls"].children_recursive:
        ob.hide_render = True
    bpy.data.objects["Garden"].location = (0, 0, 0)
    for index, x in enumerate((-1.6, 1.75), 1):
        bpy.data.objects[f"Ball_{index}"].location = (x, -3.10, 1.02)
        bpy.data.objects[f"Plate_{index}"].location = (x, -5.65, 0)
    for ob in root.children_recursive:
        if ob.name.startswith(("BellResonance", "BellError")):
            ob.hide_render = True
    bpy.data.objects["ChestIslet_Mesh"].hide_render = True
    bpy.data.objects["TerraceWalk_Mesh"].hide_render = True
    bpy.data.objects["Bridge"].location = (-7.3, 4.35, .11)
    bpy.data.objects["Bridge"].scale = (.87, .69, .87)
    bpy.data.objects["Bridge"].rotation_euler.z = -1.40
    bpy.data.objects["Treasure"].rotation_euler.z = -.20
    bpy.data.objects["Lid"].rotation_euler.x = -math.radians(35)
    bpy.data.objects["Reward"].location.z = 2.77

    paint("studio", "A999C9", roughness=.92, maps=path.parent)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
    bpy.context.object.data.materials.append(MAT["studio"])
    key_lights = [
        ((-4, -9, 13), 2900, 9, (1.0, .78, .61)),
        ((8, -2, 10), 1950, 7, (.66, .88, 1.0)),
        ((-1, 8, 11), 2900, 8, (.88, .71, 1.0)),
    ]
    for location, power, size, color in key_lights:
        bpy.ops.object.light_add(type="AREA", location=location)
        lamp = bpy.context.object
        lamp.data.energy, lamp.data.shape, lamp.data.size, lamp.data.color = power, "DISK", size, color
        aim(lamp, (0, 0, 0))
    bpy.ops.object.camera_add(location=(8.1, -26.0, 17.1))
    camera = bpy.context.object
    camera.data.type, camera.data.ortho_scale = "ORTHO", 24.2
    aim(camera, (.12, .48, 1.17))
    scene = bpy.context.scene
    scene.camera = camera
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 22
    scene.cycles.use_denoising = True
    scene.world = bpy.data.worlds.new("Studio ambience")
    scene.world.color = (.35, .35, .35)
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.resolution_x, scene.render.resolution_y = 1440, 1040
    scene.render.resolution_percentage = 100
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "art/models/cat_bell_puzzle.glb")
    parser.add_argument("--preview", type=Path)
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    args = parser.parse_args(argv)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as directory:
        palette(Path(directory))
    root = empty(None, "CatBellPuzzle")
    for i, color in enumerate(COLORS, 1):
        bell(root, i, color, ((i - 3) * 8, 0, 0))
    stele(root)
    gate_and_garden(root)
    garden = empty(root, "Garden", GARDEN)
    for i, x in enumerate((-2.75, 2.75), 1):
        planet(garden, i, x)
        plate(garden, i, x)
    bridge_and_islet(root)
    group_meshes(root)
    bpy.ops.export_scene.gltf(filepath=str(args.out), export_format="GLB", export_animations=False,
                              export_apply=True, export_extras=False)
    count = read_triangle_count(args.out)
    print(f"Cat Bell Puzzle triangles: {count}")
    if not 15000 <= count <= 25000:
        raise SystemExit(f"Triangle budget exceeded or undershot: {count}")
    if args.preview:
        args.preview.parent.mkdir(parents=True, exist_ok=True)
        preview(root, args.preview)


if __name__ == "__main__":
    main()
