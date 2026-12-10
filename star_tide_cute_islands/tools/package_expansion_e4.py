"""Assemble the two E4 hosts and update the installed profile writer in place."""

import argparse
from pathlib import Path
import re

from package_expansion_e3 import COMMON, WORLD, add_interconnect_rules, block, imports, read
from package_lantern_workshop import ROOT, SOURCES, TOY_FONT, atlas, read_module
from package_toy_ui_art import TOY_UI_ART, pack_toy_ui_art


REWARDS = ("modules.expansion_e4_rewards", ROOT / "modules/expansion_e4_rewards.lua", "ExpansionRewards")
PHOTO = ("runtime.expansion_photo", ROOT / "runtime/expansion_photo.lua", "ExpansionPhoto")
CATALOG = ("config.asset_manifest", ROOT / "config/asset_manifest.lua", "AssetManifest")
HOSTS = {
    "vertical_sky_and_cave": COMMON + (CATALOG, WORLD, REWARDS, PHOTO,
        ("runtime.expansion_ride_control", ROOT / "runtime/expansion_ride_control.lua", "RideControl"),
        ("modules.vertical_sky_and_cave", ROOT / "modules/vertical_sky_and_cave.lua", "VerticalRules")),
    "plaza_npcs_and_dressing": COMMON + (CATALOG, WORLD, REWARDS, PHOTO,
        ("modules.plaza_npcs_and_dressing", ROOT / "modules/plaza_npcs_and_dressing.lua", "MarketRules")),
}


def package(output, font):
    for host, dependencies in HOSTS.items():
        source = read(ROOT / "runtime" / f"{host}.lua")
        declarations, body = source.split("\n\n", 1)
        symbols = {name: symbol for name, _, symbol in dependencies}
        bodies = {name: read_module(name, path) for name, path, _ in dependencies if path}
        chars = {chr(code) for code in range(32, 127)}
        for content in (source, *bodies.values()):
            chars.update(char for char in content if ord(char) > 127)
        bodies["runtime.expansion_glyphs"] = atlas(sorted(chars), font)
        bodies[TOY_UI_ART[0]] = pack_toy_ui_art(include_icons=False)
        statements = [declarations, ""]
        for name, _, symbol in dependencies:
            statements.append(block(symbol, imports(bodies[name], symbols)))
        statements.append(imports(body, symbols))
        bundled = "\n".join(statements)
        remaining = re.findall(r'require\("([^"]+)"\)', bundled)
        unknown = [name for name in remaining if not name.startswith("official.")]
        if unknown:
            raise ValueError(f"{host} has unbundled modules: {unknown}")
        (output / f"{host}.lua").write_text(bundled, encoding="utf-8")


def replace(script, before, after, description):
    if script.count(before) != 1:
        raise ValueError(f"Installed E3 workshop does not match the original {description}")
    return script.replace(before, after, 1)


def patch_workshop(baseline):
    symbols = {name: symbol for name, _, symbol in SOURCES}
    script = read(baseline / "E3-workshop-installed.lua")
    recompiles = (
        ("core.player_state", "E3-player_state.lua"),
        ("runtime.stargazing_star_kite", "E3-flight.lua"),
        ("runtime.stargazing_altar", "E3-altar.lua"),
    )
    paths = {name: path for name, path, _ in SOURCES}
    for name, filename in recompiles:
        symbol = symbols[name]
        old = block(symbol, imports(read(baseline / filename), symbols))
        new = block(symbol, imports(read(paths[name]), symbols))
        if name == "core.player_state":
            new = block(REWARDS[2], imports(read(REWARDS[1]), symbols)) + "\n" + new
        script = replace(script, old, new, name)
    old = imports(read(baseline / "E3-workshop-source.lua"), symbols)
    new = imports(read(ROOT / "runtime/lantern_workshop.lua"), symbols)
    anchor = "local BadgeRoutes = StargazingBadgeRoutes\n"
    bridge = new.split(anchor, 1)[1].split("local scope =", 1)[0]
    script = replace(script, anchor, anchor + bridge, "module imports")
    first, last = "local function changed(now, immediate)\n", "\nlocal function flush(now)"
    section = lambda source: first + source.split(first, 1)[1].split(last, 1)[0]
    return add_interconnect_rules(replace(script, section(old), section(new), "profile change callback"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--font", type=Path, default=TOY_FONT)
    parser.add_argument("--e3-snapshot", type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    package(args.output, args.font)
    workshop = patch_workshop(args.e3_snapshot)
    (args.output / "lantern_workshop.lua").write_text(workshop, encoding="utf-8")


if __name__ == "__main__":
    main()
