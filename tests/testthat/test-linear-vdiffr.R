# Visual validation for banded_linear_fill().

test_that("linear bands render correctly", {
  expect_doppelganger(
    "linear",
    function() draw_linear_fill(
      colors = c("red", "yellow", "blue")
    )
  )
})

test_that("rotated linear bands render correctly", {
  expect_doppelganger(
    "linear - rotated",
    function() draw_linear_fill(
      colors = c("red", "yellow", "blue"),
      angle = 45
    )
  )
})

test_that("unequal band weights render correctly", {
  expect_doppelganger(
    "linear - unequal weights",
    function() draw_linear_fill(
      colors = c("red", "yellow", "blue"),
      weights = c(1, 2, 3)
    )
  )
})

test_that("extended bands render correctly", {
  expect_doppelganger(
    "linear - extended outer bands",
    function() draw_linear_fill(
      colors = c("red", "yellow", "blue"),
      extend = 2
    )
  )
})

test_that("transparent bands render correctly", {
  expect_doppelganger(
    "linear - transparent bands",
    function() draw_linear_fill(
      colors = c("#FF000080", "#00FF0080", "#0000FF80")
    )
  )

  expect_doppelganger(
    "linear - transparent middle band",
    function() draw_linear_fill(
      colors = c("red", "transparent", "blue")
    )
  )
})

test_that("single-color fill renders correctly", {
  expect_doppelganger(
    "linear - single color",
    function() draw_linear_fill(
      colors = "red"
    )
  )
})

test_that("combined parameters render correctly", {
  expect_doppelganger(
    "linear - combined parameters",
    function() draw_linear_fill(
      colors = c("#264653", "#2A9D8F", "#E9C46A", "#E76F51"),
      weights = c(1, 2, 1, 3),
      angle = 30,
      extend = 0.5
    )
  )
})

test_that("group controls pattern sharing", {
  draw <- function(group) {
    grid::grid.newpage()
    grid::grid.rect(
      x = c(0.25, 0.7),
      y = c(0.5, 0.5),
      width = c(0.3, 0.4),
      height = c(0.3, 0.7),
      gp = grid::gpar(
        fill = banded_linear_fill(
          colors = c("red", "yellow", "blue"),
          angle = 30,
          group = group
        ),
        col = NA
      )
    )
  }

  expect_doppelganger(
    "linear - grouped",
    function() draw(TRUE)
  )

  expect_doppelganger(
    "linear - ungrouped",
    function() draw(FALSE)
  )
})

test_that("linear bands fill irregular shape", {
  expect_doppelganger(
    "linear - irregular",
    function() {
      grid::grid.newpage()
      grid::grid.polygon(
        x = c(0.10, 0.55, 0.90, 0.75, 0.25, 0.50),
        y = c(0.25, 0.10, 0.45, 0.90, 0.80, 0.50),
        gp = grid::gpar(
          fill = banded_linear_fill(colors = c("red", "yellow", "blue"))
        )
      )
    }
  )
})
