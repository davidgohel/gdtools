## Submission

This version fixes the measure of some fonts, and gives clearer messages for
wrong arguments:

- variable fonts are measured, and kerned, at the weight asked for: bold text
  was measured as regular, about 10% too narrow;
- `font_set()` extracts the face of a font collection ('.ttc') instead of
  copying the whole collection, of which a browser only reads the first face;
- the arguments of the exported functions are checked, with messages that
  name the argument, what was expected and what was received.

'cli' is a new import, used for these messages. It was already installed
with 'systemfonts'. The API does not change.

## Test environments

- local macOS install (R 4.6.1)
- GitHub Actions: macOS (release), Windows (devel, release, oldrel-1),
  Ubuntu (devel, release, oldrel-1)
- R-hub: gcc16 (Fedora 44), nosuggests, valgrind
- win-builder (devel and release)

## R CMD check results

0 errors | 0 warnings | 0 notes

The valgrind check reports leaks, all in fontconfig (through 'systemfonts'),
libxml2, OpenSSL and libcurl, none in gdtools; it reports no invalid read or
write and no use of uninitialised values.

## Reverse dependencies

The 15 reverse dependencies were checked: no new problem.
