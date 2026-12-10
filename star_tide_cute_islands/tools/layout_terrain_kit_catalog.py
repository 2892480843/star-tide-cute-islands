"""Compose the eight Blender renders on one annotated contact sheet."""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

sys.dont_write_bytecode = True

from layout_star_candy_catalog import chinese_font


def contact_sheet(renders, records, output):
    margin, gap, top = 52, 22, 162
    render_w, render_h, caption = 586, 408, 60
    card_h = render_h + caption
    width = 2 * margin + 4 * render_w + 3 * gap
    height = top + 2 * card_h + gap + margin
    canvas = Image.new('RGB', (width, height), '#241D35')
    draw = ImageDraw.Draw(canvas)
    tag, title, label, stat = map(chinese_font, (23, 58, 27, 20))
    draw.text((margin, 55), '星潮萌岛', font=tag, fill='#FFCD9C', anchor='ls')
    draw.text((margin, 125), '岛屿地形素材套件', font=title, fill='#FFF2EA', anchor='ls')
    draw.text((width - margin, 125), '8 件独立模型  /  GLB', font=tag, fill='#E7D7EF', anchor='rs')

    mask = Image.new('L', (render_w, card_h))
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, render_w - 1, card_h - 1), radius=16, fill=255)
    for i, record in enumerate(records):
        tile = Image.new('RGB', (render_w, card_h), '#382B4A')
        with Image.open(renders / (record['id'] + '.png')) as image:
            tile.paste(ImageOps.fit(image.convert('RGB'), (render_w, render_h), Image.Resampling.LANCZOS))
        draw = ImageDraw.Draw(tile)
        draw.text((18, render_h + 29), record['title'], fill='#FFF2EA', font=label, anchor='lm')
        draw.text((render_w - 16, render_h + 30), f"{record['triangles']:,} 三角面",
                  fill='#DFC9EC', font=stat, anchor='rm')
        row, col = divmod(i, 4)
        canvas.paste(tile, (margin + col * (render_w + gap), top + row * (card_h + gap)), mask)
    canvas.save(output, optimize=True)


if __name__ == '__main__':
    renders, manifest, output = map(Path, sys.argv[1:])
    contact_sheet(renders, json.loads(manifest.read_text(encoding='utf-8'))['assets'], output)
