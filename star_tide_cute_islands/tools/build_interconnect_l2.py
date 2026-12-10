"""Assemble the L2 bridge dressing and the altar trails from registered assets."""

import argparse
import json
from math import cos, pi, sin, tau
from pathlib import Path
import struct
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_interconnect_l1 as kit
from starlight_asset_geometry import clay, mesh, node, star


ROOT = Path(__file__).resolve().parents[1]
ATLAS = ROOT / "art/models/interconnect/l2_sign_labels.png"
LAYOUT = ROOT / "scenes/interconnect_l2_layout.json"
LIFT = ROOT / "art/models/interconnect/starwind_lift_plinth.glb"
UP = Vector((0, 1, 0))


def sign_label_material():
    mat = clay("七岛路牌中文木刻", "FFFFFF", roughness=.78)
    tree = mat.node_tree
    texture = tree.nodes.new("ShaderNodeTexImage")
    texture.image = bpy.data.images.load(str(ATLAS))
    texture.image.pack()
    tree.links.new(texture.outputs["Color"], tree.nodes["Principled BSDF"].inputs["Base Color"])
    return mat


def paint_arrow(board, material, row, direction):
    board.data = board.data.copy()
    cream = board.data.materials.find("Vanilla-painted wood")
    if cream < 0:
        raise ValueError("The arrow is missing its cream-painted faces")
    board.data.materials[cream] = material
    uv = board.data.uv_layers.new(name="UVMap")
    for face in board.data.polygons:
        if face.material_index != cream:
            continue
        back = face.center.y > 0
        # Keep the lettering clear of the post where it meets the back of each arrow.
        center = direction * (.169 if back else .079)
        for i in face.loop_indices:
            point = board.data.vertices[board.data.loops[i].vertex_index].co
            x = (point.x-center) * (-1 if back else 1)
            uv.data[i].uv = .5+x/1.80, 1-(row+.5)/8+point.z/(.54*8)


def place_signs(layout):
    material = sign_label_material()
    labels = layout["labels"]
    for entry in layout["signs"]:
        yaw = entry["yaw"]
        point = Vector(entry["position"])
        direction = Vector((-cos(yaw),0,-sin(yaw)))
        scale = entry["scale"]
        parts = kit.reuse("storybook_wood_wayfinder",point,direction,size=(scale,)*3)
        boards = sorted((part for part in parts if part.name.startswith("Rounded painted arrow")),
                        key=lambda part: part.matrix_world.translation.z, reverse=True)
        if len(boards) != 2:
            raise ValueError("Both supplied wooden arrows are required")
        for board, place, direction in zip(boards, ("upper","lower"), (1,-1)):
            paint_arrow(board, material, labels.index(entry[place]), direction)
        kit.join_visuals(entry["id"], parts)


def place_garlands(layout, routes):
    for entry in layout["garlands"]:
        route = routes[entry["route"]]
        point, sideways, _, _ = route.section(entry["fraction"])
        # Post feet rest inside the width of the existing bridge railing.
        parts = kit.reuse("street_lamp_garland",point+.04*UP,sideways,size=(.946,1,1.70))
        kit.join_visuals("lamp_" + route.id, parts)


def place_reefs(layout, routes):
    for i, entry in enumerate(layout["reefs"], 1):
        scale = entry["scale"]
        if "position" in entry:
            point = Vector(entry["position"])
            sideways = Vector((-1,0,0))
        else:
            route = routes[entry["route"]]
            point, sideways, _, _ = route.section(entry["fraction"])
            point += sideways*entry["offset"] - UP*entry["drop"]
        parts = kit.reuse("marshmallow_cloud_cluster",point,sideways, size=(scale,scale*.94,scale*.69))
        crest = point + (.67*scale)*UP
        if i % 3 != 0:
            parts += kit.reuse("starflower_cluster",crest-.62*sideways,sideways,size=(.62,.62,.54))
        if i % 3 != 1:
            parts += kit.reuse("cat_moon_streetlamp",crest+.83*sideways,sideways,size=(.43,.43,.49))
        kit.join_visuals(f"reef_{i:02d}", parts)


def curve(controls, t):
    a,b,c,d = controls
    q = 1-t
    return a*q**3 + b*(3*q*q*t) + c*(3*q*t*t) + d*t**3


def build_beam_band(parent, controls, rim, core):
    positions, polys, materials = [], [], []
    segments = 66
    for band, width in enumerate((.96,.27)):
        for axis in (0,1):
            start = len(positions)
            for i in range(segments+1):
                t = i/segments
                p = curve(controls,t)
                along = (curve(controls,min(1,t+.004))-curve(controls,max(0,t-.004))).normalized()
                lateral = UP.cross(along).normalized()
                side = lateral if axis == 0 else along.cross(lateral).normalized()
                sizing = width*(.40+.60*sin(pi*t)**.55)
                positions.extend((p-side*sizing,p+side*sizing))
            for i in range(segments):
                at = start+i*2
                polys.append((at,at+1,at+3,at+2))
                materials.append(band)
    obj = mesh(parent, "半透明星光轨迹", [kit.blender_coords(p) for p in positions], polys, rim)
    obj.data.materials.append(core)
    for face, mat_index in zip(obj.data.polygons, materials):
        face.material_index = mat_index


def beam_palette(name, color, glow, alpha):
    mat = clay(name,color,glow=glow,alpha=alpha,roughness=.64)
    mat.use_backface_culling = False
    return mat


def build_beams(layout):
    parent = node("SevenIslandEnergy")
    for beam in layout["beams"]:
        island = beam["island"]
        group = node("beam_"+island,parent)
        path = [Vector(p) for p in beam["path"]]
        rim = beam_palette(island+" 星雾",beam["color"],.9,.21)
        core = beam_palette(island+" 内层星辉",beam["color"],1.16,.60)
        build_beam_band(group,path,rim,core)
        spark = node("spark_"+island,group,kit.blender_coords(path[0]))
        spark_mat = beam_palette(island+" 流动星芒","FFF4DD",2.1,.86)
        star(spark,"Star flare", (0,0,0),1.21,spark_mat,plane="front",rays=4)
        star(spark,"Star flare cross", (0,0,0),1.02,spark_mat,plane="floor",rays=4)
    crown_at = Vector(layout["rally"])
    crown = node("altar_convergence_crown",parent,kit.blender_coords(crown_at))
    color = beam_palette("七岛汇聚柔光","FFE5B4",1.21,.52)
    vertices, faces = [], []
    for i in range(42):
        angle = tau*i/42
        vertices.extend([(cos(angle)*r,sin(angle)*r,0) for r in (2.06,2.20)])
        faces.append((i*2,i*2+1,((i+1)%42)*2+1,((i+1)%42)*2))
    mesh(crown,"七岛汇聚光环",vertices,faces,color)


def fresh_export():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    kit.ORIGIN = Vector((0,0,0))
    kit.templates.clear()
    kit.materials.clear()


def write_lift_for_scene(output):
    # Animated imports are opaque models in the editor. Keep the separate ring
    # transforms and solid plinth available to the world script and collider.
    model = LIFT.read_bytes()
    magic, version, _, json_length, chunk_type = struct.unpack_from("<4sIII4s", model)
    if (magic, version, chunk_type) != (b"glTF", 2, b"JSON"):
        raise ValueError("Expected a binary glTF 2 lift model")
    topology = json.loads(model[20:20+json_length])
    topology.pop("animations", None)
    chunk = json.dumps(topology, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    chunk += b" " * (-len(chunk) % 4)
    binary = model[20+json_length:]
    header = struct.pack("<4sIII4s", magic, version, 20+len(chunk)+len(binary), len(chunk), chunk_type)
    output.write_bytes(header+chunk+binary)


def build(out):
    layout = json.loads(LAYOUT.read_text(encoding="utf-8"))
    routes = {entry["id"]: kit.Route(entry) for entry in kit.LAYOUT["routes"]}
    fresh_export()
    place_signs(layout)
    place_garlands(layout, routes)
    bpy.ops.export_scene.gltf(filepath=str(out/"bridge_signs.glb"),export_format="GLB",export_animations=False)
    fresh_export()
    place_reefs(layout, routes)
    build_beams(layout)
    bpy.ops.export_scene.gltf(filepath=str(out/"island_sky.glb"),export_format="GLB",export_animations=False)
    write_lift_for_scene(out/"starwind_plinth_static.glb")


if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--")+1:]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args(argv)
    args.out.mkdir(parents=True, exist_ok=True)
    build(args.out)
