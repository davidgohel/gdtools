# The arguments of the exported functions are checked, and the message names
# the argument, what was expected and what was received.

test_that("strings_sizes() checks its arguments", {
  expect_error(strings_sizes(3), "Incorrect input for `x`")
  expect_error(strings_sizes("a", fontsize = "12"), "Incorrect input for `fontsize`")
  expect_error(strings_sizes("a", fontsize = -1), "but got\\s+-1")
  expect_error(strings_sizes("a", fontsize = NA_real_), "Incorrect input for `fontsize`")
  expect_error(strings_sizes("a", bold = "yes"), "Incorrect input for `bold`")
  expect_error(strings_sizes("a", italic = NA), "Incorrect input for `italic`")
  expect_error(strings_sizes("a", fontname = NA_character_), "Incorrect input for `fontname`")
  expect_error(strings_sizes("a", kerning = "yes"), "`TRUE` or `FALSE`")
  expect_error(strings_sizes("a", kerning = c(TRUE, FALSE)), "Incorrect input for `kerning`")
  expect_error(
    strings_sizes(c("a", "b"), fontsize = c(1, 2, 3)),
    "Incorrect length for `fontsize`"
  )
  expect_equal(nrow(strings_sizes(character(0))), 0L)
  expect_equal(nrow(strings_sizes(c("a", "b"), fontsize = c(10, 12))), 2L)
})

test_that("font_line_metrics() checks its arguments", {
  expect_error(font_line_metrics(fontname = 3), "Incorrect input for `fontname`")
  expect_error(font_line_metrics(fontsize = "x"), "Incorrect input for `fontsize`")
  expect_error(
    font_line_metrics(c("sans", "serif", "mono"), fontsize = c(10, 12)),
    "Incorrect length for `fontsize`"
  )
  expect_equal(nrow(font_line_metrics(c("sans", "serif"), fontsize = 12)), 2L)
})

test_that("str_metrics() still coerces what it measures", {
  expect_named(str_metrics(3), c("width", "ascent", "descent"))
  expect_error(str_metrics("a", fontsize = "x"), "Incorrect input for `fontsize`")
})

test_that("font specifications check their arguments", {
  expect_error(font_google(3), "Incorrect input for `family`")
  expect_error(font_google(c("Roboto", "Lato")), "single, non-empty string")
  expect_error(font_google("qdsqsd"), "is not in 'Google Fonts'")
  expect_error(font_google("open sans"), "case sensitive")
  expect_s3_class(font_google("Open Sans"), "font_spec")
  expect_error(font_liberation("serifz"), "\"sans\", \"serif\", or \"mono\"")
  expect_equal(font_liberation()$variant, "sans")
  expect_error(font_set(sans = c("a", "b")), "Incorrect input for `sans`")
  expect_error(font_set(serif = "Not A Font Family"), "font_family_exists")
})

test_that("font_family_exists() refuses only what is not text", {
  expect_error(font_family_exists(3), "Incorrect input for `font_family`")
  expect_false(font_family_exists(NA_character_))
  expect_error(font_family_exists("sans", system_only = NA), "system_only")
})

test_that("install_gfont_script() checks the platform", {
  expect_error(
    install_gfont_script("Open Sans", platform = "beos"),
    "\"debian\", \"windows\", or \"macos\""
  )
})

test_that("register_*() check the name", {
  expect_error(register_liberationsans(c("a", "b")), "Incorrect input for `name`")
  expect_error(register_liberationserif(NA_character_), "Incorrect input for `name`")
  expect_error(register_liberationmono(3), "Incorrect input for `name`")
  expect_error(register_stixmath(""), "Incorrect input for `name`")
})

test_that("subsets of 'Google Fonts' are checked", {
  expect_error(font_google("Roboto", subset = "klingon"), "not a subset")
  expect_error(font_google("Roboto", subset = 3), "Incorrect input for `subset`")
  expect_error(register_gfont("Roboto", subset = "latn"), "not a subset")
  expect_s3_class(font_google("Roboto", subset = c("latin", "cyrillic")), "font_spec")
})

test_that("other arguments and options are checked", {
  expect_error(strings_sizes("a", fontsize = Inf), "finite numbers")
  expect_error(install_gfont_script("Roboto", file = 3), "Incorrect input for `file`")
  expect_error(check_gfonts(errors = "yes"), "Incorrect input for `errors`")
  old <- options(GDTOOLS_CACHE_DIR = 3)
  on.exit(options(old), add = TRUE)
  expect_error(fonts_cache_dir(), "option `GDTOOLS_CACHE_DIR`")
})
