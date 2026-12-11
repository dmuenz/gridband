

<!-- README.md is generated from README.qmd. Please edit only the qmd file. -->

<!-- Use `devtools::build_readme()` to render README.qmd into README.md. -->

# gridband <img src="man/figures/logo.png" align="right" height="150" alt="" />

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/dmuenz/gridband/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/dmuenz/gridband/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/dmuenz/gridband/graph/badge.svg)](https://app.codecov.io/gh/dmuenz/gridband)
<!-- badges: end -->

**gridband** provides banded linear and radial fill patterns for R’s
**grid** graphics. Linear bands with `banded_linear_fill()` can tilt
across a shape; radial bands with `banded_radial_fill()` radiate from a
chosen center.

- `banded_linear_fill()`: supports rotation (`angle`) and custom band
  widths (`weights` and `extend`).
- `banded_radial_fill()`: supports circular or polygonal shapes
  (`sides`), aspect ratios (`aspect`), center location (`x`, `y`),
  rotation (`angle`), and band widths (`weights` and `extend`).

Use these banded fill patterns with grid grobs, in the `fill` parameter
in `grid::gpar()`, to create beautiful patterns.

## Installation

Install the released version of **gridband** from CRAN:

``` r
install.packages("gridband")
```

Or install the development version from GitHub with:

``` r
# install.packages("pak")
pak::pak("dmuenz/gridband")
```

## Examples

Here’s a collection of graphic tiles.

``` r
library(grid)
library(gridband)

palette <- c("#14213D", "#FCA311", "#E5E5E5", "#E63946", "#2A9D8F")

fills <- list(
  banded_linear_fill(colors = palette, angle = 35),
  banded_linear_fill(colors = rev(palette), angle = -45),
  banded_linear_fill(
    colors = c("#F72585", "#7209B7", "#3A0CA3", "#4CC9F0"),
    angle = 0
  ),

  banded_radial_fill(colors = palette),
  banded_radial_fill(
    colors = c("#03045E", "#0077B6", "#00B4D8", "#90E0EF"),
    aspect = 0.6, angle = 30
  ),
  banded_radial_fill(
    colors = c("#FFBE0B", "#FB5607", "#FF006E", "#8338EC"),
    x = 0.2, y = 0.8
  ),

  banded_radial_fill(
    colors = c("#FF006E", "#FB5607", "#FFBE0B", "#3A86FF"),
    sides = 3, angle = 90, extend = 0.9
  ),
  banded_radial_fill(
    colors = c("#0B132B", "#1C2541", "#3A506B", "#5BC0BE", "#6FFFE9"),
    sides = 5, angle = 18
  ),
  banded_radial_fill(
    colors = c("#2D00F7", "#6A00F4", "#8900F2", "#BC00DD", "#F20089"),
    sides = 6, angle = 30
  )
)

for (fill in fills) {
  grid.newpage()
  grid.roundrect(
    r = unit(0.12, "snpc"),
    gp = gpar(fill = fill, col = NA)
  )
}
```

<table>

<tr>

<td>

<img src="man/figures/README-fig-simple-gallery-1.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-2.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-3.png" width="200">
</td>

</tr>

<tr>

<td>

<img src="man/figures/README-fig-simple-gallery-4.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-5.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-6.png" width="200">
</td>

</tr>

<tr>

<td>

<img src="man/figures/README-fig-simple-gallery-7.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-8.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-simple-gallery-9.png" width="200">
</td>

</tr>

</table>

## Even more examples!

Each of these examples combines linear and radial fills in a single
figure.

``` r
# Double exposure
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colors = c("#F72585", "#B5179E", "#7209B7", "#3A0CA3"),
      angle = 30
    ),
    col = NA
  )
)

grid.circle(
  x = 0.7, y = 0.5,
  r = 0.5,
  gp = gpar(
    fill = banded_radial_fill(
      colors = c("#FFBE0BB3", "#FB5607B3", "#FF006EB3", "#8338ECB3")
    ),
    col = NA
  )
)

# Prism
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colors = c("#03045E", "#0077B6", "#00B4D8", "#90E0EF"),
      angle = 45
    ),
    col = NA
  )
)

grid.circle(
  r = 0.48,
  gp = gpar(
    fill = banded_radial_fill(
      colors = c("#FFBE0BB3", "#FB5607B3", "#FF006EB3", "#8338ECB3"),
      sides = 3,
      angle = 90
    ),
    col = NA
  )
)

# Kaleidoscope
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colors = c("#240046", "#5A189A", "#9D4EDD", "#E0AAFF"),
      angle = 60
    ),
    col = NA
  )
)

grid.circle(
  x = 0.4, y = 0.55,
  r = 0.48,
  gp = gpar(
    fill = banded_radial_fill(
      colors = c("#FFBE0B99", "#FB560799", "#FF006E99"),
      sides = 6,
      angle = 30
    ),
    col = NA
  )
)

grid.circle(
  x = 0.65, y = 0.4,
  r = 0.38,
  gp = gpar(
    fill = banded_radial_fill(
      colors = c("#00F5D499", "#00BBF999", "#F15BB599"),
      sides = 3,
      angle = -20
    ),
    col = NA
  )
)
```

<table>

<tr>

<td>

<img src="man/figures/README-fig-combo-gallery-1.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-combo-gallery-2.png" width="200">
</td>

<td>

<img src="man/figures/README-fig-combo-gallery-3.png" width="200">
</td>

</tr>

</table>

## Acknowledgments

Portions of this package’s code were developed with assistance from a
large language model (LLM). All code was reviewed and refined by the
package author.
