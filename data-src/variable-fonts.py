# Variable fonts for the tests of the weight of a variable font
# (tests/testthat/test-variable-fonts.R).
#
# Each font has one glyph, "H", whose advance and height vary along a 'wght'
# axis, so the expected widths are written by hand:
#
# - variable-weight.ttf: a 'wght' axis from 300 (the default instance) to
#   700; "H" is 400 units wide at 300 and 800 at 700, so 500 at 400.
# - variable-other-scale.ttf: a 'wght' axis from 0.5 to 3, default 1, as
#   Skia's goes from 0.48 to 3.2; "H" is 500 units wide at 1 and 900 at 3.
#   Such an axis is not on the scale of usWeightClass and is not set.
# - variable-kerning.ttf: a 'wght' axis from 300 (default) to 700, with an
#   'avar' that maps the user value 400 to the normalized 0.5 instead of
#   0.25. Glyphs A, V, T and o are 600 units wide at every weight; the pair
#   AV (a PairPos of format 1) and the classes T o (format 2) are kerned
#   -100 at 300 and -20 at 700, so -60 at 400 through 'avar' (-80 without).
#
# Run from the package root, with fontTools 4.69.1:
#
#   python3 -m venv /tmp/ftvenv
#   /tmp/ftvenv/bin/pip install fonttools==4.69.1
#   /tmp/ftvenv/bin/python data-src/variable-fonts.py

import tempfile
from pathlib import Path

from fontTools.designspaceLib import AxisDescriptor, DesignSpaceDocument
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.varLib import build

OUT = Path("tests/testthat/fixtures/variable")


def master(path, family, weight_class, advance, height):
    builder = FontBuilder(1000, isTTF=True)
    builder.setupGlyphOrder([".notdef", "H"])
    builder.setupCharacterMap({ord("H"): "H"})
    glyphs = {}
    for name in (".notdef", "H"):
        pen = TTGlyphPen(None)
        pen.moveTo((0, 0))
        pen.lineTo((0, height))
        pen.lineTo((advance - 50, height))
        pen.lineTo((advance - 50, 0))
        pen.closePath()
        glyphs[name] = pen.glyph()
    builder.setupGlyf(glyphs)
    builder.setupHorizontalMetrics(dict.fromkeys(glyphs, (advance, 0)))
    builder.setupHorizontalHeader(ascent=900, descent=-200)
    builder.setupNameTable({"familyName": family, "styleName": "Regular"})
    builder.setupOS2(usWeightClass=weight_class, sTypoAscender=900, usWinAscent=900)
    builder.setupPost()
    builder.save(str(path))


def variable(name, family, axis_range, masters):
    work = Path(tempfile.mkdtemp())
    doc = DesignSpaceDocument()
    axis = AxisDescriptor()
    axis.tag, axis.name = "wght", "Weight"
    axis.minimum, axis.default, axis.maximum = axis_range
    doc.addAxis(axis)
    for value, weight_class, advance, height in masters:
        path = work / f"master-{value}.ttf"
        master(path, family, weight_class, advance, height)
        doc.addSourceDescriptor(path=str(path), location={"Weight": value})
    font, _, _ = build(doc)
    font.save(str(OUT / name))


variable(
    "variable-weight.ttf",
    "Variable Weight Test",
    (300, 300, 700),
    [(300, 300, 400, 600), (700, 700, 800, 800)],
)
variable(
    "variable-other-scale.ttf",
    "Variable Other Scale Test",
    (0.5, 1, 3),
    [(1, 400, 500, 600), (3, 700, 900, 800), (0.5, 300, 400, 550)],
)


def kerning_master(path, weight_class, kern):
    order = [".notdef", "A", "V", "T", "o"]
    builder = FontBuilder(1000, isTTF=True)
    builder.setupGlyphOrder(order)
    builder.setupCharacterMap({ord(g): g for g in order[1:]})
    glyphs = {}
    for name in order:
        pen = TTGlyphPen(None)
        pen.moveTo((0, 0))
        pen.lineTo((0, 700))
        pen.lineTo((550, 700))
        pen.lineTo((550, 0))
        pen.closePath()
        glyphs[name] = pen.glyph()
    builder.setupGlyf(glyphs)
    builder.setupHorizontalMetrics(dict.fromkeys(order, (600, 0)))
    builder.setupHorizontalHeader(ascent=900, descent=-200)
    builder.setupNameTable(
        {"familyName": "Variable Kerning Test", "styleName": "Regular"}
    )
    builder.setupOS2(usWeightClass=weight_class, sTypoAscender=900, usWinAscent=900)
    builder.setupPost()
    addOpenTypeFeaturesFromString(
        builder.font,
        f"""
        languagesystem DFLT dflt;
        languagesystem latn dflt;
        @T = [T];
        @o = [o];
        feature kern {{
          pos A V {kern};
          pos @T @o {kern};
        }} kern;
        """,
    )
    builder.save(str(path))


def variable_kerning():
    work = Path(tempfile.mkdtemp())
    doc = DesignSpaceDocument()
    axis = AxisDescriptor()
    axis.tag, axis.name = "wght", "Weight"
    axis.minimum, axis.default, axis.maximum = 300, 300, 700
    # user 400 is design 500, half way between the masters
    axis.map = [(300, 300), (400, 500), (700, 700)]
    doc.addAxis(axis)
    for weight, kern in ((300, -100), (700, -20)):
        path = work / f"kerning-{weight}.ttf"
        kerning_master(path, weight, kern)
        doc.addSourceDescriptor(path=str(path), location={"Weight": weight})
    font, _, _ = build(doc)
    font.save(str(OUT / "variable-kerning.ttf"))


variable_kerning()
