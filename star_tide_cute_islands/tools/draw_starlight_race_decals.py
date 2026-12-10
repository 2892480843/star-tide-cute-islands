"""Draw the Chinese gate sign and the sample lap-time display with Pillow."""

import argparse
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


SYSTEM_FONTS = Path("/System/Library/Fonts/Supplemental")


def font(size, path):
    return ImageFont.truetype(str(path), size)


def star(draw, xy, radius, tint):
    x, y = xy
    points = []
    for i in range(10):
        angle = i * math.pi / 5 - math.pi / 2
        r = radius * (.54 if i % 2 else 1)
        points.append((x + r * math.cos(angle), y + r * math.sin(angle)))
    draw.polygon(points, fill=tint)


def sign(directory, chinese_font):
    image = Image.new("RGB", (840, 200), "#ffdfc7")
    draw = ImageDraw.Draw(image)
    draw.text((420, 98), "星轨  起点 / 终点", anchor="mm", font=font(93, chinese_font),
              fill="#713353", stroke_width=3, stroke_fill="#713353")
    star(draw, (52, 101), 20, "#bd7545")
    star(draw, (788, 101), 20, "#bd7545")
    image.save(directory / "race_gate_sign.png")


def display(directory, chinese_font, number_font):
    width, height = 1100, 560
    image = Image.new("RGB", (width, height))
    draw = ImageDraw.Draw(image)
    for y in range(height):
        t = y / (height - 1)
        color = tuple(round(a + (b - a) * t) for a, b in zip((44, 43, 90), (27, 27, 59)))
        draw.line((0, y, width, y), fill=color)
    star(draw, (107, 86), 37, "#ffd896")
    draw.text((166, 87), "星光圈速排行榜", anchor="lm", font=font(69, chinese_font),
              fill="#fff0da", stroke_width=1, stroke_fill="#fff0da")
    draw.line((76, 145, 1021, 145), width=3, fill="#7474a5")

    rows = (("01", "糖云猫", "00:38.42", "#ffda96"), ("02", "星桃兔", "00:40.18", "#ffc0d3"),
            ("03", "云朵熊", "00:42.63", "#bde7ff"))
    for i, (rank, name, time, accent) in enumerate(rows):
        y = 224 + i * 120
        draw.rounded_rectangle((68, y - 49, 1032, y + 49), radius=34, fill="#575484" if i == 0 else "#3f406b")
        draw.rounded_rectangle((86, y - 33, 211, y + 33), radius=28, fill=accent)
        draw.text((148, y), rank, anchor="mm", font=font(56, number_font), fill="#302747")
        draw.text((250, y), name, anchor="lm", font=font(56, chinese_font), fill="#fff0e8")
        draw.text((1004, y), time, anchor="rm", font=font(64, number_font), fill=accent)

    image.save(directory / "lap_time_display.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--chinese-font", type=Path, default=SYSTEM_FONTS / "Arial Unicode.ttf")
    parser.add_argument("--number-font", type=Path, default=SYSTEM_FONTS / "DIN Alternate Bold.ttf")
    args = parser.parse_args()
    args.directory.mkdir(parents=True, exist_ok=True)
    sign(args.directory, args.chinese_font)
    display(args.directory, args.chinese_font, args.number_font)


if __name__ == "__main__":
    main()
