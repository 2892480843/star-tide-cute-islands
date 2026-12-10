"""Check E1's Lua selectors against the shipped GLBs and the export catalog."""

import argparse
import json
from pathlib import Path
import struct
import subprocess
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
READ_BINDINGS = """
local manifest = require("config.asset_manifest")
local expansion = manifest.expansion
print("pack", expansion.catalog, manifest.candy_model_bundle)
for id, bindings in pairs(expansion.model_bindings) do
    print("model", id, assert(manifest.model_paths[id]))
    for role, value in pairs(bindings) do
        if role == "keys" then
            for _, key in ipairs(value) do print("key", id, key.node, key.note) end
        elseif type(value) == "table" then
            for _, node in ipairs(value) do print("node", id, node) end
        else
            print("node", id, value)
        end
    end
end
"""


def read_glb(blob):
    magic, version, length, json_length, chunk_type = struct.unpack_from("<4sIII4s", blob)
    assert (magic, version, length, chunk_type) == (b"glTF", 2, len(blob), b"JSON")
    return json.loads(blob[20:20 + json_length])


def check(lua):
    output = subprocess.check_output([lua, "-e", READ_BINDINGS], cwd=ROOT, text=True)
    rows = [line.split("\t") for line in output.splitlines()]
    _, catalog_path, bundle_path = rows[0]
    catalog = ROOT / catalog_path
    assets = {asset["id"]: asset for asset in json.loads(catalog.read_bytes())["assets"]}
    paths = {row[1]: ROOT / row[2] for row in rows if row[0] == "model"}
    assert paths.keys() == assets.keys(), "Lua and the model catalog list different models"
    key_rows = [row for row in rows if row[0] == "key"]
    notes = [f"{note}{octave}" for octave in (4, 5) for note in "CDEFGAB"]
    assert [row[3] for row in key_rows] == notes, "Expected the C4–B5 diatonic scale"

    node_count = 0
    with ZipFile(ROOT / bundle_path) as bundle:
        for model, path in paths.items():
            asset = assets[model]
            assert path == catalog.parent / asset["file"], model
            blob = path.read_bytes()
            assert blob == bundle.read(f"{catalog.parent.name}/{path.name}"), model
            glb = read_glb(blob)
            nodes = {node["name"]: node for node in glb["nodes"] if "name" in node}
            names = [node.get("name") for node in glb["nodes"]]
            selectors = [row[2] for row in rows if row[0] in ("node", "key") and row[1] == model]
            assert set(selectors) == set(asset["anchors"]), (model, "catalog selector mismatch")
            assert len(selectors) == len(set(selectors)), (model, "duplicate selector")
            assert all(names.count(name) == 1 for name in selectors), (model, "missing or ambiguous GLB node")
            node_count += len(selectors)
            if model == "starlight_floor_piano":
                xs = [nodes[row[2]]["translation"][0] for row in key_rows]
                assert all(a < b for a, b in zip(xs, xs[1:])), "Physical keys must run left to right"
    print(f"Verified {len(assets)} models, {node_count} source nodes and {len(notes)} piano keys")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", default="lua", help="Lua 5.3 executable")
    check(parser.parse_args().lua)
