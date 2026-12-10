"""Build the four L1 bridge assemblies with Blender.

blender -b -t 4 -P tools/build_interconnect_l1.py -- <output-directory>
"""

from bisect import bisect_right
import json
from math import atan2, ceil, cos, pi, sin
from pathlib import Path
import re
import sys

import bpy
from mathutils import Matrix, Vector


ROOT = Path(__file__).resolve().parents[1]
LAYOUT = json.loads((ROOT / "scenes/interconnect_l1_layout.json").read_text(encoding="utf-8"))
ASSET_PATHS = dict(re.findall(r'^    (\w+) = "([^"]+\.glb)",$', (
    ROOT / "config/asset_manifest.lua").read_text(encoding="utf-8"), re.MULTILINE))
CLUSTERS = {
    "east": ["main_east", "main_south", "south_east"],
    "west": ["main_west", "main_farm", "west_farm", "farm_south"],
    "north": ["main_north", "north_west"],
    "carnival": ["main_carnival", "east_carnival", "carnival_north"],
}
TRANSPORT_CLUSTER = {
    "north_lift_up": "north", "north_lift_down": "north",
    "carnival_boost": "carnival", "east_zip_out": "carnival", "east_zip_back": "carnival",
    "north_slide": "north", "west_boost": "north", "south_bounce": "east",
}
WIDTH = 6.4
SURFACE_OFFSET = .035
UP = Vector((0, 1, 0))
ORIGIN = Vector()
templates = {}
materials = {}


def material(name, color, glow=0):
    if name not in materials:
        rgba = tuple((int(color[i:i+2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1,)
        mat = bpy.data.materials.new(name)
        mat.diffuse_color = rgba
        mat.use_nodes = True
        shader = mat.node_tree.nodes.get("Principled BSDF")
        shader.inputs["Base Color"].default_value = rgba
        shader.inputs["Roughness"].default_value = .84
        shader.inputs["Emission Color"].default_value = rgba
        shader.inputs["Emission Strength"].default_value = glow
        materials[name] = mat
    return materials[name]


def blender_coords(point):
    x, y, z = point - ORIGIN
    # The editor reflects the glTF X axis. Blender exports Z as glTF Y.
    return -x, -z, y


def xz(point):
    return Vector((point.x, 0, point.z))


def smooth_curve(controls):
    points = [Vector(p) for p in controls]
    distances = [(xz(b) - xz(a)).length for a, b in zip(points, points[1:])]
    slopes = [(b.y - a.y) / distance for a, b, distance in zip(points, points[1:], distances)]
    vertical = [0] + [2 * a * b / (a + b) if a * b > 0 else 0 for a, b in zip(slopes, slopes[1:])] + [0]
    directions = [(xz(b) - xz(a)).normalized() for a, b in zip(points, points[1:])]
    tangents = directions[:1] + [(a + b) * .5 for a, b in zip(directions, directions[1:])] + directions[-1:]
    samples = [points[0]]
    for i, (a, b, distance) in enumerate(zip(points, points[1:], distances)):
        da, db = tangents[i] * distance, tangents[i+1] * distance
        da.y, db.y = vertical[i] * distance, vertical[i+1] * distance
        count = ceil(distance / 1.25)
        for part in range(1, count + 1):
            t = part / count
            t2, t3 = t * t, t * t * t
            samples.append((2*t3 - 3*t2 + 1)*a + (t3 - 2*t2 + t)*da +
                           (-2*t3 + 3*t2)*b + (t3 - t2)*db)
    return samples


class Route:
    def __init__(self, entry):
        self.entry = entry
        self.id = entry["id"]
        self.points = [p + SURFACE_OFFSET * UP for p in smooth_curve(entry["path"])]
        self.chainage = [0]
        for a, b in zip(self.points, self.points[1:]):
            self.chainage.append(self.chainage[-1] + (xz(b) - xz(a)).length)

    @property
    def length(self):
        return self.chainage[-1]

    def point(self, fraction):
        station = fraction * self.length
        i = min(len(self.points)-2, bisect_right(self.chainage, station)-1)
        t = (station - self.chainage[i]) / (self.chainage[i+1] - self.chainage[i])
        return self.points[i].lerp(self.points[i+1], t)

    def section(self, fraction, point=None):
        tangent = xz(self.point(min(1, fraction+.006)) - self.point(max(0, fraction-.006))).normalized()
        side = Vector((-tangent.z, 0, tangent.x))
        extra = 0
        for bay in self.entry.get("bays", []):
            distance = abs(fraction - bay) * self.length
            if distance < 5:
                extra += 3.05 * (.5 + .5 * cos(distance / 5 * pi))
        return point if point is not None else self.point(fraction), side, -WIDTH/2, WIDTH/2 + extra

    def sections(self):
        return [self.section(distance / self.length, point) for distance, point in zip(self.chainage, self.points)]


def mesh(name, vertices, faces, mats, face_materials=None):
    data = bpy.data.meshes.new(name)
    data.from_pydata([blender_coords(v) for v in vertices], [], [tuple(reversed(face)) for face in faces])
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    for mat in mats:
        data.materials.append(mat)
    if face_materials:
        for face, index in zip(data.polygons, face_materials):
            face.material_index = index
    return obj


def profile_mesh(name, sections, profile, mats, indices=None, cap=True):
    size = len(profile)
    vertices = [point + side * lateral(left, right) + height * UP
                for point, side, left, right in sections for lateral, height in profile]
    stride = size if cap else size - 1
    faces, slots = [], []
    for i in range(len(sections) - 1):
        for j in range(stride):
            a, b = i*size+j, i*size+(j+1)%size
            faces.append((a, b, b+size, a+size))
            slots.append(indices[j] if indices else 0)
    if cap:
        faces.extend((tuple(reversed(range(size))), tuple(range(len(vertices)-size, len(vertices)))))
        slots.extend((0, 0))
    return mesh(name, vertices, faces, mats, slots)


def fraction_at(amount):
    return lambda left, right: left + (right - left) * amount


def deck(name, sections, top, side, stripes=()):
    lanes = max(1, len(stripes))
    offsets = [fraction_at(i / lanes) for i in range(lanes+1)]
    profile = [(offset, 0) for offset in offsets] + [
        (lambda l, r: r-.09, -.33), (lambda l, r: l+.09, -.33)]
    colors = list(stripes) or [top]
    return profile_mesh(name, sections, profile, colors + [side], list(range(len(colors))) + [len(colors)]*3)


def rail(name, sections, side, trim, base):
    def center(left, right):
        return (right - .105) if side > 0 else (left + .105)

    return profile_mesh(name, sections, [
        (lambda l, r: center(l, r)-.105, -.055),
        (lambda l, r: center(l, r)-.105, .49),
        (lambda l, r: center(l, r)-.052, .61),
        (lambda l, r: center(l, r)+.052, .61),
        (lambda l, r: center(l, r)+.105, .49),
        (lambda l, r: center(l, r)+.105, -.055),
    ], [base, trim], [0, 1, 1, 1, 0, 0])


def disk(name, center, radius, depth, mat):
    circle = [Vector((cos(i * 2*pi/20) * radius, 0, sin(i * 2*pi/20) * radius)) for i in range(20)]
    vertices = [center + p for p in circle] + [center + p - depth * UP for p in circle]
    n = len(circle)
    faces = [tuple(reversed(range(n))), tuple(range(n, 2*n))]
    faces += [(i, (i+1)%n, (i+1)%n+n, i+n) for i in range(n)]
    return mesh(name, vertices, faces, [mat])


def prime(asset):
    if asset in templates:
        return templates[asset]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(ROOT / ASSET_PATHS[asset]))
    bpy.context.view_layer.update()
    objects = set(bpy.data.objects) - before
    parts = []
    for obj in sorted(objects, key=lambda o: o.name):
        if obj.type == "MESH":
            parts.append((obj.name, obj.data, obj.matrix_world.copy()))
    for obj in objects:
        bpy.data.objects.remove(obj, do_unlink=True)
    if not parts:
        raise ValueError(f"No mesh in manifest asset {asset}")
    templates[asset] = parts
    return parts


def reuse(asset, target, side=None, *, selector=None, size=(1, 1, 1), normalize=False):
    parts = [part for part in prime(asset) if selector is None or part[0].split(".")[0] == selector]
    if not parts:
        raise ValueError(f"{asset} has no mesh {selector}")
    local = Matrix.Identity(4)
    if normalize:
        coords = [pose @ v.co for _, data, pose in parts for v in data.vertices]
        low = Vector(tuple(min(p[i] for p in coords) for i in range(3)))
        high = Vector(tuple(max(p[i] for p in coords) for i in range(3)))
        center_top = Vector(((low.x+high.x)/2, (low.y+high.y)/2, high.z))
        size = tuple(size[i] / (high[i] - low[i]) for i in range(3))
        local = Matrix.Translation(-center_top)
    yaw = atan2(-side.z, -side.x) if side is not None else 0
    transform = (Matrix.Translation(blender_coords(target)) @ Matrix.Rotation(yaw, 4, "Z") @
                 Matrix.Diagonal((*size, 1)) @ local)
    instances = []
    for name, data, pose in parts:
        obj = bpy.data.objects.new(name, data)
        bpy.context.collection.objects.link(obj)
        obj.matrix_world = transform @ pose
        instances.append(obj)
    return instances


def join_visuals(name, parts):
    if not parts:
        return
    # Retain the source material, vertex colours and UVs, with one renderer per group.
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.data = obj.data.copy()
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    parts[0].name = name


def deck_decor(route, palette):
    kind = route.entry["surface"]
    details = []
    panels = ceil(route.length / 15)
    for i in range(1, panels):
        fraction = i / panels
        p, side, left, right = route.section(fraction)
        for offset in (left, right):
            trim = p + side*(offset*.985) + .01*UP
            if kind in {"lantern", "boardwalk", "garden"} and i % 2 == 1:
                details += reuse("race_guardrail", trim, side, size=(.75, .48, .70))
            if i % 2 == 1 and route.id != "main_south":
                details += reuse("cat_moon_streetlamp", trim, side, size=(.61, .61, .70))
            if kind == "garden":
                details += reuse("starflower_cluster", trim - .30*UP, side, size=(.47, .47, .41))
        if kind in {"star", "stepping", "lantern"} and i % 2 == 1:
            details += reuse("floating_star_block", p + .037*UP, side, size=(
                1.65, 1.47, .19), selector="InlaidHoneyStar_Mesh", normalize=True)
        if kind == "rainbow" or kind == "cloud":
            details += reuse("marshmallow_cloud_cluster", p + (left-.74)*side - .68*UP, side, size=(.55,.54,.53))
    if kind == "lantern":
        for fraction in (.28, .54, .80):
            p, side, _, _ = route.section(fraction)
            details += reuse("street_lamp_garland", p + .025*UP, side, size=(.95, 1.0, 1.78))
    if kind in {"rainbow", "cloud"}:
        p, side, _, _ = route.section(.50)
        details += reuse("starlight_rainbow_bridge", p-.33*UP, side, selector="RainbowWalkway_Mesh",
                         size=(6.9, 9.0, .62), normalize=True)
    if kind in {"lantern", "boardwalk", "garden"}:
        for fraction in (.22, .49, .76):
            p, side, _, _ = route.section(fraction)
            details += reuse("sugar_cloud_lantern_bridge", p-.10*UP, side, selector="BridgeDeck_Mesh",
                             size=(6.5, 6.5, .33), normalize=True)
    for fraction in (route.entry["bays"] if route.id == "main_south" else []):
        p, side, _, right = route.section(fraction)
        details += reuse("cat_moon_streetlamp", p+(right-.20)*side, side)
    if kind in {"boardwalk", "stepping", "garden"}:
        stride = 1.08 if kind == "boardwalk" else 2.1
        # Low-contrast seams on the walking plane give the deck the look of planks or stepping stones.
        for station in range(2, ceil(route.length/stride)-2):
            fraction = station * stride / route.length
            pair = [route.section(fraction + sign*.032/route.length) for sign in (-1, 1)]
            pair = [(p+.007*UP, s, left+.19, right-.19) for p, s, left, right in pair]
            details.append(profile_mesh("Deck seams", pair, [(fraction_at(0),0),(fraction_at(1),0)],
                                        [palette["joint"]], cap=False))
    join_visuals("baked_" + route.id, details)


def build_route(route, colliders, audit):
    kind = route.entry["surface"]
    colors = {
        "rainbow": ("F5CABD", "D886A7", "FFF1CD", "FEDBCF"),
        "lantern": ("D9A182", "995C4A", "FFCC88", "F6C9A3"),
        "boardwalk": ("DCB18F", "9E6B62", "F2CF9F", "C49174"),
        "garden": ("FFF3DA", "BB9F91", "E7BC97", "ECDFC5"),
        "star": ("DFE4FF", "746EA5", "C9F5EF", "F9EABB"),
        "cloud": ("E8E9FF", "948BC2", "D3F1FF", "CAD5F2"),
        "stepping": ("F2E7CF", "9C9AB6", "FFEEBF", "D5C9BE"),
    }[kind]
    top, side, trim, joint = [material(f"{kind} {name}", value, .22 if name == "edge" else 0)
                              for name, value in zip(("deck","side","edge","joint"), colors)]
    stripes = [material("Rainbow ribbon " + tint, tint, .12) for tint in (
        "FAC3D4", "FBD0BB", "FCE4B5", "DCECC7", "BAECE2", "CDDDFD", "E3D4FA")] if kind == "rainbow" else ()
    sections = route.sections()
    colliders.append(deck(f"walk_{route.id}", sections, top, side, stripes).name)
    # End caps stop short of each island approach to leave open entry from either side.
    for sign in (-1, 1):
        flank = "left" if sign < 0 else "right"
        colliders.append(rail(f"rail_{route.id}_{flank}", sections[3:-3], sign, trim, side).name)
    deck_decor(route, {"joint": joint})
    for index, fraction in enumerate(route.entry.get("clouds", []), 1):
        point, direction, _, right = route.section(fraction)
        target = point + (right+3.20)*direction + (.49 + .13*(index%2))*UP
        name = f"jump_cloud_{route.id}_{index}"
        colliders.append(disk(name, target, 2.62, .18, top).name)
        join_visuals(name + "_shell", reuse("marshmallow_bounce_cloud", target-.05*UP, direction,
                                           size=(5.52,5.52,1.15), normalize=True))
        audit["pads"][name] = list(target)
    audit["routes"][route.id] = {"length": route.length, "width": WIDTH,
                                  "sections": [[list(p),list(s),l,r] for p,s,l,r in sections]}


def curve_point(ride, t):
    a, c, d, b = (Vector(x) for x in [ride["from"], *ride["control"], ride["to"]])
    u = 1-t
    return u**3*a + 3*u*u*t*c + 3*u*t*t*d + t**3*b


def transport_art(cluster, rides):
    mint = material("Mint wind", "82E9DF", .66)
    gold = material("Amber zip cable", "FFCF92", .37)
    props, seen = [], set()
    for ride in rides:
        if TRANSPORT_CLUSTER[ride["id"]] != cluster:
            continue
        start, finish = Vector(ride["from"]), Vector(ride["to"])
        velocity = xz(Vector(ride["control"][0]) - start).normalized()
        side = Vector((-velocity.z, 0, velocity.x))
        for point, origin in [(start, True), (finish, False)]:
            key = tuple(point)
            if key in seen:
                continue
            seen.add(key)
            if origin and ride["kind"] == "bounce":
                props += reuse("marshmallow_bounce_cloud", point-.33*UP, side,
                               size=(5.5,5.5,1.17), normalize=True)
            props += reuse("star_moon_floor_rune", point+.075*UP, size=(.66,.66,.48))
            if origin and ride["kind"] == "boost":
                props += reuse("starlight_boost_ring", point+1.45*UP, side, size=(1.0,1.0,1.0))
            if ride["kind"] == "lift":
                for age in (.08, .14, .21):
                    t = age if origin else (1-age)
                    center = curve_point(ride, t)
                    radius = 1.44 - age
                    bpy.ops.mesh.primitive_torus_add(major_segments=18, minor_segments=5, location=blender_coords(center),
                                                    major_radius=radius, minor_radius=.06)
                    ring = bpy.context.object
                    ring.data.materials.append(mint)
                    props.append(ring)
        if ride["id"] in ("east_zip_out", "north_slide"):
            sections = []
            for i in range(35):
                p = curve_point(ride, i/34) + 2.60*UP
                sections.append((p, side, -.045, .045))
            props.append(profile_mesh("Overhead slide cable", sections,
                         [(fraction_at(0), 0), (fraction_at(1), 0), (fraction_at(1), -.08), (fraction_at(0), -.08)],
                         [gold]))
            for pad in (start, finish):
                post = pad + 1.45*side
                axis = [(post-.09*velocity,side,-.07,.07), (post+.09*velocity,side,-.07,.07)]
                props.append(profile_mesh("Cable post", axis, [
                    (fraction_at(0),0),(fraction_at(0),2.6),(fraction_at(1),2.6),(fraction_at(1),0)], [gold]))
                props.append(profile_mesh("Cable support", axis, [
                    (lambda l,r: l-1.45,2.60),(fraction_at(1),2.60),
                    (fraction_at(1),2.48),(lambda l,r: l-1.45,2.48)], [gold]))
    join_visuals(cluster + "_transport_art", props)


def build(out):
    global ORIGIN
    bpy.ops.wm.read_factory_settings(use_empty=True)
    audit = {"routes": {}, "pads": {}, "groups": {}}
    routes = {entry["id"]: Route(entry) for entry in LAYOUT["routes"]}
    rides = [dict(ride) for ride in LAYOUT["transport"]]
    for ride in rides:
        if "from_bay" in ride:
            route = routes[ride["from_bay"]]
            p, side, _, _ = route.section(route.entry["bays"][0])
            ride["from"] = list(p + 4.55*side)
    audit["transport"] = rides
    for cluster, names in CLUSTERS.items():
        center = sum((routes[name].point(.5) for name in names), Vector()) / len(names)
        ORIGIN = Vector(tuple(round(v) for v in center))
        colliders = []
        for name in names:
            build_route(routes[name], colliders, audit)
        transport_art(cluster, rides)
        objects = [o for o in bpy.context.scene.objects if o.type == "MESH"]
        bpy.ops.object.select_all(action="SELECT")
        bpy.ops.export_scene.gltf(filepath=str(out / f"{cluster}.glb"), export_format="GLB",
                                  use_selection=True, export_animations=False)
        audit["groups"][cluster] = {"origin": list(ORIGIN), "colliders": colliders,
                                     "triangles": sum(sum(len(f.vertices)-2 for f in o.data.polygons) for o in objects)}
        for obj in objects:
            bpy.data.objects.remove(obj, do_unlink=True)
    (out / "assembly.json").write_text(json.dumps(audit, indent=2), encoding="utf-8")


if __name__ == "__main__":
    output = Path(sys.argv[sys.argv.index("--")+1]).resolve()
    output.mkdir(parents=True, exist_ok=True)
    build(output)
