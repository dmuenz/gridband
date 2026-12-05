

<!-- README.md is generated from README.qmd. Please edit only the qmd file. -->

<!-- Use `devtools::build_readme()` to render README.qmd into README.md. -->

# gridband <img src="man/figures/logo.png" align="right" height="150" alt="" />

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**gridband** provides linear and radial band patterns for R’s **grid**
graphics.

## Installation

You can install the development version of **gridband** like so:

``` r
# install.packages("pak")
pak::pak("dmuenz/gridband")
```

## Examples

Here’s a collection of graphic tiles. Linear bands with
`banded_linear_fill()` can tilt across a shape; radial bands with
`banded_radial_fill()` radiate from a chosen center.

``` r
library(grid)
library(gridband)

palette <- c("#14213D", "#FCA311", "#E5E5E5", "#E63946", "#2A9D8F")

fills <- list(
  banded_linear_fill(colours = palette, angle = 35),
  banded_linear_fill(colours = rev(palette), angle = -45),
  banded_linear_fill(
    colours = c("#F72585", "#7209B7", "#3A0CA3", "#4CC9F0"),
    angle = 0
  ),
  banded_radial_fill(colours = palette),
  banded_radial_fill(
    colours = c("#03045E", "#0077B6", "#00B4D8", "#90E0EF"),
    aspect = 0.6, angle = 30
  ),
  banded_radial_fill(
    colours = c("#FFBE0B", "#FB5607", "#FF006E", "#8338EC"),
    x = 0.2, y = 0.8
  )
)

for (fill in fills) {
  grid::grid.newpage()
  grid::grid.roundrect(
    width = 0.88,
    height = 0.82,
    r = grid::unit(0.12, "snpc"),
    gp = grid::gpar(fill = fill, col = NA)
  )
}
```

<div id="fig-gallery-1">

<img src="man/figures/README-fig-gallery-1.png" id="fig-gallery-1" />

Figure 1

</div>

<div id="fig-gallery-2">

<img src="man/figures/README-fig-gallery-2.png" id="fig-gallery-2" />

Figure 2

</div>

<div id="fig-gallery-3">

<img src="man/figures/README-fig-gallery-3.png" id="fig-gallery-3" />

Figure 3

</div>

<div id="fig-gallery-4">

<img src="man/figures/README-fig-gallery-4.png" id="fig-gallery-4" />

Figure 4

</div>

<div id="fig-gallery-5">

<img src="man/figures/README-fig-gallery-5.png" id="fig-gallery-5" />

Figure 5

</div>

<div id="fig-gallery-6">

<img src="man/figures/README-fig-gallery-6.png" id="fig-gallery-6" />

Figure 6

</div>

Use these banded fill patterns with grid grobs, in the `fill` graphical
parameter in `grid::gpar()`, to create beautiful patterns.

- **`banded_linear_fill()`:** supports rotation (`angle`), custom band
  widths (`weights`), and control over the outer bands (`extend`).
- **`banded_radial_fill()`:** supports custom centers (`x`, `y`),
  elliptical shapes (`aspect`), rotation (`angle`), band widths
  (`weights`), and control over the outer bands (`extend`).

## Acknowledgments

Portions of this package’s code were developed with assistance from a
large language model (LLM). All code was reviewed and refined by the
package author.
