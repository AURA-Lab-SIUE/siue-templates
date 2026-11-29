approved <- toupper(c(siue_colors, siue_grays))

# Forget the once-per-session messages so each test starts clean.
reset_said <- function() rm(list = ls(said), envir = said)

sample_plot <- function() {
  ggplot2::ggplot(datasets::penguins, ggplot2::aes(species, fill = species)) +
    ggplot2::geom_bar(color = "black") +
    ggplot2::labs(title = "Penguins by species") +
    scale_fill_siue() +
    theme_siue()
}

test_that("brand colors match the guide's hex values", {
  expect_identical(unname(siue_colors[c("red", "gold", "gray", "black")]),
                   c("#E5182D", "#B9975B", "#CDD0CF", "#000000"))
})

test_that("brand colors match the guide's RGB values (p. 25)", {
  guide_rgb <- cbind(red = c(229, 24, 45), gold = c(185, 151, 91),
                     gray = c(205, 208, 207), black = c(0, 0, 0))
  got <- grDevices::col2rgb(siue_colors[colnames(guide_rgb)])
  expect_equal(unname(got), unname(guide_rgb))
})

test_that("the supporting grays are the two from UMC's PowerPoint theme", {
  expect_identical(siue_grays, c(gray_900 = "#343433", gray_600 = "#898A89"))
})

test_that("the categorical palettes use only approved colors", {
  expect_true(all(toupper(siue_pal("fill")(4)) %in% approved))
  expect_true(all(toupper(siue_pal("color")(3)) %in% approved))
})

test_that("the fill palette is red then three grays, with no gold", {
  expect_identical(toupper(siue_pal("fill")(4)),
                   c("#E5182D", "#343433", "#898A89", "#CDD0CF"))
  expect_false(toupper(siue_colors[["gold"]]) %in% toupper(siue_pal("fill")(4)))
})

test_that("the categorical palettes refuse one color too many", {
  expect_error(siue_pal("fill")(5), "facet_wrap")
  expect_error(siue_pal("color")(4), "facet_wrap")
})

test_that("every line and text color clears 3:1 against white", {
  ratios <- vapply(siue_pal("color")(3), contrast_ratio, numeric(1), "#FFFFFF")
  expect_true(all(ratios >= 3))
})

test_that("both sequential palettes start at 3:1 or more against white", {
  for (p in c("red", "gray")) {
    expect_gte(contrast_ratio(siue_seq_pal(p)(0), "#FFFFFF"), 3)
  }
})

test_that("continuous scales accept a guide argument", {
  expect_s3_class(scale_fill_siue_c(guide = "legend"), "ScaleContinuous")
})

test_that("every theme text color clears the 5:1 house floor on the plot background", {
  th <- theme_siue(base_family = "")
  bg <- th$plot.background$fill
  elements <- c("text", "axis.text", "axis.title", "plot.title", "plot.subtitle",
                "plot.caption", "legend.title", "legend.text", "strip.text")
  for (el in elements) {
    col <- ggplot2::calc_element(el, ggplot2::theme_grey() + th)$colour
    expect_gte(contrast_ratio(col, bg), 5)
  }
})

test_that("every color the theme sets is a guide color", {
  th <- theme_siue(base_family = "")
  set <- c(th$text$colour, th$axis.line$colour, th$panel.grid.major$colour,
           th$panel.background$fill, th$plot.background$fill)
  expect_true(all(toupper(set) %in% toupper(c(siue_colors, "white"))))
  expect_identical(toupper(th$panel.grid.major$colour), "#CDD0CF")
})

test_that("the red sequential scale starts at SIUE Red and only darkens", {
  pal <- siue_seq_pal("red")
  expect_identical(toupper(pal(0)), "#E5182D")
  ratios <- vapply(pal(seq(0, 1, by = 0.25)), contrast_ratio, numeric(1), "#FFFFFF")
  expect_true(all(diff(ratios) > 0))
})

test_that("the red scale ends on a shade of SIUE Red, not a new color", {
  red <- grDevices::col2rgb(siue_colors[["red"]])
  shade <- grDevices::col2rgb(siue_seq_pal("red")(1))
  expect_equal(as.vector(shade), as.vector(round(red * 0.4)))
})

test_that("siue_font returns one family name", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  expect_type(siue_font(), "character")
  expect_length(siue_font(), 1)
})

test_that("siue_font follows the guide's order", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  local_mocked_bindings(installed_families = function() c("Arial", "Source Sans 3"))
  expect_identical(siue_font(), "Source Sans 3")
  local_mocked_bindings(installed_families = function() c("Arial", "Source Sans Pro"))
  expect_identical(siue_font(), "Source Sans Pro")
  local_mocked_bindings(installed_families = function() c("Arial", "Georgia"))
  expect_identical(siue_font(), "Arial")
  local_mocked_bindings(installed_families = function() "Georgia")
  expect_identical(siue_font(), "")
})

test_that("a missing brand font gives one message, not an error", {
  withr::local_options(ggsiue.quiet = NULL, ggsiue.font = NULL,
                       knitr.in.progress = NULL)
  local_mocked_bindings(installed_families = function() character())
  reset_said()
  expect_message(font <- siue_font(), "device's own sans-serif font")
  expect_identical(font, "")
  expect_no_message(siue_font())
  reset_said()
  local_mocked_bindings(installed_families = function() "Arial")
  expect_message(siue_font(), "Arial, the SIUE brand guide's fallback")
  expect_no_message(siue_font())
  reset_said()
})

test_that("no font message with Source Sans, while knitting, or when quiet", {
  withr::local_options(ggsiue.quiet = NULL, ggsiue.font = NULL,
                       knitr.in.progress = NULL)
  reset_said()
  local_mocked_bindings(installed_families = function() "Source Sans 3")
  expect_no_message(siue_font())
  local_mocked_bindings(installed_families = function() "Arial")
  withr::with_options(list(knitr.in.progress = TRUE), expect_no_message(siue_font()))
  withr::with_options(list(ggsiue.quiet = TRUE), expect_no_message(siue_font()))
  reset_said()
})

test_that("options(ggsiue.font = ) switches the family when it is installed", {
  withr::local_options(ggsiue.quiet = NULL, knitr.in.progress = NULL)
  reset_said()
  local_mocked_bindings(installed_families = function() c("Arial", "URW Grotesk T"))
  withr::local_options(ggsiue.font = "URW Grotesk T")
  expect_identical(siue_font(), "URW Grotesk T")
  expect_true("URW Grotesk T" %in% names(grDevices::pdfFonts()))
  withr::local_options(ggsiue.font = "urw grotesk t")
  expect_identical(siue_font(), "URW Grotesk T")
  withr::local_options(ggsiue.font = "Not A Real Font")
  assign("fallback", TRUE, envir = said)  # the Arial note is tested above
  expect_message(font <- siue_font(), "is not installed")
  expect_identical(font, "Arial")
  expect_no_message(siue_font())
  withr::local_options(ggsiue.font = "Another Missing Font")
  expect_message(siue_font(), "Another Missing Font")
  reset_said()
})

test_that("theme_siue() takes an odd base_family without touching the font tables", {
  before <- names(grDevices::pdfFonts())
  expect_no_error(theme_siue(base_family = NULL))
  expect_no_error(theme_siue(base_family = NA_character_))
  # ggplot2 itself warns about a vector of families; only the error matters here.
  expect_no_error(suppressWarnings(theme_siue(base_family = c("Arial", "Georgia"))))
  expect_identical(names(grDevices::pdfFonts()), before)
  expect_false("NA" %in% grDevices::ps.options()$fonts)
})

test_that("the default theme carries the brand font", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  local_mocked_bindings(installed_families = function() "Source Sans 3")
  expect_identical(theme_siue()$text$family, "Source Sans 3")
  expect_identical(theme_siue(base_family = "")$text$family, "")
})

test_that("ggsave to PDF works with any font the theme can pick", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  for (families in list("Source Sans 3", "Arial", character())) {
    local_mocked_bindings(installed_families = function() families)
    f <- withr::local_tempfile(fileext = ".pdf")
    expect_no_error(suppressMessages(
      ggplot2::ggsave(f, sample_plot(), width = 5, height = 3.5)
    ))
    expect_gt(file.size(f), 0)
  }
})

test_that("ggsave to EPS works without a font error or warning", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  for (families in list("Source Sans 3", "Arial", character())) {
    local_mocked_bindings(installed_families = function() families)
    f <- withr::local_tempfile(fileext = ".eps")
    expect_no_warning(suppressMessages(
      ggplot2::ggsave(f, sample_plot(), width = 5, height = 3.5)
    ))
    expect_gt(file.size(f), 0)
  }
})

test_that("a family passed to theme_siue() does not stop pdf()", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  f <- withr::local_tempfile(fileext = ".pdf")
  p <- sample_plot() + theme_siue(base_family = "Some Licensed Face")
  expect_no_error(suppressMessages(ggplot2::ggsave(f, p, width = 5, height = 3.5)))
})

test_that("the base bitmap device draws the default theme without a font warning", {
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  f <- withr::local_tempfile(fileext = ".png")
  expect_no_warning({
    grDevices::png(f, width = 800, height = 500, res = 120)
    print(sample_plot())
    grDevices::dev.off()
  })
  expect_gt(file.size(f), 0)
})

test_that("a plot with the theme and scales renders with ragg", {
  skip_if_not_installed("ragg")
  withr::local_options(ggsiue.quiet = TRUE, ggsiue.font = NULL)
  f <- withr::local_tempfile(fileext = ".png")
  ragg::agg_png(f, width = 800, height = 500, res = 120)
  print(sample_plot())
  grDevices::dev.off()
  expect_gt(file.size(f), 0)
})
