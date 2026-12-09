# Wrapper around vdiffr::expect_doppelganger that uses a more recent version of
# svglite with support for grid's tiling patterns.
expect_doppelganger <- function(title, fig) {
  testthat::skip_if_not_installed("vdiffr")
  testthat::skip_if_not_installed("svglite")

  vdiffr::expect_doppelganger(
    title,
    fig,
    writer = write_svg
  )
}

write_svg <- function(plot, file, title = "") {
  svglite::svglite(file, width = 4, height = 4)
  on.exit(grDevices::dev.off())
  plot()
}
