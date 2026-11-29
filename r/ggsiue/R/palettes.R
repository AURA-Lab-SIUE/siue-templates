#' Categorical palettes
#'
#' Two palettes, because a filled mark can take a black outline and a line or
#' text cannot.
#'
#' `"fill"` (bars, areas, boxes, outlined points) has four colors: SIUE Red,
#' then three grays from dark to light (the two SIUE presentation grays and
#' the guide's Gray). Red first and grays after is the order of the charts in
#' the PowerPoint template from University Marketing and Communications.
#' Measured with the 'colorspace' package, the closest pair is 26 CIELAB units
#' apart under simulated deuteranopia, protanopia, and tritanopia alike, and 9
#' in grayscale, so pair it with shape or pattern. Gray (1.55:1) is below the
#' 3:1 non-text contrast floor against white (WCAG 2.1 SC 1.4.11), so give
#' filled marks a black outline.
#'
#' Gold is not in either palette. The guide's swatch note keeps it mainly for
#' mascot work (p. 25), and UMC's own charts do not use it. It stays in
#' [siue_colors] for a chart that has a reason to use it.
#'
#' `"color"` (lines, unfilled points, text) has three colors, each at least
#' 3:1 against white: SIUE Red (4.67:1) and the two SIUE presentation grays
#' (12.46:1 and 3.47:1). See [siue_grays] for where the grays come from. The closest pair is 36 CIELAB units apart under
#' deuteranopia, 32 under protanopia, 36 under tritanopia, and 9 in grayscale,
#' so pair it with linetype or shape.
#'
#' Both palettes stop short on purpose. Show more groups with facets
#' ([ggplot2::facet_wrap()]) or direct labels instead, which also satisfies
#' WCAG 2.1 SC 1.4.1 (color is never the only cue).
#'
#' @param type `"fill"` or `"color"`.
#' @return A function of `n` that returns `n` hex colors, for use in
#'   [ggplot2::discrete_scale()].
#' @examples
#' siue_pal("fill")(4)
#' siue_pal("color")(3)
#' @export
siue_pal <- function(type = c("fill", "color")) {
  type <- match.arg(type)
  cols <- switch(type,
    fill  = c(siue_colors[["red"]], siue_grays[["gray_900"]],
              siue_grays[["gray_600"]], siue_colors[["gray"]]),
    color = c(siue_colors[["red"]], siue_grays[["gray_900"]],
              siue_grays[["gray_600"]])
  )
  function(n) {
    if (n > length(cols)) {
      stop(
        "The SIUE ", type, " palette has ", length(cols), " colors and this ",
        "plot needs ", n, ". Show the extra groups with facet_wrap() or ",
        "direct labels instead of more colors.",
        call. = FALSE
      )
    }
    cols[seq_len(n)]
  }
}

#' Sequential palettes
#'
#' `"red"` runs from SIUE Red to a shade of SIUE Red (40% red, 60% black),
#' because the brand guide asks that gradients using SIUE Red go to a darker
#' shade, never a lighter tint (p. 25). `"gray"` runs between the two SIUE
#' presentation grays, from the middle gray to the darkest. Both start at 3:1
#' or more against white, so the lowest values stay visible on the theme's
#' white panel.
#'
#' @param palette `"red"` or `"gray"`.
#' @return A function of a number from 0 to 1 that returns a hex color.
#' @examples
#' siue_seq_pal("red")(c(0, 0.5, 1))
#' @export
siue_seq_pal <- function(palette = c("red", "gray")) {
  palette <- match.arg(palette)
  ends <- switch(palette,
    red  = c(siue_colors[["red"]], siue_red_shade),
    gray = c(siue_grays[["gray_600"]], siue_grays[["gray_900"]])
  )
  scales::pal_seq_gradient(ends[1], ends[2], space = "Lab")
}
