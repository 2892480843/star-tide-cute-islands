"""Build the seamless illustrated night and aurora skyboxes for Star Tide."""

import argparse
import base64
import itertools
import json
from pathlib import Path
import textwrap

import numpy as np
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SIZE = 144
FACE_NAMES = ("PositiveX", "NegativeX", "PositiveY", "NegativeY", "PositiveZ", "NegativeZ")
PALETTE = json.loads((ROOT / "scenes/star_tide_art_direction.json").read_text(encoding="utf-8"))["palette"]


def color(name):
    value = PALETTE[name].removeprefix("#")
    return np.array([float(int(value[i:i + 2], 16)) for i in (0, 2, 4)])


def unit(angle, height):
    radius = np.cos(height)
    return np.array((radius * np.sin(angle), np.sin(height), radius * np.cos(angle)))


def cubemap_coordinates(size):
    axis = (np.arange(size) + 0.5) / size * 2 - 1
    u, v = np.meshgrid(axis, axis)
    one = np.ones_like(u)
    faces = (
        (one, v, -u), (-one, v, u), (u, one, -v),
        (u, -one, v), (u, v, one), (-u, v, -one),
    )
    for x, y, z in faces:
        length = np.sqrt(x * x + y * y + z * z)
        yield x / length, y / length, z / length


def smooth01(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def wash(sky, pigment, opacity):
    sky += (pigment - sky) * opacity[..., None]


def painted_clouds(sky, theta, height):
    # Each formation is drawn as a broad group of round lobes with a soft color ramp.
    formations = (
        (-2.39, -.18, .59, .18), (-1.36, -.11, .40, .13),
        (-.57, -.20, .52, .175), (.27, -.21, .49, .175),
        (1.03, -.13, .44, .14), (2.09, -.16, .63, .19),
        (2.93, -.24, .48, .13), (-2.88, -.36, .63, .23),
        (-1.65, -.42, .73, .25), (-.30, -.53, .83, .31),
        (.91, -.53, .77, .30), (2.34, -.43, .72, .27),
    )
    lobes = ((-.71,-.02,.47,.53),(-.41,.17,.48,.77),(-.09,.26,.42,1.02),
             (.25,.12,.40,.90),(.60,-.02,.43,.66),(.83,-.13,.36,.47))
    for i, (az, elevation, width, depth) in enumerate(formations):
        u = np.arctan2(np.sin(theta - az), np.cos(theta - az)) / width
        v = (height - elevation) / depth
        edge = np.full_like(height, -10.0)
        for x, y, rx, ry in lobes:
            boundary = 1 - np.sqrt(np.square((u - x) / rx) + np.square((v - y) / ry))
            edge = np.maximum(edge, boundary)
        body = smooth01((edge + .08) * 2.6)
        warm = smooth01((v + .58) * .60)
        shade = color("stone") * .92 + (i % 3) * 2.
        highlight = color("cloud") * .77 + color("petal") * .23
        painted = shade + warm[..., None] * (highlight - shade)
        rim = smooth01((v - .16) * 1.18) * np.exp(-np.square((edge - .09) / .25))
        painted += rim[..., None] * (13., 10., 12.)
        wash(sky, painted, body * (.56 if i < 7 else .77))


def stars(seed):
    rng = np.random.default_rng(seed)
    return [(unit(rng.uniform(-np.pi, np.pi), rng.uniform(.065, np.pi / 2)), rng.random())
            for _ in range(332)]


def night_face(x, y, z, star_seeds):
    direction = np.stack((x, y, z), axis=-1)
    theta, height = np.arctan2(x, z), np.arcsin(y)
    horizon = np.exp(-np.square((height + .045) / .45))
    sky = color("night") + horizon[..., None] * (40., 43., 49.)
    sky += smooth01((-height - .09) / .95)[..., None] * (38., 39., 58.)

    for az, altitude, spread, pigment in ((-.91,.37,3.4,"petal"),(.96,.47,4.6,"jade"),(2.74,.29,4.9,"lilac")):
        direction_sway = .14 * np.sin(theta * 2 + az)
        mist = np.maximum(0, direction @ unit(az, altitude)) ** spread
        mist *= np.exp(-np.square((height - altitude - direction_sway) / .36))
        wash(sky, color(pigment), mist * (.23 if pigment == "petal" else .16))

    painted_clouds(sky, theta, height)
    light = np.zeros_like(y)
    for seed, magnitude in star_seeds:
        radius = .0047 + magnitude * .0043
        distance = np.maximum(0, 1 - direction @ seed)
        light += np.exp(-distance * (1.8 / radius**2)) * (25 + 100 * magnitude**2)
    sky += light[..., None] * (.93, .91, 1.0)

    moon = 1 - direction @ unit(.44, .40)
    hollow = 1 - direction @ unit(.46, .42)
    crescent = smooth01((.00168 - moon) / .00034) * smooth01((hollow - .00136) / .00024)
    sky += np.exp(-np.maximum(0, moon) * 215)[..., None] * (16., 17., 30.)
    wash(sky, color("gold"), crescent * .96)
    return sky, theta, height


def aurora_face(x, y, z, star_seeds):
    sky, theta, height = night_face(x, y, z, star_seeds)
    for level, phase, pigment in ((.29, .69, "jade"), (.43, 2.12, "petal"), (.60, 4.2, "lilac")):
        fold = level + .083 * np.sin(theta * 2 + phase) + .042 * np.sin(theta * 5 - phase)
        above = height - fold
        span = smooth01(.56 + .49 * np.cos(theta * 2 - phase) + .14 * np.sin(theta * 3 + phase))
        curtain = np.exp(-np.maximum(0, above) / .147 - np.square(np.minimum(0, above) / .023))
        ribbon = .84 + .095 * np.sin(theta * 13 + phase) + .065 * np.sin(theta * 26 - phase)
        sky += (span * curtain * ribbon)[..., None] * color(pigment) * .36
        edge = np.exp(-np.square((above - .007) / .016))
        sky += (span * edge)[..., None] * color("cream") * .12
    return sky


def encode_face(data):
    encoded = bytearray()
    for color_id, run in itertools.groupby(data):
        length = sum(1 for _ in run)
        while length:
            count = min(length, 255)
            encoded.extend((count, color_id))
            length -= count
    return base64.b64encode((b"\x01" + encoded) if len(encoded) < len(data) else (b"\x00" + data.tobytes())).decode()


def bake(render, seed, source):
    seeds = stars(seed)
    faces = [np.clip(render(*face, seeds), 0, 255).astype(np.uint8) for face in cubemap_coordinates(SIZE)]
    strip = Image.fromarray(np.concatenate(faces))
    indexed = strip.quantize(colors=256, method=Image.Quantize.MEDIANCUT)
    values = indexed.getpalette()
    integers = [str(r*65536 + g*256 + b) for r, g, b in zip(values[::3], values[1::3], values[2::3])]
    lines = [
        "-- Generated by " + source + ". Original procedural Star Tide sky artwork.",
        "return {",
        f"    size = {SIZE},",
        "    palette = {",
        *("        " + line for line in textwrap.wrap(", ".join(integers) + ",", 100)),
        "    },",
        "    faces = {",
    ]
    for name, face in zip(FACE_NAMES, np.asarray(indexed).reshape(6, SIZE * SIZE)):
        lines.append(f'        {{ name = "{name}", data = {{')
        lines.extend(f'            "{chunk}",' for chunk in textwrap.wrap(encode_face(face), 108))
        lines.append("        } },")
    lines.extend(("    },", "}", ""))
    return "\n".join(lines), strip


def write_sky(render, seed, output, source):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--preview", type=Path)
    args = parser.parse_args()
    content, preview = bake(render, seed, source)
    if args.check:
        if output.read_text(encoding="utf-8") != content:
            parser.exit(1, f"{output.name} is out of date.\n")
    else:
        output.write_text(content, encoding="utf-8")
    if args.preview:
        preview.save(args.preview)


if __name__ == "__main__":
    write_sky(aurora_face, 22105, ROOT / "runtime/aurora_cubemap.lua", "tools/build_phase4_sky.py")
