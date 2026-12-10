"""Package the plaza interactions or claw room state as an editor-registered Lua script."""

import argparse
from pathlib import Path
import re
import runpy

from PIL import Image, ImageDraw, ImageFont
from package_toy_ui_art import TOY_UI, TOY_UI_ART, pack_toy_ui_art


ROOT = Path(__file__).resolve().parents[1]
SHARED = ROOT.parent
FONT = Path("/System/Library/Fonts/Hiragino Sans GB.ttc")
TOY_FONT = ROOT / "art/fonts/LXGWMarkerGothic-Regular.ttf"
WORLD_LINK = ("modules.world_interconnect", ROOT / "modules/world_interconnect.lua", "InterconnectRules")
SOURCES = (
    ("config.world_registry", ROOT / "config/world_registry.lua", "WorldRegistry"),
    WORLD_LINK,
    ("modules.wish_lantern_room", ROOT / "modules/wish_lantern_room.lua", "WishRules"),
    ("modules.island7_pet_farm", ROOT / "modules/island7_pet_farm.lua", "Island7Rules"),
    ("modules.expansion_e4_rewards", ROOT / "modules/expansion_e4_rewards.lua", "ExpansionRewards"),
    ("core.player_state", ROOT / "core/player_state.lua", "SharedPlayerState"),
    ("modules.plaza_craft_and_claw", ROOT / "modules/plaza_craft_and_claw.lua", "PlazaRules"),
    ("modules.star_cat_claw", ROOT / "modules/star_cat_claw.lua", "ClawRules"),
    ("modules.cat_bell_puzzle", ROOT / "modules/cat_bell_puzzle.lua", "CatBellRules"),
    ("modules.star_sea_fishing", ROOT / "modules/star_sea_fishing.lua", "FishingRules"),
    ("modules.stargazing_altar", ROOT / "modules/stargazing_altar.lua", "StargazingRules"),
    ("runtime.lifetime", SHARED / "runtime/lifetime.lua", "SharedLifetime"),
    ("runtime.sky_atlas", SHARED / "runtime/sky_atlas.lua", "SkyAtlas"),
    ("runtime.aurora_cubemap", SHARED / "runtime/aurora_cubemap.lua", "AuroraCubemap"),
    ("runtime.glyph_atlas", SHARED / "runtime/glyph_atlas.lua", "SharedAtlas"),
    ("runtime.lantern_workshop_glyphs", None, "WorkshopGlyphs"),
    TOY_UI_ART,
    TOY_UI,
    ("runtime.lantern_workshop_ui", ROOT / "runtime/lantern_workshop_ui.lua", "WorkshopView"),
    ("runtime.star_cat_claw_view", ROOT / "runtime/star_cat_claw_view.lua", "ClawView"),
    ("runtime.star_cat_claw", ROOT / "runtime/star_cat_claw.lua", "ClawRuntime"),
    ("runtime.wish_lantern_geometry", ROOT / "runtime/wish_lantern_geometry.lua", "WishGeometry"),
    ("runtime.wish_name_glyphs", SHARED / "runtime/wish_name_glyphs.lua", "WishNames"),
    ("runtime.wish_lettering", SHARED / "runtime/wish_lettering.lua", "WishLettering"),
    ("runtime.wish_lanterns", SHARED / "runtime/wish_lanterns.lua", "WishLanterns"),
    ("runtime.wish_pose", SHARED / "runtime/wish_pose.lua", "WishPose"),
    ("runtime.wish_lantern_view", ROOT / "runtime/wish_lantern_view.lua", "WishView"),
    ("runtime.wish_lantern_fx", ROOT / "runtime/wish_lantern_fx.lua", "WishFX"),
    ("runtime.wish_lantern_stage", ROOT / "runtime/wish_lantern_stage.lua", "WishStage"),
    ("runtime.cat_bell_puzzle", ROOT / "runtime/cat_bell_puzzle.lua", "CatBellRuntime"),
    ("runtime.star_sea_fishing_view", ROOT / "runtime/star_sea_fishing_view.lua", "FishingView"),
    ("runtime.star_sea_fishing", ROOT / "runtime/star_sea_fishing.lua", "FishingRuntime"),
    ("runtime.stargazing_altar_scene", ROOT / "runtime/stargazing_altar_scene.lua", "StargazingScene"),
    ("runtime.stargazing_altar_camera", ROOT / "runtime/stargazing_altar_camera.lua", "StargazingCamera"),
    ("runtime.stargazing_star_kite", ROOT / "runtime/stargazing_star_kite.lua", "StargazingKite"),
    ("runtime.stargazing_altar_view", ROOT / "runtime/stargazing_altar_view.lua", "StargazingView"),
    ("runtime.stargazing_altar", ROOT / "runtime/stargazing_altar.lua", "StargazingRuntime"),
    ("runtime.stargazing_badge_routes", ROOT / "runtime/stargazing_badge_routes.lua", "StargazingBadgeRoutes"),
)


def read_module(name, path):
    source = path.read_text(encoding="utf-8")
    if name == WORLD_LINK[0]:
        rules = source.split("-- Scene binding\n",1)[0].split("\n\n",1)[1]
        return rules.rstrip()+"\n\nreturn Link\n"
    return source


def atlas(characters, font_path):
    pack = runpy.run_path(str(SHARED / "tools/build_phase2_glyphs.py"))["pack_alpha"]
    em, cell_width, cell_height, columns, padding = 34, 42, 47, 14, 4
    if font_path.resolve() == TOY_FONT:
        # The marker font's lowercase j has a six-pixel overhang at this size.
        cell_width, padding = 46, 7
    font = ImageFont.truetype(str(font_path), em)
    rows = (len(characters) + columns - 1) // columns
    image = Image.new("L", (columns * cell_width, rows * cell_height))
    painter = ImageDraw.Draw(image)
    entries = []
    for index, char in enumerate(characters):
        origin = ((index % columns) * cell_width + padding, (index // columns) * cell_height + 35)
        if char == "✓":
            x, baseline = origin
            painter.line([(x+2,baseline-12),(x+10,baseline-4),(x+25,baseline-24)],
                         fill=255, width=4, joint="curve")
            advance = 29
        else:
            painter.text(origin, char, anchor="ls", font=font, fill=255)
            advance = font.getlength(char)
        entries.append(f"        [{ord(char)}] = {{ {index}, {advance:.3f} }},")
    alpha = image.transpose(Image.Transpose.FLIP_TOP_BOTTOM).tobytes()
    encoded = pack(alpha)
    chunks = [f'        "{encoded[i:i+112]}",' for i in range(0, len(encoded), 112)]
    return "\n".join([
        "return {",
        f"    em={em}, cell_w={cell_width}, cell_h={cell_height}, pad_x={padding}, columns={columns},",
        f"    width={image.width}, height={image.height},",
        "    glyphs={", *entries, "    },",
        "    data={", *chunks, "    },",
        "}", "",
    ])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("installed_script", type=Path)
    parser.add_argument("--font", type=Path, default=TOY_FONT)
    target = parser.add_mutually_exclusive_group()
    target.add_argument("--room", action="store_true")
    target.add_argument("--wish-room", action="store_true")
    args = parser.parse_args()
    header = args.installed_script.read_text(encoding="utf-8").splitlines()[:2]
    if len(header) != 2 or not header[0].startswith("---@id ") or not header[1].startswith("---@referenceName "):
        parser.error("the installed script is missing editor-generated headers")

    if args.room or args.wish_room:
        names = {"config.world_registry", "modules.wish_lantern_room"}
        if args.room:
            names.update(("core.player_state", "modules.star_cat_claw", "modules.island7_pet_farm",
                          "modules.expansion_e4_rewards", WORLD_LINK[0]))
        sources = [row for row in SOURCES if row[0] in names]
        room_script = "star_cat_claw_room.lua" if args.room else "wish_lantern_room.lua"
        room = (ROOT / "runtime" / room_script).read_text(encoding="utf-8")
        declarations, host = room.split("\n\n", 1)
        header.append(declarations)
    else:
        sources = SOURCES
        host = (ROOT / "runtime/lantern_workshop.lua").read_text(encoding="utf-8")

    bodies = {name: read_module(name, path) for name, path, _ in sources if path}
    if not (args.room or args.wish_room):
        characters = {chr(code) for code in range(32, 127)}
        interface_sources = (body for name, body in bodies.items() if name != "runtime.wish_name_glyphs")
        for source in (host, *interface_sources):
            characters.update(char for char in source if ord(char) > 127)
        bodies["runtime.lantern_workshop_glyphs"] = atlas(sorted(characters), args.font)
        bodies[TOY_UI_ART[0]] = pack_toy_ui_art(include_icons=False)

    symbols = {name: symbol for name, _, symbol in sources}
    if not (args.room or args.wish_room):
        symbols["runtime.altar_assets"] = symbols["runtime.wish_lantern_geometry"]
        symbols["runtime.glyphs"] = symbols["runtime.lantern_workshop_glyphs"]

    def imports(source):
        pattern = r'require\("([^"]+)"\)'
        return re.sub(pattern, lambda match: symbols.get(match.group(1), match.group(0)), source)

    sections = ["\n".join(header), ""]
    for name, _, symbol in sources:
        sections.append(f"local {symbol} = (function()\n{imports(bodies[name])}end)()")
    sections.append(imports(host))
    args.installed_script.write_text("\n".join(sections), encoding="utf-8")


if __name__ == "__main__":
    main()
