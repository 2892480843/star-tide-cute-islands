"""Generate the G1 layout from the seven island and bridge outlines."""

import json
import math
import random
from pathlib import Path


SCENES = Path(__file__).resolve().parents[1] / 'scenes'

TERRACES = (
    ('gate', 'cloud_gate', (0, 0, -25), .66, (5.25, 2.18), 'peach'),
    ('fountain', 'plaza_star_cat_fountain', (10, 0, 27), .72, (4.63, 4.62), 'mint'),
    ('piano', 'carnival_floor_piano', (118, 24, -124), .66, (5.91, 3.42), 'peach'),
    ('dessert', 'farm_dessert_house', (-135, -4, 156), .70, (5.07, 4.42), 'peach'),
    ('altar', 'stargazing_altar', (19, 32, -147), .64, (6.65, 6.65), 'sky'),
)

LOOKOUTS = {
    'main': [(-15, -43, 167), (22, -42, 188)], 'east': [(113, -18, 244), (167, 17, 38)],
    'west': [(-111, 18, 95), (-174, -14, 219)], 'south': [(-30, 158, 248), (22, 171, 51)],
    'north': [(-28, -134, 300), (30, -134, 40), (28, -162, 80)],
    'carnival': [(111, -115, 232), (157, -110, 37)], 'pet_farm': [(-156, 112, 234), (-111, 157, 65)],
}

CLOUD_ROWS = (
    ((-166, -172), (-79, -169), (5, -175), (89, -167), (168, -151)),
    ((-175, -88), (-93, -94), (82, -87), (166, -79)),
    ((-182, -2), (-92, -6), (-9, 0), (77, 0), (173, 5)),
    ((-170, 82), (-88, 80), (0, 77), (90, 84), (174, 91)),
    ((-151, 155), (-64, 164), (23, 159), (117, 153)),
)


def read(name):
    return json.loads((SCENES / name).read_text(encoding='utf-8'))


def segment_distance(x, z, a, b):
    dx, dz = b[0] - a[0], b[2] - a[2]
    length = dx * dx + dz * dz
    if not length:
        return math.hypot(x - a[0], z - a[2])
    t = max(0., min(1., ((x - a[0]) * dx + (z - a[2]) * dz) / length))
    return math.hypot(x - a[0] - t * dx, z - a[2] - t * dz)


def placement(asset, x, y, z, yaw, scale, group):
    return {'asset': asset, 'position': [round(n, 3) for n in (x, y, z)], 'yaw': round(yaw, 2),
            'scale': [round(n, 3) for n in scale], 'group': group}


def plan():
    rng = random.Random(20061210)
    islands = {k: ([v['center'][a] for a in 'xyz'], v['radius_x'], v['radius_z'])
               for k, v in read('phase1_layout.json')['islands'].items()}
    islands.update(carnival=([135, 24, -135], 43, 41), pet_farm=([-135, -4, 135], 45, 41))
    routes = read('interconnect_l1_layout.json')['routes']
    rows, sectors = [], {}
    for j, (key, ((cx, cy, cz), rx, rz)) in enumerate(islands.items()):
        segments = [(a, b) for route in routes if key in route['ends']
                    for a, b in zip(route['path'], route['path'][1:])]
        count = round(math.tau * math.hypot(rx, rz) / math.sqrt(2) / 14.2)
        sectors[key] = []
        for i in range(count):
            angle = math.tau * (i + .44 + .10 * math.sin(i * 2.7 + j)) / count
            c, s = math.cos(angle), math.sin(angle)
            norm = math.hypot(c / rx, s / rz)
            nx, nz = c / rx / norm, s / rz / norm
            yaw = math.degrees(math.atan2(nx, nz))
            x, z = cx + .974 * rx * c, cz + .974 * rz * s
            clearance = min((segment_distance(x, z, a, b) for a, b in segments), default=100.)
            if clearance < 6.8:
                continue
            size = rng.uniform(1.7, 2.9) if clearance > 12. else rng.uniform(1.5, 1.9)
            y = cy - rng.uniform(.48, 1.06)
            rows.append(placement('cliff', x, y, z, yaw, (size, size * .90, size), key))
            sectors[key].append(round(math.degrees(angle), 2))
            if i % 4 == 1 and clearance > 10.:
                size = rng.uniform(1.6, 2.65)
                rows.append(placement('puff', x + nx * 2.3, y - 3.2, z + nz * 2.3, yaw - 21,
                                      (size * 1.1, size, size), key))

    for island, points in LOOKOUTS.items():
        y = islands[island][0][1]
        for i, (x, z, yaw) in enumerate(points):
            angle = math.radians(yaw)
            rows.append(placement('fence', x, y, z, yaw, (1., 1.06, 1.), island))
            if island == 'north' or i == 0:
                rows.append(placement('lamp', x + 2.15 * math.cos(angle), y, z - 2.15 * math.sin(angle), yaw,
                                      (.9, .92, .9), island))
            else:
                rows.append(placement('garland', x + 2.65 * math.sin(angle), y, z + 2.65 * math.cos(angle), yaw,
                                      (.74, .76, .74), island))

    for j, cells in enumerate(CLOUD_ROWS):
        for i, (x, z) in enumerate(cells):
            size = rng.uniform(1.12, 1.57)
            y = -32.5 - (i * 7 + 4 * j) % 21 - rng.uniform(0., 1.1)
            rows.append(placement('cloud', x, y, z, rng.uniform(-32, 33),
                                  (size, rng.uniform(.37, .67), size * .96), f'cloud_bank_{j + 1}'))
    for x, y, z in ((-39, -45, -122), (43, -37, -125), (-125, -49, -41), (125, -43, 29),
                    (-77, -35, 119), (68, -39, 98), (-38, -32, 171)):
        rows.append(placement('puff', x, y, z, rng.uniform(-70, 65), (3.4, 2.3, 3.1), 'cloud_reefs'))

    return {'name': '星潮萌岛 · G1 云岩台地与星河云海', 'edge_sectors': sectors,
            'terraces': [{'id': k, 'landmark': n, 'center': p, 'rise': h, 'upper_radii': r, 'pigment': c}
                         for k, n, p, h, r, c in TERRACES], 'placements': rows, 'existing_cloud_top_y': -41,
            'amber_lamps': [[-28, 34.1, -134], [30, 34.1, -134], [28, 34.1, -162]],
            'altar_approach': {
                'center_x': 19,
                'ground_y': 32,
                'profile': [(-136.88, 0., 2.10), (-137.48, .08, 2.12), (-138.05, .25, 2.08),
                            (-138.56, .454, 2.02), (-139.02, .666, 1.98), (-139.50, .904, 1.94),
                            (-139.78, 1.006, 1.91), (-140.15, 1.142, 1.87), (-140.48, 1.279, 1.85),
                            (-140.83, 1.427, 1.82), (-141.10, 1.494, 1.79), (-141.80, 1.498, 1.77)],
            },
            'layer_heights_m': {'ground': 0., 'paving': .04, 'rim_and_pebbles': .08, 'photo_ring': .11}}


if __name__ == '__main__':
    (SCENES / 'pass_g1_layout.json').write_text(json.dumps(plan(), indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
