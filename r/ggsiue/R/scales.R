#' Discrete color and fill scales
#'
#' Use `scale_fill_siue()` for bars, areas, boxes, and filled points, and give
#' those marks a black outline (`color = "black"`): Gold and Gray are below the
#' 3:1 non-text contrast floor against white, and the outline keeps each mark's
#' edge visible. Use `scale_color_siue()` for lines, unfilled points, and text;
#' its three colors each clear 3:1 against white. See [siue_pal()].
#'
#' @param ... Passed to [ggplot2::discrete_scale()], such as `name` or
#'   `labels`.
#' @examples
#' library(ggplot2)
#' ggplot(penguins, aes(x = species, fill = species)) +
#'   geom_bar(color = "black") +
#'   scale_fill_siue() +
#'   theme_siue()
#' @export
scale_color_siue <- function(...) {
  ggplot2::discrete_scale("colour", palette = siue_pal("color"), ...)
}

#' @rdname scale_color_siue
#' @export
scale_colour_siue <- scale_color_siue

#' @rdname scale_color_siue
#' @export
scale_fill_siue <- function(...) {
  ggplot2::discrete_scale("fill", palette = siue_pal("fill"), ...)
}

#' Continuous color and fill scales
#'
#' @param palette `"red"` (SIUE Red to dark red, the default) or `"gray"`.
#' @param guide The legend type. Default `"colourbar"`.
#' @param ... Passed to [ggplot2::continuous_scale()], such as `name` or
#'   `limits`.
#' @examples
#' library(ggplot2)
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_siue_c() +
#'   theme_siue()
#' @export
scale_color_siue_c <- function(palette = "red", guide = "colourbar", ...) {
  ggplot2::continuous_scale("colour", palette = siue_seq_pal(palette),
                            guide = guide, ...)
}

#' @rdname scale_color_siue_c
#' @export
scale_colour_siue_c <- scale_color_siue_c

#' @rdname scale_color_siue_c
#' @export
scale_fill_siue_c <- function(palette = "red", guide = "colourbar", ...) {
  ggplot2::continuous_scale("fill", palette = siue_seq_pal(palette),
                            guide = guide, ...)
}
