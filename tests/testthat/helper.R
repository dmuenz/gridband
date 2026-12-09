# Helper to draw a banded radial fill.
draw_linear_fill <- function(...) {
  grid::grid.newpage()
  grid::grid.rect(
    gp = grid::gpar(
      fill = banded_linear_fill(...),
      col = NA
    )
  )
}

# Helper to draw a banded radial fill.
draw_radial_fill <- function(...) {
  grid::grid.newpage()
  grid::grid.rect(
    gp = grid::gpar(
      fill = banded_radial_fill(...),
      col = NA
    )
  )
}
