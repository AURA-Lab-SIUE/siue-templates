approved <- toupper(c(siue_colors, siue_grays))

test_that("brand colors match the guide's hex values", {
  expect_identical(unname(siue_colors[c("red", "gold", "gray", "black")]),
                   c("#E5182D", "#B9975B", "#CDD0CF", "#000000"))
})

test_that("the categorical palettes use only approved colors", {
  expect_true(all(toupper(siue_pal("fill")(4)) %in% approved))
  expect_true(all(toupper(siue_pal("color")(3)) %in% approved))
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
  th <- theme_siue()
  bg <- th$plot.background$fill
  elements <- c("text", "axis.text", "axis.title", "plot.title", "plot.subtitle",
                "plot.caption", "legend.title", "legend.text", "strip.text")
  for (el in elements) {
    col <- ggplot2::calc_element(el, ggplot2::theme_grey() + th)$colour
    expect_gte(contrast_ratio(col, bg), 5)
  }
})

test_that("the red sequential scale starts at SIUE Red and only darkens", {
  pal <- siue_seq_pal("red")
  expect_identical(toupper(pal(0)), "#E5182D")
  ratios <- vapply(pal(seq(0, 1, by = 0.25)), contrast_ratio, numeric(1), "#FFFFFF")
  expect_true(all(diff(ratios) > 0))
})

test_that("siue_font returns a usable family", {
  expect_type(siue_font(), "character")
  expect_length(siue_font(), 1)
})

test_that("a plot with the theme and scales renders", {
  skip_if_not_installed("ragg")
  p <- ggplot2::ggplot(datasets::penguins,
                       ggplot2::aes(species, fill = species)) +
    ggplot2::geom_bar(color = "black") +
    scale_fill_siue() +
    theme_siue()
  f <- tempfile(fileext = ".png")
  ragg::agg_png(f, width = 800, height = 500, res = 120)
  print(p)
  grDevices::dev.off()
  expect_gt(file.size(f), 0)
})
