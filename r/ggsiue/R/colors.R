#' SIUE brand colors
#'
#' The four colors of the SIUE primary palette (Visual Identity Requirements,
#' version 092326v6, 2026-10-05, printed page 25) plus white.
#'
#' Only black and white carry text. SIUE Red is 4.67:1 against white, which
#' passes WCAG 2.1 AA for text with no margin, so the theme keeps red for marks,
#' rules, and fills. Gold (2.75:1) and Gray (1.55:1) fall below the 3:1
#' non-text contrast floor against white (WCAG 2.1 SC 1.4.11), so a filled
#' gold or gray mark needs a black outline.
#'
#' @format A named character vector of hex colors.
#' @source University Marketing and Communications, SIUE Visual Identity
#'   Requirements and Brand Guidelines, version 092326v6, p. 25.
#' @examples
#' siue_colors
#' @export
siue_colors <- c(
  red   = "#E5182D",  # PMS 186 C, 4.67:1 vs white
  gold  = "#B9975B",  # PMS 465, 2.75:1 vs white
  gray  = "#CDD0CF",  # PMS 427, 1.55:1 vs white
  black = "#000000",
  white = "#FFFFFF"
)

#' SIUE presentation grays
#'
#' The neutral ramp from the theme of University Marketing and Communications'
#' official PowerPoint template (`general.pptx`, theme colors Dark 2, Accent 2
#' to Accent 6, and Light 2). UMC's own chart slides pair SIUE Red with these
#' grays, which is the treatment the scales in this package follow.
#'
#' @format A named character vector of seven hex colors, darkest first.
#' @source `siue.edu/marketing-and-communications/services/graphic-design/img/powerpoint/general.pptx`,
#'   file `ppt/theme/theme1.xml`, last modified 2026-10-15.
#' @examples
#' siue_grays
#' @export
siue_grays <- c(
  gray_900 = "#343433",  # 12.46:1 vs white
  gray_800 = "#4B4C4B",  #  8.63:1
  gray_700 = "#6D6E6C",  #  5.13:1
  gray_600 = "#898A89",  #  3.47:1
  gray_500 = "#A9AAA8",  #  2.33:1
  gray_400 = "#CACBCA",  #  1.63:1
  gray_300 = "#E3E3E2"   #  1.28:1
)

# Contrast ratio between two colors (WCAG 2.1 relative luminance).
contrast_ratio <- function(a, b) {
  lum <- function(hex) {
    m <- grDevices::col2rgb(hex) / 255
    m <- ifelse(m <= 0.04045, m / 12.92, ((m + 0.055) / 1.055)^2.4)
    as.vector(c(0.2126, 0.7152, 0.0722) %*% m)
  }
  l <- sort(c(lum(a), lum(b)), decreasing = TRUE)
  (l[1] + 0.05) / (l[2] + 0.05)
}
