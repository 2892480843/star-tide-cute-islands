"""Export the starlight models and render the Blender presentation scenes."""

import argparse
import json
import subprocess
import sys
import tempfile
from pathlib import Path

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

from build_star_kite import triangle_count
from build_star_whale import batch
from starlight_asset_geometry import clay, linear, mesh, node, round_box
from starlight_flight_models import kite, whale
from starlight_race_models import boost_lane, gate, leaderboard


ROOT = Path(__file__).resolve().parents[1]
MODELS = (
    ("startrail_start_finish_arch", "星轨起点终点拱门", 12000),
    ("starlight_lap_board", "星光圈速排行榜大屏", 4000),
    ("startrail_boost_lane", "星轨加速光带与护栏", 4000),
    ("star_cloud_whale", "星光云鲸", 8000),
    ("starlight_kite", "星光飞鸢", 6000),
)


def new_scene(name):
    scene = bpy.data.scenes.new(name)
    bpy.context.window.scene = scene
    scene.unit_settings.system = "METRIC"
    return scene


def export_model(spec, build, directory):
    key, title, limit = spec
    scene = new_scene(title)
    collection = bpy.data.collections.new(key)
    scene.collection.children.link(collection)
    bpy.context.view_layer.active_layer_collection = bpy.context.view_layer.layer_collection.children[key]
    root = build()

    # Keep named controls and anchors, and combine decorative meshes at each control.
    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children_recursive:
        if obj.type == "MESH":
            obj.select_set(True)
            bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")
    batch(root)
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    bpy.context.view_layer.objects.active = root
    path = directory / f"{key}.glb"
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_active_scene=True,
                              export_animations=False, export_extras=True, export_apply=True)
    count = triangle_count(path)
    if not 0 < count <= limit:
        raise RuntimeError(f"{key}: {count} triangles exceeds the {limit} triangle budget")
    return collection, {"file": path.name, "title": title, "triangles": count, "triangle_limit": limit}


def model_instance(collection, position=(0, 0, 0), rotation=0):
    instance = node(collection.name, position=position)
    instance.instance_type = "COLLECTION"
    instance.instance_collection = collection
    instance.rotation_euler.z = rotation
    return instance


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def stage_light(name, pos, target, energy, size, color):
    light = bpy.data.lights.new(name, "AREA")
    light.shape, light.size = "DISK", size
    light.energy, light.color = energy, color
    lamp = bpy.data.objects.new(name, light)
    bpy.context.collection.objects.link(lamp)
    lamp.location = pos
    aim(lamp, target)


def camera(scene, pos, target, width):
    lens = bpy.data.cameras.new("Presentation camera")
    lens.type, lens.ortho_scale = "ORTHO", width
    lens.clip_end = 10 * width
    obj = bpy.data.objects.new(lens.name, lens)
    bpy.context.collection.objects.link(obj)
    obj.location = pos
    aim(obj, target)
    scene.camera = obj


def frame_instance(scene, margin, lower=0):
    """Frame the visible model geometry while leaving room for its floor shadow."""
    view = scene.camera
    basis = view.rotation_euler.to_matrix()
    right, up = (basis @ Vector(axis) for axis in ((1, 0, 0), (0, 1, 0)))
    bpy.context.view_layer.update()
    points = []
    for item in bpy.context.evaluated_depsgraph_get().object_instances:
        if item.is_instance and item.object.type == "MESH":
            points.extend(item.matrix_world @ vertex.co - view.location for vertex in item.object.data.vertices)
    x = [point.dot(right) for point in points]
    y = [point.dot(up) for point in points]
    x0, x1, y0, y1 = min(x), max(x), min(y), max(y)
    view.location += right * (.5 * (x0 + x1)) + up * (.5 * (y0 + y1) - lower)
    aspect = scene.render.resolution_x / scene.render.resolution_y
    view.data.ortho_scale = margin * max(x1 - x0, (y1 - y0 + 2 * lower) * aspect)


def bloom(scene):
    tree = bpy.data.node_groups.new("Soft amber bloom", "CompositorNodeTree")
    scene.compositing_node_group = tree
    tree.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    layers = tree.nodes.new("CompositorNodeRLayers")
    glare = tree.nodes.new("CompositorNodeGlare")
    glare.inputs["Type"].default_value = "Fog Glow"
    glare.inputs["Threshold"].default_value = .92
    glare.inputs["Strength"].default_value = .38
    glare.inputs["Size"].default_value = .26
    output = tree.nodes.new("NodeGroupOutput")
    tree.links.new(layers.outputs["Image"], glare.inputs["Image"])
    tree.links.new(glare.outputs["Image"], output.inputs["Image"])


def studio(scene, target, scale, color, floor_height, frame, args):
    target = Vector(target)
    scene.world = bpy.data.worlds.new(scene.name + " dusk")
    if scene.world.node_tree is None:
        scene.world.use_nodes = True
    background = scene.world.node_tree.nodes.get("Background")
    background.inputs["Color"].default_value = (.19, .17, .28, 1)
    background.inputs["Strength"].default_value = .43
    floor = clay(scene.name + " backdrop", color, roughness=.90)
    extent = 14 * scale
    mesh(None, "Photography backdrop", [(sx * extent, sy * extent, floor_height)
         for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], floor)

    for name, offset, energy, size, tint in (
        ("Warm softbox", (.38, -.62, .90), 10.0, .82, (1.0, .87, .77)),
        ("Sky fill", (-.70, -.19, .49), 5.6, .93, (.67, .77, 1.0)),
        ("Blue rim", (.02, .73, .75), 8.6, .70, (.55, .66, 1.0)),
        ("Rosy rim", (.73, .20, .44), 4.5, .59, (1.0, .56, .73)),
    ):
        stage_light(name, target + scale * Vector(offset), target, energy * scale * scale, size * scale, tint)

    scene.render.engine = "CYCLES"
    scene.cycles.samples = args.samples
    scene.cycles.use_denoising = True
    scene.cycles.transparent_max_bounces = 8
    scene.render.image_settings.file_format = "PNG"
    scene.render.resolution_x, scene.render.resolution_y = frame
    scene.render.resolution_percentage = args.resolution
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = .12
    bloom(scene)


def race_preview(assets, args):
    scene = new_scene("预览 · 星轨赛车场")
    target = (1.63, -1.90, 2.49)
    camera(scene, (9.3, -23.0, 13.65), target, 24.7)
    studio(scene, target, 18.0, "3D3159", -1.22, (1600, 1050), args)
    model_instance(assets[0], (-.42, 2.05, .0))
    model_instance(assets[1], (9.04, 1.37, .0), .22)
    model_instance(assets[2], (-.42, -4.15, .0))

    cake = clay("Diorama sugared edge", "A381CF", roughness=.79)
    icing = clay("Diorama lavender shoulder", "D1B9E7", roughness=.81)
    road = clay("Diorama blue-lilac racetrack", "747BA7", roughness=.85)
    white = clay("Finish line ivory squares", "FBDFDC", roughness=.86)
    dark = clay("Finish line plum squares", "4B466A", roughness=.84)
    round_box(None, "Preview foundation", (1.66, -2.38, -.64), (20.6, 16.0, 1.11), .49, cake, segments=6)
    round_box(None, "Preview shoulder", (1.66, -2.38, -.124), (20.46, 15.88, .245), .12, icing, segments=5)
    round_box(None, "Preview race surface", (-.42, -2.38, -.008), (8.90, 15.75, .027), .011, road, segments=3)
    for i in range(14):
        for j in range(2):
            round_box(None, "Finish line marking", (-.42 + (i - 6.5) * .635, 1.95 + j * .40, .012),
                      (.635, .40, .008), .003, white if (i + j) % 2 else dark, segments=1)
    return scene, "preview_race.png"


def whale_preview(asset, args):
    scene = new_scene("预览 · 星光云鲸")
    target = (-1.60, -6.0, 2.1)
    camera(scene, (56, 40, 26), target, 55.5)
    studio(scene, target, 43, "433B74", -9.2, (1500, 920), args)
    model_instance(asset)
    frame_instance(scene, 1.16, 2.6)
    return scene, "preview_whale.png"


def kite_preview(asset, args):
    scene = new_scene("预览 · 星光飞鸢")
    target = (0, -.62, 0)
    camera(scene, (3.20, 1.49, 7.34), target, 6.35)
    studio(scene, target, 5.2, "563C68", -.80, (1320, 1000), args)
    model_instance(asset)
    frame_instance(scene, 1.19, .12)
    return scene, "preview_kite.png"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "art/models/starlight_asset_pack")
    parser.add_argument("--python", default="python3", help="System Python with Pillow for the decal artwork")
    parser.add_argument("--samples", type=int, default=28)
    parser.add_argument("--resolution", type=int, default=100, help="Preview resolution percentage")
    parser.add_argument("--skip-previews", action="store_true")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    args.out = args.out.resolve()
    args.out.mkdir(parents=True, exist_ok=True)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    empty_scene = bpy.context.scene
    bpy.context.preferences.filepaths.save_version = 0
    with tempfile.TemporaryDirectory() as directory:
        art = Path(directory)
        subprocess.run([args.python, str(ROOT / "tools/draw_starlight_race_decals.py"), directory], check=True)
        builders = (lambda: gate(art), lambda: leaderboard(art), boost_lane, whale, kite)
        assets, records = zip(*(export_model(spec, build, args.out) for spec, build in zip(MODELS, builders)))
    bpy.data.scenes.remove(empty_scene)
    (args.out / "manifest.json").write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for record in records:
        print(f"{record['file']}: {record['triangles']} / {record['triangle_limit']} triangles", flush=True)

    previews = [race_preview(assets, args), whale_preview(assets[3], args), kite_preview(assets[4], args)]
    for scene, filename in previews:
        scene.render.filepath = "//" + filename
    bpy.context.window.scene = previews[0][0]
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                area.spaces.active.region_3d.view_perspective = "CAMERA"
                area.spaces.active.shading.color_type = "MATERIAL"
    bpy.ops.wm.save_as_mainfile(filepath=str(args.out / "starlight_assets.blend"))
    if not args.skip_previews:
        for scene, filename in previews:
            bpy.context.window.scene = scene
            scene.render.filepath = str(args.out / filename)
            bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
