"""Extract one usable lane-edge rail from the lantern bridge model."""

import argparse
import json
import struct
from pathlib import Path


def read_glb(path):
    data = path.read_bytes()
    magic, version, length, size, chunk = struct.unpack_from("<4sIII4s", data)
    if (magic, version, length, chunk) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError("Expected a GLB 2.0 file")
    binary_size, binary_type = struct.unpack_from("<I4s", data, 20 + size)
    if binary_type != b"BIN\x00":
        raise ValueError("Expected embedded model geometry")
    return json.loads(data[20:20 + size]), data[28 + size:28 + size + binary_size]


def accessor(document, data, index):
    definition = document["accessors"][index]
    view = document["bufferViews"][definition["bufferView"]]
    layout = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}[definition["componentType"]]
    count = {"SCALAR": 1, "VEC3": 3}[definition["type"]]
    row = struct.Struct("<" + layout * count)
    start = view.get("byteOffset", 0) + definition.get("byteOffset", 0)
    stride = view.get("byteStride", row.size)
    return [row.unpack_from(data, start + i * stride) for i in range(definition["count"])]


def extract_half(document, data):
    mesh = next(mesh for mesh in document["meshes"] if mesh["name"] == "SideRails_Mesh")
    parts = []
    for primitive in mesh["primitives"]:
        positions = accessor(document, data, primitive["attributes"]["POSITION"])
        normals = accessor(document, data, primitive["attributes"]["NORMAL"])
        indices = [row[0] for row in accessor(document, data, primitive["indices"])]
        selected = []
        for offset in range(0, len(indices), 3):
            triangle = indices[offset:offset + 3]
            sides = [positions[index][0] > 0 for index in triangle]
            if any(sides) and not all(sides):
                raise ValueError("Source rail crosses the bridge centre")
            if all(sides):
                selected.extend(triangle)
        if selected:
            parts.append((positions, normals, selected, primitive["material"]))
    return parts


def write_rail(source, parts, target):
    all_positions = [positions[index] for positions, _, indices, _ in parts for index in indices]
    minimum = tuple(map(min, zip(*all_positions)))
    maximum = tuple(map(max, zip(*all_positions)))
    origin = ((minimum[0] + maximum[0]) / 2, minimum[1], (minimum[2] + maximum[2]) / 2)
    document = {
        "asset": {"version": "2.0"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "CandySideRail", "mesh": 0}],
        "meshes": [{"name": "CandySideRail", "primitives": []}],
        "materials": [],
        "bufferViews": [],
        "accessors": [],
    }
    binary = bytearray()

    def add_rows(rows, layout, component, shape, buffer_target, bounds=False):
        binary.extend(bytes(-len(binary) % 4))
        offset = len(binary)
        pack = struct.Struct("<" + layout).pack
        for row in rows:
            binary.extend(pack(*row))
        view = len(document["bufferViews"])
        document["bufferViews"].append({
            "buffer": 0, "byteOffset": offset, "byteLength": len(binary) - offset,
            "target": buffer_target,
        })
        definition = {"bufferView": view, "componentType": component, "count": len(rows), "type": shape}
        if bounds:
            definition["min"] = tuple(map(min, zip(*rows)))
            definition["max"] = tuple(map(max, zip(*rows)))
        document["accessors"].append(definition)
        return len(document["accessors"]) - 1

    for positions, normals, indices, material_index in parts:
        unique = list(dict.fromkeys(indices))
        remap = {original: index for index, original in enumerate(unique)}
        centred = [tuple(value - base for value, base in zip(positions[index], origin)) for index in unique]
        position_id = add_rows(centred, "fff", 5126, "VEC3", 34962, bounds=True)
        normal_id = add_rows([normals[index] for index in unique], "fff", 5126, "VEC3", 34962)
        index_id = add_rows([(remap[index],) for index in indices], "H", 5123, "SCALAR", 34963)
        material = source["materials"][material_index]
        if "Texture" in json.dumps(material):
            raise ValueError("Source rails now use a texture. Review the export.")
        document["meshes"][0]["primitives"].append({
            "attributes": {"POSITION": position_id, "NORMAL": normal_id},
            "indices": index_id,
            "material": len(document["materials"]),
        })
        document["materials"].append(material)

    binary.extend(bytes(-len(binary) % 4))
    document["buffers"] = [{"byteLength": len(binary)}]
    header = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode()
    header += b" " * (-len(header) % 4)
    target.write_bytes(
        struct.pack("<4sII", b"glTF", 2, 28 + len(header) + len(binary))
        + struct.pack("<I4s", len(header), b"JSON") + header
        + struct.pack("<I4s", len(binary), b"BIN\x00") + binary
    )
    print(json.dumps({
        "length_m": maximum[2] - minimum[2],
        "height_m": maximum[1] - minimum[1],
        "triangles": sum(len(indices) // 3 for _, _, indices, _ in parts),
    }))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    args = parser.parse_args()
    document, binary = read_glb(args.source)
    write_rail(document, extract_half(document, binary), args.target)


if __name__ == "__main__":
    main()
