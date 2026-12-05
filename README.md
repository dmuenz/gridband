

<!-- README.md is generated from README.qmd. Please edit only the qmd file. -->

<!-- Use `devtools::build_readme()` to render README.qmd into README.md. -->

# gridband <img src="man/figures/logo.png" align="right" height="150" alt="" />

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**gridband** provides banded linear and radial fill patterns for R’s
**grid** graphics. Linear bands with `banded_linear_fill()` can tilt
across a shape; radial bands with `banded_radial_fill()` radiate from a
chosen center.

- **`banded_linear_fill()`:** supports rotation (`angle`), custom band
  widths (`weights`), and control over the outer bands (`extend`).
- **`banded_radial_fill()`:** supports custom centers (`x`, `y`),
  elliptical shapes (`aspect`), rotation (`angle`), band widths
  (`weights`), and control over the outer bands (`extend`).

Use these banded fill patterns with grid grobs, in the `fill` parameter
in `grid::gpar()`, to create beautiful patterns.

## Installation

You can install the development version of **gridband** like so:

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

</table>

## Even more examples!

Each of these examples combines linear and radial fills in a single
figure.

``` r
# Interference pattern
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colours = c("#14213D", "#4361EE", "#4CC9F0"),
      angle = 45
    ),
    col = NA
  )
)

grid.circle(
  gp = gpar(
    fill = banded_radial_fill(
      colours = c("#FFBE0BA6", "#FB5607A6", "#FF006EA6", "#8338ECA6")
    ),
    col = NA
  )
)


# Solar flare
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_radial_fill(
      colours = c("#FFBE0B", "#FB5607", "#FF006E", "#8338EC"),
      x = 0.25, y = 0.75
    ),
    col = NA
  )
)

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colours = c("#00F5D466", "#00BBF966", "#9B5DE566"),
      angle = -35
    ),
    col = NA
  )
)


# Double exposure
grid.newpage()

grid.roundrect(
  r = unit(0.12, "snpc"),
  gp = gpar(
    fill = banded_linear_fill(
      colours = c("#F72585", "#B5179E", "#7209B7", "#3A0CA3"),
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
      colours = c("#FFBE0BB3", "#FB5607B3", "#FF006EB3", "#8338ECB3")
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
