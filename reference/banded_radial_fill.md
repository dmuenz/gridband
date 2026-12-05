# Create a banded radial pattern fill

Creates a grid pattern consisting of concentric circular or elliptical
bands of solid colors. The first color forms the innermost band, and
subsequent colors form bands extending outward from the specified
center.

## Usage

``` r
banded_radial_fill(
  colours,
  x = 0.5,
  y = 0.5,
  default.units = "npc",
  aspect = 1,
  angle = 0,
  extend = 1,
  weights = NULL,
  group = TRUE
)
```

## Arguments

- colours:

  A character vector of colors, ordered from the center outward.

- x, y:

  Numeric values or [`grid::unit()`](https://rdrr.io/r/grid/unit.html)
  objects specifying the center of the concentric bands within the
  pattern bounding box. The center may lie outside the pattern bounding
  box, although some inner bands may then fall entirely outside the
  filled shape.

- default.units:

  A string giving the default units for `x` and `y` when either is
  supplied as a numeric value. See
  [`grid::unit()`](https://rdrr.io/r/grid/unit.html).

- aspect:

  A positive number specifying the ratio of the horizontal to vertical
  semiaxis lengths before rotation. A value of `1` produces circles,
  values greater than `1` produce horizontally elongated ellipses, and
  values less than `1` produce vertically elongated ellipses.

- angle:

  A number giving the counterclockwise rotation angle of the ellipses,
  in physical degrees. Relevant only if `aspect` is not `1`.

- extend:

  A positive number controlling the relative width of the outermost
  band. A value of `1` gives all bands equal radial widths. Values
  greater than `1` make the outermost band wider, with the intervening
  band boundaries redistributed accordingly. For example, `extend = 1.5`
  makes the outermost band 1.5 times its equal-width size. This can be
  useful when clipping to an irregular shape leaves little of the
  outermost color visible.

- weights:

  An optional positive numeric vector specifying the relative radial
  widths of the bands. Must have the same length as `colours`. If
  `NULL`, the bands have equal nominal radial widths, subject to
  `extend`. When supplied, the weights multiply the widths determined by
  `extend`, and the results are normalized to the outer radius.

- group:

  A boolean passed to
  [`grid::pattern()`](https://rdrr.io/r/grid/patterns.html). If `TRUE`,
  the pattern is relative to the bounding box of all shapes drawn by a
  grob. If `FALSE`, the pattern is relative to each individual shape.

## Value

A `GridPattern` object suitable for use as the `fill` graphical
parameter in [`grid::gpar()`](https://rdrr.io/r/grid/gpar.html).

## Details

The outer radius is calculated when the pattern is drawn as the distance
from the specified center to the farthest corner of the pattern bounding
box. This ensures that the outermost band covers the complete bounding
box and, consequently, the complete grob being filled.

## See also

Other banded fills:
[`banded_linear_fill()`](https://dmuenz.github.io/gridband/reference/banded_linear_fill.md)

## Examples

``` r
# Draw a rectangle filled with concentric circles. For rectangles,
# the default `extend = 1` usually works well.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_radial_fill(
      colours = rainbow(6),
      x = 0.3,
      y = 0.7
    )
  )
)


# Draw an irregular shape filled with concentric circles. For non-rectangles,
# increasing `extend` is usually helpful to make the outermost circle more
# visible. Finding the right value requires trial and error.
grid::grid.newpage()
grid::grid.polygon(
  x = c(0.10, 0.55, 0.90, 0.75, 0.25),
  y = c(0.25, 0.10, 0.45, 0.90, 0.80),
  gp = grid::gpar(
    fill = banded_radial_fill(
      colours = rainbow(6),
      x = 0.3,
      y = 0.7,
      extend = 1.75
    )
  )
)


# Example using different aspect ratio, angle, and weights.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_radial_fill(
      colours = rainbow(6),
      aspect = 2,
      angle = 30,
      weights = 2 ^ (1:6)
    )
  )
)
```
