# A font collection for the tests of tests/testthat/test-font-collection.R.
#
# collection.ttc holds the four faces of "Collection Test", one glyph "H"
# whose advance tells the face: 400 units for the regular (index 0), 600 for
# the bold (1), 450 for the italic (2) and 650 for the bold italic (3), 1000
# units per em. The bold italic is in CFF, so that a collection mixing both
# kinds of outlines is covered.
#
# Run from the package root, with fontTools 4.69.1:
#
#   python3 -m venv /tmp/ftvenv
#   /tmp/ftvenv/bin/pip install fonttools==4.69.1
#   /tmp/ftvenv/bin/python data-src/collection-font.py

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTCollection

FACES = [
    # style, weight class, italic, advance, CFF outlines
    ("Regular", 400, False, 400, False),
    ("Bold", 700, False, 600, False),
    ("Italic", 400, True, 450, False),
    ("Bold Italic", 700, True, 650, True),
]


def face(style, weight_class, italic, advance, cff):
    order = [".notdef", "H"]
    builder = FontBuilder(1000, isTTF=not cff)
    builder.setupGlyphOrder(order)
    builder.setupCharacterMap({ord("H"): "H"})

    def draw(pen):
        pen.moveTo((0, 0))
        pen.lineTo((0, 700))
        pen.lineTo((advance - 50, 700))
        pen.lineTo((advance - 50, 0))
        pen.closePath()

    if cff:
        charstrings = {}
        for name in order:
            pen = T2CharStringPen(advance, None)
            draw(pen)
            charstrings[name] = pen.getCharString()
        builder.setupCFF("CollectionTest-BoldItalic", {}, charstrings, {})
    else:
        glyphs = {}
        for name in order:
            pen = TTGlyphPen(None)
            draw(pen)
            glyphs[name] = pen.glyph()
        builder.setupGlyf(glyphs)
    builder.setupHorizontalMetrics(dict.fromkeys(order, (advance, 0)))
    builder.setupHorizontalHeader(ascent=900, descent=-200)
    ps_name = "CollectionTest-" + style.replace(" ", "")
    builder.setupNameTable(
        {
            "familyName": "Collection Test",
            "styleName": style,
            "fullName": "Collection Test " + style,
            "psName": ps_name,
        }
    )
    selection = (0x01 if italic else 0) | (0x20 if weight_class >= 700 else 0)
    builder.setupOS2(
        usWeightClass=weight_class,
        fsSelection=selection or 0x40,
        sTypoAscender=900,
        usWinAscent=900,
    )
    builder.setupPost()
    builder.font["head"].macStyle = (1 if weight_class >= 700 else 0) | (
        2 if italic else 0
    )
    return builder.font


collection = TTCollection()
collection.fonts = [face(*f) for f in FACES]
collection.save("tests/testthat/fixtures/collection/collection.ttc")
