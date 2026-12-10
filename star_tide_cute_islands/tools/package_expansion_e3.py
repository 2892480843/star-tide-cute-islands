"""Assemble the three E3 runtime hosts and patch the installed save bridge."""

import argparse
from pathlib import Path
import re

from package_lantern_workshop import ROOT, SHARED, TOY_FONT, WORLD_LINK, atlas, read_module
from package_toy_ui_art import TOY_UI, TOY_UI_ART, pack_toy_ui_art


COMMON = (
    ("config.world_registry", ROOT / "config/world_registry.lua", "WorldRegistry"),
    WORLD_LINK,
    ("runtime.lifetime", SHARED / "runtime/lifetime.lua", "SharedLifetime"),
    ("runtime.glyph_atlas", SHARED / "runtime/glyph_atlas.lua", "SharedAtlas"),
    ("runtime.expansion_glyphs", None, "ExpansionGlyphs"),
    TOY_UI_ART,
    TOY_UI,
    ("runtime.expansion_hud", ROOT / "runtime/expansion_hud.lua", "ExpansionHUD"),
)
FARM = ("modules.island7_pet_farm", ROOT / "modules/island7_pet_farm.lua", "Island7Rules")
WORLD = ("runtime.expansion_world", ROOT / "runtime/expansion_world.lua", "ExpansionWorld")
PHOTO = ("runtime.expansion_photo", ROOT / "runtime/expansion_photo.lua", "ExpansionPhoto")
FERRIS = tuple(dep for dep in COMMON if dep[2] not in {"WorldRegistry", "InterconnectRules"})
HOSTS = {
    "island6_carnival.lua": COMMON + (
        ("config.asset_manifest", ROOT / "config/asset_manifest.lua", "AssetManifest"),
        ("modules.island6_carnival", ROOT / "modules/island6_carnival.lua", "CarnivalRules"),
        WORLD,
        ("runtime.expansion_ride_control", ROOT / "runtime/expansion_ride_control.lua", "RideControl"),
        ("runtime.carnival_audio", ROOT / "runtime/carnival_audio.lua", "CarnivalAudio"),
    ),
    "island7_pet_farm.lua": COMMON + (FARM, WORLD),
    "navigation_and_hud.lua": (*COMMON, WORLD, PHOTO),
}


def read(path):
    return path.read_text(encoding="utf-8")


def imports(source, symbols):
    return re.sub(r'require\("([^"]+)"\)', lambda match: symbols.get(match[1], match[0]), source)


def block(name, body):
    return f"local {name} = (function()\n{body.rstrip()}\nend)()\n"


def module_body(name, path, characters, font, include_icons=False, include_map=False):
    if path:
        return read_module(name, path)
    if name == TOY_UI_ART[0]:
        return pack_toy_ui_art(include_icons, include_map)
    return atlas(sorted(characters), font)


def package(out, font):
    out.mkdir(parents=True, exist_ok=True)
    for name, dependencies in {**HOSTS, "star_trail_ferris.lua": FERRIS}.items():
        source = read(ROOT / "runtime" / name)
        declarations, body = source.split("\n\n", 1)
        symbols = {module: symbol for module, _, symbol in dependencies}
        characters = {chr(code) for code in range(32, 127)}
        for path in (ROOT / "config/world_registry.lua", ROOT / "runtime" / name):
            characters.update(char for char in read(path) if ord(char) > 127)
        sections = [declarations, ""]
        is_map = name == "navigation_and_hud.lua"
        for name0, path, symbol in dependencies:
            module = module_body(name0, path, characters, font, include_icons=is_map, include_map=is_map)
            sections.append(block(symbol, imports(module, symbols)))
        sections.append(imports(body, symbols))
        (out / name).write_text("\n".join(sections), encoding="utf-8")


def replace_once(script, before, after):
    if script.count(before) != 1:
        raise ValueError("The installed workshop no longer matches the E2 save bridge")
    return script.replace(before, after, 1)


def add_interconnect_rules(script):
    marker = "local WorldRegistry = (function()\n"
    if script.count(marker) != 1:
        raise ValueError("Missing the workshop registry block")
    prefix, body = script.split(marker, 1)
    close = "\nend)()"
    _, suffix = body.split(close, 1)
    linked = block(WORLD_LINK[2], imports(read_module(*WORLD_LINK[:2]), {"config.world_registry": "WorldRegistry"}))
    if f"local {WORLD_LINK[2]} = (function()" in suffix:
        linked = ""
    return prefix + block("WorldRegistry", read(ROOT / "config/world_registry.lua")) + linked + suffix


def patch_workshop(script, baseline_player_state):
    rewards = "modules.expansion_e4_rewards"
    symbols = {"config.world_registry": "WorldRegistry", "modules.wish_lantern_room": "WishRules",
               FARM[0]: FARM[2], rewards: "ExpansionRewards", WORLD_LINK[0]: WORLD_LINK[2]}
    before = block("SharedPlayerState", imports(read(baseline_player_state), symbols))
    after = "\n".join([
        block(FARM[2], imports(read(FARM[1]), symbols)),
        block(symbols[rewards], imports(read(ROOT / "modules/expansion_e4_rewards.lua"), symbols)),
        block("SharedPlayerState", imports(read(ROOT / "core/player_state.lua"), symbols)),
    ])
    script = replace_once(script, before, after)
    host = read(ROOT / "runtime/lantern_workshop.lua")
    anchor = "function GetClawSnapshot()"
    bridge = host.split("function GetExpansionProfile", 1)[1].split(anchor, 1)[0]
    return add_interconnect_rules(replace_once(script, anchor, "function GetExpansionProfile" + bridge + anchor))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    parser.add_argument("--font", type=Path, default=TOY_FONT)
    parser.add_argument("--installed-workshop", type=Path)
    parser.add_argument("--baseline-player-state", type=Path)
    args = parser.parse_args()
    package(args.out, args.font)
    if args.installed_workshop:
        if not args.baseline_player_state:
            parser.error("--installed-workshop requires --baseline-player-state")
        patched = patch_workshop(read(args.installed_workshop), args.baseline_player_state)
        (args.out / "lantern_workshop.lua").write_text(patched, encoding="utf-8")


if __name__ == "__main__":
    main()
