"""Draw Media/Marks/Marks.tga, the small marks a list puts before what to do
with an item (UI/Marks.lua): a coin for Sell, a letter for Mail, a lock for
Keep and the rest.

    python tools/make_mark_art.py

Drawn here, never shipped from the game. Every mark is white with a thin dark
edge, so the game tints it by colour (SetVertexColor) and one picture serves
every colour, in both window styles. They sit in one 128 by 128 sheet, four
across and four down, each 32 pixels square; UI/Marks.lua knows each one's
place (Marks.CELLS, in the order of MARKS below). Uncompressed 32-bit TGA,
supersampled 8 by 8 per pixel. The same tool in all five Blackthornes addons;
rerun it, never edit the TGA.
"""

import os
import struct

import numpy as np

CELL = 32
COLUMNS = 4
ROWS = 4
SAMPLES = 8
OUTLINE = 1.4

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Media", "Marks")

FILL_TOP = np.array([1.0, 1.0, 1.0])
FILL_BOTTOM = np.array([0.80, 0.80, 0.82])
EDGE = np.array([0.02, 0.02, 0.03])


def polygon(points, x, y):
    """True where (x, y) is inside the polygon (even-odd)."""
    result = np.zeros(x.shape, dtype=bool)
    count = len(points)
    for i in range(count):
        ax, ay = points[i]
        bx, by = points[(i + 1) % count]
        if ay == by:
            continue
        crosses = (ay > y) != (by > y)
        at = ax + (y - ay) / (by - ay) * (bx - ax)
        result ^= crosses & (x < at)
    return result


def disc(cx, cy, r, x, y):
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def ring(cx, cy, inner, outer, x, y):
    d = (x - cx) ** 2 + (y - cy) ** 2
    return (d <= outer * outer) & (d >= inner * inner)


def box(x0, y0, x1, y1, x, y):
    return (x >= x0) & (x <= x1) & (y >= y0) & (y <= y1)


def ellipse(cx, cy, rx, ry, x, y):
    return ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1


def segment(ax, ay, bx, by, width, x, y):
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return (x - (ax + t * dx)) ** 2 + (y - (ay + t * dy)) ** 2 <= (width / 2) ** 2


def rounded(x0, y0, x1, y1, r, x, y):
    """A box with round corners."""
    dx = np.maximum(np.maximum(x0 + r - x, x - (x1 - r)), 0)
    dy = np.maximum(np.maximum(y0 + r - y, y - (y1 - r)), 0)
    return box(x0, y0, x1, y1, x, y) & (dx * dx + dy * dy <= r * r)


# Each mark is a function of the cell's coordinates (0 to 32, y downward)
# that answers where it is filled.
#
# One rule for all of them (2026-12-21): a filled shape, its parts STROKE
# wide or more, what is inside it shown by cuts of CUT.
# STROKE is the gem marks' three squares of 24 (tools/make_gem_marks.py). A
# mark is drawn 12 across, so a cut is one pixel on a small screen; thinner
# ones closed up and the marks read as a mix of outlines and blocks.
STROKE = 4.0
CUT = 3.0


def coin(x, y):
    """A solid coin, its raised rim set off by a line. The line is thinner
    than CUT: a wide one makes a target of it, and where it closes up on a
    small screen a solid coin still reads right."""
    return disc(16, 16, 12, x, y) & ~ring(16, 16, 6.5, 8.6, x, y)


def letter(x, y):
    body = rounded(3.5, 7.5, 28.5, 25, 2, x, y)
    flap = segment(2, 8, 16, 18, CUT, x, y) | segment(16, 18, 30, 8, CUT, x, y)
    return body & ~flap


def lock(x, y):
    """The padlock of the lock gem with no keyhole, as it has when small."""
    body = rounded(6.5, 16, 25.5, 28.5, 2.5, x, y)
    shackle = ring(16, 12.2, 8 - STROKE, 8, x, y) & (y <= 12.2)
    legs = box(8, 12, 8 + STROKE, 17, x, y) | box(24 - STROKE, 12, 24, 17, x, y)
    return body | shackle | legs


def star(x, y):
    """A sparkle: four points, thick enough to keep them when small."""
    dx, dy = np.abs(x - 16) / 14, np.abs(y - 16) / 14
    return dx ** 0.62 + dy ** 0.62 <= 1


def bank(x, y):
    roof = polygon([(2.5, 12), (16, 3), (29.5, 12)], x, y) | box(3.5, 11, 28.5, 13, x, y)
    columns = np.zeros(x.shape, dtype=bool)
    for left in (5.5, 14, 22.5):
        columns |= box(left, 12, left + STROKE, 24, x, y)
    return roof | columns | rounded(3.5, 24, 28.5, 28, 1, x, y)


def upgrade(x, y):
    """The gem marks' UpgradeArrow, the same numbers a third bigger."""
    k = CELL / 24.0
    head = polygon([(12 * k, 2.6 * k), (20.6 * k, 11.6 * k), (3.4 * k, 11.6 * k)], x, y)
    return head | rounded(9 * k, 11 * k, 15 * k, 21 * k, 1.5 * k, x, y)


def look(x, y):
    lens = ring(12.75, 12.75, 10 - STROKE - 0.5, 10, x, y)
    return lens | segment(20, 20, 26.5, 26.5, STROKE + 1.5, x, y)


def tag(x, y):
    shape = polygon([(4, 4), (17, 4), (29, 16.5), (16.5, 29), (4, 17)], x, y)
    return shape & ~disc(11, 11, CUT, x, y)


def hourglass(x, y):
    ends = rounded(6, 3, 26, 3 + STROKE, 1, x, y) | rounded(6, 29 - STROKE, 26, 29, 1, x, y)
    glass = polygon([(8, 6.5), (24, 6.5), (18, 16), (24, 25.5), (8, 25.5), (14, 16)], x, y)
    return ends | glass


def quest(x, y):
    bar = polygon([(11.5, 3), (20.5, 3), (18.7, 19), (13.3, 19)], x, y)
    return bar | disc(16, 25.2, 3.8, x, y)


def door(x, y):
    """A closed door with a round top, its handle cut out."""
    leaf = disc(16, 11.5, 8, x, y) | box(8, 11.5, 24, 28.5, x, y)
    return leaf & ~disc(19.6, 18, CUT * 0.85, x, y)


def anvil(x, y):
    return polygon([(2, 8), (29, 8), (29, 15), (21.5, 15), (19.5, 20), (25.5, 23),
                    (25.5, 28), (6.5, 28), (6.5, 23), (12.5, 20), (10.5, 15), (7.5, 13.5)], x, y)


def paw(x, y):
    pad = ellipse(16, 21.5, 7.6, 6.2, x, y)
    toes = (disc(6.8, 13.2, 3.3, x, y) | disc(12.2, 7, 3.3, x, y)
            | disc(19.8, 7, 3.3, x, y) | disc(25.2, 13.2, 3.3, x, y))
    return pad | toes


def never(x, y):
    """A solid disc with two half circles cut out, a bar left across it."""
    bar = segment(8, 24, 24, 8, STROKE, x, y) & disc(16, 16, 12, x, y)
    return ring(16, 16, 12 - STROKE, 12, x, y) | bar


def check(x, y):
    """The gem marks' MarkCheck, the same numbers a third bigger."""
    k = CELL / 24.0
    points = [(4.4 * k, 12.4 * k), (9.7 * k, 17.7 * k), (19.8 * k, 6.1 * k)]
    marks = [segment(*a, *b, STROKE, x, y) for a, b in zip(points, points[1:])]
    return marks[0] | marks[1] | disc(*points[0], STROKE / 2, x, y) | disc(*points[1], STROKE / 2, x, y) \
        | disc(*points[2], STROKE / 2, x, y)


# The order is the sheet's, left to right then down; UI/Marks.lua's CELLS
# keeps the same order.
MARKS = [
    ("coin", coin), ("letter", letter), ("lock", lock), ("star", star),
    ("bank", bank), ("upgrade", upgrade), ("look", look), ("tag", tag),
    ("hourglass", hourglass), ("quest", quest), ("door", door), ("anvil", anvil),
    ("paw", paw), ("never", never), ("check", check),
]


def dilate(mask, steps):
    grown = mask.copy()
    for _ in range(steps):
        shifted = grown.copy()
        shifted[1:, :] |= grown[:-1, :]
        shifted[:-1, :] |= grown[1:, :]
        shifted[:, 1:] |= grown[:, :-1]
        shifted[:, :-1] |= grown[:, 1:]
        grown = shifted
    return grown


def cell(shape):
    size = CELL * SAMPLES
    coords = (np.arange(size) + 0.5) / SAMPLES
    x, y = np.meshgrid(coords, coords)
    fill = shape(x, y)
    edge = dilate(fill, int(round(OUTLINE * SAMPLES))) & ~fill

    shade = (y / CELL)[..., None]
    color = FILL_TOP * (1 - shade) + FILL_BOTTOM * shade
    rgb = np.where(fill[..., None], color, EDGE)
    alpha = (fill | edge).astype(float)

    # Average each pixel's samples, colour weighted by coverage.
    def down(values):
        return values.reshape(CELL, SAMPLES, CELL, SAMPLES, -1).mean(axis=(1, 3))

    a = down(alpha[..., None])
    weighted = down(rgb * alpha[..., None])
    rgb_out = np.where(a > 0, weighted / np.maximum(a, 1e-9), 0)
    return np.concatenate([rgb_out, a], axis=2)


def main():
    sheet = np.zeros((ROWS * CELL, COLUMNS * CELL, 4))
    for index, (_, shape) in enumerate(MARKS):
        row, column = divmod(index, COLUMNS)
        sheet[row * CELL:(row + 1) * CELL, column * CELL:(column + 1) * CELL] = cell(shape)

    pixels = np.clip(np.round(sheet * 255), 0, 255).astype(np.uint8)
    # BGRA, bottom-up rows, the orientation a plain TGA declares.
    bgra = pixels[::-1, :, [2, 1, 0, 3]]
    height, width = pixels.shape[:2]
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 8)
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, "Marks.tga")
    with open(path, "wb") as handle:
        handle.write(header)
        handle.write(bgra.tobytes())
    print("wrote %s (%d bytes)" % (os.path.relpath(path, ROOT), os.path.getsize(path)))


if __name__ == "__main__":
    main()
