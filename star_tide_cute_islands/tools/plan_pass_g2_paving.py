"""Clip the G2 road tiles by island and prepare the mesh and prop placements."""

import argparse
from collections import defaultdict
import json
import math
from pathlib import Path
import random
from zipfile import ZipFile

from shapely import constrained_delaunay_triangles
from shapely.affinity import rotate, scale, translate
from shapely.geometry import LineString, Point, Polygon, box
from shapely.geometry.polygon import orient
from shapely.ops import unary_union


SCENES = Path(__file__).resolve().parents[1] / 'scenes'
FARM = 'pet_farm'
GOLD = 'E9BB76'
CREAM = 'FFF1DA'
PEACH = 'F3C4BA'
MINT = 'C0E3D9'
IRIS = 'C2BBE6'
BLUE = 'BCD6EB'


def read_json(name):
    return json.loads((SCENES / name).read_text(encoding='utf-8'))


def oval(x, z, rx, rz=None, resolution=12):
    return translate(scale(Point(0, 0).buffer(1, quad_segs=resolution), rx,
                           rx if rz is None else rz, origin=(0, 0)), x, z)


def rounded_rectangle(x, z, width, depth, corner, angle=0):
    inner = box(x - width / 2 + corner, z - depth / 2 + corner,
                x + width / 2 - corner, z + depth / 2 - corner)
    return rotate(inner.buffer(corner, quad_segs=2), angle, origin=(x, z))


def polygons(geometry):
    if not geometry.is_empty:
        if geometry.geom_type == 'Polygon':
            if geometry.area > 1e-5:
                yield geometry
        elif hasattr(geometry, 'geoms'):
            for item in geometry.geoms:
                yield from polygons(item)


def star(x, z, size, angle=0, points=5):
    return Polygon([
        (x + size * (1 if i % 2 == 0 else .48) * math.cos(angle + i * math.pi / points),
         z + size * (1 if i % 2 == 0 else .48) * math.sin(angle + i * math.pi / points))
        for i in range(points * 2)
    ])


def rounded_line(path):
    result = [path[0]]
    for a, b, c in zip(path, path[1:], path[2:]):
        def approach(p):
            length = math.dist(p, b)
            size = min(2.25, length * .29)
            return tuple(v + (u - v) * size / length for u, v in zip(p, b))

        start, end = approach(a), approach(c)
        for tick in range(5):
            t = tick / 4
            result.append(tuple((1-t)**2*x + 2*t*(1-t)*y + t**2*z for x, y, z in zip(start, b, end)))
    return LineString([*result, path[-1]])


class PavingMeshes:
    def __init__(self):
        self.meshes = defaultdict(lambda: {'vertices': [], 'faces': [], 'colors': []})

    def surface(self, group, material, shape, height, tint):
        batch = self.meshes[(group, material)]
        for region in polygons(shape):
            if not region.interiors and abs(region.convex_hull.area - region.area) < 1e-8:
                pieces = [region]
            else:
                pieces = constrained_delaunay_triangles(region).geoms
            for piece in pieces:
                points = list(orient(piece, sign=1).exterior.coords)[:-1]
                start = len(batch['vertices'])
                batch['vertices'].extend([round(-x, 4), round(-z, 4), round(height, 4)] for x, z in points)
                batch['colors'].extend([tint] * len(points))
                batch['faces'].append(list(range(start, start + len(points))))


def tiled(meshes, group, surface, level, palette, step, mode='offset', angle=0):
    if surface.is_empty:
        return
    meshes.surface(group, 'clay', surface, level + .014, palette[-1])
    if angle:
        surface = rotate(surface, -angle, origin=(0, 0))
    min_x, min_z, max_x, max_z = surface.bounds
    sx, sz = step
    for j in range(math.floor(min_z / sz), math.ceil(max_z / sz) + 1):
        shift = sx * .5 if mode == 'offset' and j % 2 else 0
        for i in range(math.floor((min_x - shift) / sx), math.ceil((max_x - shift) / sx) + 1):
            x, z = i * sx + shift + sx / 2, j * sz + sz / 2
            bounds = box(x - sx/2, z - sz/2, x + sx/2, z + sz/2)
            if not surface.intersects(bounds):
                continue
            corner = min(.13, sx * .13, sz * .19)
            tile = rounded_rectangle(x, z, sx - .06, sz - .056, corner).intersection(surface)
            if angle:
                tile = rotate(tile, angle, origin=(0, 0))
            index = (i + j) % len(palette) if mode == 'checker' else (i * 73 + j * 47 + (i+j)**2) % len(palette)
            meshes.surface(group, 'clay', tile, level + .04, palette[index])


def rims(meshes, group, surface, height, tint, width=.16, luminous=False):
    trim = surface.difference(surface.buffer(-width, quad_segs=4))
    meshes.surface(group, 'gold' if luminous else 'clay', trim, height + .08, tint)


def medallion(meshes, group, shape, level, palette, step=(1.45, 1.45), style='checker', angle=0, tint=GOLD):
    tiled(meshes, group, shape, level, palette, step, style, angle)
    rims(meshes, group, shape, level, tint, .19, True)


def star_marks(meshes, group, positions, height, tint=GOLD, size=.29):
    for i, (x, z) in enumerate(positions):
        meshes.surface(group, 'gold', star(x, z, size, i * .49), height + .078, tint)


def ring_mark(meshes, group, x, z, radius, width, height, tint, rx_scale=1.0):
    stripe = oval(x, z, rx_scale * radius, radius).difference(
        oval(x, z, rx_scale * (radius - width), radius - width))
    meshes.surface(group, 'gold', stripe, height + .078, tint)


def placement(asset, x, z, y, yaw=0, size=1):
    return {'asset': asset, 'position': [round(n, 3) for n in (x, y, z)], 'yaw': yaw,
            'scale': [size, size, size] if isinstance(size, (int, float)) else list(size)}


def orchard_fence(props, level):
    # Leave pedestrian openings at the north and south approaches.
    segments = [((-163.2,127.1),(-155.7,127.1)),((-150.3,127.1),(-143.6,127.1)),
                ((-163.2,140.9),(-155.7,140.9)),((-150.3,140.9),(-143.6,140.9)),
                ((-163.2,127.6),(-163.2,132.0)),((-163.2,135.5),(-163.2,140.4)),
                ((-143.6,127.6),(-143.6,132.0)),((-143.6,135.5),(-143.6,140.4))]
    for a, b in segments:
        length = math.dist(a, b)
        props.append({'asset':'orchard_rail', 'start': [*a, level], 'end': [*b, level],
                      'sections': math.ceil(length / 2.05)})


def build_landmarks(meshes, key, road, y, props):
    group = key + '_mosaic'
    panels = []

    def panel(x, z, rx, rz, palette, *, tile=(1.5, 1.5), angle=0, rounded=False, rim=GOLD):
        shape = rounded_rectangle(x, z, rx * 2, rz * 2, .72) if rounded else oval(x, z, rx, rz)
        panels.append((shape, y, palette, tile, angle, rim))
        return shape

    calm = [CREAM, PEACH]
    if key == 'main':
        panel(0, -7.9, 4.3, 3.2, calm, tile=(1.05,1.05))
        panel(10, 26.4, 9.7, 9.9, [CREAM, 'EBD4BD'],
              tile=(1.55,1.55))
        panel(26, 24.3, 5.3, 4.45, ['F8DCD8','F5E9CC'], tile=(1.5,1.25))
        for x, z in [(-14.5, 18.1), (-8.2, 26.2), (17.9, 17.6), (21.5, 28.6)]:
            props.append(placement('flower', x, z, y, 12, .66))
        for r in (3.34, 4.24):
            ring_mark(meshes, group, 10, 27, r, .16, y+.72, GOLD)
        star_marks(meshes, group, [
            (10+3.83*math.cos(i*math.tau/10),27+3.83*math.sin(i*math.tau/10)) for i in range(10)
        ], y+.72, 'FAE3AE', .21)
    elif key == FARM:
        panel(-130, 133, 6.9, 5.3, [CREAM, 'EFD4B3'], tile=(1.35,1.20))
        panel(-135.2, 145.9, 4.5, 2.95, calm, tile=(.86,.86), rounded=True)
        panel(-153,134,10.25,7.9,['EBCDAC','DFC29A'],tile=(2.15,1.38),rounded=True)
        panel(-117,149,7.4,9.1,['F1D6D0','F8E3C8','F4D7C8','F6DCC8'],tile=(1.65,1.52))
        top = oval(-135, 156, 4.75, 4.10)
        medallion(meshes, group, top, y+.70, calm, (.87,.87), tint='DEAD79')
        orchard_fence(props, y)
        for i in range(11):
            a = .20 + 5.6 * i / 10
            x, z = -117 + 7.52*math.cos(a), 149 + 9.16*math.sin(a)
            if road.distance(Point(x,z)) > .42:
                props.append(placement('flower', x, z, y, i*39, .60))
    elif key == 'carnival':
        panel(133.7,-134.7,6.95,5.35,[CREAM,'EBC9E1','F4D1B6','EFD3DA'],tile=(1.38,1.38))
        panel(152,-121,10.0,9.65,['DECCEE','F3D7E3','EBD6F0','F6E0D4'],tile=(1.64,1.64))
        panel(145.1,-150.9,2.35,4.7,
              ['F4BBC8','F9D5A9','F8E6C8','C8E4D7','CAD9EF','DFC9EC'],
              tile=(1.03,1.77),angle=90,rounded=True)
        panel(123.2,-150.3,5.85,4.7,['E8D7ED','D9E7D4','E4E7DA'],tile=(1.54,1.29))
        medallion(meshes, group, oval(118,-124,5.69,3.24),y+.66,
                  ['EBD7EA','F4E2D5','E6CFDA','F9E9D2'],(.99,.84),tint='D5A36F')
        for i, (x, z) in enumerate(((114.2,-124),(115.8,-126.0),(118.1,-126.7),
                                     (120.2,-126.3),(121.9,-124.6),(122.4,-122.5))):
            note = unary_union((oval(x,z,.23,.145,5), box(x+.14,z,x+.215,z+.51),
                                Polygon(((x+.205,z+.51),(x+.50,z+.35),(x+.21,z+.28)))))
            meshes.surface(group,'gold',note,y+.738,('F3CD91','EAE5FB','F8C697')[i%3])
        for i, a in enumerate((.15,.76,1.48,2.31,3.04,3.73,5.44,5.96)):
            x,z = 152+9.74*math.cos(a), -121+9.37*math.sin(a)
            props.append(placement('pennant',x,z,y,math.degrees(-a),1.))
        for x,z,yaw in [(120.3,-154.9,12),(124.6,-154.4,-10),(118.5,-151.4,77)]:
            props.append(placement('bench',x,z,y,yaw,.80))
        for x,z in [(122.2,-153.5),(126.5,-152.9),(119.2,-149.6)]:
            props.append(placement('flower',x,z,y,20,.66))
    elif key == 'east':
        panel(110,5.4,3.4,2.88,[CREAM,BLUE,MINT,'EEE1F3'],tile=(.92,.91),rounded=True)
        medallion(meshes, group, rounded_rectangle(176.3,-14.1,4.5,3.1,.46),37,
                  [CREAM,BLUE,'F2DCBF',IRIS],(.75,.72),tint='E0BD8B')
        star_marks(meshes, group, [(175.1,-14),(177.5,-14.8)],37,'F4D187',.25)
        star_marks(meshes, group, [(108.2,5.5),(110,4.6),(111.85,5.5)],y,'ECD097',.31)
    elif key == 'west':
        panel(-145,-9.85,3.65,2.5,['D6D4EE','E2D5ED',MINT],tile=(1.18,1.10),rim='B9A3D5')
        panel(-163,11.9,3.45,3.05,['DED4EE','C4DDE4','EBD7F2'],tile=(1.45,1.15),rim='B7A7DC')
        star_marks(meshes, group, [(x,-9.5) for x in range(-161,-128,8)],y,'F0D29E',.22)
    elif key == 'south':
        from_island = rounded_rectangle(-9, 192.1, 4.52, 5., .64)
        dock = rounded_rectangle(-9, 197.20, 22.6, 4.75, .40)
        panels.append((from_island,y,[CREAM,'E8C69F','E1BE96'],(1.77,.73),0,'D8AA86'))
        medallion(meshes, group, dock, -11.965, ['ECD3B0','D9AC89','E6C3A1','E9D0AC'],
                  (1.92,.74),'offset',tint='F0CF98')
        for x in (-18,-12,-6,0):
            star_marks(meshes, group, [(x,198.9)],-11.965,'F0D094',.32)
        shore = oval(0,145,40.2,49.2).difference(oval(0,145,34.8,44.4))
        shore = shore.intersection(box(-42,163,42,192)).difference(road.buffer(.35))
        meshes.surface('south_shallows','glass',shore,y+.038,'AADDD5')
        scallops = oval(0,145,38.1,47.0).difference(oval(0,145,37.5,46.45))
        meshes.surface('south_shallows','glass',shore.intersection(scallops),y+.058,'DAF4DD')
        for n in range(31):
            a = .41+n*(math.pi-.82)/30
            x,z = 38.35*math.cos(a),145+47.3*math.sin(a)
            if z < 191 and road.distance(Point(x,z)) > .56:
                props.append(placement('pebble',x,z,y,n*31,.61+(n%3)*.12))
    elif key == 'north':
        panel(8.4,-173.65,4.6,3.35,[CREAM,'E0D5ED','F1D5C9'],tile=(1.35,1.32))
        panel(19,-147,11.6,11.6,['D9DCED','E1D8EB','EFE1D4'],tile=(1.86,1.86))
        for radius, tint in ((9.8,'C7B7DF'),(10.55,'F1D1A0'),(11.2,'EBD7BF')):
            ring_mark(meshes,group,19,-147,radius,.13,y,tint)
        star_marks(meshes,group,[
            (19+10.87*math.cos(i*math.tau/16),-147+10.87*math.sin(i*math.tau/16)) for i in range(16)
        ],y,'F4D18D',.19)
        panel(-3.8,-162.6,4.25,2.6,['CCDDBE','D9E2C7','E4E7CF'],tile=(1.36,1.25))
        for x,z,yaw in [(-7.0,-161.6,15),(-3.8,-162.5,0),(-.4,-162.1,-14)]:
            props.append(placement('bench',x,z,y,yaw,.68))
        for x,z in [(-7.4,-164.6),(-4.7,-164.8),(-1.0,-164.1),(.8,-161.1)]:
            props.append(placement('flower',x,z,y,27,.62))
    return panels


def existing_obstacles(path):
    if path is None:
        return []
    with ZipFile(path) as archive:
        doc = json.loads(archive.read('SerializePcgData.json'))
    name_parts = ('starlight_tree', 'cave_bounce_mushroom', 'photo_spot_', 'photo_rune',
                  'rail_', 'north_caramel_loveseat', 'pressure_plate', 'Entrance', 'stele')
    rows = []
    for node in doc['nodeTransformDatas']:
        basic = node['basic']
        if any(f in basic['nodeName'] for f in name_parts) and basic['isActive']:
            rows.append(tuple(basic['pos'][axis] for axis in 'xyz'))
    return rows


def accent_placements(lines, road, y, props, hull, width, key, obstacles):
    fixed = [Point(x,z) for x, level, z in obstacles if abs(level-y) < 1.7]
    accepted = []
    rng = random.Random(1234 + len(key))
    for route_index, line in enumerate(lines):
        for i in range(1, math.floor(line.length / 6) + 1):
            distance = min(line.length - .6, i * 6 - 2.2)
            center = line.interpolate(distance)
            p = line.interpolate(max(0,distance-.31))
            q = line.interpolate(min(line.length,distance+.31))
            dx, dz = q.x-p.x, q.y-p.y
            length = math.hypot(dx,dz)
            side = width/2 + .61
            for direction in (1, -1):
                x = center.x - dz/length * side*direction
                z = center.y + dx/length * side*direction
                spot = Point(x,z)
                if road.distance(spot) < .39 or not hull.contains(spot):
                    continue
                if any(spot.distance(previous) < 2.25 for previous in accepted) or any(
                        spot.distance(previous) < 1.2 for previous in fixed):
                    continue
                if key == 'west':
                    asset = 'mushroom' if (i+route_index+direction)%3 else 'flower'
                    size = rng.uniform(.29,.46) if asset == 'mushroom' else rng.uniform(.34,.48)
                elif key == 'east':
                    asset = 'cloud' if (i+route_index)%2 else 'flower'
                    size = rng.uniform(.16,.23) if asset == 'cloud' else rng.uniform(.33,.49)
                else:
                    asset = 'lamp' if (i+direction+route_index)%3 == 0 else 'flower'
                    size = rng.uniform(.24,.34) if asset == 'lamp' else rng.uniform(.34,.51)
                props.append(placement(asset,x,z,y,rng.randint(-180,180),size))
                accepted.append(spot)
    return len(accepted)


def build(out, scene_path):
    spec = read_json('pass_g2_layout.json')
    base = read_json('phase1_layout.json')['islands']
    base.update(carnival={'center': dict(x=135,y=24,z=-135),'radius_x':43,'radius_z':41},
                pet_farm={'center':dict(x=-135,y=-4,z=135),'radius_x':45,'radius_z':41})
    bridges = read_json('interconnect_l1_layout.json')['routes']
    obstacles = existing_obstacles(scene_path)
    meshes = PavingMeshes()
    prop_groups, coverage = {}, {}
    for key, item in spec['islands'].items():
        surface = base[key]
        px,y,pz = (surface['center'][a] for a in 'xyz')
        hull = oval(px,pz,surface['radius_x']-.4,surface['radius_z']-.4,resolution=26)
        lines = [rounded_line(path) for path in item['roads']]
        width = item['width']
        road = unary_union([line.buffer(width/2, quad_segs=5) for line in lines]).intersection(hull)
        components = list(polygons(road))
        assert len(components) == 1, (key, 'disconnected routes', [p.area for p in components])
        endpoints = {b['id']: b['path'][0 if b['ends'][0] == key else -1]
                     for b in bridges if key in b['ends']}
        for label, (x,z) in (item['stops'] | {s:(a[0],a[2]) for s,a in endpoints.items()}).items():
            assert road.covers(Point(x,z)), (key, label, x,z, road.distance(Point(x,z)))
        assert 3.5 <= width <= 5 and road.contains(Point(*item['hub']))
        props = []
        panels = build_landmarks(meshes,key,road,y,props)
        occupied = Polygon()
        for shape, level, palette, step, angle, rim in reversed(panels):
            shape = shape.intersection(hull)
            uncovered = shape.difference(occupied)
            medallion(meshes, key+'_mosaic', uncovered, level, palette, step, angle=angle, tint=rim)
            occupied = occupied.union(shape)
        paved = road.difference(occupied)
        # Old demonstration paving and its raised model remain part of the main island.
        if key == 'main':
            paved = paved.difference(oval(6.5,-34,2.88)).difference(oval(21,-25.7,3.7,3.3))
        step = (2.01,.79) if key == FARM else (2.22,1.42)
        tiled(meshes,key+'_roads',paved,y,item['palette'],step)
        rims(meshes,key+'_roads',paved,y,item['rim'],.127)
        accents = accent_placements(lines,road.union(occupied),y,props,hull,width,key,obstacles)
        prop_groups[key] = props
        coverage[key] = {'label':item['label'],'width_m':width,'hub':item['hub'],
                         'bridges':list(endpoints),'stops':item['stops'],
                         'centerline_m':round(sum(line.length for line in lines),1),
                         'junctions_connected':True,'path_accents':accents}
    payload = {'name':spec['name'], 'meshes':[dict(group=k,material=m,**v) for (k,m),v in meshes.meshes.items()],
               'props':prop_groups, 'coverage':coverage}
    out.write_text(json.dumps(payload,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
    print(json.dumps(coverage,ensure_ascii=False))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mesh_plan', type=Path)
    parser.add_argument('--scene', type=Path)
    args = parser.parse_args()
    build(args.mesh_plan,args.scene)
