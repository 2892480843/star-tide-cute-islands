"""Stage the verified G1 transform changes on a copy of a Creator scene."""

import argparse
import copy
import json
import math
from pathlib import Path
from zipfile import ZipFile


PROJECT = Path(__file__).resolve().parents[1]
SCENE_MEMBER = 'SerializePcgData.json'

LANDMARK_PARENTS = {
    'gate': 'world_anchors', 'fountain': '主岛烟火市集', 'piano': '糖果星光游乐场',
    'dessert': '萌宠星光小农场', 'altar': '星潮萌岛五岛白盒',
}

PHOTO_SURFACES = {
    'photo_spot_01_rune': 0., 'photo_spot_02_rune': 0., 'photo_spot_03_rune': 8.9,
    'photo_spot_04_rune': -11.965, 'photo_spot_05_rune': 32., 'photo_spot_06_rune': 32.,
    'plaza_wish_tree_photo_rune': 0.,
}


def stage(scene, layout):
    nodes = scene['nodeTransformDatas']
    by_id = {node['id']: node for node in nodes}
    children = {}
    for node in nodes:
        children.setdefault(node['basic']['parentId'], []).append(node)

    def named(name, parent=None):
        matching = [node for node in nodes if node['basic']['nodeName'] == name
                    and (parent is None or by_id[node['basic']['parentId']]['basic']['nodeName'] == parent)]
        if len(matching) != 1:
            raise ValueError(f'Expected one node named {name!r} under {parent!r}, got {len(matching)}')
        return matching[0]

    def subtree(node):
        branch = [node]
        for item in branch:
            branch.extend(children.get(item['id'], ()))
        return branch

    def set_height(node, height):
        delta = height - node['basic']['pos']['y']
        for child in subtree(node):
            pos = child['basic']['pos']
            pos['y'] = round(pos['y'] + delta, 7)

    def collision_off(node):
        for child in subtree(node):
            collider = ((child.get('physics') or {}).get('physicsColliderData') or {})
            if collider.get('enableCollision'):
                collider['enableCollision'] = False

    moved = {}
    for platform in layout['terraces']:
        label = platform['landmark']
        node = named(label, LANDMARK_PARENTS[platform['id']])
        p = node['basic']['pos']
        x, y, z = platform['center']
        if not math.isclose(p['x'], x, abs_tol=.02) or not math.isclose(p['z'], z, abs_tol=.02):
            raise ValueError(f'Landmark changed position: {label} {p}')
        old = y + (.02 if platform['id'] == 'dessert' else 0.)
        if not math.isclose(p['y'], old, abs_tol=.03):
            raise ValueError(f'Unexpected starting height for {label}: {p["y"]}')
        set_height(node, old + platform['rise'])
        moved[label] = {'rise_m': platform['rise'], 'nodes': len(subtree(node)), 'id': node['id']}

    plaza = named('星月奶油拼花广场地台', '星潮地形素材')
    pebbles = named('童话卵石步道砖', '星潮地形素材')
    collision_off(plaza)
    collision_off(pebbles)
    for obj in children[plaza['id']]:
        basic = obj['basic']
        name = basic['nodeName']
        if name.startswith(('Rounded amber rim', 'Star embossed', 'Cream crescent')):
            basic['scale']['y'] *= .077 / .069
            basic['pos']['y'] = round(basic['pos']['y'] + .003 - .005 * .077 / .069, 7)
        else:
            basic['scale']['y'] *= layout['layer_heights_m']['paving'] / .063
    for index, thickness in enumerate((.05841, .06726, .06018), 1):
        node = named(f'Stepping stone {index}', '童话卵石步道砖')
        node['basic']['scale']['y'] *= layout['layer_heights_m']['rim_and_pebbles'] / thickness
    for name, ground in PHOTO_SURFACES.items():
        marker = named(name)
        set_height(marker, ground + layout['layer_heights_m']['photo_ring'])
        collision_off(marker)
    current_cloud = named('星河棉花糖云毯', '星潮地形素材')
    set_height(current_cloud, layout['existing_cloud_top_y'])
    collision_off(current_cloud)
    return moved


def write(input_file, output_file):
    if input_file.resolve() == output_file.resolve():
        raise ValueError('Use a separate output scene for verification')
    layout = json.loads((PROJECT / 'scenes/pass_g1_layout.json').read_text(encoding='utf-8'))
    with ZipFile(input_file) as source:
        before = json.loads(source.read(SCENE_MEMBER))
        candidate = copy.deepcopy(before)
        moved = stage(candidate, layout)
        assert {k: v for k, v in candidate.items() if k != 'nodeTransformDatas'} == {
            k: v for k, v in before.items() if k != 'nodeTransformDatas'}
        for orig, updated in zip(before['nodeTransformDatas'], candidate['nodeTransformDatas'], strict=True):
            assert orig['id'] == updated['id']
            assert orig.get('runtimeScriptBindings') == updated.get('runtimeScriptBindings')
            assert orig['basic']['parentId'] == updated['basic']['parentId']
        with ZipFile(output_file, 'w') as out:
            for member in source.infolist():
                data = (json.dumps(candidate, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
                        if member.filename == SCENE_MEMBER else source.read(member))
                out.writestr(member, data)
    return moved


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('original', type=Path)
    parser.add_argument('candidate', type=Path)
    args = parser.parse_args()
    print(json.dumps(write(args.original, args.candidate), indent=2, ensure_ascii=False))
