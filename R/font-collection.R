# A face of a font collection, written as a font file of its own.
#
# A collection ('.ttc', '.otc') holds several faces in one file: Helvetica,
# Avenir or Menlo on macOS keep regular, bold and italics together. A browser
# given the whole collection in an @font-face rule reads its first face only:
# measured in Chrome, the bold of Helvetica was drawn as its regular, 494.64
# px instead of 538.92 for "Hello world" at 100 px. The face is therefore
# extracted, as the OpenType specification describes a font file: its table
# directory, then its tables, each aligned on four bytes, and the checksum of
# the whole file written in 'head'.

# TRUE when the file is a font collection, whatever its extension.
is_font_collection <- function(path) {
  con <- file(path, "rb")
  on.exit(close(con))
  identical(readBin(con, "raw", n = 4L), charToRaw("ttcf"))
}

# Write face `index` of collection `path` to `dest`, without extension: the
# extension is '.otf' for outlines in CFF, '.ttf' otherwise. Returns the path
# written.
extract_font_face <- function(path, index, dest) {
  bytes <- readBin(path, "raw", n = file.size(path))
  u16 <- function(o) sum(as.integer(bytes[o + 1:2]) * c(256, 1))
  u32 <- function(o) sum(as.numeric(bytes[o + 1:4]) * 256^(3:0))
  be <- function(x, size) as.raw((x %/% 256^((size - 1):0)) %% 256)

  if (!identical(bytes[1:4], charToRaw("ttcf"))) {
    stop(shQuote(path), " is not a font collection.", call. = FALSE)
  }
  n_fonts <- u32(8)
  if (index < 0 || index >= n_fonts) {
    stop(
      "face ", index, " is not in ", shQuote(path),
      ", which holds ", n_fonts, " faces.",
      call. = FALSE
    )
  }
  font <- u32(12 + 4 * index)
  sfnt <- bytes[font + 1:4]
  n_tables <- u16(font + 4)

  records <- font + 12 + 16 * (seq_len(n_tables) - 1)
  tags <- lapply(records, function(r) bytes[r + 1:4])
  checksums <- lapply(records, function(r) bytes[r + 5:8])
  offsets <- vapply(records, function(r) u32(r + 8), numeric(1))
  lengths <- vapply(records, function(r) u32(r + 12), numeric(1))

  # the tables, each padded to a multiple of four bytes
  data <- lapply(seq_len(n_tables), function(i) {
    table <- if (lengths[i] > 0) bytes[offsets[i] + seq_len(lengths[i])] else raw()
    c(table, raw((4 - length(table) %% 4) %% 4))
  })
  start <- 12 + 16 * n_tables
  new_offsets <- start + c(0, cumsum(vapply(data, length, numeric(1))))[
    seq_len(n_tables)
  ]

  power <- 2^floor(log2(n_tables))
  header <- c(
    sfnt,
    be(n_tables, 2),
    be(power * 16, 2),
    be(log2(power), 2),
    be(n_tables * 16 - power * 16, 2)
  )
  directory <- unlist(lapply(seq_len(n_tables), function(i) {
    c(tags[[i]], checksums[[i]], be(new_offsets[i], 4), be(lengths[i], 4))
  }))
  out <- c(header, directory, unlist(data))

  # 'head' holds the checksum adjustment of the whole file: zero while the
  # file is summed, then 0xB1B0AFBA minus that sum
  head <- which(vapply(tags, identical, logical(1), charToRaw("head")))
  if (length(head) == 1L) {
    at <- new_offsets[head] + 8
    out[at + 1:4] <- raw(4)
    words <- matrix(as.numeric(out), nrow = 4)
    sums <- colSums(words * 256^(3:0))
    total <- 0
    for (chunk in split(sums, ceiling(seq_along(sums) / 100000))) {
      total <- (total + sum(chunk)) %% 2^32
    }
    out[at + 1:4] <- be((0xB1B0AFBA - total) %% 2^32, 4)
  }

  is_cff <- identical(sfnt, charToRaw("OTTO"))
  file <- paste0(dest, if (is_cff) ".otf" else ".ttf")
  writeBin(out, file)
  file
}
