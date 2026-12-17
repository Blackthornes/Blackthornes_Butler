"""Draw Media/Frame/chevron_down.tga and chevron_right.tga, the gold chevrons
a group heading folds with in the glass look (UI/ButlerGlass.lua).

    python tools/make_chevron_art.py

White on clear, 32 px, drawn at 8x and shrunk; the game tints them gold.
"""

import os

from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media", "Frame")
S = 32 * 8


def chevron(points, name):
    im = Image.new("RGBA", (S, S), (255, 255, 255, 0))
    d = ImageDraw.Draw(im)
    d.line([(x * S, y * S) for x, y in points], fill=(255, 255, 255, 255), width=int(S * 0.13), joint="curve")
    for x, y in (points[0], points[-1]):
        r = S * 0.065
        d.ellipse((x * S - r, y * S - r, x * S + r, y * S + r), fill=(255, 255, 255, 255))
    im = im.resize((32, 32), Image.LANCZOS)
    im.save(os.path.join(OUT, name + ".tga"))


if __name__ == "__main__":
    chevron([(0.25, 0.38), (0.5, 0.63), (0.75, 0.38)], "chevron_down")
    chevron([(0.38, 0.25), (0.63, 0.5), (0.38, 0.75)], "chevron_right")
