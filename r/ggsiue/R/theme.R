#' Brand font for plots
#'
#' Picks the font family [theme_siue()] uses, so a plot gets the brand guide's
#' typeface where the computer has it and a safe fallback where it does not.
#' It never stops a plot with a font error.
#'
#' The order follows the guide (version 092326v6, printed pp. 26 to 28):
#'
#' 1. The family named in `options(ggsiue.font = )`, when it is installed
#'    (upper and lower case do not matter). This is the switch for the guide's
#'    licensed print faces (URW Grotesk and ITC Slimbach), which this package
#'    cannot ship.
#' 2. Source Sans 3, then Source Sans Pro. Source Sans is the guide's digital
#'    face and is free on Google Fonts.
#' 3. Arial, the guide's named fallback.
#' 4. The graphics device's own sans-serif font (`""`), when none of those
#'    is installed.
#'
#' When the result is not Source Sans, one message per R session says which
#' font is in use. The message is skipped while a document is knitting, and
#' `options(ggsiue.quiet = TRUE)` turns it off.
#'
#' Base R's `pdf()` device, which `ggsave("plot.pdf")` uses, cannot embed an
#' installed font and normally stops with "invalid font type" on any family it
#' does not know. `siue_font()` therefore registers the family with the `pdf()`
#' and `postscript()` devices as an alias of Helvetica, so those two devices
#' draw the text in Helvetica (a fallback in the guide's web font stack, p. 39)
#' and every other device draws the brand font. On Windows it also registers
#' the family with the window and bitmap devices. To embed the brand font in a
#' PDF, use `ggsave("plot.pdf", device = cairo_pdf)`.
#'
#' These registrations change the session's `pdfFonts()`, `postscriptFonts()`,
#' `ps.options()`, and (on Windows) `windowsFonts()` tables by adding one
#' family name. They change no existing entry.
#'
#' @return A font family name, or `""` for the graphics device's own font.
#' @examples
#' siue_font()
#' @export
siue_font <- function() {
  installed <- installed_families()
  wanted <- getOption("ggsiue.font")
  if (is_family(wanted)) {
    # Match the way the operating system does, without regard to case, and
    # use the installed spelling.
    found <- installed[tolower(installed) == tolower(wanted)]
    if (length(found) > 0) {
      register_family(found[[1]])
      return(found[[1]])
    }
    say_once(
      paste0("option:", tolower(wanted)),
      "ggsiue: the font in options(ggsiue.font = \"", wanted, "\") is not ",
      "installed on this computer, so plots use the next font in the SIUE order."
    )
  }
  for (family in c("Source Sans 3", "Source Sans Pro")) {
    if (family %in% installed) {
      register_family(family)
      return(family)
    }
  }
  if ("Arial" %in% installed) {
    register_family("Arial")
    say_once(
      "fallback",
      "ggsiue: plots use Arial, the SIUE brand guide's fallback font, because ",
      "Source Sans 3 is not installed on this computer. Nothing is wrong. To ",
      "use Source Sans 3, install it free from ",
      "https://fonts.google.com/specimen/Source+Sans+3 and restart R."
    )
    return("Arial")
  }
  say_once(
    "fallback",
    "ggsiue: plots use the graphics device's own sans-serif font, because ",
    "neither Source Sans 3 nor Arial is installed on this computer. Nothing ",
    "is wrong. To use Source Sans 3, install it free from ",
    "https://fonts.google.com/specimen/Source+Sans+3 and restart R."
  )
  ""
}

# One non-empty font family name.
is_family <- function(x) {
  is.character(x) && length(x) == 1 && !is.na(x) && nzchar(x)
}

# Families installed on this computer, listed once per R session (a new font
# needs a restart of R anyway). A separate function so tests can replace it.
installed_families <- function() {
  if (is.null(cache$families)) {
    cache$families <- tryCatch(unique(systemfonts::system_fonts()$family),
                               error = function(e) character())
  }
  cache$families
}

cache <- new.env(parent = emptyenv())

# Make `family` safe on the base devices that keep their own font tables.
# pdf() stops on an unknown family and postscript() warns on every string, so
# the family becomes an alias of Helvetica there. The Windows devices warn on every string and fall
# back, so the family is registered by name. Other devices look fonts up by
# name on their own. Nothing here can stop a plot: a failed registration only
# means the device keeps its usual behavior.
register_family <- function(family) {
  if (!is_family(family) || family %in% c("sans", "serif", "mono")) {
    return(invisible(family))
  }
  try(silent = TRUE, {
    if (!family %in% names(grDevices::pdfFonts())) {
      alias <- stats::setNames(list(grDevices::pdfFonts()$Helvetica), family)
      do.call(grDevices::pdfFonts, alias)
    }
  })
  try(silent = TRUE, {
    if (!family %in% names(grDevices::postscriptFonts())) {
      alias <- stats::setNames(list(grDevices::postscriptFonts()$Helvetica), family)
      do.call(grDevices::postscriptFonts, alias)
    }
    # postscript() also needs the family declared when the device opens.
    declared <- grDevices::ps.options()$fonts
    if (!family %in% declared) grDevices::ps.options(fonts = c(declared, family))
  })
  if (.Platform$OS.type == "windows") {
    try(silent = TRUE, {
      windows_fonts <- utils::getFromNamespace("windowsFonts", "grDevices")
      windows_font <- utils::getFromNamespace("windowsFont", "grDevices")
      if (!family %in% names(windows_fonts())) {
        do.call(windows_fonts, stats::setNames(list(windows_font(family)), family))
      }
    })
  }
  invisible(family)
}

# One message per key per R session, never inside a knitting document.
said <- new.env(parent = emptyenv())

say_once <- function(key, ...) {
  if (isTRUE(getOption("ggsiue.quiet")) ||
      isTRUE(getOption("knitr.in.progress")) ||
      exists(key, envir = said, inherits = FALSE)) {
    return(invisible(FALSE))
  }
  assign(key, TRUE, envir = said)
  message(...)
  invisible(TRUE)
}

#' SIUE ggplot2 theme
#'
#' A light theme with black text on white, gridlines in the brand guide's
#' Gray, and a left-aligned title. It follows the guide's color jobs (p. 25):
#' Black for typography, Gray for rules, and SIUE Red left to the data as the
#' accent. The theme draws no logo or wordmark.
#'
#' @param base_size Base font size in points. Default 12.
#' @param base_family Font family. The default, [siue_font()], is the brand
#'   guide's Source Sans where it is installed, then Arial, then the graphics
#'   device's own font. Any family named here is made safe for `pdf()` in the
#'   same way, so `ggsave("plot.pdf")` does not stop on it. Use `""` for the
#'   device's own font.
#' @return A [ggplot2::theme()] object.
#' @examples
#' library(ggplot2)
#' ggplot(penguins, aes(flipper_len, body_mass, color = species, shape = species)) +
#'   geom_point(na.rm = TRUE) +
#'   scale_color_siue() +
#'   theme_siue()
#' @export
theme_siue <- function(base_size = 12, base_family = siue_font()) {
  register_family(base_family)
  ink  <- siue_colors[["black"]]
  grid <- siue_colors[["gray"]]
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
