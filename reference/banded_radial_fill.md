# Create a banded concentric pattern fill

Creates a grid pattern consisting of concentric bands of solid colors.
By default, the bands are circular. Use `sides` to produce regular
polygonal bands, `aspect` to stretch, and `angle` to rotate. The bands
span the bounding box of the grob to which the pattern is applied.

## Usage

``` r
banded_radial_fill(
  colors,
  x = 0.5,
  y = 0.5,
  default.units = "npc",
  sides = NULL,
  aspect = 1,
  angle = 0,
  extend = 1,
  weights = NULL,
  group = TRUE,
  colours
)
```

## Arguments

- colors, colours:

  A character vector of colors, ordered from the center outward. Use
  either `colors` or `colours` but not both.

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

- sides:

  Number of polygon sides (integer \>= `3`), or `NULL` for circles or
  ellipses. Values greater than `1000` are treated as `NULL`.

- aspect:

  A positive number specifying the horizontal-to-vertical scaling ratio
  before rotation. A value of `1` produces circles/squares/regular
  polygons, while other values produce elongated shapes like ellipses,
  rectangles, etc. Values greater than `1` stretch the shapes
  horizontally, while values less than `1` stretch vertically.

- angle:

  A number giving the counterclockwise rotation angle of the bands, in
  physical degrees.

- extend:

  A positive numeric multiplier applied to the weight of the outermost
  band. Values greater than `1` increase its relative width, while
  values less than `1` decrease it. This can be useful when clipping to
  an irregular shape leaves too little of the outermost color visible.

- weights:

  An optional positive numeric vector, the same length as `colors`,
  specifying the relative widths of the bands. If `NULL`, the weights
  are equal. The outermost weight is multiplied by `extend`.

- group:

  A boolean passed to
  [`grid::pattern()`](https://rdrr.io/r/grid/patterns.html). If `TRUE`,
  the pattern is relative to the bounding box of all shapes drawn by a
  grob. If `FALSE`, the pattern is relative to each individual shape.

## Value

A `GridPattern` object suitable for use as the `fill` graphical
parameter in [`grid::gpar()`](https://rdrr.io/r/grid/gpar.html).

## Details

For polygonal fills, odd-sided polygons have a vertex at the top, while
even-sided polygons have a horizontal top edge before rotation. All
bands are geometrically similar, sharing the same aspect ratio and
rotation.

Rendering requires a graphics device that supports grid pattern fills
and filled paths. See the notes about this on the
[`grid::pattern()`](https://rdrr.io/r/grid/patterns.html) and
[`grid::fillGrob()`](https://rdrr.io/r/grid/grid.stroke.html) help
pages.

## See also

Other banded fills:
[`banded_linear_fill()`](https://dmuenz.github.io/gridband/reference/banded_linear_fill.md)

## Examples

``` r
# Draw a rectangle filled with concentric circles.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_radial_fill(
      colors = rainbow(6),
      x = 0.3,
      y = 0.7
    )
  )
)


# Draw an irregular shape filled with concentric circles. For examples like
# this, increasing `extend` is usually helpful to make the outermost circle
# more visible. Finding the right value requires trial and error.
grid::grid.newpage()
grid::grid.polygon(
  x = c(0.10, 0.55, 0.90, 0.75, 0.25),
  y = c(0.25, 0.10, 0.45, 0.90, 0.80),
  gp = grid::gpar(
    fill = banded_radial_fill(
      colors = rainbow(6),
      x = 0.3,
      y = 0.7,
      extend = 2.5
    )
  )
)


# Concentric ellipses by changing the aspect ratio. Also change the angle and
# weights.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_radial_fill(
      colors = rainbow(6),
      aspect = 2,
      angle = 30,
      weights = 2 ^ (1:6)
    )
  )
)


# Same example as above but with triangles.
grid::grid.newpage()
grid::grid.rect(
  width = 0.9,
  height = 0.9,
  gp = grid::gpar(
    fill = banded_radial_fill(
      colors = rainbow(6),
      sides = 3,
      aspect = 2,
      angle = 30,
      weights = 2 ^ (1:6)
    )
  )
)
```
