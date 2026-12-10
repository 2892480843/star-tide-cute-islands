"""Lay out artwork from the Blender renders into three asset catalog sheets."""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps


SHEETS = {
    'rides': ('游乐设施与广场', 3),
    'farm_cave': ('星光农场与星海洞窟', 4),
    'market_npcs': ('童话市集与角色', 5),
}


def chinese_font(size):
    for path in (Path('/System/Library/Fonts/STHeiti Medium.ttc'),
                 Path('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc')):
        if path.is_file():
            return ImageFont.truetype(str(path), size)
    raise FileNotFoundError('Install a Heiti SC or Noto Sans CJK font to render the catalog captions.')


def make_sheet(group, records, renders, out):
    heading, columns = SHEETS[group]
    rows = (len(records) + columns - 1) // columns
    margin, gap, width = 54, 25, 2240
    tile_w = (width - 2 * margin - (columns - 1) * gap) // columns
    tile_h = round(tile_w * 482 / 680)
    caption, top = (68, 204)
    height = top + rows * (tile_h + caption) + (rows - 1) * gap + margin
    canvas = Image.new('RGB', (width, height), '#261D36')
    draw = ImageDraw.Draw(canvas)
    tag_font, title_font, caption_font, stat_font = map(chinese_font, (28, 63, 28 if columns == 5 else 32, 18))
    draw.text((margin, 58), '星潮萌岛  /  星轨糖果', fill='#FFCA95', font=tag_font, anchor='ls')
    draw.text((margin, 146), heading, fill='#FFF1E8', font=title_font, anchor='ls')
    draw.text((width - margin, 141), f'{len(records)} 件模型  /  GLB', fill='#E2CADD', font=tag_font, anchor='rs')

    shape = Image.new('L', (tile_w, tile_h + caption))
    ImageDraw.Draw(shape).rounded_rectangle((0, 0, tile_w - 1, tile_h + caption - 1), radius=20, fill=255)
    for index, record in enumerate(records):
        tile = Image.new('RGB', shape.size, '#3A2A48')
        with Image.open(renders / (record['id'] + '.png')) as render:
            tile.paste(ImageOps.fit(render.convert('RGB'), (tile_w, tile_h), Image.Resampling.LANCZOS), (0, 0))
        art = ImageDraw.Draw(tile)
        art.text((18, tile_h + 31), record['title'], fill='#FFF2E9', font=caption_font, anchor='lm')
        art.text((tile_w - 16, tile_h + 52), f"{record['triangles']:,} 三角面", fill='#E7C6DD', font=stat_font, anchor='rs')
        row, column = divmod(index, columns)
        canvas.paste(tile, (margin + column * (tile_w + gap), top + row * (tile_h + caption + gap)), shape)
    canvas.save(out / f'preview_{group}.png', optimize=True)


if __name__ == '__main__':
    renders, out, manifest = map(Path, sys.argv[1:])
    records = json.loads(manifest.read_text(encoding='utf-8'))['assets']
    for group in SHEETS:
        make_sheet(group, [record for record in records if record['group'] == group], renders, out)
