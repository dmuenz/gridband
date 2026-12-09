# Visual validation for banded_radial_fill().

test_that("circular bands render correctly", {
  expect_doppelganger(
    "radial - circles",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue")
    )
  )
})

test_that("elliptical bands render correctly", {
  expect_doppelganger(
    "radial - circles stretched horizontal",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      aspect = 2
    )
  )

  expect_doppelganger(
    "radial - circles stretched vertical",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      aspect = 0.5
    )
  )
})

test_that("rotated elliptical bands render correctly", {
  expect_doppelganger(
    "radial - circles stretched vertical and rotated",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      aspect = 0.5,
      angle = 45
    )
  )
})

test_that("polygonal bands render correctly", {
  expect_doppelganger(
    "radial - triangles",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      sides = 3
    )
  )

  expect_doppelganger(
    "radial - squares",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      sides = 4
    )
  )

  expect_doppelganger(
    "radial - hexagons",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      sides = 6
    )
  )
})

test_that("rotated polygonal bands render correctly", {
  expect_doppelganger(
    "radial - squares rotated",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      sides = 4,
      angle = 45
    )
  )

  expect_doppelganger(
    "radial - pentagons stretched vertical and rotated",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      sides = 5,
      aspect = 0.6,
      angle = 30
    )
  )
})

test_that("unequal band weights render correctly", {
  expect_doppelganger(
    "radial - circles with unequal weights",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      weights = c(1, 2, 3)
    )
  )
})

test_that("extended bands render correctly", {
  expect_doppelganger(
    "radial - circles with extended outer band",
    function() draw_radial_fill(
      colors = c("red", "yellow", "blue"),
      extend = 2
    )
  )
})

test_that("transparent bands render correctly", {
  expect_doppelganger(
    "radial - circles with transparent bands",
    function() draw_radial_fill(
      colors = c("#FF000080", "#00FF0080", "#0000FF80")
    )
  )

  expect_doppelganger(
    "radial - circles with transparent middle band",
    function() draw_radial_fill(
      colors = c("red", "transparent", "blue")
    )
  )
})

test_that("single-color fill renders correctly", {
  expect_doppelganger(
    "radial - circle - single color",
    function() draw_radial_fill(
      colors = "red"
    )
  )
})

test_that("combined parameters render correctly", {
  expect_doppelganger(
    "radial - hexagons - combined parameters",
    function() draw_radial_fill(
      colors = c("#264653", "#2A9D8F", "#E9C46A", "#E76F51"),
      x = 0.6,
      y = 0.4,
      weights = c(1, 2, 1, 3),
      aspect = 0.65,
      angle = 30,
      sides = 6,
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
        fill = banded_radial_fill(
          colors = c("red", "yellow", "blue"),
          group = group
        ),
        col = NA
      )
    )
  }

  expect_doppelganger(
    "radial - circles grouped",
    function() draw(TRUE)
  )

  expect_doppelganger(
    "radial - circles ungrouped",
    function() draw(FALSE)
  )
})

test_that("radial bands fill irregular shape", {
  expect_doppelganger(
    "radial - irregular",
    function() {
      grid::grid.newpage()
      grid::grid.polygon(
        x = c(0.10, 0.55, 0.90, 0.75, 0.25, 0.50),
        y = c(0.25, 0.10, 0.45, 0.90, 0.80, 0.50),
        gp = grid::gpar(
          fill = banded_radial_fill(colors = c("red", "yellow", "blue"))
        )
      )
    }
  )
})
