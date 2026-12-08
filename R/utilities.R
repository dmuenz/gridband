# Validate the colors/colours parameters -- only one can be specified, and it
# must contain at least one valid color.
check_colors <- function(colors, colours) {
  if (is.null(colors) && is.null(colours)) {
    stop(
      "`colors` (or `colours`) must contain at least one color.",
      call. = FALSE
    )
  }
  if (!is.null(colors) && !is.null(colours)) {
    stop("Specify only one of `colors` and `colours`.", call. = FALSE)
  }

  if (is.null(colors)) colors <- colours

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

# Validate a numeric parameter.
check_finite_number <- function(
  x,
  min_ex = NULL,
  min_in = NULL,
  length = 1, # Must be either 1 number or 2 numbers indicating a range.
  integer = FALSE,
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
    !is.null(min_ex) && any(x <= min_ex) ||
    !is.null(min_in) && any(x <  min_in) ||
    isTRUE(integer) && any(x != floor(x))
  ) {
    what <- paste(
      "a",
      if (any(length > 1)) {
        diff_len <- diff(length)
        paste(
          "vector of length",
          if (diff_len == 0) {
            length[1]
          } else {
            paste(
              length,
              collapse = if (diff_len == 1) " or " else if (diff_len > 1) " to "
            )
          },
          "of"
        )
      },
      "finite",
      if (!is.null(min_ex) && min_ex == 0) "positive",
      paste0(
        if (isTRUE(integer)) "integer" else "number",
        if (any(length > 1)) "s"
      ),
      if (!is.null(min_ex) && min_ex != 0) paste(">",  min_ex),
      if (!is.null(min_in) && min_in != 0) paste(">=", min_in)
    )

    what <- trimws(gsub("  +", " ", what))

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

check_bool <- function(x, arg = deparse1(substitute(x))) {
  if (length(x) == 1L && is.logical(x) && !is.na(x)) {
    return(NULL)
  }

  stop("`", arg, "` must be `TRUE` or `FALSE`.", call. = FALSE)
}
