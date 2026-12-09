# Parameter validation for banded_linear_fill().

test_that("colors/colours is validated", {
  f <- banded_linear_fill

  expect_no_error(f(colors = "red"))
  expect_no_error(f(colors = c("red", "blue")))
  expect_no_error(f(colors = c("#FF0000", "#0000FF")))
  expect_no_error(f(colors = NA))
  expect_no_error(f(colors = c("red", NA)))
  expect_no_error(f(colors = 1:3))

  expect_no_error(f(colours = "red"))

  expect_error(f())
  expect_error(f(colors = character()))
  expect_error(f(colors = "not-a-color"))
  expect_error(f(colors = list("red", "blue")))

  expect_error(f(colors = "red", colours = "red"))
})

test_that("angle is validated", {
  f <- banded_linear_fill

  expect_no_error(f("red", angle = 0))
  expect_no_error(f("red", angle = 45))
  expect_no_error(f("red", angle = -90))

  expect_error(f("red", angle = numeric()))
  expect_error(f("red", angle = c(0, 90)))
  expect_error(f("red", angle = NA_real_))
  expect_error(f("red", angle = Inf))
  expect_error(f("red", angle = -Inf))
  expect_error(f("red", angle = NaN))
  expect_error(f("red", angle = "45"))
})

test_that("extend is validated", {
  f <- banded_linear_fill
  colors <- c("red", "green", "blue")

  expect_no_error(f(colors, extend = 0.5))
  expect_no_error(f(colors, extend = 1))
  expect_no_error(f(colors, extend = 2))
  expect_no_error(f(colors, extend = c(1, 2)))

  expect_error(f(colors, extend = 0))
  expect_error(f(colors, extend = numeric()))
  expect_error(f(colors, extend = c(0, 1)))
  expect_error(f(colors, extend = NA_real_))
  expect_error(f(colors, extend = Inf))
  expect_error(f(colors, extend = NaN))
  expect_error(f(colors, extend = -1))
  expect_error(f(colors, extend = "1"))
})

test_that("weights is validated", {
  f <- banded_linear_fill
  colors <- c("red", "green", "blue")

  expect_no_error(f(colors, weights = NULL))
  expect_no_error(f(colors, weights = c(1, 1, 1)))
  expect_no_error(f(colors, weights = c(1, 2, 3)))
  expect_no_error(f(colors, weights = c(0.1, 0.2, 0.7)))

  expect_error(f(colors, weights = numeric()))
  expect_error(f(colors, weights = 1))
  expect_error(f(colors, weights = c(1, 2)))
  expect_error(f(colors, weights = c(1, 2, 3, 4)))
  expect_error(f(colors, weights = c(1, NA, 1)))
  expect_error(f(colors, weights = c(1, Inf, 1)))
  expect_error(f(colors, weights = c(1, NaN, 1)))
  expect_error(f(colors, weights = c(1, -1, 1)))
  expect_error(f(colors, weights = c(0, 0, 0)))
  expect_error(f(colors, weights = c("1", "2", "3")))
})

test_that("group is validated", {
  f <- banded_linear_fill

  expect_no_error(f("red", group = TRUE))
  expect_no_error(f("red", group = FALSE))

  expect_error(f("red", group = 1))
  expect_error(f("red", group = 0))
})
