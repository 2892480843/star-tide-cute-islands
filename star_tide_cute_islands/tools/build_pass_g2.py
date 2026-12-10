"""Export the G2 tile network and reused scenery as a low-poly Creator GLB."""

from collections import defaultdict
import json
import math
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Vector


sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True
from build_pass_g1 import source_geometry
from starlight_asset_geometry import clay, linear, mesh


PROPS = {
    'bench': ('starlight_scenery/caramel_loveseat.glb', .13),
    'cloud': ('starlight_scenery/marshmallow_cloud_cluster.glb', .045),
    'flower': ('starlight_scenery/starflower_cluster.glb', .060),
    'lamp': ('starlight_scenery/cat_moon_streetlamp.glb', .072),
    'mushroom': ('starlight_mushroom_cluster.glb', .027),
}


def editor_point(x, z, y):
    return Vector((-x,-z,y))


def add_shape(batch, positions, faces, tint):
    vertices, colors, polygons = batch
    start = len(vertices)
    vertices.extend(positions)
    colors.extend([tint] * len(positions))
    polygons.extend(tuple(start+i for i in row) for row in faces)


def rod(batch, a, b, radius, tint):
    direction = (b-a).normalized()
    normal = direction.cross(Vector((0.,1.,0.))).normalized()
    if not normal.length:
        normal = Vector((1.,0.,0.))
    other = direction.cross(normal)
    sides = 6
    positions = [end + size*radius*(normal*math.cos(j*math.tau/sides)+other*math.sin(j*math.tau/sides))
                 for end,size in ((a,.88),(b,1.)) for j in range(sides)]
    faces = [tuple(reversed(range(sides))),tuple(range(sides,2*sides))]
    for i in range(sides):
        j = (i+1)%sides
        faces.append((i,j,j+sides,i+sides))
    add_shape(batch,positions,faces,tint)


def orchard_rail(batches, spec):
    ax,az,y = spec['start']
    bx,bz,_ = spec['end']
    posts = spec['sections']
    wood = linear('C89062')
    lighter = linear('E8B681')
    caps = linear('F0D1A0')
    wood_mesh = batches['clay']
    for i in range(posts+1):
        t = i/posts
        x,z = ax+(bx-ax)*t, az+(bz-az)*t
        rod(wood_mesh,editor_point(x,z,y),editor_point(x,z,y+.69),.105,wood)
        rod(wood_mesh,editor_point(x,z,y+.62),editor_point(x,z,y+.75),.116,caps)
    for h in (.24,.51):
        rod(wood_mesh,editor_point(ax,az,y+h),editor_point(bx,bz,y+h),.064,lighter)


def pennant(batches, spec, index):
    x,z,y = spec['position']
    a = math.radians(spec['yaw'])
    dx,dz = .78*math.cos(a),.78*math.sin(a)
    rod(batches['clay'],editor_point(x,z,y+.012),editor_point(x,z,y+1.35),.047,linear('CA926A'))
    rod(batches['amber'],editor_point(x,z,y+1.32),editor_point(x,z,y+1.49),.072,linear('F6D58B'))
    tones = ('F6B6C5','F5C994','BFDAD0','CDBDEB','BCD4EB')
    add_shape(batches['clay'],[editor_point(x,z,y+1.32),editor_point(x,z,y+.77),
                               editor_point(x+dx,z+dz,y+1.112)],[(0,1,2)],linear(tones[index%5]))


def shore_pebble(batches, spec, index):
    x,z,y = spec['position']
    size = spec['scale'][0]
    a = math.radians(spec['yaw'])
    directions = [i*math.tau/8 for i in range(8)]
    points = []
    for r,h in ((.72,.025),(1.,.084),(.76,.172),(.42,.211)):
        for t in directions:
            dx,dz = r*.35*math.cos(t),r*.23*math.sin(t)
            points.append(editor_point(x+size*(dx*math.cos(a)-dz*math.sin(a)),
                                       z+size*(dx*math.sin(a)+dz*math.cos(a)),y+h*size))
    faces = [tuple(range(24,32))]
    for ring in range(3):
        for j in range(8):
            k = (j+1)%8
            faces.append((8*ring+j,8*ring+k,8*(ring+1)+k,8*(ring+1)+j))
    add_shape(batches['clay'],points,faces,linear(('BDC4E5','D1C1E3','DDEAE8')[index%3]))


def add_prop_groups(plan, material):
    sources = {key:source_geometry(path,ratio,key) for key,(path,ratio) in PROPS.items()}
    for island, specs in plan.items():
        batches = defaultdict(lambda: ([],[],[]))
        for i, spec in enumerate(specs):
            asset = spec['asset']
            if asset == 'orchard_rail':
                orchard_rail(batches,spec)
            elif asset == 'pennant':
                pennant(batches,spec,i)
            elif asset == 'pebble':
                shore_pebble(batches,spec,i)
            else:
                x,y,z = spec['position']
                sx,sy,sz = spec['scale']
                pose = (Matrix.Translation(editor_point(x,z,y)) @
                        Matrix.Rotation(-math.radians(spec['yaw']),4,'Z') @
                        Matrix.Diagonal((sx,sz,sy,1)))
                for shader,(points,colors,faces) in sources[asset].items():
                    batch = batches[shader]
                    offset = len(batch[0])
                    batch[0].extend(pose @ v for v in points)
                    batch[1].extend(colors)
                    batch[2].extend(tuple(offset+n for n in face) for face in faces)
        for shader,(vertices,colors,faces) in batches.items():
            if faces:
                mesh(None,f'g2_{island}_accents_{shader}',vertices,faces,material[shader],
                     smooth=True,colors=colors)


def build(mesh_plan, out):
    plan = json.loads(mesh_plan.read_text(encoding='utf-8'))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    materials = {
        'clay':clay('G2 hand painted stone and wood','FFFFFF',roughness=.88,gradient=True),
        'gold':clay('G2 warm amber inlay','FFFFFF',glow=.22,roughness=.77,gradient=True),
        'amber':clay('G2 warm path lanterns','FFD69B',glow=.62,roughness=.61,gradient=True),
        'glass':clay('G2 mint star sand shoal','D6F5EE',glow=.08,alpha=.66,roughness=.65,gradient=True),
    }
    palette = {}
    for row in plan['meshes']:
        colors = [palette.setdefault(hex_color,linear(hex_color)) for hex_color in row['colors']]
        mesh(None,f'g2_{row["group"]}_{row["material"]}',row['vertices'],row['faces'],
             materials[row['material']],colors=colors)
    add_prop_groups(plan['props'],materials)
    tris = {}
    for obj in bpy.context.scene.objects:
        if obj.type == 'MESH':
            obj.data.calc_loop_triangles()
            tris[obj.name] = len(obj.data.loop_triangles)
    print(json.dumps({'nodes':len(tris),'triangles':sum(tris.values()),'meshes':tris}),flush=True)
    bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_yup=True,
                              export_materials='EXPORT',export_vertex_color='MATERIAL',export_apply=True)


if __name__ == '__main__':
    mesh_plan, out = (Path(item).resolve() for item in sys.argv[sys.argv.index('--')+1:])
    build(mesh_plan,out)
