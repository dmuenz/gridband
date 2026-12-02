#' Create a banded radial pattern fill
#'
#' Creates a grid pattern consisting of concentric circular bands of solid
#' colors. The first color forms the innermost circle, and subsequent colors
#' form bands extending outward from the specified center.
#'
#' @param colours A character vector of colors, ordered from the center outward.
#' @param x,y Numeric values or [grid::unit()] objects specifying the center of
#'   the concentric circles within the pattern bounding box.
#' @param default.units A string giving the default units for `x` and `y` when
#'   either is supplied as a numeric value. See [grid::unit()].
#' @param extend A positive number controlling the relative width of the
#'   outermost band. A value of `1` gives all bands equal radial widths. Values
#'   greater than `1` make the outermost band wider, with the intervening band
#'   boundaries redistributed accordingly. For example, `extend = 1.5` makes the
#'   outermost band 1.5 times its equal-width size.
#' @param weights An optional positive numeric vector specifying the relative
#'   radial widths of the bands. Must have the same length as `colours`. If
#'   `NULL`, the bands have equal nominal radial widths, subject to `extend`.
#'   When supplied, the weights multiply the widths determined by `extend`, and
#'   the results are normalized to the outer radius.
#' @param group A boolean passed to [grid::pattern()]. If `TRUE`, the pattern is
#'   relative to the bounding box of all shapes drawn by a grob. If `FALSE`, the
#'   pattern is relative to each individual shape.
#'
#' @return A `GridPattern` object suitable for use as the `fill` graphical
#'   parameter in [grid::gpar()].
#'
#' @details
#' The outer radius is calculated when the pattern is drawn as the distance
#' from the specified center to the farthest corner of the pattern bounding
#' box. This ensures that the outermost circle covers the complete bounding
#' box and, consequently, the complete grob being filled.
#'
#' Band widths are measured in physical units, so the bands remain circular
#' rather than becoming elliptical when the pattern bounding box is not
#' square.
#'
#' With the default `extend = 1`, all bands have equal radial widths. Values
#' greater than `1` increase the width of the outermost band while preserving
#' the radius of the innermost circle and evenly redistributing the
#' intervening boundaries. This can be useful when clipping to an irregular
#' shape leaves little of the outermost color visible.
#'
#' The center may be specified using arbitrary grid units, including
#' `"npc"`, `"mm"`, and `"inches"`, as well as unit expressions. Numeric
#' values use `default.units`. The center may also lie outside the pattern
#' bounding box, although some inner bands may then fall entirely outside
#' the filled shape.
#'
#' @export
#' @family banded fills
#' @examples
#' # Draw a rectangle filled with concentric circles. For rectangles,
#' # the default `extend = 1` usually works well.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_radial_fill(
#'       colours = rainbow(6),
#'       x = 0.3,
#'       y = 0.7
#'     )
#'   )
#' )
#'
#' # Draw an irregular shape filled with concentric circles. For non-rectangles,
#' # increasing `extend` is usually helpful to make the outermost circle more
#' # visible. Finding the right value requires trial and error.
#' grid::grid.newpage()
#' grid::grid.polygon(
#'   x = c(0.10, 0.55, 0.90, 0.75, 0.25),
#'   y = c(0.25, 0.10, 0.45, 0.90, 0.80),
#'   gp = grid::gpar(
#'     fill = banded_radial_fill(
#'       colours = rainbow(6),
#'       x = 0.3,
#'       y = 0.7,
#'       extend = 1.75
#'     )
#'   )
#' )
#'
#' # Example using different weights.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_radial_fill(
#'       colours = rainbow(6),
#'       weights = 1:6
#'     )
#'   )
#' )
banded_radial_fill <- function(
  colours,
  x = 0.5,
  y = 0.5,
  default.units = "npc",
  extend = 1,
  weights = NULL,
  group = TRUE
) {
  if (length(colours) < 1L) {
    stop("`colours` must contain at least one color.", call. = FALSE)
  }

  if (length(x) != 1L) {
    stop("`x` must have length 1.", call. = FALSE)
  }

  if (length(y) != 1L) {
    stop("`y` must have length 1.", call. = FALSE)
  }

  if (
    length(extend) != 1L ||
    !is.numeric(extend) ||
    is.na(extend) ||
    !is.finite(extend) ||
    extend <= 0
  ) {
    stop("`extend` must be a positive finite number.", call. = FALSE)
  }

  n <- length(colours)

  if (n > 1L && extend > n - 1) {
    stop("`extend` must not exceed `length(colours) - 1`.", call. = FALSE)
  }

  if (is.null(weights)) {
    weights <- rep(1, n)
  }

  if (
    !is.numeric(weights) ||
    length(weights) != n ||
    anyNA(weights) ||
    any(!is.finite(weights)) ||
    any(weights <= 0)
  ) {
    stop(
      "`weights` must be `NULL` or a positive finite numeric vector with the",
      " same length as `colours`.",
      call. = FALSE
    )
  }

  if (!grid::is.unit(x)) {
    x <- grid::unit(x, default.units)
  }

  if (!grid::is.unit(y)) {
    y <- grid::unit(y, default.units)
  }

  radial_grob <- grid::gTree(
    centre_x = x,
    centre_y = y,
    colours = colours,
    extend = extend,
    weights = weights,
    cl = "banded_radial_pattern_grob"
  )

  grid::pattern(
    grob = radial_grob,
    extend = "none",
    group = group
  )
}

#' Resolve a banded radial pattern grob
#'
#' @param x A `banded_radial_pattern_grob` object.
#'
#' @return The modified grob with its circular bands added as children.
#'
#' @noRd
#' @exportS3Method grid::makeContent
makeContent.banded_radial_pattern_grob <- function(x) {
  centre_x <- grid::convertX(x$centre_x, "inch", valueOnly = TRUE)
  centre_y <- grid::convertY(x$centre_y, "inch", valueOnly = TRUE)

  # Resolve the physical dimensions of the pattern bounding box.
  width <- grid::convertWidth(grid::unit(1, "npc"), "inch", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "inch", valueOnly = TRUE)

  # Find the physical distance from the center to each corner.
  corner_x <- c(0, width, width, 0)
  corner_y <- c(0, 0, height, height)

  corner_radii <- sqrt(
    (corner_x - centre_x)^2 + (corner_y - centre_y)^2
  )

  outer_radius <- max(corner_radii)
  n <- length(x$colours)

  # Calculate the original radial widths, including `extend`.
  if (n == 1L) {
    widths <- 1
  } else if (n == 2L) {
    widths <- c(1, x$extend)
  } else {
    widths <- c(
      1,
      rep((n - 1 - x$extend) / (n - 2L), n - 2L),
      x$extend
    )
  }

  # Apply custom weights and normalize to the outer radius.
  widths <- widths * x$weights
  widths <- widths / max(widths)
  widths <- outer_radius * widths / sum(widths)

  radii <- cumsum(widths)
  radii[n] <- outer_radius

  # Draw outside-in so that smaller circles expose concentric portions
  # of the larger circles beneath them.
  circles <- Map(
    function(radius, colour) {
      grid::circleGrob(
        x = x$centre_x,
        y = x$centre_y,
        r = grid::unit(radius, "inches"),
        gp = grid::gpar(
          col = NA,
          fill = colour
        )
      )
    },
    radius = rev(radii),
    colour = rev(x$colours)
  )

  grid::setChildren(x, do.call(grid::gList, circles))
}
