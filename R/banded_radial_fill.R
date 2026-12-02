#' Create a banded radial pattern fill
#'
#' Creates a grid pattern consisting of concentric circular or elliptical bands
#' of solid colors. The first color forms the innermost band, and subsequent
#' colors form bands extending outward from the specified center.
#'
#' @param colours A character vector of colors, ordered from the center outward.
#' @param x,y Numeric values or [grid::unit()] objects specifying the center of
#'   the concentric bands within the pattern bounding box. The center may lie
#'   outside the pattern bounding box, although some inner bands may then fall
#'   entirely outside the filled shape.
#' @param default.units A string giving the default units for `x` and `y` when
#'   either is supplied as a numeric value. See [grid::unit()].
#' @param aspect A positive number specifying the ratio of the horizontal to
#'   vertical semiaxis lengths before rotation. A value of `1` produces circles,
#'   values greater than `1` produce horizontally elongated ellipses, and values
#'   less than `1` produce vertically elongated ellipses.
#' @param angle A number giving the counterclockwise rotation angle of the
#'   ellipses, in physical degrees. Relevant only if `aspect` is not `1`.
#' @param extend A positive number controlling the relative width of the
#'   outermost band. A value of `1` gives all bands equal radial widths. Values
#'   greater than `1` make the outermost band wider, with the intervening band
#'   boundaries redistributed accordingly. For example, `extend = 1.5` makes the
#'   outermost band 1.5 times its equal-width size. This can be useful when
#'   clipping to an irregular shape leaves little of the outermost color
#'   visible.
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
#' box. This ensures that the outermost band covers the complete bounding
#' box and, consequently, the complete grob being filled.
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
#' # Example using different aspect ratio, angle, and weights.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_radial_fill(
#'       colours = rainbow(6),
#'       aspect = 2,
#'       angle = 30,
#'       weights = 2 ^ (1:6)
#'     )
#'   )
#' )
banded_radial_fill <- function(
  colours,
  x = 0.5,
  y = 0.5,
  default.units = "npc",
  aspect = 1,
  angle = 0,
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
    length(aspect) != 1L ||
    !is.numeric(aspect) ||
    is.na(aspect) ||
    !is.finite(aspect) ||
    aspect <= 0
  ) {
    stop("`aspect` must be a positive finite number.", call. = FALSE)
  }

  if (
    length(angle) != 1L ||
    !is.numeric(angle) ||
    is.na(angle) ||
    !is.finite(angle)
  ) {
    stop("`angle` must be a finite number.", call. = FALSE)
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
    aspect = aspect,
    angle = angle,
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
#' @return The modified grob with its circular or elliptical bands added as
#'   children.
#'
#' @noRd
#' @exportS3Method grid::makeContent
makeContent.banded_radial_pattern_grob <- function(x) {
  centre_x <- grid::convertX(x$centre_x, "inch", valueOnly = TRUE)
  centre_y <- grid::convertY(x$centre_y, "inch", valueOnly = TRUE)

  # Resolve the physical dimensions of the pattern bounding box.
  width <- grid::convertWidth(grid::unit(1, "npc"), "inch", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "inch", valueOnly = TRUE)

  theta <- x$angle * pi / 180
  cos_theta <- cos(theta)
  sin_theta <- sin(theta)

  # Express the bounding-box corners relative to the center.
  corner_x <- c(0, width, width, 0) - centre_x
  corner_y <- c(0, 0, height, height) - centre_y

  # Rotate the corners into the ellipse's coordinate system.
  rotated_x <-  cos_theta * corner_x + sin_theta * corner_y
  rotated_y <- -sin_theta * corner_x + cos_theta * corner_y

  # Scale the horizontal coordinate by the inverse aspect ratio.
  # The resulting distances determine the required outer radius.
  corner_radii <- sqrt(
    (rotated_x / x$aspect)^2 + rotated_y^2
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

  # Construct each circle or ellipse.
  make_band <- function(radius, colour) {
    if (x$aspect == 1) {
      # Preserve exact circular geometry.
      return(grid::circleGrob(
        x = x$centre_x,
        y = x$centre_y,
        r = grid::unit(radius, "inches"),
        gp = grid::gpar(
          col = NA,
          fill = colour
        )
      ))
    }

    # Parametric ellipse, sampled in physical coordinates.
    t <- seq(0, 2 * pi, length.out = 361L)

    ellipse_x <- x$aspect * radius * cos(t)
    ellipse_y <- radius * sin(t)

    # Rotate the ellipse counterclockwise.
    rotated_x <- cos_theta * ellipse_x - sin_theta * ellipse_y
    rotated_y <- sin_theta * ellipse_x + cos_theta * ellipse_y

    grid::polygonGrob(
      x = grid::unit(centre_x + rotated_x, "inches"),
      y = grid::unit(centre_y + rotated_y, "inches"),
      gp = grid::gpar(
        col = NA,
        fill = colour
      )
    )
  }

  # Draw outside-in so smaller bands cover the central portions of the larger
  # bands beneath them.
  bands <- Map(
    make_band,
    radius = rev(radii),
    colour = rev(x$colours)
  )

  grid::setChildren(x, do.call(grid::gList, bands))
}
