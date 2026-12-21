# The faces of a font collection are written as font files of their own.
#
# collection.ttc is built by data-src/collection-font.py: four faces of
# "Collection Test" whose "H" is 400 units wide in the regular (index 0), 600
# in the bold (1), 450 in the italic (2) and 650 in the bold italic (3), the
# last one in CFF.

collection_file <- function() {
  test_path("fixtures", "collection", "collection.ttc")
}

# width of "H" in font units, read from a font file
h_units <- function(file) {
  glyph_metrics_(
    "H",
    fontname = "",
    fontsize = 1000,
    bold = FALSE,
    italic = FALSE,
    fontfile = file
  )$width
}

# a new empty directory, removed with the session
temp_dir <- function() {
  dir <- tempfile("collection")
  dir.create(dir)
  dir
}

# the sum of a font file as 32-bit big-endian words, modulo 2^32
file_sum <- function(file) {
  bytes <- readBin(file, "raw", n = file.size(file))
  bytes <- c(bytes, raw((4 - length(bytes) %% 4) %% 4))
  sum(colSums(matrix(as.numeric(bytes), nrow = 4) * 256^(3:0))) %% 2^32
}

test_that("a collection is recognized by its content", {
  expect_true(is_font_collection(collection_file()))
  expect_false(
    is_font_collection(test_path("fixtures", "variable", "variable-weight.ttf"))
  )
})

test_that("each face is extracted as a font file of its own", {
  dir <- temp_dir()
  files <- vapply(0:3, function(i) {
    extract_font_face(collection_file(), i, file.path(dir, paste0("face", i)))
  }, character(1))
  # TrueType outlines give '.ttf', CFF outlines '.otf'
  expect_identical(tools::file_ext(files), c("ttf", "ttf", "ttf", "otf"))
  expect_equal(vapply(files, h_units, numeric(1), USE.NAMES = FALSE), c(400, 600, 450, 650))
})

test_that("an extracted face has the checksum of a whole font file", {
  # 'head' holds the adjustment that makes the sum of the file 0xB1B0AFBA
  dir <- temp_dir()
  for (i in 0:3) {
    file <- extract_font_face(collection_file(), i, file.path(dir, "face"))
    expect_equal(file_sum(file), 0xB1B0AFBA)
  }
})

test_that("a face that is not in the collection is refused", {
  dir <- temp_dir()
  expect_error(
    extract_font_face(collection_file(), 4, file.path(dir, "face")),
    "Face 4 is not in"
  )
  expect_error(
    extract_font_face(
      test_path("fixtures", "variable", "variable-weight.ttf"),
      0,
      file.path(dir, "face")
    ),
    "not a font collection"
  )
})

register_collection <- function(family) {
  file <- normalizePath(collection_file())
  systemfonts::register_font(
    name = family,
    plain = list(file, 0L),
    bold = list(file, 1L),
    italic = list(file, 2L),
    bolditalic = list(file, 3L)
  )
}

test_that("font_set() gives the browser the face matched, not the collection", {
  dummy_setup()
  family <- "gdtools Collection Test"
  register_collection(family)
  font_id <- sysfont_to_cache(family)
  files <- list.files(font_dir(font_id), full.names = TRUE)
  expect_setequal(
    basename(files),
    paste0(font_id, "-", c("regular.ttf", "bold.ttf", "italic.ttf", "bolditalic.otf"))
  )
  widths <- vapply(
    paste0(font_id, "-", c("regular.ttf", "bold.ttf", "italic.ttf", "bolditalic.otf")),
    function(f) h_units(file.path(font_dir(font_id), f)),
    numeric(1),
    USE.NAMES = FALSE
  )
  expect_equal(widths, c(400, 600, 450, 650))
  css <- readLines(css_filepath(font_id))
  expect_false(any(grepl(".ttc", css, fixed = TRUE)))
  expect_true(any(grepl("format('opentype')", css, fixed = TRUE)))
})

test_that("a cache that points at a collection is written again", {
  dummy_setup()
  family <- "gdtools Stale Collection"
  register_collection(family)
  font_id <- tolower(gsub("[^a-zA-Z0-9]+", "-", family))
  # what an earlier version of gdtools left in the cache
  ensure_cache_dir(font_dir(font_id))
  ensure_cache_dir(css_dir(font_id))
  stale <- file.path(font_dir(font_id), paste0(font_id, "-bold.ttc"))
  file.copy(collection_file(), stale)
  writeLines(
    sprintf("  src: url('../fonts/%s') format('truetype');", basename(stale)),
    css_filepath(font_id)
  )
  sysfont_to_cache(family)
  expect_false(file.exists(stale))
  expect_false(any(grepl(".ttc", readLines(css_filepath(font_id)), fixed = TRUE)))
})
