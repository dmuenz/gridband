#' Create a banded linear pattern fill
#'
#' Creates a grid pattern consisting of parallel bands of solid colors. The
#' bands span the bounding box of the grob to which the pattern is applied and
#' may be drawn at an arbitrary angle.
#'
#' @param colors,colours A character vector of colors, in the order in which
#'   they should appear across the pattern. Use either `colors` or `colours` but
#'   not both.
#' @param angle A number giving the angle, in degrees, of the direction in which
#'   the colors progress. An angle of `0` produces vertical bands progressing
#'   from left to right, while an angle of `90` produces horizontal bands
#'   progressing from bottom to top.
#' @param extend A positive numeric multiplier applied to the weights of the
#'   two outermost bands. A length-2 vector can be used to control each end
#'   separately. Values greater than `1` increase the relative band widths,
#'   while values less than `1` decrease them. This can be useful when clipping
#'   to an irregular shape leaves too little of the outermost colors visible.
#' @param weights An optional positive numeric vector, the same length as
#'   `colors`, specifying the relative widths of the bands. If `NULL`, the
#'   weights are equal. The two outermost weights are multiplied by `extend`.
#' @param group A boolean passed to [grid::pattern()]. If `TRUE`, the pattern is
#'   relative to the bounding box of all shapes drawn by a grob. If `FALSE`, the
#'   pattern is relative to each individual shape.
#'
#' @returns A `GridPattern` object suitable for use as the `fill` graphical
#'   parameter in [grid::gpar()].
#'
#' @details
#' Band widths are defined along the direction in which the colors progress. By
#' default, the complete projected extent of the pattern bounding box is divided
#' into equal-width bands.
#'
#' Rendering requires a graphics device that supports grid pattern fills. See
#' the note about this on the [grid::pattern()] help page.
#'
#' @export
#' @family banded fills
#' @examples
#' # Draw a rectangle filled with parallel bands.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(fill = banded_linear_fill(rainbow(6)))
#' )
#'
#' # Draw an irregular shape filled with angled parallel bars. In examples like
#' # this, increasing `extend` is usually helpful to make the outermost bars
#' # more visible. Finding the right value requires trial and error.
#' grid::grid.newpage()
#' grid::grid.polygon(
#'   x = c(0.10, 0.55, 0.90, 0.75, 0.25),
#'   y = c(0.25, 0.10, 0.45, 0.90, 0.80),
#'   gp = grid::gpar(fill = banded_linear_fill(
#'     colors = rainbow(6), angle = 30, extend = c(1.3, 2)
#'   ))
#' )
#'
#' # Example using different weights.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_linear_fill(colors = rainbow(6), weights = 1:6)
#'   )
#' )
banded_linear_fill <- function(
  colors,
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

  check_finite_number(angle)
  check_finite_number(extend, min_ex = 0, length = 1:2)

  extend <- rep(extend, length.out = 2L)

  n <- length(colors)

  check_finite_number(weights, min_ex = 0, length = n, allow_null = TRUE)
  weights <- if (is.null(weights)) rep(1, n) else weights / max(weights)

  # Apply the extension factor to the outermost bands.
  if (n > 1L) weights[c(1L, n)] <- weights[c(1L, n)] * extend

  check_bool(group)

  grob <- grid::gTree(
    colors = colors,
    angle = angle,
    weights = weights,
    cl = "banded_linear_pattern_grob"
  )

  grid::pattern(grob, extend = "none", group = group)
}

#' Resolve a banded linear pattern grob
#'
#' @param x A `banded_linear_pattern_grob` object.
#'
#' @return The modified grob with its bands added as children.
#'
#' @noRd
#' @exportS3Method grid::makeContent
makeContent.banded_linear_pattern_grob <- function(x) {
  # Resolve the physical dimensions of the pattern bounding box.
  width <- grid::convertWidth(grid::unit(1, "npc"), "inch", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "inch", valueOnly = TRUE)

  theta <- x$angle * (pi / 180)

  # Physical directions of color progression and band boundaries.
  normal <- c(cos(theta), sin(theta))
  tangent <- c(-normal[2], normal[1])

  # Work in physical coordinates centered on the bounding box.
  center <- c(width / 2, height / 2)

  # Bounding-box boundary.
  corners <- rbind(
    c(0, 0),
    c(width, 0),
    c(width, height),
    c(0, height)
  )

  # Project the physical corners onto the color direction.
  projection <- drop(
    sweep(corners, 2, center) %*% normal
  )

  limits <- range(projection)
  span <- diff(limits)
  n <- length(x$colors)

  # Normalize the band widths to the projected span. For numerical stability,
  # first normalize using the maximum weight before summing.
  weights <- x$weights / max(x$weights)
  widths <- span * weights / sum(weights)

  breaks <- limits[1] + c(0, cumsum(widths))
  breaks[length(breaks)] <- limits[2]

  # Extend each band beyond the bounding box in its tangent direction.
  extent <- sqrt(width^2 + height^2)

  # Determine whether each color is fully opaque.
  opaque <- grDevices::col2rgb(x$colors, alpha = TRUE)[4, ] == 255

  bands <- lapply(seq_along(x$colors), function(i) {
    lower <- center + normal * breaks[i]
    upper <- center + normal * breaks[i + 1L]

    # Extend beneath the next band if that band is opaque. This eliminates
    # hairline seams between bands, but only works if the outer band is opaque.
    if (i < n && opaque[i + 1L]) {
      upper <- upper + normal * 0.5 * widths[i + 1L]
    }

    xy <- rbind(
      lower - extent * tangent,
      upper - extent * tangent,
      upper + extent * tangent,
      lower + extent * tangent
    )

    grid::polygonGrob(
      x = grid::unit(xy[, 1], "inches"),
      y = grid::unit(xy[, 2], "inches"),
      gp = grid::gpar(
        col = NA,
        fill = x$colors[i]
      )
    )
  })

  grid::setChildren(x, do.call(grid::gList, bands))
}
