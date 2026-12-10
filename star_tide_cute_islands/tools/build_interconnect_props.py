"""Build the two low-poly world-interconnect props and their studio preview."""

import argparse
import json
from math import atan2, cos, pi, sin, tau
from pathlib import Path
import struct
import sys

import bpy
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_star_kite import soft_corners
from build_starlight_scenery import studio
from starlight_asset_geometry import clay, lens, linear, mesh, node, relief, star


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art/models/interconnect"
PLINTH_TOP = .344
FLOW_FRAMES = 108
FLOW_FPS = 30


def pigments():
    return {
        "wood": clay("Caramel timber", "B97247", roughness=.84),
        "cream": clay("Vanilla-painted wood", "FFF2DB", roughness=.78),
        "cyan_trim": clay("Icy mint edge", "79C4DC", roughness=.76),
        "peach_trim": clay("Peach icing edge", "F7A997", roughness=.76),
        "ear": clay("Toasted caramel cat ears", "CA885D", roughness=.79),
        "ear_inlay": clay("Peach ear interior", "F2A08F", roughness=.82),
        "brass": clay("Amber nail heads", "BF8451", roughness=.57),
        "star": clay("Glowing amber star", "FFBD59", glow=2.25, roughness=.70),
        "star_side": clay("Amber star edge", "E79A43", glow=.65, roughness=.72),
        "stone": clay("Cloudstone vanilla", "FFF1E1", roughness=.76),
        "stone_shade": clay("Cloudstone shaded base", "D9C9DB", roughness=.78),
        "stone_lip": clay("Cloudstone warm icing", "FAE3D0", roughness=.72),
        "cyan_glass": clay("Blue-mint wind glass", "50B8DB", glow=.59, roughness=.38),
        "gold_inlay": clay("Honey starlight inlay", "F1AB50", glow=.76, roughness=.42),
        "wind": clay("Translucent blue-mint airflow", "83D0EB", alpha=.34, glow=.32, roughness=.55),
        "wind_light": clay("Bright airy filaments", "AAE5F9", alpha=.53, glow=.61, roughness=.49),
    }


def sculpted_lathe(parent, name, profile, sides, mat):
    """Join slightly irregular sections with rounded side normals and planar ends."""
    vertices = []
    for z, r, offset, lobes in profile:
        for i in range(sides):
            angle = tau * i / sides
            radius = r * (1 + lobes * cos(7 * angle + .30))
            vertices.append((offset + radius * cos(angle), radius * sin(angle), z))
    faces = [tuple(reversed(range(sides)))]
    for row in range(len(profile) - 1):
        for a in range(sides):
            b = (a + 1) % sides
            lower = row * sides
            faces.append((lower+a, lower+b, lower+b+sides, lower+a+sides))
    faces.append(tuple(range(len(vertices) - sides, len(vertices))))
    obj = mesh(parent, name, vertices, faces, mat, smooth=True)
    obj.data.polygons[0].use_smooth = False
    obj.data.polygons[-1].use_smooth = False
    return obj


def wood_grain(pole):
    # A wrapped colour wash is baked into one small texture for the game material.
    w, h = 160, 256
    u, v = np.meshgrid(np.linspace(0, tau, w, endpoint=False), np.linspace(0, 1, h))
    bend = .44 * np.sin(5*v + u) + .16 * np.sin(12*v + 3*u)
    grain = np.cos(7*u + bend) * .12 + np.cos(13*u - .55*bend) * .045
    tint = np.clip(.58 + grain + .14*v + .07*np.cos(u - 1.1), 0, 1)
    low = np.array(linear("9F5636"))
    high = np.array(linear("D6945D"))
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[:, :, :3] = low + tint[..., None] * (high - low)
    image = bpy.data.images.new("Hand-painted caramel wood grain", width=w, height=h, alpha=False)
    image.pixels.foreach_set(rgba.reshape(-1))
    image.pack()

    data = pole.data
    uv = data.uv_layers.new(name="Wood unwrap")
    for face in data.polygons:
        coordinates = [data.vertices[data.loops[index].vertex_index].co for index in face.loop_indices]
        angles = [atan2(y, x-.016*z/2.2) / tau % 1 for x,y,z in coordinates]
        if max(angles) - min(angles) > .5:
            angles = [angle + (1 if angle < .5 else 0) for angle in angles]
        for index, angle, point in zip(face.loop_indices, angles, coordinates):
            uv.data[index].uv = angle, point.z / 2.2
    mat = data.materials[0].node_tree
    texture = mat.nodes.new("ShaderNodeTexImage")
    texture.image = image
    mat.links.new(texture.outputs["Color"], mat.nodes["Principled BSDF"].inputs["Base Color"])


def arrow(parent, name, placement, direction, tilt, trim, mats):
    mount = node(name, parent, placement)
    mount.rotation_euler.y = tilt
    outline = [
        (-.673,-.180), (.304,-.180), (.304,-.291), (.772,0),
        (.304,.291), (.304,.180), (-.673,.180),
    ]
    inset = [
        (-.640,-.151), (.328,-.151), (.328,-.239), (.710,0),
        (.328,.239), (.328,.151), (-.640,.151),
    ]
    contours = []
    for shape in (outline,inset):
        points = [(direction*x, z) for x,z in shape]
        contours.append(soft_corners(points if direction==1 else points[::-1], radius=.21, steps=2))
    outer, inner = contours
    count = len(outer)
    vertices = []
    # Each inset is authored at the concave shoulder so the bevel cannot fold.
    for depth, blend in [(.068,1),(.061,.33),(.033,0),(-.033,0),(-.061,.33),(-.068,1)]:
        vertices.extend((p.x,depth,p.y) for p in (a.lerp(b,blend) for a,b in zip(outer,inner)))
    faces = [tuple(reversed(range(count)))]
    for row in range(5):
        for a in range(count):
            b = (a+1)%count
            base = row*count
            faces.append((base+a,base+b,base+b+count,base+a+count))
    faces.append(tuple(range(len(vertices)-count,len(vertices))))
    board = mesh(mount, "Rounded painted arrow", vertices, faces, mats["cream"], smooth=True)
    board.data.polygons[0].use_smooth = board.data.polygons[-1].use_smooth = False
    board.data.materials.append(trim)
    for face in board.data.polygons[1:-1]:
        face.material_index = 1
    for height in (-.081,.081):
        lens(mount, "Rounded nail head", (-direction*.438,-.071,height), (.038,.017,.039),
             mats["brass"], sides=7, rings=4)
    label = node("LabelTop" if direction > 0 else "LabelBottom", mount, (-direction*.009,-.077,0))
    label.empty_display_size = .06


def wayfinder(mats):
    root = node("storybook_wood_wayfinder")
    root["display_name"] = "童话木质指路牌"
    profile = [
        (0,.166), (.032,.212), (.104,.219), (.23,.184), (.37,.153),
        (.70,.151), (1.23,.142), (1.77,.148), (2.01,.154), (2.12,.174),
        (2.19,.134), (2.217,.086),
    ]
    pole = sculpted_lathe(root, "Rounded caramel timber post",
                           [(z,r,.016*z/2.2,0) for z,r in profile], 12, mats["wood"])
    wood_grain(pole)
    arrow(root, "Upper arrow and label", (.402,-.17,1.635), 1, -.098, mats["cyan_trim"], mats)
    arrow(root, "Lower arrow and label", (-.385,-.174,1.103), -1, -.076, mats["peach_trim"], mats)

    for sign, side in [(1, "Right"),(-1, "Left")]:
        center = (sign*.179,-.031,2.196)
        ear = [(-.089,-.037),(.094,-.034),(.046,.218)]
        outer = soft_corners([(sign*x,z) for x,z in ear], radius=.23, steps=2)
        inset = soft_corners([(sign*x*.62,z*.62+.019) for x,z in ear], radius=.21, steps=1)
        relief(root, side+" caramel cat ear", center, outer, .130,.028,
               mats["ear"], plane="front", bevel_steps=1)
        relief(root, side+" peach ear inlay", (center[0],-.103,center[2]), inset, .021,.007,
               mats["ear_inlay"], plane="front", bevel_steps=1)

    lantern = star(root, "Warm amber star charm", (.014,-.116,2.291), .206, mats["star"], plane="front", turn=.078)
    lantern.data.materials.append(mats["star_side"])
    for face in lantern.data.polygons[1:-1]:
        face.material_index = 1
    return root


def wind_scroll(parent, name, offset, mat, *, narrow=False):
    length = 27
    vertices = []
    for i in range(length + 1):
        t = i / length
        angle = offset + 3.90*t
        radius = .215 + 1.06*t**.83
        width = (.105 if narrow else .147) * sin(pi*t)**.69 * (.58 + .70*t) + .005
        for side in (-1, 1):
            r = radius + side*width/2
            vertices.append((cos(angle)*r, sin(angle)*r, PLINTH_TOP+.003))
    faces = [(2*i,2*i+1,2*i+3,2*i+2) for i in range(length)]
    return mesh(parent, name, vertices, faces, mat)


def air_ring(parent, name, mats, phase):
    rotor = node(name, parent)
    count = 44
    radius = 1.33

    def ring_point(theta, extent, height):
        z = .063*sin(theta + tau*phase) + .017*sin(3*theta-.4)
        r = radius + extent + .027*cos(2*theta+.8)
        return (r*cos(theta), r*sin(theta), z+height)

    vertices, faces, slots = [], [], []
    for i in range(count):
        theta = tau * i / count
        vertices.extend((ring_point(theta,-.078,-.036),ring_point(theta,.042,.053)))
        j = (i + 1) % count
        faces.append((2*i,2*i+1,2*j+1,2*j))
        slots.append(0)
    for offset, span in ((-.34,1.92),(2.67,1.44)):
        initial = len(vertices)
        for i in range(13):
            t = i/12
            theta = offset + span*t
            width = .032*sin(pi*t)**.75 + .0015
            crest = .075 + .155*t*t
            vertices.extend((ring_point(theta,.036-width,crest-width),
                             ring_point(theta,.036+width,crest+width)))
            if i:
                k = initial+2*i
                faces.append((k-2,k-1,k+1,k))
                slots.append(1)
    ribbon = mesh(rotor, "Soft airflow band", vertices, faces, mats["wind"], smooth=True)
    ribbon.data.materials.append(mats["wind_light"])
    for face, slot in zip(ribbon.data.polygons, slots):
        face.material_index = slot

    # Scale to a pinpoint at the loop seam, so the hop back down is hidden.
    # Transform-only animation keeps the loop portable in GLB.
    wrap = round(FLOW_FRAMES * (1-phase))
    for step in sorted(set(range(0,FLOW_FRAMES+1,2)) | {wrap-1,wrap}):
        time = step / FLOW_FRAMES
        flight = 1-1e-9 if step==wrap-1 else (time+phase+1e-9)%1
        breath = min(1, flight/.105, (1-flight)/.115)
        scale = (.88 + flight*.11) * max(.003, breath)
        rotor.location.z = PLINTH_TOP+.165 + flight*1.63
        rotor.rotation_euler.z = tau * (phase + time)
        rotor.scale = (scale,scale,scale)
        for channel in ("location", "rotation_euler", "scale"):
            rotor.keyframe_insert(data_path=channel, frame=step+1, group="Rising airflow")
    rotor.animation_data.action.name = name
    for layer in rotor.animation_data.action.layers:
        for strip in layer.strips:
            for channel in strip.channelbags:
                for curve in channel.fcurves:
                    for key in curve.keyframe_points:
                        key.interpolation = "LINEAR"
    return rotor


def lift(mats):
    root = node("starwind_lift_plinth")
    root["display_name"] = "星风气柱阵"
    root["animation_duration_s"] = FLOW_FRAMES / FLOW_FPS
    for key in ("wind","wind_light"):
        mats[key].use_backface_culling = False
    profile = [
        (0,1.414,0,.030), (.026,1.565,0,.040), (.081,1.667,0,.063),
        (.171,1.730,0,.064), (.248,1.688,0,.069), (.312,1.610,0,.057),
        (PLINTH_TOP,1.496,0,.045),
    ]
    sides = 56
    stone = sculpted_lathe(root, "Rounded vanilla cloudstone plinth", profile, sides, mats["stone"])
    stone.data.materials.append(mats["stone_shade"])
    stone.data.materials.append(mats["stone_lip"])
    for face in stone.data.polygons:
        if face.index <= sides*2:
            face.material_index = 1
        elif face.index <= sides*3:
            face.material_index = 2
    wind_scroll(root, "Blue-mint glazed wind spiral", .22, mats["cyan_glass"])
    wind_scroll(root, "Gold glowing wind spiral", pi+.24, mats["gold_inlay"], narrow=True)
    star(root, "Star at the centre of the wind", (0,0,PLINTH_TOP+.008), .099, mats["gold_inlay"], rays=4)
    for k, angle in enumerate((.91, 3.98), start=1):
        pos = (1.331*cos(angle), 1.331*sin(angle), PLINTH_TOP+.008)
        star(root, f"Small rim sparkle {k}", pos, .078, mats["cyan_glass"], rays=4)
    board = node("BoardingSurface", root, (0,0,PLINTH_TOP))
    board.empty_display_size = .11
    for name, phase in zip(("AirflowLow", "AirflowMiddle", "AirflowHigh"), (1/6,1/2,5/6)):
        air_ring(root, name, mats, phase)
    scene = bpy.context.scene
    scene.frame_end, scene.render.fps = FLOW_FRAMES+1, FLOW_FPS
    scene.frame_set(1)
    return root


def reset(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.context.scene.name = name


def count_glb(path):
    data = path.read_bytes()
    json_size = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20:20+json_size])
    return sum(doc["accessors"][part["indices"]]["count"] // 3 for model in doc["meshes"] for part in model["primitives"])


def save_prop(out, make, name, budget, animated):
    reset("StarwindUpdraft" if animated else "Storybook wayfinder")
    root = make(pigments())
    generated = out / (name + ".glb")
    bpy.ops.export_scene.gltf(filepath=str(generated), export_format="GLB", export_yup=True,
                              export_extras=True, export_animations=animated, export_animation_mode="SCENE",
                              export_anim_scene_split_object=False, export_anim_slide_to_zero=True)
    triangles = count_glb(generated)
    if triangles >= budget:
        raise ValueError(f"{name}: exported {triangles} triangles (limit {budget})")
    root["triangle_count"] = triangles
    bpy.ops.wm.save_as_mainfile(filepath=str(out / (name + ".blend")))
    print(f"{name}: {triangles} triangulated faces")


def render_preview(path, samples):
    reset("Star Tide · Interconnect prop preview")
    mats = pigments()
    left, right = wayfinder(mats), lift(mats)
    left.location.x, right.location.x = -2.06, 1.18
    bpy.context.view_layer.update()
    vertices = [obj.matrix_world @ v.co for obj in bpy.context.scene.objects
                if obj.type=="MESH" for v in obj.data.vertices]
    scene = bpy.context.scene
    studio(scene, vertices, (.13,-1,.63), (1490,930), "555776", [
        (-2.04,-.35,2.28,"FFC88B",3.2), (1.18,.08,.62,"ADEAFF",2.1)
    ], samples)
    scene.view_settings.exposure = -.77
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--out", type=Path, default=OUT)
    args.add_argument("--preview", type=Path)
    args.add_argument("--samples", type=int, default=32)
    options = args.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    options.out.mkdir(parents=True, exist_ok=True)
    save_prop(options.out, wayfinder, "storybook_wood_wayfinder", 1500, False)
    save_prop(options.out, lift, "starwind_lift_plinth", 3000, True)
    if options.preview:
        options.preview.parent.mkdir(parents=True, exist_ok=True)
        render_preview(options.preview, options.samples)
