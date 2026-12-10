# Create a banded linear pattern fill

Creates a grid pattern consisting of parallel bands of solid colors. The
bands span the bounding box of the grob to which the pattern is applied
and may be drawn at an arbitrary angle.

## Usage

``` r
banded_linear_fill(
  colors,
  angle = 0,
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

  A positive numeric multiplier applied to the weights of the two
  outermost bands. A length-2 vector can be used to control each end
  separately. Values greater than `1` increase the relative band widths,
  while values less than `1` decrease them. This can be useful when
  clipping to an irregular shape leaves too little of the outermost
  colors visible.

- weights:

  An optional positive numeric vector, the same length as `colors`,
  specifying the relative widths of the bands. If `NULL`, the weights
  are equal. The two outermost weights are multiplied by `extend`.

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
progress. By default, the complete projected extent of the pattern
bounding box is divided into equal-width bands.

Rendering requires a graphics device that supports grid pattern fills.
See the note about this on the
[`grid::pattern()`](https://rdrr.io/r/grid/patterns.html) help page.

## See also

Other banded fills:
[`banded_radial_fill()`](https://dmuenz.github.io/gridband/reference/banded_radial_fill.md)

## Examples

``` r
# Draw a rectangle filled with parallel bands.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(fill = banded_linear_fill(rainbow(6)))
)


# Draw an irregular shape filled with angled parallel bars. In examples like
# this, increasing `extend` is usually helpful to make the outermost bars
# more visible. Finding the right value requires trial and error.
grid::grid.newpage()
grid::grid.polygon(
  x = c(0.10, 0.55, 0.90, 0.75, 0.25),
  y = c(0.25, 0.10, 0.45, 0.90, 0.80),
  gp = grid::gpar(fill = banded_linear_fill(
    colors = rainbow(6), angle = 30, extend = c(1.3, 2)
  ))
)


# Example using different weights.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_linear_fill(colors = rainbow(6), weights = 1:6)
  )
)
```
