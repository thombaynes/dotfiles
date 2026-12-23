"""Adds symbols to a JetBrainsMono Nerd Font face, for Alacritty.

Alacritty on macOS only falls back to a fixed list of Apple's fonts, so a symbol font in ~/Library/Fonts is never
used. Anything Apple's fonts lack has to be in the main font. Run by setup.sh, which installs fontTools for it.

Usage: build-font.py <JetBrainsMono face> <Noto Sans Symbols 2> <output>
"""

import sys

from fontTools.misc.transform import Transform
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

# Copied from Noto. To add one, list it here and run `task alacritty` again
SYMBOLS = "⏴⏵⏶⏷⛀⛁⛂⛃⛝"
# Not in Noto, so drawn below
FOUR_CORNERS = "⛶"

FAMILY = "JetBrainsMono NFM Symbols"
MARGIN = 20  # Space left at each side of the cell, in font units


def draw_four_corners(pen, width, middle):
    """The four corners of a square, as in a camera viewfinder."""
    half, arm, stroke = width / 2 - 60, 150, 60
    cx = width / 2
    for sx, sy in ((-1, -1), (-1, 1), (1, 1), (1, -1)):
        points = [(0, 0), (arm, 0), (arm, stroke), (stroke, stroke), (stroke, arm), (0, arm)]
        points = [(round(cx + sx * (half - x)), round(middle + sy * (half - y))) for x, y in points]
        # Mirroring flips the direction, and TrueType fills clockwise outlines
        if sx * sy > 0:
            points.reverse()
        pen.moveTo(points[0])
        for point in points[1:]:
            pen.lineTo(point)
        pen.closePath()


def add_glyph(font, char, glyph, width):
    name = f"symbol.{ord(char):04X}"
    font["glyf"][name] = glyph  # Also adds it to the glyph order
    glyph.recalcBounds(font["glyf"])
    font["hmtx"][name] = (width, glyph.xMin)
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap[ord(char)] = name


def rename(font):
    style = font["name"].getBestSubFamilyName()
    postscript = f"{FAMILY.replace(' ', '')}-{style.replace(' ', '')}"
    names = {1: FAMILY, 3: f"{FAMILY} {style}", 4: f"{FAMILY} {style}", 6: postscript, 16: FAMILY}
    for record in font["name"].names:
        if record.nameID in names:
            record.string = names[record.nameID]


def main(base_path, symbols_path, output_path):
    font, symbols = TTFont(base_path), TTFont(symbols_path)
    base_cmap, symbols_cmap = font.getBestCmap(), symbols.getBestCmap()
    glyphs = symbols.getGlyphSet()
    width = font["hmtx"][base_cmap[ord("0")]][0]
    middle = font["OS/2"].sCapHeight / 2
    unit = font["head"].unitsPerEm / symbols["head"].unitsPerEm

    for char in SYMBOLS:
        name = symbols_cmap[ord(char)]
        box = symbols["glyf"][name]
        # Shrink to the cell width if needed, then centre on the cell and on the capitals
        scale = min(unit, (width - 2 * MARGIN) / (box.xMax - box.xMin))
        dx = width / 2 - scale * (box.xMin + box.xMax) / 2
        dy = middle - scale * (box.yMin + box.yMax) / 2
        pen = TTGlyphPen(None)
        glyphs[name].draw(TransformPen(pen, Transform(scale, 0, 0, scale, dx, dy)))
        add_glyph(font, char, pen.glyph(), width)

    pen = TTGlyphPen(None)
    draw_four_corners(pen, width, middle)
    add_glyph(font, FOUR_CORNERS, pen.glyph(), width)

    rename(font)
    font.save(output_path)


if __name__ == "__main__":
    main(*sys.argv[1:])
