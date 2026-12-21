"""Draw Media/Frame/chevron_down.tga and chevron_right.tga, the gold chevrons
a group heading folds with in the glass look (UI/ButlerGlass.lua).

    python tools/make_chevron_art.py

White on clear, 32 px, drawn at 8x and shrunk; the game tints them gold.
The same two shapes as the family's ChevronDown and ChevronRight
(tools/make_gem_marks.py): the stroke is 3 squares of 24 with round ends.
"""

import os

from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media", "Frame")
S = 32 * 8
STROKE = 3 / 24


def chevron(points, name):
    im = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    d = ImageDraw.Draw(im)
    d.line([(x * S, y * S) for x, y in points], fill=(255, 255, 255, 255), width=round(S * STROKE), joint="curve")
    for x, y in (points[0], points[-1]):
        r = S * STROKE / 2
        d.ellipse((x * S - r, y * S - r, x * S + r, y * S + r), fill=(255, 255, 255, 255))
    im = im.resize((32, 32), Image.LANCZOS)
    im.save(os.path.join(OUT, name + ".tga"))


if __name__ == "__main__":
    chevron([(6 / 24, 9 / 24), (12 / 24, 15 / 24), (18 / 24, 9 / 24)], "chevron_down")
    chevron([(9 / 24, 6 / 24), (15 / 24, 12 / 24), (9 / 24, 18 / 24)], "chevron_right")
