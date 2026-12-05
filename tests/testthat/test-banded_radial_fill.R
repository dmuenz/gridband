test_that("radial parameters are validated", {
  cols <- c("red", "green", "blue")

  expect_error(banded_radial_fill(cols, weights = "waka"), "`weights`")
  expect_error(banded_radial_fill(cols, weights = c(1, 2)), "`weights`")
  expect_error(banded_radial_fill(cols, weights = c(1, 0, 1)), "`weights`")
  expect_error(banded_radial_fill(cols, weights = c(1, NA, 1)), "`weights`")
  expect_error(banded_radial_fill(cols, weights = c(1, Inf, 1)), "`weights`")
})
