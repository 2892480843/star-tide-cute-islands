"""Build the low-poly G1 perimeter, terrace and cloud model for Creator."""

import json
import math
import sys
from collections import defaultdict
from pathlib import Path

import bpy
from mathutils import Matrix, Vector


PROJECT = Path(__file__).resolve().parents[1]
TOOLS = PROJECT / 'tools'
sys.path.insert(0, str(TOOLS))
sys.dont_write_bytecode = True

from starlight_asset_geometry import clay, linear, mesh
from build_star_whale import mix


ASSETS = {
    'cliff': ('terrain_kit/candy_cliff_cloud_edging.glb', .090),
    'puff': ('starlight_scenery/marshmallow_cloud_cluster.glb', .070),
    'cloud': ('terrain_kit/galaxy_marshmallow_cloud_bed.glb', .083),
    'fence': ('terrain_kit/star_flowerbed_fence.glb', .079),
    'lamp': ('starlight_scenery/cat_moon_streetlamp.glb', .108),
    'garland': ('star_candy_pack/street_lamp_garland.glb', .086),
}

# Use the same paint and amber material in each batch without adding texture draws.
PALETTE = {'peach': 'F1ACAC', 'mint': '9CCDCB', 'sky': 'B9C6F0'}


def source_geometry(relative, ratio, key):
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=str(PROJECT / 'art/models' / relative), merge_vertices=True)
    imported = set(bpy.context.scene.objects) - before
    buckets = defaultdict(lambda: ([], [], []))
    for obj in sorted(imported, key=lambda item: item.name):
        if obj.type != 'MESH':
            continue
        if key == 'cliff' and (obj.name.startswith(('Folded grass', 'Small star on vine'))
                               or obj.name.endswith('.002') and 'vine' in obj.name):
            continue
        obj.data.calc_loop_triangles()
        if len(obj.data.loop_triangles) > 8:
            bpy.ops.object.select_all(action='DESELECT')
            obj.select_set(True)
            bpy.context.view_layer.objects.active = obj
            modifier = obj.modifiers.new('Island distance detail', 'DECIMATE')
            modifier.ratio = max(ratio, 6 / len(obj.data.loop_triangles))
            modifier.use_collapse_triangulate = True
            bpy.ops.object.modifier_apply(modifier=modifier.name)
            obj.data.validate(clean_customdata=False)
        obj.data.calc_loop_triangles()
        palette = []
        for material in obj.data.materials:
            shader = material.node_tree.nodes.get('Principled BSDF')
            luminous = shader.inputs['Emission Strength'].default_value > .27
            tint = tuple(shader.inputs['Base Color'].default_value[:3])
            colored = shader.inputs['Base Color'].is_linked and len(obj.data.color_attributes) > 0
            palette.append(('amber' if luminous else 'clay', tint, colored))
        attr = obj.data.color_attributes.active_color
        keys = {}
        for face in obj.data.loop_triangles:
            mat_id = face.material_index
            shader, tint, colored = palette[mat_id]
            vertices, colors, faces = buckets[shader]
            indices = []
            for index, loop in zip(face.vertices, face.loops):
                color_index = index if not attr or attr.domain == 'POINT' else loop
                lookup = (index, mat_id, color_index if colored else 0)
                if lookup not in keys:
                    xyz = obj.matrix_world @ obj.data.vertices[index].co
                    keys[lookup] = len(vertices)
                    vertices.append(xyz)
                    colors.append(tuple(attr.data[color_index].color[:3]) if colored and attr else tint)
                indices.append(keys[lookup])
            faces.append(tuple(indices))
    for obj in imported:
        bpy.data.objects.remove(obj, do_unlink=True)
    return buckets


def place_batches(layout, sources):
    geometry = defaultdict(lambda: ([], [], []))
    for item in layout['placements']:
        x, y, z = item['position']
        sx, sy, sz = item['scale']
        transform = (Matrix.Translation((-x, -z, y)) @ Matrix.Rotation(-math.radians(item['yaw']), 4, 'Z')
                     @ Matrix.Diagonal((sx, sz, sy, 1)))
        for shader, (points, rgba, triangles) in sources[item['asset']].items():
            vertices, colors, faces = geometry[(item['group'], shader)]
            offset = len(vertices)
            vertices.extend(transform @ p for p in points)
            colors.extend(rgba)
            faces.extend(tuple(i + offset for i in face) for face in triangles)
    return geometry


def terrace(entry, material):
    x, y, z = entry['center']
    rx, rz = entry['upper_radii']
    rise = entry['rise']
    # An open lower landing separates both gentle slopes. The lip begins below the island surface.
    profile = ((-.024, 2.81), (.021, 2.74), (.105, 2.53), (rise * .46, 2.03),
               (rise * .50, 1.84), (rise * .50, 1.36), (rise * .60, .98),
               (rise * .95, .285), (rise, .04), (rise, -.30))
    steps = 36
    positions, tones, faces = [], [], []
    cream = linear('FFF2D8')
    shade = linear('D9B3AD')
    topping = linear(PALETTE[entry['pigment']])
    for ring, (h, inset) in enumerate(profile):
        for j in range(steps):
            angle = math.tau * j / steps
            positions.append(((rx + inset) * math.cos(angle), (rz + inset) * math.sin(angle), h))
            base = mix(shade, cream, min(1., .32 + .69 * ring / (len(profile) - 1)))
            if ring in (4, 5):
                base = mix(base, linear('FFD0BE'), .62)
            if ring >= 8:
                base = mix(base, topping, .87 if ring == 9 else .31)
            tones.append(tuple(min(1., color * (.97 + .031 * math.cos(6 * angle))) for color in base))
    faces.append(tuple(reversed(range(steps))))
    for ring in range(len(profile) - 1):
        for j in range(steps):
            a, b = ring * steps + j, ring * steps + (j + 1) % steps
            faces.append((a, b, b + steps, a + steps))
    faces.append(tuple(range(len(positions) - steps, len(positions))))
    obj = mesh(None, 'g1_walk_' + entry['id'], positions, faces, material, smooth=True, colors=tones)
    obj.location = (-x, -z, y)
    obj.data.polygons[0].use_smooth = False
    obj.data.polygons[-1].use_smooth = False


def altar_apron(layout):
    approach = layout['altar_approach']
    cream, pearl, violet = map(linear, ('F6E8DA', 'C0C9EB', 'A7ACD5'))
    vertices, colors, faces = [], [], []
    for z, height, width in approach['profile']:
        y = -z
        bottom = max(-.045, height - .50)
        for x, h, tone in ((-width, height - .025, cream), (-.80 * width, height, pearl),
                           (.80 * width, height, pearl), (width, height - .025, cream),
                           (.91 * width, bottom, violet), (-.91 * width, bottom, violet)):
            vertices.append((x - approach['center_x'], y, h + approach['ground_y']))
            colors.append(tone)
    corners = 6
    for section in range(len(approach['profile']) - 1):
        for j in range(corners):
            a = section * corners + j
            b = section * corners + (j + 1) % corners
            faces.append((a, b, b + corners, a + corners))
    faces.append(tuple(reversed(range(corners))))
    faces.append(tuple(range(len(vertices) - corners, len(vertices))))
    material = clay('G1 observatory approach clay', 'FFFFFF', roughness=.82, gradient=True)
    mesh(None, 'g1_altar_apron', vertices, faces, material, smooth=True, colors=colors)


def main(out, apron):
    layout = json.loads((PROJECT / 'scenes/pass_g1_layout.json').read_text(encoding='utf-8'))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if apron:
        altar_apron(layout)
    else:
        sources = {key: source_geometry(relative, ratio, key) for key, (relative, ratio) in ASSETS.items()}
        painted = clay('G1 matte clay', 'FFFFFF', roughness=.82, gradient=True)
        amber = clay('G1 warm gold', 'FFE0A0', roughness=.56, glow=.86, gradient=True)
        for (group, shader), (vertices, colors, faces) in place_batches(layout, sources).items():
            mesh(None, f'g1_{group}_{shader}', vertices, faces, amber if shader == 'amber' else painted,
                 smooth=True, colors=colors)
        for entry in layout['terraces']:
            terrace(entry, painted)
    triangles = 0
    for obj in bpy.context.scene.objects:
        if obj.type == 'MESH':
            obj.data.calc_loop_triangles()
            triangles += len(obj.data.loop_triangles)
    print(f'G1 GEOMETRY {len(bpy.context.scene.objects)} meshes, {triangles:,} triangles', flush=True)
    bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_animations=False, export_yup=True)


if __name__ == '__main__':
    arguments = sys.argv[sys.argv.index('--') + 1:]
    main(Path(arguments[0]).resolve(), '--altar-apron' in arguments[1:])
