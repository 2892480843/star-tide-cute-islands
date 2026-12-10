"""Build the Blender source, placeable terrain GLBs, and their preview sheet."""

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
TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

from build_star_kite import triangle_count
from build_starlight_assets import camera, frame_instance, model_instance, new_scene, studio
from build_starlight_scenery import material
from starlight_asset_geometry import node
from terrain_kit_models import cake, cliff, cloud_bed, fence, plaza, pond, shrub_cluster, stepping_stones


OUT = TOOLS.parent / 'art/models/terrain_kit'
SOURCE_FILE = 'star_tide_terrain_kit.blend'
ARCHIVE_FILE = 'star_tide_terrain_kit.zip'


@dataclass(frozen=True)
class Asset:
    id: str
    title: str
    build: Callable
    limit: int
    view: tuple[float, float, float]
    backdrop: str
    placement: str
    shadow_gap: float = .005


ASSETS = (
    Asset('star_moon_cream_plaza', '星月奶油拼花广场地台', plaza, 1500, (.20, -1., 1.34), '574769',
          '底部中心贴地，主走面高约 0.063 米，琥珀镶边向外降至约 0.012 米。'),
    Asset('fairytale_pebble_tiles', '童话卵石步道砖', stepping_stones, 1500, (.14, -1., 1.07), '45546E',
          '底部贴地，三块可分别调整，石砖走面高约 0.058–0.067 米。'),
    Asset('candy_cliff_cloud_edging', '糖果悬崖云岩包边', cliff, 2500, (.25, -1., .32), '54436E',
          '将 `CliffRim` 对准悬崖顶缘，`+Z` 朝向落差侧。参考圆弧半径为 4.60 米。', .048),
    Asset('star_flowerbed_fence', '星星花坛围栏', fence, 2500, (.32, -1., .56), '55456B',
          '按 `FenceLeft`、`FenceRight` 对齐两端立柱中心，参考圆弧半径为 3.43 米。'),
    Asset('fairytale_cake_terrace', '童话双层蛋糕圆台', cake, 3000, (.26, -1., .72), '59466C',
          '底部中心贴地，下层蜜桃粉面高 0.149 米，上层薄荷青面高 0.299 米。'),
    Asset('starlight_shrub_cluster', '星草双灌木组合簇', shrub_cluster, 1800, (.10, -1., .76), '484D6D',
          '根部中心贴地，适合靠树根、墙角与路肩旋转摆放。'),
    Asset('star_sea_waterfall_pool', '星海瀑布浪花潭', pond, 3000, (.23, -1., .92), '41526F',
          '底部中心为原点，将瀑布落点对准 `FallImpact`。水体使用半透明自发光材质。'),
    Asset('galaxy_marshmallow_cloud_bed', '星河棉花糖云毯', cloud_bed, 3500, (.33, -1., .40), '45436F',
          '原点与 `CloudTop` 对应云顶最高标高，云体向下延伸。', .134),
)


def export_asset(spec, dest):
    model_scene = new_scene(spec.title)
    collection = bpy.data.collections.new(spec.id)
    model_scene.collection.children.link(collection)
    layer = bpy.context.view_layer
    layer.active_layer_collection = layer.layer_collection.children[collection.name]
    root = node(spec.id)
    root['title'] = spec.title
    spec.build(root)

    # The shared cloud tooling puts temporary objects in the scene root.
    for obj in root.children_recursive:
        if collection not in obj.users_collection:
            collection.objects.link(obj)
        for owner in tuple(obj.users_collection):
            if owner != collection:
                owner.objects.unlink(obj)
    layer.update()
    points = [obj.matrix_world @ vert.co for obj in root.children_recursive if obj.type == 'MESH'
              for vert in obj.data.vertices]
    low = Vector(tuple(min(p[i] for p in points) for i in range(3)))
    high = Vector(tuple(max(p[i] for p in points) for i in range(3)))
    glb = dest / (spec.id + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(glb), export_format='GLB', use_active_scene=True,
                              export_animations=False, export_extras=True, export_apply=True, export_yup=True)
    count = triangle_count(glb)
    print(f'BUDGET {glb.name} {count:,} / {spec.limit:,}', flush=True)
    if not 0 < count <= spec.limit:
        raise ValueError(f'{glb.name} has {count:,} triangles. Budget is {spec.limit:,}.')

    def gltf_xyz(vec):
        return [round(vec.x, 4), round(vec.z, 4), round(-vec.y, 4)]

    record = {
        'id': spec.id, 'file': glb.name, 'title': spec.title, 'triangles': count,
        'max_triangles': spec.limit, 'bounds_min_m_xyz': gltf_xyz(Vector((low.x, high.y, low.z))),
        'bounds_max_m_xyz': gltf_xyz(Vector((high.x, low.y, high.z))),
        'dimensions_m_xyz': [round(high.x - low.x, 3), round(high.z - low.z, 3), round(high.y - low.y, 3)],
        'anchors': {obj.name: {'position_m_xyz': gltf_xyz(obj.matrix_world.translation), 'purpose': obj['purpose']}
                    for obj in root.children_recursive if 'purpose' in obj},
    }
    bpy.ops.object.select_all(action='DESELECT')
    root.select_set(True)
    layer.objects.active = root
    return collection, low, high, record


def make_preview(spec, asset, args):
    collection, low, high, _ = asset
    preview = new_scene('预览 · ' + spec.title)
    focus = (low + high) / 2
    extent = max(high - low)
    camera(preview, focus + extent * Vector(spec.view) * 1.75, focus, extent)
    studio(preview, focus, extent, spec.backdrop, low.z - spec.shadow_gap * extent, (688, 480), args)
    preview.view_settings.look = 'AgX - Medium High Contrast'
    preview.view_settings.exposure = -.08
    model_instance(collection)
    frame_instance(preview, 1.15, .028 * extent)
    preview.render.filepath = '//' + spec.id + '_preview.png'
    return preview


def write_catalog(dest, records, with_preview):
    manifest = dest / 'manifest.json'
    fields = {'format': 'GLB 2.0', 'units': 'm', 'up_axis': '+Y', 'front_axis': '+Z', 'assets': records}
    manifest.write_text(json.dumps(fields, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    lines = ['# 星潮萌岛 · 岛屿地形素材套件', '',
             f'[Blender 源文件]({SOURCE_FILE})包含八个模型场景及各自的布光预览。GLB 是独立的三维模型文件。', '']
    if with_preview:
        lines.extend(['[查看八款模型总览](preview.png)', ''])
    lines.extend([
        'GLB 使用米制，`+Y` 向上，正面或临崖外侧朝 `+Z`。发光来自自发光材质，预览的柔和光晕由后期渲染生成。',
        '铺装、平台的表面和坡沿为可见几何，实际通行效果取决于场景实例的碰撞体设置。', '',
        '## 模型与面数', '',
        '按导出后的三角面统计。三角面是渲染使用的三角形。完整尺寸和挂点坐标见 [manifest.json](manifest.json)。', '',
        '| 模型 | 三角面数 / 上限 | 摆放说明 |', '| --- | ---: | --- |',
    ])
    for spec, record in zip(ASSETS, records):
        lines.append(f"| [{spec.title}]({record['file']}) | {record['triangles']:,} / {spec.limit:,} | {spec.placement} |")
    lines.extend(['', '## 重建', '', '从工作区根目录运行以下命令。总览排版使用装有 Pillow 的系统 `python3`。', '',
                  '```zsh', 'blender --factory-startup -b -t 8 --python-exit-code 1 \\',
                  '  --python star_tide_cute_islands/tools/build_terrain_kit.py', '```', ''])
    (dest / 'README.md').write_text('\n'.join(lines), encoding='utf-8')
    return manifest


def build(dest, args):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    initial = bpy.context.scene
    material('Painted clay', 'FFF3E6', painted=True)
    assets = [export_asset(spec, dest) for spec in ASSETS]
    bpy.data.scenes.remove(initial)
    records = [asset[-1] for asset in assets]
    manifest = write_catalog(dest, records, not args.skip_previews)
    previews = [make_preview(spec, asset, args) for spec, asset in zip(ASSETS, assets)]
    bpy.context.window.scene = previews[0]
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                area.spaces.active.region_3d.view_perspective = 'CAMERA'
                area.spaces.active.shading.color_type = 'MATERIAL'
    bpy.ops.wm.save_as_mainfile(filepath=str(dest / SOURCE_FILE), compress=True)
    deliverables = [record['file'] for record in records] + [SOURCE_FILE, 'manifest.json', 'README.md']

    if not args.skip_previews:
        with tempfile.TemporaryDirectory(prefix='star-tide-terrain-renders-') as rendered:
            rendered = Path(rendered)
            for spec, preview in zip(ASSETS, previews):
                bpy.context.window.scene = preview
                preview.render.filepath = str(rendered / (spec.id + '.png'))
                print('RENDER ' + spec.id, flush=True)
                bpy.ops.render.render(write_still=True)
            subprocess.run([args.python, str(TOOLS / 'layout_terrain_kit_catalog.py'),
                            str(rendered), str(manifest), str(dest / 'preview.png')], check=True)
        deliverables.append('preview.png')

    with ZipFile(dest / ARCHIVE_FILE, 'w', compression=ZIP_DEFLATED) as archive:
        for name in deliverables:
            archive.write(dest / name, 'star_tide_terrain_kit/' + name)
    return [*deliverables, ARCHIVE_FILE]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out', type=Path, default=OUT)
    parser.add_argument('--samples', type=int, default=26)
    parser.add_argument('--resolution', type=int, default=100)
    parser.add_argument('--python', default='python3')
    parser.add_argument('--skip-previews', action='store_true')
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
    out = args.out.resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.terrain-kit-build-', dir=out.parent) as staging:
        staged = Path(staging)
        files = build(staged, args)
        out.mkdir(exist_ok=True)
        for name in files:
            (staged / name).replace(out / name)


if __name__ == '__main__':
    main()
