#' Brand font for plots
#'
#' Returns the first of Source Sans 3, Source Sans Pro, and Arial that is
#' installed, or `"sans"` when none is. Source Sans is the brand guide's
#' digital typeface and is free on Google Fonts; Arial is the guide's named
#' fallback for presentations and Office documents (p. 28).
#'
#' Pass it to [theme_siue()] only when the plot is drawn by a device that reads
#' installed fonts, such as 'ragg' (`ggsave("plot.png", device = ragg::agg_png)`)
#' or 'svglite'. Base R's `pdf()` device knows only its built-in families and
#' stops with "invalid font type" on any other name.
#'
#' @return A font family name.
#' @examples
#' siue_font()
#' @export
siue_font <- function() {
  installed <- unique(systemfonts::system_fonts()$family)
  for (family in c("Source Sans 3", "Source Sans Pro", "Arial")) {
    if (family %in% installed) return(family)
  }
  "sans"
}

#' SIUE ggplot2 theme
#'
#' A light theme with black text on white, faint gray gridlines, and a
#' left-aligned title, following the brand guide's rule that text is black or
#' white and red is an accent. The theme draws no logo or wordmark.
#'
#' @param base_size Base font size in points. Default 12.
#' @param base_family Font family. The default, `""`, is the graphics device's
#'   own sans-serif font, which works on every device. Use
#'   `base_family = siue_font()` with a device that reads installed fonts.
#' @return A [ggplot2::theme()] object.
#' @examples
#' library(ggplot2)
#' ggplot(penguins, aes(flipper_len, body_mass, color = species, shape = species)) +
#'   geom_point(na.rm = TRUE) +
#'   scale_color_siue() +
#'   theme_siue()
#' @export
theme_siue <- function(base_size = 12, base_family = "") {
  ink  <- siue_colors[["black"]]
  grid <- siue_grays[["gray_300"]]
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      text              = ggplot2::element_text(color = ink),
      axis.text         = ggplot2::element_text(color = ink, size = ggplot2::rel(0.85)),
      axis.title        = ggplot2::element_text(color = ink, size = ggplot2::rel(0.9)),
      axis.line         = ggplot2::element_line(color = ink, linewidth = 0.4),
      panel.grid.major  = ggplot2::element_line(color = grid, linewidth = 0.4),
      panel.grid.minor  = ggplot2::element_blank(),
      panel.background  = ggplot2::element_rect(fill = "white", color = NA),
      plot.background   = ggplot2::element_rect(fill = "white", color = NA),
      plot.title        = ggplot2::element_text(face = "bold", size = ggplot2::rel(1.3),
                                                hjust = 0, margin = ggplot2::margin(b = 6)),
      plot.title.position = "plot",
      plot.subtitle     = ggplot2::element_text(color = ink, hjust = 0,
                                                margin = ggplot2::margin(b = 8)),
      plot.caption      = ggplot2::element_text(color = ink, size = ggplot2::rel(0.75),
                                                hjust = 0),
      plot.caption.position = "plot",
      legend.position   = "bottom",
      legend.title      = ggplot2::element_text(color = ink, face = "bold"),
      legend.text       = ggplot2::element_text(color = ink),
      strip.text        = ggplot2::element_text(color = ink, face = "bold", hjust = 0),
      strip.background  = ggplot2::element_blank(),
      plot.margin       = ggplot2::margin(12, 12, 12, 12)
    )
}
