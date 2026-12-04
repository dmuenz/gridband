check_finite_number_or_unit <- function(x, arg = deparse1(substitute(x))) {
  if (is_finite_number_or_unit(x)) {
    return(NULL)
  }

  stop("`", arg, "` must be a finite number or grid unit.", call. = FALSE)
}

# Report whether `x` is a finite, length-1 number or unit.
#
# For compound units, recursively remove classes and check all numeric
# components for finiteness, without evaluating units or requiring a graphics
# device. This approach may also check unrelated numeric metadata and relies on
# undocumented grid internals.
is_finite_number_or_unit <- function(x) {
  if (length(x) != 1L) {
    return(FALSE)
  }

  if (is.numeric(x)) {
    return(is.finite(x))
  }

  if (!grid::is.unit(x)) {
    return(FALSE)
  }

  check <- function(x) {
    x <- unclass(x)

    switch(
      typeof(x),
      "double" = all(is.finite(x)),
      "integer" = all(is.finite(x)),
      "list" = all(vapply(x, check, logical(1))),
      TRUE
    )
  }

  check(x)
}
