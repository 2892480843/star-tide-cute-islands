"""Build the star candy models, editable Blender scenes and rendered asset catalog."""

import argparse
import json
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Callable
from zipfile import ZIP_DEFLATED, ZipFile

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

from build_star_kite import triangle_count
from build_starlight_assets import camera, frame_instance, model_instance, studio
from star_candy_geometry import glaze, node
from star_candy_landscape import (
    bounce_mushroom, cave_arch, farm_plot, golden_sunflower, hot_air_balloon,
    pet_nest, star_crystals, star_pumpkin, starberries,
)
from star_candy_market import candy_stand, capsule_machine, dessert_house, milk_tea_stand, wish_tree
from star_candy_npcs import chef_cat, farm_rabbit, owl_priest, park_fox, sailor_seal
from star_candy_plaza import star_cat_fountain, street_garland
from star_candy_rides import RAIL_TOP, bumper_car, bumper_fence, coaster_star_gate, coaster_train, floor_piano, station


TOOLS = Path(__file__).resolve().parent
OUT = TOOLS.parent / 'art/models/star_candy_pack'


@dataclass(frozen=True)
class Model:
    id: str
    title: str
    build: Callable
    max_triangles: int
    view: tuple = (.38, -1, .39)
    backdrop: str = '635579'
    min_triangles: int = 1


CATALOG = {
    'rides': ('游乐设施与广场', (
        Model('startrack_coaster_station', '星轨糖果过山车站台', station, 15000, (.63, -1, .52), '50466A'),
        Model('startrack_coaster_train', '三节星轨糖果过山车', coaster_train, 6000, (.86, -1, .49), '544A73'),
        Model('startrack_coaster_star_gate', '星轨糖果五角星穿越拱门', coaster_star_gate, 6000, (.24, -1, .36), '473E64'),
        Model('starlight_floor_piano', '星光大钢琴', floor_piano, 10000, (.31, -1, .66), '55486F'),
        Model('cloud_bumper_car', '云朵碰碰车', bumper_car, 4000, (.47, -1, .53), '5D547B'),
        Model('candy_bumper_arena_fence', '圆形糖果碰碰车围栏', bumper_fence, 8000, (.29, -1, .73), '4B496F'),
        Model('star_dream_hot_air_balloon', '星梦热气球', hot_air_balloon, 12000, (.39, -1, .17), '55517F'),
        Model('star_cat_plaza_fountain', '星猫广场喷泉', star_cat_fountain, 10000, (.23, -1, .44), '565276'),
        Model('street_lamp_garland', '街景挂灯串', street_garland, 2000, (.25, -1, .24), '514462'),
    )),
    'farm_cave': ('星光农场与星海洞窟', (
        Model('starlight_farm_plot', '星光种植田格', farm_plot, 2500, (.54, -1, .72), '66516B'),
        Model('glowing_starberry_cluster', '星莓簇', starberries, 2500, (.23, -1, .28), '5F4C73'),
        Model('cloud_star_pumpkin', '云朵星南瓜', star_pumpkin, 2500, (.28, -1, .41), '674F72'),
        Model('smiling_golden_sunflower', '黄金向日葵', golden_sunflower, 2500, (.14, -1, .30), '5D506B'),
        Model('pet_starlight_nest', '萌宠星光小窝', pet_nest, 2500, (.33, -1, .39), '625075'),
        Model('star_sea_cave_arch', '星海洞窟拱门', cave_arch, 15000, (.22, -1, .36), '3C365E'),
        Model('star_crystal_cluster', '星水晶簇', star_crystals, 3000, (.34, -1, .42), '44395E'),
        Model('cave_bounce_mushroom', '洞窟跳跳大蘑菇', bounce_mushroom, 3000, (.38, -1, .49), '4A3B65'),
    )),
    'market_npcs': ('童话市集与角色', (
        Model('cat_dessert_house', '猫猫甜品屋', dessert_house, 24000, (.34, -1, .29), '65516E', 15000),
        Model('star_cloud_milk_tea_stand', '星云奶茶铺', milk_tea_stand, 8000, (.34, -1, .28), '5C4D69'),
        Model('star_sugar_art_stand', '糖画小摊', candy_stand, 8000, (.33, -1, .37), '62506E'),
        Model('lucky_star_capsule_machine', '幸运星扭蛋机', capsule_machine, 8000, (.24, -1, .27), '5E5478'),
        Model('thousand_wish_glow_tree', '千愿荧光大树', wish_tree, 18000, (.39, -1, .26), '493A60'),
        Model('npc_lamp_chef_cat', '炼灯猫店长', chef_cat, 4500, (.25, -1, .18), '6B5576'),
        Model('npc_farm_cloud_rabbit', '农场云兔', farm_rabbit, 4500, (.46, -1, .22), '6D5577'),
        Model('npc_harbor_seal_captain', '码头海豹船长', sailor_seal, 4500, (.24, -1, .20), '5F567D'),
        Model('npc_amusement_fox_director', '游乐园狐狸园长', park_fox, 4500, (.29, -1, .20), '685471'),
        Model('npc_stargazing_owl_priest', '观星猫头鹰祭司', owl_priest, 4500, (.30, -1, .20), '574D78'),
    )),
}


def scene(name):
    model_scene = bpy.data.scenes.new(name)
    bpy.context.window.scene = model_scene
    model_scene.unit_settings.system = 'METRIC'
    return model_scene


def export(spec, group, out):
    model_scene = scene(spec.title)
    collection = bpy.data.collections.new(spec.id)
    model_scene.collection.children.link(collection)
    bpy.context.view_layer.active_layer_collection = bpy.context.view_layer.layer_collection.children[collection.name]
    root = node(spec.id)
    root['title'] = spec.title
    spec.build(root)
    objects = [obj for obj in collection.objects if obj.type == 'MESH']
    for obj in objects:
        glaze(obj)
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    points = [obj.matrix_world @ Vector(corner) for obj in (o.evaluated_get(depsgraph) for o in objects)
              for corner in obj.bound_box]
    low = Vector(tuple(min(p[i] for p in points) for i in range(3)))
    high = Vector(tuple(max(p[i] for p in points) for i in range(3)))
    anchors = {obj.name: obj['purpose'] for obj in root.children_recursive if 'purpose' in obj}
    filename = spec.id + '.glb'
    path = out / filename
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_active_scene=True,
                              export_animations=False, export_extras=True, export_apply=True, export_yup=True)
    triangles = triangle_count(path)
    if not spec.min_triangles <= triangles <= spec.max_triangles:
        raise RuntimeError(f'{filename}: {triangles} triangles outside {spec.min_triangles}–{spec.max_triangles}')
    record = {
        'id': spec.id, 'title': spec.title, 'group': group, 'file': filename,
        'triangles': triangles, 'min_triangles': spec.min_triangles, 'max_triangles': spec.max_triangles,
        'dimensions_m_xyz': [round(high.x - low.x, 3), round(high.z - low.z, 3), round(high.y - low.y, 3)],
        'anchors': anchors,
    }
    print(f'BUDGET {filename} {triangles:,} / {spec.max_triangles:,}', flush=True)
    return collection, low, high, record


def coaster_preview(assets, args):
    preview = scene('预览 · 星轨糖果过山车')
    target = (0, .18, 2)
    camera(preview, (20, -23.6, 15.8), target, 26)
    studio(preview, target, 19, '51436C', -.035, (1660, 1120), args)
    model_instance(assets['startrack_coaster_star_gate'][0], (0, -4.35, 0))
    model_instance(assets['startrack_coaster_train'][0], (0, -4.86, RAIL_TOP))
    model_instance(assets['startrack_coaster_station'][0], (0, 4.95, 0))
    frame_instance(preview, 1.15, .31)
    return preview


def render_cards(assets, out, manifest, args):
    with tempfile.TemporaryDirectory(prefix='star-candy-previews-') as temporary:
        temporary = Path(temporary)
        for _, models in CATALOG.values():
            for spec in models:
                collection, low, high, _ = assets[spec.id]
                preview = scene('预览 · ' + spec.title)
                size = max(high - low) * 1.23
                target = (low + high) / 2
                camera(preview, target + size * Vector(spec.view) * 1.7, target, size)
                studio(preview, target, size, spec.backdrop, low.z - .005 * size, (680, 482), args)
                model_instance(collection)
                frame_instance(preview, 1.15, .023 * size)
                preview.render.filepath = str(temporary / (spec.id + '.png'))
                print('RENDER ' + spec.id, flush=True)
                bpy.ops.render.render(write_still=True)
        subprocess.run([args.python, str(TOOLS / 'layout_star_candy_catalog.py'),
                        str(temporary), str(out), str(manifest)], check=True)


def write_catalog(out, records, has_previews):
    manifest = out / 'manifest.json'
    manifest.write_text(json.dumps({'format': 'GLB 2.0', 'units': 'm', 'up_axis': '+Y', 'front_axis': '+Z',
                                  'assets': records}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    lines = ['# 星潮萌岛 · 星轨糖果 3D 资产包', '',
             '27 件独立 GLB（可导入的 3D 模型文件）。[Blender 源文件](star_candy_assets.blend)包含 27 个可编辑模型场景和过山车组合场景。', '']
    if has_previews:
        lines.extend(['[过山车组合](preview_coaster.png) · [游乐设施与广场](preview_rides.png) · '
                      '[农场与洞窟](preview_farm_cave.png) · [市集与角色](preview_market_npcs.png)', ''])
    lines.extend([
        'GLB 使用米制，`+Y` 向上，模型正面朝 `+Z`。发光部分使用自发光材质，水流、水晶及玻璃窗使用半透明材质。'
        '薄荷青统一采用冰蓝偏青色。预览中的柔光光晕来自布光与后期。', '',
        '站台和星门共用 1.30 米轨距，轨顶高 0.88 米。通过各自的轨道进出端点拼装，车组的 `TrainRailContact` 对齐轨顶。'
        '钢琴含 9 个白键和 5 个蓝紫黑键，音位对应 E3–F4，14 个琴键各有 `Key_` 前缀的按压转轴。'
        '甜品屋门框内可通过约 1.9 米宽、2.3 米高的矩形截面，门扇默认打开，`DessertDoorHinge` 可调整开合。', '',
        '## 面数验收', '',
        '面数为导出后的三角面计数，即渲染时使用的三角形数量。坐标、包围尺寸和挂点说明见 [manifest.json](manifest.json)。', '',
        '| 资产 | 三角面数 | 预算 |', '| --- | ---: | ---: |',
    ])
    for record in records:
        minimum = f"{record['min_triangles']:,}–" if record['min_triangles'] > 1 else '≤ '
        lines.append(f"| [{record['title']}]({record['file']}) | {record['triangles']:,} | {minimum}{record['max_triangles']:,} |")
    lines.extend(['', '## 重建', '', '从工作区根目录运行以下命令。渲染总览需要带 Pillow 的 `python3`。', '',
                  '```zsh', 'blender --factory-startup -b -t 8 --python-exit-code 1 \\',
                  '  --python star_tide_cute_islands/tools/build_star_candy_pack.py', '```', ''])
    (out / 'README.md').write_text('\n'.join(lines), encoding='utf-8')
    return manifest


def write_package(out, args):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    initial = bpy.context.scene
    assets = {spec.id: export(spec, group, out) for group, (_, models) in CATALOG.items() for spec in models}
    bpy.data.scenes.remove(initial)
    records = [asset[-1] for asset in assets.values()]
    manifest = write_catalog(out, records, not args.skip_previews)
    hero = coaster_preview(assets, args)
    hero.render.filepath = '//preview_coaster.png'
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                area.spaces.active.region_3d.view_perspective = 'CAMERA'
                area.spaces.active.shading.color_type = 'MATERIAL'
    bpy.ops.wm.save_as_mainfile(filepath=str(out / 'star_candy_assets.blend'), compress=True)

    files = [r['file'] for r in records] + ['star_candy_assets.blend', 'manifest.json', 'README.md']
    if not args.skip_previews:
        bpy.ops.render.render(write_still=True)
        render_cards(assets, out, manifest, args)
        files += ['preview_coaster.png', *(f'preview_{group}.png' for group in CATALOG)]
    with ZipFile(out / 'star_candy_pack.zip', 'w', compression=ZIP_DEFLATED) as archive:
        for filename in files:
            archive.write(out / filename, f'star_candy_pack/{filename}')
    return [*files, 'star_candy_pack.zip']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out', type=Path, default=OUT)
    parser.add_argument('--samples', type=int, default=20)
    parser.add_argument('--resolution', type=int, default=100)
    parser.add_argument('--python', default='python3')
    parser.add_argument('--skip-previews', action='store_true')
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
    out = args.out.resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.star-candy-build-', dir=out.parent) as directory:
        staged = Path(directory)
        files = write_package(staged, args)
        out.mkdir(exist_ok=True)
        for filename in files:
            (staged / filename).replace(out / filename)


if __name__ == '__main__':
    main()
