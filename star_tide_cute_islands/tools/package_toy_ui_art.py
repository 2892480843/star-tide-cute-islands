"""Pack the transparent soft-clay sheets for the Unity UI runtime."""

from base64 import b64encode
from pathlib import Path

from PIL import Image, ImageOps


ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art/ui"
TOY_UI_ART = ("ui.toy_ui_art", None, "ToyUIArt")
TOY_UI = ("ui.toy_ui_kit", ROOT / "ui/toy_ui_kit.lua", "ToyUI")
ICONS = ("map", "bag", "pet", "photo", "dash", "cloud", "magnet", "bubble")
ISLANDS = tuple(f"island_{name}" for name in ("main", "east", "west", "north", "south", "carnival", "pet_farm"))
PLATES = ("primary", "accent", "neutral")
GUTTER = 4
ICON_SIZE = 72
PLATE_HEIGHT = 46


def open_sheet(name):
    with Image.open(ART / name) as source:
        if source.mode != "RGBA":
            raise ValueError(f"{name} must contain transparent pixels")
        return source.copy()


def cells(sheet, columns, rows):
    for index in range(columns * rows):
        x, y = index % columns, index // columns
        yield sheet.crop((x * sheet.width // columns, y * sheet.height // rows,
                          (x + 1) * sheet.width // columns, (y + 1) * sheet.height // rows))


def trim(cell, name):
    alpha = cell.getchannel("A")
    bounds = alpha.point(lambda a: 255 if a >= 128 else 0).getbbox()
    if not bounds:
        raise ValueError(f"The sheet is missing {name}")
    left, top, right, bottom = bounds
    if left < 3 or top < 3 or right > cell.width - 3 or bottom > cell.height - 3:
        raise ValueError(f"{name} crosses its sprite cell")
    # Trim around the opaque silhouette so sub-visible alpha outside a cutout cannot affect sizing.
    return cell.crop((left - 2, top - 2, right + 2, bottom + 2))


def pack_toy_ui_art(include_icons=True, include_map=False):
    plates = []
    for name, cell in zip(PLATES, cells(open_sheet("soft_clay_button_plates_alpha.png"), 1, 3)):
        tile = trim(cell, name)
        if tile.width < 4 * tile.height:
            raise ValueError(f"{name} must be a horizontal plate")
        size = round(tile.width * PLATE_HEIGHT / tile.height), PLATE_HEIGHT
        plates.append(tile.resize(size, Image.Resampling.LANCZOS))

    groups = []
    if include_icons:
        groups.append((ICONS, "soft_clay_icon_sheet_alpha.png", ICON_SIZE, 64))
    if include_map:
        groups.append((ISLANDS, "miniature_island_icons.png", 80, 76))
    icon_width = max((4 * (size + GUTTER) for _, _, size, _ in groups), default=0)
    icon_height = sum(2 * (size + GUTTER) for _, _, size, _ in groups)
    width = max(icon_width, max(tile.width for tile in plates) + GUTTER) + GUTTER
    height = icon_height + len(plates) * (PLATE_HEIGHT + GUTTER) + GUTTER
    atlas = Image.new("RGBA", (width, height))
    metadata = []
    top = GUTTER
    for names, file, size, artwork in groups:
        stride = size + GUTTER
        tiles = list(cells(open_sheet(file), 3, 3))
        if any(tile.getchannel("A").getextrema()[1] >= 128 for tile in tiles[len(names):]):
            raise ValueError(f"{file} has artwork in an empty sprite cell")
        for index, (name, cell) in enumerate(zip(names, tiles)):
            x, y = GUTTER + index % 4 * stride, top + index // 4 * stride
            icon = ImageOps.contain(trim(cell, name), (artwork, artwork), Image.Resampling.LANCZOS)
            atlas.paste(icon, (x + (size - icon.width) // 2, y + (size - icon.height) // 2))
            metadata.append(f"        {name} = {{ {x}, {height-y-size}, {size}, {size} }},")
        top += 2 * stride

    for index, (name, plate) in enumerate(zip(PLATES, plates)):
        y = GUTTER + icon_height + index * (PLATE_HEIGHT + GUTTER)
        atlas.paste(plate, (GUTTER, y))
        # The curved caps and highlight stay fixed. The center spans the button's runtime width.
        metadata.append(f"        {name} = {{ {GUTTER}, {height-y-plate.height}, {plate.width}, {plate.height}, 24, 22 }},")

    # Gameplay Lua can upload raw texture data. Its SDK does not expose image decoders.
    pixels = atlas.transpose(Image.Transpose.FLIP_TOP_BOTTOM).tobytes()
    encoded = b64encode(pixels).decode("ascii")
    chunks = [f'        "{encoded[i:i+112]}",' for i in range(0, len(encoded), 112)]
    return "\n".join(["return {", f"    width = {width}, height = {height},", "    rgba = {",
                      *chunks, "    },", "    sprites = {", *metadata, "    },", "}", ""])
