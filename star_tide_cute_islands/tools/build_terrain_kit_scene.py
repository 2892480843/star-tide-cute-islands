"""Position the original terrain kit models for a grouped scene import."""

import json
import sys
from math import radians
from pathlib import Path

import bpy


PROJECT = Path(__file__).resolve().parents[1]


def build(output):
    layout = json.loads((PROJECT / 'scenes/terrain_kit_layout.json').read_text(encoding='utf-8'))
    folder = PROJECT / 'art/models/terrain_kit'
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for placement in layout['placements']:
        before = set(bpy.context.scene.objects)
        bpy.ops.import_scene.gltf(filepath=str(folder / (placement['asset'] + '.glb')))
        added = set(bpy.context.scene.objects) - before
        roots = [obj for obj in added if obj.parent not in added]
        if len(roots) != 1:
            raise ValueError(f"{placement['asset']} must have one model root")
        root = roots[0]
        root.name = placement['name']
        x, y, z = placement['position']
        # The Creator model loader mirrors GLB X on import. Blender is Z-up.
        root.location = (-x, -z, y)
        root.rotation_mode = 'XYZ'
        root.rotation_euler.z = radians(-placement['yaw'])
    bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', export_yup=True,
                              export_animations=False, export_extras=True)


if __name__ == '__main__':
    build(Path(sys.argv[sys.argv.index('--') + 1]).resolve())
