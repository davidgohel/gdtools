# Checks of the arguments of the exported functions. Each message names the
# argument, says what was expected and what was received, as in officer and
# munch. `call` is the frame of the exported function, so that the error is
# reported as raised by it.

# A value as a message shows it: a single number, string or logical is
# shown as such, anything else by its type.
received <- function(x) {
  if ((is.numeric(x) || is.logical(x)) && length(x) == 1L) {
    return(format(x))
  }
  if (is.character(x) && length(x) == 1L) {
    return(encodeString(x, quote = "\""))
  }
  cli::format_inline("{.obj_type_friendly {x}}")
}

abort_input <- function(arg, expected, x, hint = NULL, call) {
  got <- received(x)
  expected <- cli::format_inline(expected)
  cli::cli_abort(
    c(
      "Incorrect input for {.arg {arg}}.",
      "x" = "Expected {expected}, but got {got}.",
      hint
    ),
    call = call
  )
}

# A vector of length 1 or `n`, the length of the strings to measure.
check_length <- function(x, arg, n, call = parent.frame()) {
  if (!length(x) %in% c(1L, n)) {
    cli::cli_abort(
      c(
        "Incorrect length for {.arg {arg}}.",
        "x" = "Expected 1 or {n} value{?s}, one per string, but got {length(x)}."
      ),
      call = call
    )
  }
  invisible(NULL)
}

# Font family names: a character vector without NA.
check_fontname <- function(x, arg = "fontname", call = parent.frame()) {
  if (!is.character(x) || anyNA(x)) {
    abort_input(
      arg, "font family names, a character vector without {.code NA}", x,
      hint = c("i" = "For example {.val sans}, {.val Arial} or {.val Liberation Serif}."),
      call = call
    )
  }
  invisible(NULL)
}

# Font sizes in points: numbers, not negative, without NA.
check_fontsize <- function(x, arg = "fontsize", call = parent.frame()) {
  if (!is.numeric(x) || anyNA(x) || any(x < 0) || any(!is.finite(x))) {
    abort_input(
      arg, "font sizes in points, finite numbers not negative and without {.code NA}",
      x, call = call
    )
  }
  invisible(NULL)
}

# A logical vector without NA, such as `bold`; `single` for a single flag.
check_flag <- function(x, arg, single = FALSE, call = parent.frame()) {
  ok <- is.logical(x) && !anyNA(x) && (!single || length(x) == 1L)
  if (!ok) {
    expected <- if (single) "{.code TRUE} or {.code FALSE}" else
      "a logical vector without {.code NA}"
    abort_input(arg, expected, x, call = call)
  }
  invisible(NULL)
}

# A single string, such as a family name.
check_string <- function(x, arg, call = parent.frame()) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    abort_input(arg, "a single, non-empty string", x, call = call)
  }
  invisible(NULL)
}

# One of a set of values, in place of match.arg(), whose message does not
# name the argument.
check_choice <- function(x, choices, arg, call = parent.frame()) {
  if (!is.character(x) || length(x) != 1L || !x %in% choices) {
    expected <- cli::format_inline("one of {.or {.val {choices}}}")
    abort_input(arg, expected, x, call = call)
  }
  x
}

# Subsets of 'Google Fonts', such as "latin" or "cyrillic": only the subsets
# of the family are downloaded, so a subset is checked against all those of
# 'Google Fonts', to catch a misspelling without refusing the default
# c("latin", "latin-ext") for a family that has no "latin-ext".
check_subset <- function(x, arg = "subset", call = parent.frame()) {
  if (!is.character(x) || !length(x) || anyNA(x)) {
    abort_input(arg, "a character vector, such as {.val latin}", x, call = call)
  }
  known <- unique(unlist(gfonts_summary()$subsets))
  unknown <- setdiff(x, known)
  if (length(unknown)) {
    cli::cli_abort(
      c(
        "Incorrect input for {.arg {arg}}.",
        "x" = "{.val {unknown}} {?is/are} not a subset of 'Google Fonts'.",
        "i" = "Subsets are, for example, {.val latin}, {.val latin-ext}, {.val cyrillic} or {.val greek}."
      ),
      call = call
    )
  }
  invisible(NULL)
}
