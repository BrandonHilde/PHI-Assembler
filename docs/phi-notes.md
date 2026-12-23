# Notes on PHI, from writing this

## A class's `str` that grows is slow once it's long (2026-12-22, phi 1.2.1)

`phiasm --all-errors` took 6.4 s to report 8,000 mistakes. The messages were put together in a class's
variable, `text++ file ':' line ': error: ' what '\n';`. Alone in a program, built for macOS on an arm64 Mac,
appending a line of about 117 letters each time, or one text of 51:

| `text` is | values in each `++` | 4,000 times | 8,000 times |
|---|---|---|---|
| a method's own | 1 | 0.0025 s | 0.0025 s |
| a method's own | 6 | 0.0025 s | 0.0029 s |
| a class's | 1 | 0.12 s | 0.47 s |
| a class's | 6 | 1.61 s | 6.44 s |

Twice as many take four times as long for a class's, and each value adds to it. PHI's docs/language.md says
why, under "Building a `str`": a text ends at a zero and has no length beside it, a method remembers how long
its own `str` is, and a class's "is measured each time". So this is as written down, but it's easy to miss.

What to do: build long text in a method's own `str`, or in a `u8` array (`text++ c;`), as `report.phi`
does now: 8,000 mistakes take 0.03 s. What PHI could do: measure a class's `str` once for each statement and
not once for each value, which would make the last row like the one above it.
