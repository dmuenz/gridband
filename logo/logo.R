hex_logo <- function() {
  # coordinates of a regular hexagon with a vertex on top
  theta <- seq(1.5 * pi, -0.5 * pi, length.out = 7)
  hex <- data.frame(
    x = cos(theta),
    y = sin(theta)
  )

  # distance from hexagon's center (0, 0) to right edge, equal to cos(pi / 6)
  x.max <- max(hex$x)

  grid::grid.newpage()

  # setup viewport with fixed aspect ratio
  grid::viewport(
    width = grid::unit(1, "npc"),
    height = grid::unit(1, "npc"),
    xscale = c(-1, 1) * x.max,
    yscale = c(-1, 1)
  ) |>
    grid::pushViewport()

  draw_hexagon <- function(expand = 0, ...) {
    grid::grid.draw(ggforce::shapeGrob(
      hex$x,
      hex$y,
      default.units = "native",
      expand = expand,
      radius = 0.1,
      gp = grid::gpar(...)
    ))
  }

  outline_color <- "#263238"

  draw_hexagon(fill = outline_color, lwd = 0)
  draw_hexagon(expand = grid::unit(-0.5, "mm"), fill = "white")

  inner_hex_expand <- -0.1

  draw_hexagon(
    expand = inner_hex_expand,
    fill = gridband::banded_linear_fill(
      colours = c("#E76F51", "#E9A23B", "#A7C957", "#45B5A5", "#6099BB", "#B181D5"),
      angle = -45,
      extend = 1.5
    ),
    col = NA
  )

  draw_hexagon(
    expand = inner_hex_expand,
    fill = gridband::banded_radial_fill(
      colours = c("#E76F51", NA, "#34495E"),
      weights = c(0.7, 1.1, 1)
    ),
    col = "black",
    lwd = 2
  )

  t <- seq(0, 2 * pi, length.out = 100)
  r <- 0.56

  text <- geomtextpath::textpathGrob(
    label = c("g\u200Ar\u200Ai\u200Ad", "band"),
    x = c(sin(t), sin(t)) * r,
    y = c(-cos(t), cos(t)) * r,
    default.units = "native",
    id = rep(1:2, each = length(t)),
    vjust = c(0.6, 0.7),
    hjust = 0.5,
    gp_text = grid::gpar(
      fontsize = 48,
      fontfamily = "Arial",
      fontface = "bold",
      col = "#263238"
    ),
    gp_path = grid::gpar(lty = 0)
  )

  outlined <- grid::grobTree(
    grid::strokeGrob(
      text,
      gp = grid::gpar(col = "white", lwd = 1)
    ),
    text
  )

  grid::grid.draw(text)
}

ragg::agg_png(width = 433, height = 500, res = 150,
              filename = "logo/logo.png", background = "transparent")
hex_logo()
dev.off()

plotpeek::peek("logo/logo.png", border = "grey")

# make favicons for pkgdown site, but we don't need SVG or manifest files
pkgdown::build_favicons(overwrite = TRUE)
fs::file_delete("pkgdown/favicon/favicon.svg")
fs::file_delete(list.files("pkgdown/favicon", "manifest", full.names = TRUE))

# compress pkgdown favicon PNGs
tinyimg::tinypng(
  c(
    "logo/logo.png",
    list.files("pkgdown/favicon", "\\.png$", full.names = TRUE)
  ),
  output = identity,
  level = 6L,
  alpha = TRUE,
  lossy = 2.3
)

# copy logo so README can use it
fs::file_copy("logo/logo.png", "man/figures/", overwrite = TRUE)
