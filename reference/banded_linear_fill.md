# Create a banded linear pattern fill

Creates a grid pattern consisting of parallel bands of solid colors. The
bands span the bounding box of the grob to which the pattern is applied
and may be drawn at an arbitrary angle.

## Usage

``` r
banded_linear_fill(
  colors,
  angle = 30,
  extend = 1,
  weights = NULL,
  group = TRUE,
  colours
)
```

## Arguments

- colors, colours:

  A character vector of colors, in the order in which they should appear
  across the pattern. Use either `colors` or `colours` but not both.

- angle:

  A number giving the angle, in degrees, of the direction in which the
  colors progress. An angle of `0` produces vertical bands progressing
  from left to right, while an angle of `90` produces horizontal bands
  progressing from bottom to top.

- extend:

  A positive numeric vector of length one or two controlling the
  relative widths of the first and last bands. A scalar applies to both
  bands; a length-two vector specifies their widths separately. A value
  of `1` gives the corresponding edge band its nominal width. Values
  greater than `1` make it wider, with the interior bands resized
  accordingly. The sum of the two extension factors must be less than
  the number of colors when there are at least three colors. For
  example, `extend = 1.5` makes the edge bands 1.5 times their
  equal-width size. This can be useful at oblique angles, where clipping
  to an arbitrary shape may otherwise leave little of the first and last
  colors visible.

- weights:

  An optional positive numeric vector specifying the relative widths of
  the bands. Must have the same length as `colors`. If `NULL`, the bands
  have equal nominal widths, subject to `extend`. When supplied, the
  weights multiply the widths determined by `extend`, and the results
  are normalized to span the pattern bounding box.

- group:

  A boolean passed to
  [`grid::pattern()`](https://rdrr.io/r/grid/patterns.html). If `TRUE`,
  the pattern is relative to the bounding box of all shapes drawn by a
  grob. If `FALSE`, the pattern is relative to each individual shape.

## Value

A `GridPattern` object suitable for use as the `fill` graphical
parameter in [`grid::gpar()`](https://rdrr.io/r/grid/gpar.html).

## Details

Band widths are defined along the direction in which the colors
progress. With the default `extend = 1`, the complete projected extent
of the pattern bounding box is divided into equal-width bands.

## See also

Other banded fills:
[`banded_radial_fill()`](https://dmuenz.github.io/gridband/reference/banded_radial_fill.md)

## Examples

``` r
# Draw a rectangle filled with parallel bars. For rectangles, the default
# `extend = 1` usually works well.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(fill = banded_linear_fill(rainbow(6)))
)


# Draw an irregular shape filled with parallel bars. For non-rectangles,
# increasing `extend` is usually helpful to make the outermost bars more
# visible. Finding the right value requires trial and error.
grid::grid.newpage()
grid::grid.polygon(
  x = c(0.10, 0.55, 0.90, 0.75, 0.25),
  y = c(0.25, 0.10, 0.45, 0.90, 0.80),
  gp = grid::gpar(fill = banded_linear_fill(rainbow(6), extend = 1.3))
)


# Example using different angle and weights.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_linear_fill(colors = rainbow(6), angle = 0, weights = 1:6)
  )
)
```
