#' Create a banded radial pattern fill
#'
#' Creates a grid pattern consisting of concentric circular or elliptical bands
#' of solid colors. The first color forms the innermost band, and subsequent
#' colors form bands extending outward from the specified center.
#'
#' @param colors,colours A character vector of colors, ordered from the center
#'   outward. Use either `colors` or `colours` but not both.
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
#'   radial widths of the bands. Must have the same length as `colors`. If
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
#' The outer radius is calculated when the pattern is drawn as the distance from
#' the specified center to the farthest corner of the pattern bounding box. This
#' ensures that the outermost band covers the complete bounding box and,
#' consequently, the complete grob being filled.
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
#'       colors = rainbow(6),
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
#'       colors = rainbow(6),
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
#'       colors = rainbow(6),
#'       aspect = 2,
#'       angle = 30,
#'       weights = 2 ^ (1:6)
#'     )
#'   )
#' )
banded_radial_fill <- function(
  colors,
  x = 0.5,
  y = 0.5,
  default.units = "npc",
  aspect = 1,
  angle = 0,
  extend = 1,
  weights = NULL,
  group = TRUE,
  colours
) {
  colors <- check_colors(colors, colours, missing(colors), missing(colours))

  check_finite_number_or_unit(x)
  if (!grid::is.unit(x)) x <- grid::unit(x, default.units)

  check_finite_number_or_unit(y)
  if (!grid::is.unit(y)) y <- grid::unit(y, default.units)

  if (
    length(aspect) != 1L ||
    !is.numeric(aspect) ||
    !is.finite(aspect) ||
    aspect <= 0
  ) {
    stop("`aspect` must be a positive finite number.", call. = FALSE)
  }

  if (
    length(angle) != 1L ||
    !is.numeric(angle) ||
    !is.finite(angle)
  ) {
    stop("`angle` must be a finite number.", call. = FALSE)
  }

  if (
    length(extend) != 1L ||
    !is.numeric(extend) ||
    !is.finite(extend) ||
    extend <= 0
  ) {
    stop("`extend` must be a positive finite number.", call. = FALSE)
  }

  n <- length(colors)

  if (n > 1L && extend > n - 1) {
    stop("`extend` must not exceed `length(colors) - 1`.", call. = FALSE)
  }

  if (is.null(weights)) weights <- rep(1, n)

  if (
    !is.numeric(weights) ||
    length(weights) != n ||
    any(!is.finite(weights)) ||
    any(weights <= 0)
  ) {
    stop(
      "`weights` must be `NULL` or a positive finite numeric vector with the",
      " same length as `colors`.",
      call. = FALSE
    )
  }

  radial_grob <- grid::gTree(
    center_x = x,
    center_y = y,
    colors = colors,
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
  center_x <- grid::convertX(x$center_x, "inch", valueOnly = TRUE)
  center_y <- grid::convertY(x$center_y, "inch", valueOnly = TRUE)

  # Resolve the physical dimensions of the pattern bounding box.
  width <- grid::convertWidth(grid::unit(1, "npc"), "inch", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "inch", valueOnly = TRUE)

  theta <- x$angle * pi / 180
  cos_theta <- cos(theta)
  sin_theta <- sin(theta)

  # Express the bounding-box corners relative to the center.
  corner_x <- c(0, width, width, 0) - center_x
  corner_y <- c(0, 0, height, height) - center_y

  # Rotate the corners into the ellipse's coordinate system.
  rotated_x <-  cos_theta * corner_x + sin_theta * corner_y
  rotated_y <- -sin_theta * corner_x + cos_theta * corner_y

  # Scale the horizontal coordinate by the inverse aspect ratio.
  # The resulting distances determine the required outer radius.
  corner_radii <- sqrt(
    (rotated_x / x$aspect)^2 + rotated_y^2
  )

  outer_radius <- max(corner_radii)
  n <- length(x$colors)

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

  # Construct the boundary of a circle or rotated ellipse.
  make_boundary <- function(radius, outermost = FALSE) {
    if (x$aspect == 1) {
      return(grid::circleGrob(
        x = x$center_x,
        y = x$center_y,
        r = grid::unit(radius, "inches")
      ))
    }

    # Approximate an ellipse using a polygon in physical coordinates.
    segments <- 720L
    t <- seq(0, 2 * pi, length.out = segments + 1L)
    t <- t[-length(t)]

    # Ensure the outermost polygon covers the complete bounding box.
    if (outermost) {
      radius <- radius / cos(pi / segments)
    }

    ellipse_x <- x$aspect * radius * cos(t)
    ellipse_y <- radius * sin(t)

    # Rotate the ellipse counterclockwise.
    rotated_x <- cos_theta * ellipse_x - sin_theta * ellipse_y
    rotated_y <- sin_theta * ellipse_x + cos_theta * ellipse_y

    grid::polygonGrob(
      x = grid::unit(center_x + rotated_x, "inches"),
      y = grid::unit(center_y + rotated_y, "inches")
    )
  }

  # Determine whether each color is fully opaque.
  opaque <- grDevices::col2rgb(x$colors, alpha = TRUE)[4, ] == 255

  # Construct each band as a filled path, with a hole when necessary.
  bands <- lapply(seq_len(n), function(i) {
    radius <- radii[i]

    # Extend beneath the next band if that band is opaque. This eliminates
    # hairline seams between bands, but only works if the outer band is opaque.
    if (i < n && opaque[i + 1L]) {
      radius <- radius + 0.5 * (radii[i + 1L] - radii[i])
    }

    outer <- make_boundary(radius, outermost = i == n)

    if (i == 1L) {
      # The innermost band is a solid circle or ellipse.
      path <- outer
    } else {
      # Subsequent bands are annuli with genuine holes.
      inner <- make_boundary(radii[i - 1L])
      path <- grid::grobTree(outer, inner)
    }

    grid::fillGrob(path, rule = "evenodd", gp = grid::gpar(fill = x$colors[i]))
  })

  grid::setChildren(x, do.call(grid::gList, bands))
}
