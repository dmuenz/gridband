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
#' @param extend A positive numeric vector of length one or two controlling the
#'   relative widths of the first and last bands. A scalar applies to both
#'   bands; a length-two vector specifies their widths separately. A value of
#'   `1` gives the corresponding edge band its nominal width. Values greater
#'   than `1` make it wider, with the interior bands resized accordingly. The
#'   sum of the two extension factors must be less than the number of colors
#'   when there are at least three colors. For example, `extend = 1.5` makes the
#'   edge bands 1.5 times their equal-width size. This can be useful at oblique
#'   angles, where clipping to an arbitrary shape may otherwise leave little of
#'   the first and last colors visible.
#' @param weights An optional positive numeric vector specifying the relative
#'   widths of the bands. Must have the same length as `colors`. If `NULL`, the
#'   bands have equal nominal widths, subject to `extend`. When supplied, the
#'   weights multiply the widths determined by `extend`, and the results are
#'   normalized to span the pattern bounding box.
#' @param group A boolean passed to [grid::pattern()]. If `TRUE`, the pattern is
#'   relative to the bounding box of all shapes drawn by a grob. If `FALSE`, the
#'   pattern is relative to each individual shape.
#'
#' @return A `GridPattern` object suitable for use as the `fill` graphical
#'   parameter in [grid::gpar()].
#'
#' @details
#' Band widths are defined along the direction in which the colors progress.
#' With the default `extend = 1`, the complete projected extent of the pattern
#' bounding box is divided into equal-width bands.
#'
#' @export
#' @family banded fills
#' @examples
#' # Draw a rectangle filled with parallel bars. For rectangles, the default
#' # `extend = 1` usually works well.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(fill = banded_linear_fill(rainbow(6)))
#' )
#'
#' # Draw an irregular shape filled with parallel bars. For non-rectangles,
#' # increasing `extend` is usually helpful to make the outermost bars more
#' # visible. Finding the right value requires trial and error.
#' grid::grid.newpage()
#' grid::grid.polygon(
#'   x = c(0.10, 0.55, 0.90, 0.75, 0.25),
#'   y = c(0.25, 0.10, 0.45, 0.90, 0.80),
#'   gp = grid::gpar(fill = banded_linear_fill(rainbow(6), extend = 1.3))
#' )
#'
#' # Example using different angle and weights.
#' grid::grid.newpage()
#' grid::grid.rect(
#'   width = 0.9,
#'   height = 0.9,
#'   gp = grid::gpar(
#'     fill = banded_linear_fill(colors = rainbow(6), angle = 0, weights = 1:6)
#'   )
#' )
banded_linear_fill <- function(
  colors,
  angle = 30,
  extend = 1,
  weights = NULL,
  group = TRUE,
  colours
) {
  colors <- check_colors(colors, colours, missing(colors), missing(colours))

  if (
    length(angle) != 1L ||
    !is.numeric(angle) ||
    !is.finite(angle)
  ) {
    stop("`angle` must be a finite number.", call. = FALSE)
  }

  if (
    !length(extend) %in% 1:2 ||
    !is.numeric(extend) ||
    any(!is.finite(extend)) ||
    any(extend <= 0)
  ) {
    stop(
      "`extend` must be a positive finite numeric vector of length 1 or 2.",
      call. = FALSE
    )
  }

  extend <- rep(extend, length.out = 2L)

  n <- length(colors)

  # With at least three colors, the two edge bands must leave positive
  # space for the interior bands.
  if (n > 2L && sum(extend) >= n) {
    stop(
      "The sum of the two `extend` values (after recycling a scalar) must be",
      " less than `length(colors)`.",
      call. = FALSE
    )
  }

  if (is.null(weights)) {
    weights <- rep(1, n)
  }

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

  linear_grob <- grid::gTree(
    colors = colors,
    angle = angle,
    extend = extend,
    weights = weights,
    cl = "banded_linear_pattern_grob"
  )

  grid::pattern(
    grob = linear_grob,
    extend = "none",
    group = group
  )
}

#' Resolve a banded linear pattern grob
#'
#' @param x A `banded_linear_pattern_grob` object.
#'
#' @return The modified grob with its linear bands added as children.
#'
#' @noRd
#' @exportS3Method grid::makeContent
makeContent.banded_linear_pattern_grob <- function(x) {
  # Resolve the physical dimensions of the pattern bounding box.
  width <- grid::convertWidth(grid::unit(1, "npc"), "inch", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "inch", valueOnly = TRUE)

  theta <- x$angle * pi / 180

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

  # Calculate the original relative widths, including `extend`.
  if (n <= 2L) {
    widths <- rep(1, n)
  } else {
    widths <- c(
      x$extend[1],
      rep((n - sum(x$extend)) / (n - 2L), n - 2L),
      x$extend[2]
    )
  }

  # Apply custom weights and normalize to the projected span.
  widths <- widths * x$weights
  widths <- widths / max(widths)
  widths <- span * widths / sum(widths)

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
