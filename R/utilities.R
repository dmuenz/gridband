# Validate the colors/colours parameters -- only one can be specified, and it
# must contain at least one valid color.
check_colors <- function(colors, colours, missing_colors, missing_colours) {
  if (missing_colors && missing_colours) {
    stop(
      "`colors` (or `colours`) must contain at least one color.",
      call. = FALSE
    )
  }
  if (!missing_colors && !missing_colours) {
    stop("Specify only one of `colors` and `colours`.", call. = FALSE)
  }

  if (missing_colors) colors <- colours

  if (length(colors) == 0L || !is.atomic(colors)) {
    stop(
      "`colors` (or `colours`) must contain at least one color.",
      call. = FALSE
    )
  }

  # Call col2rgb() for its side effect of erroring with invalid input.
  grDevices::col2rgb(colors)

  return(colors)
}

# Validate a parameter that can be either a number or a grid unit.
check_finite_number <- function(
  x,
  positive = FALSE,
  length = 1, # Must be either 1 number or 2 numbers indicating a range.
  allow_null = FALSE,
  arg = deparse1(substitute(x))
) {
  if (length(length) == 1) length <- rep(length, 2)

  if (isTRUE(allow_null) && is.null(x)) {
    return(NULL)
  }

  if (
    is.null(x) ||
    length(x) < length[1] ||
    length(x) > length[2] ||
    !is.numeric(x) ||
    any(!is.finite(x)) ||
    isTRUE(positive) && any(x <= 0)
  ) {
    what <- paste(
      "a",
      if (isTRUE(positive)) "positive",
      "finite",
      if (all(length == 1)) {
        "number"
      } else if (diff(length) == 0) {
        paste("numeric vector of length", length[1])
      } else {
        paste(
          "numeric vector of length",
          length[1],
          if (diff(length) == 1) "or" else "to",
          length[2]
        )
      }
    )

    if (isTRUE(allow_null)) what <- paste("`NULL` or", what)

    stop("`", arg, "` must be ", what, ".", call. = FALSE)
  }

  NULL
}

# Validate a parameter that can be either a number or a grid unit.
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
