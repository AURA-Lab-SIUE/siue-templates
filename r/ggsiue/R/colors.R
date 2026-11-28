#' SIUE brand colors
#'
#' The four colors of the SIUE primary palette (Visual Identity Requirements,
#' version 092326v6, 2026-10-05, printed page 25) plus white, which the same
#' page names as the color that gives a layout "openness and breathing room."
#' Each hex value is the guide's own.
#'
#' The guide gives each color a job (p. 25): Black is for typography; SIUE Red
#' is the accent, used on purpose and not in large areas; Gray is for secondary
#' information, backgrounds, rules, and supporting graphics; Gold is a
#' supporting accent, and its swatch note says it is used mainly for Eddie the
#' Cougar and other mascot work.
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
#' Two supporting grays for data, taken from the color theme of University
#' Marketing and Communications' official PowerPoint template (`general.pptx`,
#' theme colors Dark 2 and Accent 4). They are not in the brand guide's
#' palette. They are here because a chart needs dark neutrals that the palette
#' does not have, and UMC's own template is where UMC supplies them: its chart
#' slides draw their series in SIUE Red and the theme's grays.
#'
#' The package uses them only as data colors, never for text, rules, or
#' backgrounds.
#'
#' @format A named character vector of two hex colors, darkest first.
#' @source `siue.edu/marketing-and-communications/services/graphic-design/img/powerpoint/general.pptx`,
#'   file `ppt/theme/theme1.xml`, last modified 2026-10-15. Linked from UMC's
#'   Resources for Download page.
#' @examples
#' siue_grays
#' @export
siue_grays <- c(
  gray_900 = "#343433",  # Dark 2, 12.46:1 vs white
  gray_600 = "#898A89"   # Accent 4, 3.47:1 vs white
)

# The dark end of the red sequential scale: a shade of SIUE Red (40% red, 60%
# black, mixed in sRGB). The guide asks that gradients from SIUE Red go "to a
# darker shade rather than a lighter tint" (p. 25) and names no second color.
siue_red_shade <- grDevices::rgb(
  t(round(grDevices::col2rgb(siue_colors[["red"]]) * 0.4)),
  maxColorValue = 255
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
