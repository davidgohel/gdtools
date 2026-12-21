# Changelog

## gdtools 0.6.1

### issues

- [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  measures a variable font at the weight asked for. A variable font
  holds every weight in one file, and it was read at its default
  instance: bold text was measured as regular, about 10% too narrow,
  where ‘Word’ and ‘ragg’ draw the bold instance (“Hello world” in STIX
  Two Text 11pt bold: 61.15 points, as drawn, instead of 55.23). The
  weight is the one ‘systemfonts’ gives with the file. A file given with
  `fontfile` is still read at its default instance.
- `strings_sizes(kerning = TRUE)` kerns a variable font at the weight
  asked for: the adjustments of its ‘GPOS’ table are varied through the
  item variation store of ‘GDEF’, ‘avar’ included, as the OpenType
  specification describes. They were those of the default instance, up
  to 0.6% of the width in Kefa III bold. The ‘kern’ and ‘kerx’ tables do
  not vary.
- [`font_set()`](https://davidgohel.github.io/gdtools/dev/reference/font_set.md)
  with a font of the system stored in a collection (‘.ttc’, ‘.otc’, as
  Helvetica, Avenir or Menlo on macOS) gives the browser the face
  matched for each of the four styles, extracted as a font file of its
  own. It copied the whole collection four times, and a browser reads
  the first face of a collection only: in a ‘ggiraph’ graphic, bold and
  italic text was drawn as regular, narrower than measured (494.64 px
  instead of 538.92 for “Hello world” in Helvetica bold at 100 px, in
  Chrome). A cache written by an earlier version is written again.

### changes

- Wrong arguments give clear messages.
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md),
  [`font_line_metrics()`](https://davidgohel.github.io/gdtools/dev/reference/font_line_metrics.md),
  [`str_metrics()`](https://davidgohel.github.io/gdtools/dev/reference/str_metrics.md),
  [`font_set()`](https://davidgohel.github.io/gdtools/dev/reference/font_set.md),
  [`font_google()`](https://davidgohel.github.io/gdtools/dev/reference/font_google.md),
  [`font_liberation()`](https://davidgohel.github.io/gdtools/dev/reference/font_liberation.md),
  [`font_family_exists()`](https://davidgohel.github.io/gdtools/dev/reference/font_family_exists.md),
  [`register_gfont()`](https://davidgohel.github.io/gdtools/dev/reference/register_gfont.md),
  [`gfontHtmlDependency()`](https://davidgohel.github.io/gdtools/dev/reference/gfontHtmlDependency.md)
  and
  [`install_gfont_script()`](https://davidgohel.github.io/gdtools/dev/reference/install_gfont_script.md)
  check their arguments, and the message names the argument, what was
  expected and what was received. Before, `strings_sizes(3)` said
  “is.character(x) is not TRUE”, a missing font name an error about
  `family`, an argument the function does not have; a negative or
  missing font size, and vectors whose lengths do not match the strings,
  were accepted without a word. A font family missing from ‘Google
  Fonts’ or from the system says where to check the name.
  [`font_google()`](https://davidgohel.github.io/gdtools/dev/reference/font_google.md)
  checks the name against the list of ‘Google Fonts’ shipped with
  gdtools, as
  [`register_gfont()`](https://davidgohel.github.io/gdtools/dev/reference/register_gfont.md)
  does: a misspelled family is reported by
  [`font_google()`](https://davidgohel.github.io/gdtools/dev/reference/font_google.md),
  where it was only reported later by
  [`font_set()`](https://davidgohel.github.io/gdtools/dev/reference/font_set.md).
  The `name` of
  [`register_liberationsans()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationsans.md),
  [`register_liberationserif()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationserif.md),
  [`register_liberationmono()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationmono.md)
  and
  [`register_stixmath()`](https://davidgohel.github.io/gdtools/dev/reference/register_stixmath.md),
  the `subset` of the ‘Google Fonts’ functions (checked against the
  subsets of ‘Google Fonts’, to catch a misspelling), the `file` of
  [`install_gfont_script()`](https://davidgohel.github.io/gdtools/dev/reference/install_gfont_script.md),
  an infinite font size and the option `GDTOOLS_CACHE_DIR` are checked
  too.
- The list of ‘Google Fonts’ shipped with gdtools is refreshed (1970
  families). ‘cli’ is a new import; it was already installed with
  ‘systemfonts’.
- Documentation of
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  and README: [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) is
  no longer listed among the devices whose rendering matches the
  metrics. Cairo devices round the advance of each glyph, so that the
  drawn text drifts from the measured width as it gets longer, even when
  the font is installed. Metrics are accurate for ‘systemfonts’-based
  devices (ragg, svglite, ggiraph).
- Documentation of
  [`font_set()`](https://davidgohel.github.io/gdtools/dev/reference/font_set.md):
  with ‘ggiraph’, the whole object is passed to
  `girafe(font_set = ...)`; `girafe(fonts = ...)` is no longer
  mentioned.

## gdtools 0.6.0

CRAN release: 2026-11-13

### new features

- The font ‘STIX Two Math’ (version 2.13 b171, SIL Open Font License) is
  shipped with the package, for the layout of equations: new functions
  [`register_stixmath()`](https://davidgohel.github.io/gdtools/dev/reference/register_stixmath.md),
  which registers it with ‘systemfonts’, and
  [`stixmath_file()`](https://davidgohel.github.io/gdtools/dev/reference/stixmath_file.md),
  which returns the path of the file.
- [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  has a new argument `kerning`. With `kerning = TRUE`, the width
  includes the kerning stored in the font file (‘kerx’, ‘GPOS’ or ‘kern’
  tables), as drawn by devices that kern (ragg, svglite, ggiraph,
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html)). The tables
  are read with FreeType, without text shaping and without new
  dependency. Ligatures and contextual kerning are not applied: see the
  section “Kerning” of
  [`?strings_sizes`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md).
  The default, `kerning = FALSE`, keeps the previous values.
- New function
  [`font_line_metrics()`](https://davidgohel.github.io/gdtools/dev/reference/font_line_metrics.md):
  the part of a line of text above its baseline, the part below and the
  distance between the baselines of two lines in single spacing, read
  from the ‘OS/2’ and ‘hhea’ tables of the font file, with the rule of
  ‘Microsoft Word’. They depend on the font only, unlike the ascent and
  descent of
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md),
  which are those of the ink of a string.

## gdtools 0.5.3

CRAN release: 2026-11-05

### internals

- [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md),
  [`str_metrics()`](https://davidgohel.github.io/gdtools/dev/reference/str_metrics.md)
  and
  [`m_str_extents()`](https://davidgohel.github.io/gdtools/dev/reference/m_str_extents.md)
  no longer use Cairo. The metrics are read with FreeType from the font
  file, without scaling or hinting: the width is the sum of the glyph
  advances of the ‘hmtx’ table and the ascent and descent are those of
  the box enclosing the ink of the glyphs. The values are unchanged and
  only depend on the font file, so the same file gives the same values
  on every platform.
- When the font file found by ‘systemfonts’ cannot be read, a warning is
  issued and the default sans-serif font is used.
- `str_metrics(NA)` now returns `NA` metrics, as
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  does, instead of measuring the string `"NA"`.
- Cairo is no longer a system requirement: gdtools only needs FreeType
  (`SystemRequirements: freetype2`). On Windows, FreeType comes from
  Rtools, or from the r-windows bundles for older R versions, as for
  ‘systemfonts’.
- [`version_cairo()`](https://davidgohel.github.io/gdtools/dev/reference/version_cairo.md)
  is deprecated and returns `NULL`.
- [`match_family()`](https://davidgohel.github.io/gdtools/dev/reference/match_family.md)
  is deprecated, use
  [`systemfonts::match_fonts()`](https://systemfonts.r-lib.org/reference/match_fonts.html)
  instead.
- `set_dummy_conf()`, deprecated since version 0.4.4 and without any
  effect, is removed.
- The minimum version of ‘Rcpp’ is now 0.12.16: version 0.12.12 cannot
  be installed with R \>= 4.0.0
  ([\#58](https://github.com/davidgohel/gdtools/issues/58)).

## gdtools 0.5.2

CRAN release: 2026-10-15

### issues

- The list of system fonts is now read once per R session, as reading it
  is slow when many fonts are installed:
  [`font_family_exists()`](https://davidgohel.github.io/gdtools/dev/reference/font_family_exists.md),
  [`sys_fonts()`](https://davidgohel.github.io/gdtools/dev/reference/sys_fonts.md),
  [`font_set_liberation()`](https://davidgohel.github.io/gdtools/dev/reference/font_set_liberation.md)
  and
  [`font_set_auto()`](https://davidgohel.github.io/gdtools/dev/reference/font_set_auto.md)
  no longer list all the installed fonts on each call
  ([\#84](https://github.com/davidgohel/gdtools/issues/84)). Fonts
  registered during the session are still found; new function
  [`sys_fonts_reset()`](https://davidgohel.github.io/gdtools/dev/reference/sys_fonts_reset.md)
  refreshes the list after a font is installed on the system.
- [`m_str_extents()`](https://davidgohel.github.io/gdtools/dev/reference/m_str_extents.md)
  is deprecated, use
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  instead.
- The unused argument `debug` of
  [`match_family()`](https://davidgohel.github.io/gdtools/dev/reference/match_family.md)
  is removed.

## gdtools 0.5.1

CRAN release: 2026-05-25

### issues

- font cache helpers now raise an explicit error when the cache
  directory cannot be created (e.g. unwritable parent), instead of
  showing a confusing [`file.copy()`](https://rdrr.io/r/base/files.html)
  error ([\#82](https://github.com/davidgohel/gdtools/issues/82)).

## gdtools 0.5.0

CRAN release: 2026-02-09

### New features

- New font management API:
  [`font_set()`](https://davidgohel.github.io/gdtools/dev/reference/font_set.md),
  [`font_set_liberation()`](https://davidgohel.github.io/gdtools/dev/reference/font_set_liberation.md),
  and
  [`font_set_auto()`](https://davidgohel.github.io/gdtools/dev/reference/font_set_auto.md)
  provide a unified way to configure font aliases, register fonts with
  ‘systemfonts’, and generate ‘htmlDependency’ objects in a single step.
  Helper functions
  [`font_google()`](https://davidgohel.github.io/gdtools/dev/reference/font_google.md)
  and
  [`font_liberation()`](https://davidgohel.github.io/gdtools/dev/reference/font_liberation.md)
  declare individual font sources.

### changes

- [`register_liberationsans()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationsans.md),
  [`register_liberationserif()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationserif.md)
  and
  [`register_liberationmono()`](https://davidgohel.github.io/gdtools/dev/reference/register_liberationmono.md)
  gain a `name` parameter to register Liberation fonts under a custom
  family name (e.g. `"sans"`, `"serif"`, `"mono"`). Default values are
  unchanged.
- remove unused `str_extents()`.
- remove C++ exported interface as no package uses `LinkingTo: gdtools`
  anymore.

### issues

- fix face mapping in
  [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md):
  italic text was incorrectly measured as bold-italic (face 4 instead of
  face 3).
- [`strings_sizes()`](https://davidgohel.github.io/gdtools/dev/reference/strings_sizes.md)
  now re-uses Cairo text measurement instead of
  [`systemfonts::string_metrics_dev()`](https://systemfonts.r-lib.org/reference/string_metrics_dev.html).
  Callers no longer need a ragg device open for accurate metrics. The
  measurements are accurate for devices that use Cairo or ‘systemfonts’
  (ragg, svglite, ggiraph,
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html), …).

## gdtools 0.4.4

CRAN release: 2025-10-06

- add tools to use fonts ‘Liberation Serif’ and ‘Liberation Mono’.
- deprecate `set_dummy_conf()` that should be removed from the package
  in a later version.
- remove `raster_*` functions not used anymore

## gdtools 0.4.2

CRAN release: 2025-03-27

- Windows: use cairo from Rtools if available on recent R versions

## gdtools 0.4.1

CRAN release: 2024-11-04

- specify systemfonts version should be 1.1.0
  ([\#71](https://github.com/davidgohel/gdtools/issues/71))

## gdtools 0.4.0

CRAN release: 2024-08-28

### Changes

- Move ‘gfonts’ and ‘curl’ in ‘Suggests’ dependencies so that it can be
  used with ‘webR’.

## gdtools 0.3.7

CRAN release: 2024-03-05

### Issues

- fix htmlDependancy for Liberation Sans

## gdtools 0.3.6

CRAN release: 2024-02-22

### Changes

- update ‘Google Fonts’ font database

## gdtools 0.3.5

CRAN release: 2023-12-09

### Issues

- fix -Wformat-security issue under r-devel

### New features

- [`install_gfont_script()`](https://davidgohel.github.io/gdtools/dev/reference/install_gfont_script.md)
  can now directly generate a script file ready to be executed to
  install a ‘Google Font’, use argument `file`.

## gdtools 0.3.4

CRAN release: 2023-10-15

### Changes

- update to libcairo 1.18
- use dontrun macro to avoid CRAN errors

## gdtools 0.3.3

CRAN release: 2023-03-27

### Issues

- no more calls to
  [`gfonts::get_all_fonts()`](https://dreamrs.github.io/gfonts/reference/get_all_fonts.html).
  This should enable usage for those with no access to website used by
  ‘gfonts’.

## gdtools 0.3.2

CRAN release: 2023-03-13

### New features

- new function
  [`installed_gfonts()`](https://davidgohel.github.io/gdtools/dev/reference/installed_gfonts.md)
  to list installed font from ‘Google’

## gdtools 0.3.1

CRAN release: 2023-02-17

### New features

- add ‘liberation-sans’ for having a fallback when off-line

## gdtools 0.3.0

CRAN release: 2023-01-15

### New features

- The package now allows to download and work with Google Fonts thanks
  to the ‘gfonts’ and ‘systemfonts’ package. This is very useful for
  managing fonts with graphics produced with ‘ragg’, ‘svglite’ and
  ‘ggiraph’ but also with ‘flextable’ tables. Finally, it is possible to
  easily embed these fonts in HTML documents.

## gdtools 0.2.4

CRAN release: 2022-02-14

- Windows: add support for ucrt toolchains

## gdtools 0.2.3

CRAN release: 2021-01-06

- fixes for configure script for M1 mac and solaris

## gdtools 0.2.2

CRAN release: 2020-04-03

- Small tweaks for configure script

## gdtools 0.2.1

CRAN release: 2019-10-14

### issues

- Change font_family_exists so that it only check a family exists in
  family column returned by systemfonts::system_fonts()
- fix a memory leak

## gdtools 0.2.0

CRAN release: 2019-09-03

- refactor - package is now using package systemfonts instead of using
  fontconfig to locate fonts file

## gdtools 0.1.9

CRAN release: 2019-06-18

- keep locale intact when using various gdtools functions (fix
  [\#51](https://github.com/davidgohel/gdtools/issues/51))
- Reuse magick FONTCONFIG_PATH if exists

## gdtools 0.1.8

CRAN release: 2019-04-02

- Windows: update cairo stack to rwinlib/cairo v1.15.10

## gdtools 0.1.6

CRAN release: 2017-09-01

- update with Rcpp 0.12.12
- new function `glyphs_match` to test whether glyphs in strings are all
  existing in a font table or not.

## gdtools 0.1.5

CRAN release: 2017-08-08

- increase tolerance in font metrics unit-tests as new version of
  freetype is slightly changing returned extents.

## gdtools 0.1.4

CRAN release: 2017-03-17

- New file src/registerDynamicSymbol.c to correctly register provided
  routines
- a cleanup file to delete src/Makevars when package has been built

## gdtools 0.1.3

CRAN release: 2016-11-11

- Add set_dummy_conf() and unset_dummy_conf() to set a minimalistic
  Fontconfig configuration. Useful to speed up cache building on
  Appveyor or CRAN.
- skip tests that need fontquiver when not installed.

## gdtools 0.1.2

CRAN release: 2016-11-06

- Fix a crash on some Linux platforms (hadley/svglite#80)

## gdtools 0.1.1

CRAN release: 2016-11-01

### updates

- examples from sys_fonts and match_family are marked as donttest as
  their first run can be slow if no font caches are existing.

## gdtools 0.1.0

### new functions

- sys_fonts: get system fonts details.
- font_family_exists: test if a given font family name can be matched
  exactly
- match_family: find best family match for a given Fontconfig pattern
- match_font: returns font information for a given Fontconfig pattern
- base64_string_export: encode a string in base64
- version_cairo: runtime version of the Cairo library
- version_freetype: runtime version of the FreeType library
- version_fontconfig: compile-time version of the Fontconfig library

### updates

- CONFIGURE file has been updated with Homebrew new repo (Jeroen Ooms)
- GPL-3 license file has been added
- CairoContext now uses Fontconfig to find system fonts
- CairoContext now supports user-defined font files

## gdtools 0.0.7

CRAN release: 2016-02-16

- Fix to let OS X Snow Leopard produce binaries (Jeroen Ooms)

## gdtools 0.0.6

CRAN release: 2015-11-25

- Fix to prevent OSX CRAN builder from linking against old libs in
  /usr/local/lib (Jeroen Ooms)

## gdtools 0.0.5

CRAN release: 2015-11-12

- new function raster_write to write raster object to a png file
- usage of testthat

## gdtools 0.0.4

CRAN release: 2015-10-28

- Fix for Mavericks CRAN builder (Jeroen Ooms)
- Fix for solaris CRAN builder (Jeroen Ooms)
