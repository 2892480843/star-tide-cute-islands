"""Bundle L3 into the existing gameplay bindings without replacing their scene nodes."""

import argparse
import json
from pathlib import Path
import re
import subprocess

from package_expansion_e3 import COMMON, HOSTS, WORLD, block, imports
from package_lantern_workshop import ROOT, SOURCES, TOY_FONT, WORLD_LINK, atlas, read_module
from package_toy_ui_art import TOY_UI, TOY_UI_ART, pack_toy_ui_art


LINK = WORLD_LINK
TARGET = "local guide_definition = [==[{}]==]"
WORKSHOP_CHANGES = {
    "WorldRegistry", "Island7Rules", "SharedPlayerState", "PlazaRules", "ClawRules", "WorkshopView",
    "ClawRuntime", "WishFX", "WishStage", "CatBellRuntime", "FishingRuntime", "StargazingRuntime",
    "StargazingBadgeRoutes", "ClawView", "WishView", "FishingView", "StargazingView",
}
TARGETS = (*HOSTS, "world_interconnect_l2.lua", "lantern_workshop.lua", "star_cat_claw_room.lua", "parkour_course.lua")
MODULE = re.compile(r'(?m)^local ([A-Z]\w+) = \(function\(\)\n')


def read(path):
    return path.read_text(encoding="utf-8")


def rules_source():
    return read_module(LINK[0],LINK[1])


def glyphs_text(font, *sources):
    chars = {chr(code) for code in range(32, 127)}
    for code in sources:
        chars.update(char for char in code if ord(char) > 127)
    return atlas(sorted(chars), font)


def make_content(dependencies, src, font, shared_text="", include_icons=False):
    symbols = {name: symbol for name, _, symbol in dependencies}
    bodies = {name: rules_source() if name == LINK[0] else read(path)
              for name, path, _ in dependencies if path}
    bodies["runtime.expansion_glyphs"] = glyphs_text(font, src, shared_text, *bodies.values())
    if TOY_UI_ART[0] in symbols:
        bodies[TOY_UI_ART[0]] = pack_toy_ui_art(include_icons, include_map=include_icons)
    return "\n".join([*(block(symbol, imports(bodies[name], symbols)) for name, _, symbol in dependencies),
                      imports(src, symbols)])


def workshop(baseline, font, room):
    symbols = {name: symbol for name, _, symbol in (*SOURCES, LINK)}
    symbols.update({"runtime.altar_assets": "WishGeometry", "runtime.glyphs": "WorkshopGlyphs"})
    names = ({"WorldRegistry", "SharedPlayerState", "ClawRules"} if room else WORKSHOP_CHANGES)
    bodies = {symbol: read(path) for _, path, symbol in SOURCES if path and symbol in names}
    if not room:
        body = read(ROOT / "runtime/lantern_workshop.lua")
        full_text = [read(path) for name, path, _ in SOURCES if path and name not in {"runtime.wish_name_glyphs",LINK[0]}]
        bodies["WorkshopGlyphs"] = glyphs_text(font, body, rules_source(), *full_text)
        tail_start = "\nlocal registry = WorldRegistry\nlocal PlayerState = SharedPlayerState\nlocal Plaza = PlazaRules\n"
        prefix, tail = baseline.rsplit(tail_start,1)
        assert tail.startswith("local View = WorkshopView\n"), "Workshop runtime marker changed"
        tail = imports(body,symbols)
    else:
        tail_start = "\nlocal Claw=ClawRules\n"
        tail_at = baseline.rfind(tail_start)
        if tail_at < 0:
            idx = baseline.rfind("\nend)()")
            assert idx >= 0
            tail_at=idx+len("\nend)()")
        prefix, tail = baseline[:tail_at],baseline[tail_at:]
        if "local Island7Rules = (function()" not in prefix:
            # The claw network owner still uses the original E2 profile reader.
            bodies["SharedPlayerState"] = None
    positions = list(MODULE.finditer(prefix))
    seen={m.group(1) for m in positions}
    added = []
    if not room:
        for name, source in ((TOY_UI_ART[2],pack_toy_ui_art(include_icons=False)),(TOY_UI[2],read(TOY_UI[1]))):
            if name in seen:
                bodies[name] = source
            else:
                added.append(block(name,imports(source,symbols)))
    assert bodies.keys() <= seen, bodies.keys()-seen
    result = [prefix[:positions[0].start()]]
    for i,m in enumerate(positions):
        name=m.group(1)
        end=positions[i+1].start() if i+1<len(positions) else len(prefix)
        old=prefix[m.start():end]
        if name == "WorkshopView": result.extend(added)
        if name in bodies and bodies[name] is not None:
            assert old.rstrip().endswith("end)()"), name
            result.append(block(name,imports(bodies[name],symbols)))
        else:
            result.append(old)
        if name=="WorldRegistry": result.append(block(LINK[2],imports(rules_source(),symbols)))
    return "\n".join(result+[tail])


def route_geometry(output, blender):
    command='''import json,sys
from pathlib import Path
root=Path(sys.argv[sys.argv.index('--')+1]); out=Path(sys.argv[-1]); sys.path.insert(0,str(root/'tools'))
from build_interconnect_l1 import LAYOUT,Route
s=json.loads((root/'scenes/interconnect_l2_layout.json').read_text())
anchors={(entry['bridge'],entry['island']):entry['position'] for entry in s['signs']}
result=[]
for entry in LAYOUT['routes']:
 r=Route(entry); result.append({'id':r.id,'ends':entry['ends'],'length':round(r.length,3),
   'path':[[round(x,3) for x in p] for p in r.points],
   'signs':[anchors[(r.id,one)] for one in entry['ends']]})
out.write_text(json.dumps({'routes':result},separators=(',',':')),encoding='utf-8')'''
    subprocess.run([blender,"-b","--python-expr",command,"--",str(ROOT),str(output)],check=True)


def bundle(name, baseline, topology, font):
    header=[]
    for line in baseline.splitlines():
        if not line.startswith(("---@id ","---@sourceScriptId ","---@referenceName ")): break
        header.append(line)
    assert header[0].startswith("---@id ") and header[-1].startswith("---@referenceName "),name
    if name in HOSTS:
        source=read(ROOT/"runtime"/name)
        declarations, body=source.split("\n\n",1)
        runtime=make_content(HOSTS[name],body,font,
                             read(ROOT/"runtime/wish_lantern_fx.lua"),include_icons=name=="navigation_and_hud.lua")
        return "\n".join([*header,declarations,"",runtime])
    if name=="world_interconnect_l2.lua":
        declarations,body=read(LINK[1]).split("\n\n",1)
        assert body.count(TARGET)==1
        runtime=make_content((*(dep for dep in COMMON if dep!=LINK),WORLD),body.replace(TARGET,"local guide_definition = [==["+topology+"]==]",1),font,
                             read(ROOT/"runtime/navigation_and_hud.lua"))
        return "\n".join([*header,declarations,"",runtime])
    if name=="parkour_course.lua":
        anchor='local Logger = require("official.core.logger")'
        prefix=baseline.split(anchor,1)[0]
        return prefix+anchor+read(ROOT/"runtime"/name).split(anchor,1)[1]
    return workshop(baseline,font,name=="star_cat_claw_room.lua")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline",type=Path,help="Folder with the existing editor scripts and headers")
    parser.add_argument("output",type=Path)
    parser.add_argument("--blender",default="blender")
    parser.add_argument("--geometry",type=Path,help="Reuse an exported route geometry file")
    parser.add_argument("--font",type=Path,default=TOY_FONT)
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    geometry=args.geometry or args.output/"guide_geometry.json"
    if not args.geometry: route_geometry(geometry,args.blender)
    topology=read(geometry)
    for name in TARGETS:
        compiled=bundle(name,read(args.baseline/name),topology,args.font)
        unbundled=re.findall(r'require\("(?!official\.)([^"\n]+)"\)',compiled)
        if unbundled: raise ValueError(f'{name} contains missing dependencies: {sorted(set(unbundled))}')
        (args.output/name).write_text(compiled,encoding="utf-8")


if __name__=="__main__":
    main()
