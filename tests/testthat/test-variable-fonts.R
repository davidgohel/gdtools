# A variable font is read at the weight systemfonts gives for it.
#
# The test fonts are built by data-src/variable-fonts.py, 1000 units per em:
# - variable-weight.ttf: 'wght' from 300 (the default instance) to 700, "H"
#   400 units wide at 300, 500 at 400 and 800 at 700;
# - variable-other-scale.ttf: 'wght' from 0.5 to 3, default 1, as Skia's,
#   "H" 500 units wide at its default instance.

variable_font <- function(name) {
  test_path("fixtures", "variable", paste0(name, ".ttf"))
}

# the width of "H" in font units, read at `weight`
h_width <- function(name, weight) {
  n <- length(weight)
  glyph_strings_(
    rep("H", n),
    seq_len(n),
    rep(variable_font(name), n),
    integer(n),
    weight,
    FALSE
  )$width * 1000
}

test_that("a variable font is read at the weight given", {
  expect_equal(h_width("variable-weight", c(400, 700)), c(500, 800))
})

test_that("without a weight, a variable font is read at its default instance", {
  expect_equal(h_width("variable-weight", NA_real_), 400)
})

test_that("a weight out of reach is kept within the axis", {
  expect_equal(h_width("variable-weight", c(100, 900)), c(400, 800))
})

test_that("an axis that is not on the scale of usWeightClass is not set", {
  expect_equal(h_width("variable-other-scale", c(400, 700)), c(500, 500))
})

test_that("the ink box is that of the weight", {
  m <- glyph_strings_(
    c("H", "H"),
    1:2,
    rep(variable_font("variable-weight"), 2),
    integer(2),
    c(400, 700),
    FALSE
  )
  expect_equal(m$ascent * 1000, c(650, 800))
})

test_that("a file given is read at its default instance", {
  # as before: fontfile names a face, and bold is ignored
  w <- glyph_metrics_(
    c("H", "H"),
    fontname = c("", ""),
    fontsize = c(1000, 1000),
    bold = c(FALSE, TRUE),
    italic = c(FALSE, FALSE),
    fontfile = rep(variable_font("variable-weight"), 2)
  )$width
  expect_equal(w, c(400, 400))
})

test_that("the weight is read from the variations of systemfonts", {
  wght <- function(axis, value) {
    structure(list(axis = axis, value = value), class = "font_variation")
  }
  # 'wght' is 2003265652, and the value is in 16.16 fixed point
  expect_equal(wght_of_(wght(2003265652L, 45875200L)), 700)
  expect_equal(wght_of_(wght(integer(), integer())), NA_real_)
  # another axis only ('wdth')
  expect_equal(wght_of_(wght(2003072104L, 6553600L)), NA_real_)
})

test_that("bold text in a variable font of the system is wider than regular", {
  # STIX Two Text is variable on recent macOS; skipped where it is not
  found <- systemfonts::match_fonts("STIX Two Text", weight = "bold")
  skip_if(
    !grepl("STIXTwoText", basename(found$path)) ||
      is.na(wght_of_(found$variations[[1]])),
    "no variable STIX Two Text on this machine"
  )
  w <- strings_sizes(
    c("Hello world", "Hello world"),
    fontname = "STIX Two Text",
    fontsize = 11,
    bold = c(FALSE, TRUE)
  )$width * 72
  # 55.26 and 61.17 points in Word
  expect_equal(w, c(55.23, 61.15), tolerance = 1e-3)
})
