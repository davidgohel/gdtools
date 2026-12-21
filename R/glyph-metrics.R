# Text measurement from the metrics stored in font files.
#
# Strings are measured in C++ (`glyph_strings_()`) with FreeType: each
# distinct glyph is read once per font, unscaled and unhinted, in font units.
# The width is the sum of the glyph advances of the 'hmtx' table, plus the
# kerning read from the font tables when `kerning` is TRUE (src/kerning.h),
# the ascent and the descent are those of the union of the ink boxes of the glyph outlines. Values are
# exact: they only depend on the font file.
#
# Fonts are resolved by systemfonts; files are opened by the FreeType gdtools
# is linked with, not the one of systemfonts.
#
# Values are returned in points, as a list of three numeric vectors (width,
# ascent, descent): building a data.frame costs more than measuring a few
# strings.

glyph_metrics_ <- function(
  x,
  fontname,
  fontsize,
  bold,
  italic,
  fontfile,
  kerning = FALSE
) {
  has_file <- !is.na(fontfile) & nzchar(fontfile)
  key <- ifelse(
    has_file,
    paste("file", fontfile, sep = "\r"),
    paste("name", fontname, bold, italic, sep = "\r")
  )
  first <- which(!duplicated(key))
  font_id <- match(key, key[first])
  fonts <- resolve_fonts_(
    fontname = fontname[first],
    bold = bold[first],
    italic = italic[first],
    fontfile = ifelse(has_file[first], fontfile[first], "")
  )

  m <- glyph_strings_(
    x,
    font_id,
    fonts$path,
    fonts$index,
    fonts$weight,
    kerning
  )

  if (any(m$failed)) {
    # The file found by systemfonts may not be readable, e.g. reserved
    # macOS system fonts with some FreeType builds. Same fallback as ragg:
    # warn and use the default sans-serif font.
    failed <- sort(unique(font_id[m$failed]))
    warn_unreadable_font(fonts$label[failed])
    sans <- resolve_fonts_(
      fontname = rep("sans", length(failed)),
      bold = fonts$bold[failed],
      italic = fonts$italic[failed],
      fontfile = rep("", length(failed))
    )
    redo <- m$failed
    m2 <- glyph_strings_(
      x[redo],
      match(font_id[redo], failed),
      sans$path,
      sans$index,
      sans$weight,
      kerning
    )
    m$width[redo] <- m2$width
    m$ascent[redo] <- m2$ascent
    m$descent[redo] <- m2$descent
  }

  # values are in em
  list(
    width = m$width * fontsize,
    ascent = m$ascent * fontsize,
    descent = m$descent * fontsize
  )
}

# Font file and index for each font description, resolved by systemfonts,
# and the weight a variable font is to be read at.
#
# A variable font holds every weight in one file. systemfonts gives, with the
# file, the value of its 'wght' axis for the weight asked for (400 or 700),
# and FreeType reads the default instance unless that value is set: bold text
# was then measured as regular, about 10% too narrow, where Word and ragg
# draw the bold instance. A file given with `fontfile` is read at its default
# instance (weight NA).
resolve_fonts_ <- function(fontname, bold, italic, fontfile) {
  path <- fontfile
  index <- integer(length(fontfile))
  weight <- rep(NA_real_, length(fontfile))
  by_name <- !nzchar(fontfile)
  if (any(by_name)) {
    found <- systemfonts::match_fonts(
      family = fontname[by_name],
      italic = italic[by_name],
      weight = ifelse(bold[by_name], "bold", "normal")
    )
    path[by_name] <- found$path
    index[by_name] <- found$index
    weight[by_name] <- vapply(found$variations, wght_of_, numeric(1))
  }
  list(
    path = path,
    index = index,
    weight = weight,
    label = ifelse(by_name, fontname, fontfile),
    bold = bold,
    italic = italic
  )
}

# The value of the 'wght' axis in a variation of systemfonts, NA if absent.
# systemfonts keeps the axis as an OpenType tag and the value in 16.16 fixed
# point, so 700 is 45875200.
wght_of_ <- function(variation) {
  axis <- unclass(variation)$axis
  value <- unclass(variation)$value
  wght <- utf8ToInt("w") * 2^24 + utf8ToInt("g") * 2^16 +
    utf8ToInt("h") * 2^8 + utf8ToInt("t")
  hit <- which(axis == wght)
  if (length(hit) != 1L) {
    return(NA_real_)
  }
  value[hit] / 65536
}

# The file found by systemfonts for a font cannot be read by FreeType (for
# example a reserved font of macOS): the default sans-serif font is used.
warn_unreadable_font <- function(labels) {
  labels <- unique(labels)
  cli::cli_warn(
    c(
      "Cannot read the font file of {.val {labels}}, {.val sans} is used instead.",
      "i" = "The file found for this name is not readable by FreeType; check it with {.fn systemfonts::match_fonts}."
    ),
    call = NULL
  )
}
