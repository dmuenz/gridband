#' Create a banded concentric pattern fill
#'
#' Creates a grid pattern consisting of concentric bands of solid colors. By
#' default, the bands are circular. Use `sides` to produce regular polygonal
#' bands, `aspect` to stretch, and `angle` to rotate. The bands span the
#' bounding box of the grob to which the pattern is applied.
#'
#' @param colors,colours A character vector of colors, ordered from the center
#'   outward. Use either `colors` or `colours` but not both.
#' @param x,y Numeric values or [grid::unit()] objects specifying the center of
#'   the concentric bands within the pattern bounding box. The center may lie
#'   outside the pattern bounding box, although some inner bands may then fall
#'   entirely outside the filled shape.
#' @param default.units A string giving the default units for `x` and `y` when
#'   either is supplied as a numeric value. See [grid::unit()].
#' @param sides An optional integer specifying the number of sides of the
#'   concentric polygons. Must be at least 3. If `NULL` (the default), the bands
#'   are circular or elliptical.
#' @param aspect A positive number specifying the horizontal-to-vertical scaling
#'   ratio before rotation. A value of `1` produces circles/squares/regular
#'   polygons, while other values produce elongated shapes like ellipses,
#'   rectangles, etc. Values greater than `1` stretch the shapes horizontally,
#'   while values less than `1` stretch vertically.
#' @param angle A number giving the counterclockwise rotation angle of the
#'   bands, in physical degrees.
#' @param extend A positive number controlling the relative width of the
#'   outermost band. A value of `1` gives all bands equal radial widths. Values
#'   greater than `1` make the outermost band wider, with the intervening band
#'   boundaries redistributed accordingly. For example, `extend = 1.5` makes the
#'   outermost band 1.5 times its equal-width size. This can be useful when
#'   clipping to an irregular shape leaves little of the outermost color
#'   visible.
#' @param weights An optional positive numeric vector specifying the relative
#'   widths of the bands. Must have the same length as `colors`. If `NULL`, the
#'   bands have equal nominal widths, subject to `extend`. When supplied, the
#'   weights multiply the widths determined by `extend`, and the results are
#'   normalized to the outermost band.
#' @param group A boolean passed to [grid::pattern()]. If `TRUE`, the pattern is
#'   relative to the bounding box of all shapes drawn by a grob. If `FALSE`, the
#'   pattern is relative to each individual shape.
#'
#' @return A `GridPattern` object suitable for use as the `fill` graphical
#'   parameter in [grid::gpar()].
#'
#' @details
#' For polygonal fills, odd-sided polygons have a vertex at the top, while
#' even-sided polygons have a horizontal top edge before rotation. All bands are
#' geometrically similar, sharing the same aspect ratio and rotation.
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
#' # Concentric ellipses by changing the aspect ratio. Also change the angle and
#' # weights.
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
#'
#' # Same example as above but with triangles.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_radial_fill(
#'       colors = rainbow(6),
#'       sides = 3,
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
  sides = NULL,
  aspect = 1,
  angle = 0,
  extend = 1,
  weights = NULL,
  group = TRUE,
  colours
) {
  colors <- check_colors(
    colors = if (missing(colors)) NULL else colors,
    colours = if (missing(colours)) NULL else colours
  )

  check_finite_number_or_unit(x)
  if (!grid::is.unit(x)) x <- grid::unit(x, default.units)

  check_finite_number_or_unit(y)
  if (!grid::is.unit(y)) y <- grid::unit(y, default.units)

  check_finite_number(sides, min_in = 3, integer = TRUE, allow_null = TRUE)
  check_finite_number(aspect, min_ex = 0)
  check_finite_number(angle)
  check_finite_number(extend, min_ex = 0)

  n <- length(colors)

  if (n > 1L && extend > n - 1) {
    stop("`extend` must not exceed `length(colors) - 1`.", call. = FALSE)
  }

  if (is.null(weights)) weights <- rep(1, n)
  check_finite_number(weights, min_ex = 0, length = n, allow_null = TRUE)

  grob <- grid::gTree(
    center_x = x,
    center_y = y,
    colors = colors,
    sides = sides,
    aspect = aspect,
    angle = angle,
    extend = extend,
    weights = weights,
    cl = "banded_radial_pattern_grob"
  )

  grid::pattern(grob, extend = "none", group = group)
}

#' Resolve a banded radial pattern grob
#'
#' @param x A `banded_radial_pattern_grob` object.
#'
#' @return The modified grob with its bands added as children.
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

  outer_radius <- banded_outer_radius(
    sides = x$sides,
    center_x = center_x,
    center_y = center_y,
    width = width,
    height = height,
    aspect = x$aspect,
    cos_theta = cos_theta,
    sin_theta = sin_theta
  )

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

  # Apply custom weights and normalize.
  widths <- widths * x$weights
  widths <- outer_radius * widths / sum(widths)

  radii <- cumsum(widths)
  radii[n] <- outer_radius

  # Construct a boundary using the selected geometry.
  make_boundary <- function(radius, outermost = FALSE) {
    banded_boundary(
      sides = x$sides,
      radius = radius,
      center_x = center_x,
      center_y = center_y,
      center_x_unit = x$center_x,
      center_y_unit = x$center_y,
      aspect = x$aspect,
      cos_theta = cos_theta,
      sin_theta = sin_theta,
      outermost = outermost
    )
  }

  # Determine whether each color is fully opaque.
  opaque <- grDevices::col2rgb(x$colors, alpha = TRUE)[4, ] == 255

  # Construct each band as a filled path, with a hole when necessary.
  bands <- lapply(seq_len(n), function(i) {
    radius <- radii[i]

    # Extend beneath the next band if that band is opaque.
    # This eliminates hairline seams between bands.
    if (i < n && opaque[i + 1L]) {
      radius <- radius + 0.5 * (radii[i + 1L] - radii[i])
    }

    outer <- make_boundary(radius, outermost = i == n)

    if (i == 1L) {
      # The innermost band is solid.
      path <- outer
    } else {
      # Subsequent bands have genuine holes.
      inner <- make_boundary(radii[i - 1L])
      path <- grid::grobTree(outer, inner)
    }

    grid::fillGrob(path, rule = "evenodd", gp = grid::gpar(fill = x$colors[i]))
  })

  grid::setChildren(x, do.call(grid::gList, bands))
}

# Calculate the minimum outer radius that encloses all corners of the pattern
# bounding box, accounting for geometry, aspect ratio, and rotation.
banded_outer_radius <- function(
  sides = NULL,
  center_x,
  center_y,
  width,
  height,
  aspect,
  cos_theta,
  sin_theta
) {
  # Express the bounding-box corners relative to the center.
  corner_x <- c(0, width, width, 0) - center_x
  corner_y <- c(0, 0, height, height) - center_y

  # Rotate the corners into the band's coordinate system.
  rotated_x <-  cos_theta * corner_x + sin_theta * corner_y
  rotated_y <- -sin_theta * corner_x + cos_theta * corner_y

  # Scale the horizontal coordinate by the inverse aspect ratio.
  scaled_x <- rotated_x / aspect

  if (is.null(sides)) {
    radii <- sqrt(scaled_x^2 + rotated_y^2)

  } else {
    vertices <- banded_polygon_vertices(sides)

    # Calculate outward normals for the polygon edges.
    next_vertex <- c(seq.int(2L, sides), 1L)

    dx <- vertices[next_vertex, 1] - vertices[, 1]
    dy <- vertices[next_vertex, 2] - vertices[, 2]

    normal_x <- dy
    normal_y <- -dx

    # Each edge defines a half-plane. Find the scale required to place every
    # bounding-box corner inside every half-plane.
    limits <- normal_x * vertices[, 1] + normal_y * vertices[, 2]

    projections <- outer(normal_x, scaled_x) + outer(normal_y, rotated_y)

    radii <- projections / limits

  }

  max(0, radii)
}

# Construct a circular, elliptical, or polygonal boundary in physical
# coordinates, applying the specified aspect ratio and rotation.
banded_boundary <- function(
  sides = NULL,
  radius,
  center_x,
  center_y,
  center_x_unit,
  center_y_unit,
  aspect,
  cos_theta,
  sin_theta,
  outermost = FALSE
) {
  if (is.null(sides) && aspect == 1) {
    return(grid::circleGrob(
      x = center_x_unit,
      y = center_y_unit,
      r = grid::unit(radius, "inches")
    ))
  }

  if (is.null(sides)) {
    # Approximate an ellipse using a polygon in physical coordinates.
    segments <- 720L
    t <- seq(0, 2 * pi, length.out = segments + 1L)
    t <- t[-length(t)]

    # Ensure the outermost polygon covers the bounding box.
    if (outermost) {
      radius <- radius / cos(pi / segments)
    }

    boundary_x <- aspect * radius * cos(t)
    boundary_y <- radius * sin(t)

  } else {
    vertices <- banded_polygon_vertices(sides)

    # Allow a small tolerance for floating-point error at the outermost
    # boundary.
    if (outermost) {
      radius <- radius * (1 + 1e-12)
    }

    boundary_x <- aspect * radius * vertices[, 1]
    boundary_y <- radius * vertices[, 2]

  }

  # Rotate counterclockwise.
  rotated_x <- cos_theta * boundary_x - sin_theta * boundary_y
  rotated_y <- sin_theta * boundary_x + cos_theta * boundary_y

  grid::polygonGrob(
    x = grid::unit(center_x + rotated_x, "inches"),
    y = grid::unit(center_y + rotated_y, "inches")
  )
}

# Calculate the vertices of a regular polygon with unit circumradius.
# Orient odd-sided polygons with a vertex at the top and even-sided polygons
# with a horizontal top edge.
banded_polygon_vertices <- function(sides) {
  offset <- if (sides %% 2L) {
    pi / 2
  } else {
    pi / 2 - pi / sides
  }

  theta <- offset + 2 * pi * seq.int(0, sides - 1L) / sides

  cbind(
    x = cos(theta),
    y = sin(theta)
  )
}
