# make-deck.R
# Start a slide deck from SIUE's official PowerPoint template.
#
# Before you run this:
#   1. Download "General - Option 1" (general.pptx) from University Marketing
#      and Communications:
#      https://www.siue.edu/marketing-and-communications/services/graphic-design/wordmarks-for-download.shtml
#   2. Put general.pptx in the same folder as this script.
#   3. Install the packages once:
#      install.packages(c("officer", "ggplot2", "remotes"))
#      remotes::install_github("AURA-Lab-SIUE/siue-templates", subdir = "r/ggsiue")
#
# The script does not change UMC's file. It reads it, leaves every master
# slide, layout, color, and logo as UMC made them, removes UMC's sample slides,
# and writes a new file, my-deck.pptx, with five starter slides for you to edit.
# It stops if my-deck.pptx is already in the folder, so it never replaces a
# deck you have edited.

library(officer)
library(ggplot2)
library(ggsiue)

# ---- Change these -----------------------------------------------------------

bar_title <- "Mass Communications"            # the red bar; it fits about 20 letters
deck_title <- "Flipper Length and Body Mass"  # the cover
presenter <- "Your Name"
occasion <- "Conference or course, Month 20XX"

# ---- File names (leave these as they are) -----------------------------------

template <- "general.pptx"      # UMC's file
output <- "my-deck.pptx"        # the deck this script writes

# ---- The chart --------------------------------------------------------------

# UMC's template uses Arial, so the chart does too.
options(ggsiue.font = "Arial")

chart <- ggplot(penguins, aes(x = flipper_len, y = body_mass, fill = species, shape = species)) +
  geom_point(size = 4, color = "black", na.rm = TRUE) +
  scale_fill_siue() +
  scale_shape_manual(values = c(21, 24, 22)) +
  labs(x = "Flipper length (mm)", y = "Body mass (g)", fill = "Species", shape = "Species") +
  theme_siue(base_size = 20)

chart_alt <- paste(
  "Scatter plot of body mass against flipper length for three penguin species.",
  "Body mass rises with flipper length, and Gentoo penguins are the largest."
)

# ---- Build the deck ---------------------------------------------------------

if (!file.exists(template)) {
  stop(
    "Cannot find ", template, ". Download \"General - Option 1\" from UMC's ",
    "Resources for Download page and put it in this folder: ", getwd(),
    call. = FALSE
  )
}

if (file.exists(output)) {
  stop(
    output, " is already in this folder (", getwd(), "). Rename it or move it, ",
    "then run the script again. The script stops here so that it does not ",
    "replace a deck you have edited.",
    call. = FALSE
  )
}

deck <- read_pptx(template)

needed <- c("Top Bar w/ Centerd Text", "Top Title Full Image Two Column")
missing <- setdiff(needed, layout_summary(deck)$layout)
if (length(missing) > 0) {
  stop(
    "This file does not have the layouts the script uses (", paste(missing, collapse = ", "),
    "). Use \"General - Option 1\" from UMC's Resources for Download page.",
    call. = FALSE
  )
}

# Remove UMC's sample and instruction slides. The layouts stay.
while (length(deck) > 0) {
  deck <- remove_slide(deck, index = 1)
}

# The id of a placeholder on a layout, found by its place from the left, so
# that two placeholders with the same name can be told apart.
placeholder_id <- function(layout, label, position = 1) {
  found <- layout_properties(deck, layout = layout)
  found <- found[found$ph_label == label, ]
  found <- found[order(found$offx), ]
  found$id[position]
}

# One slide with a bar title, a heading, and a block of text.
text_slide <- function(deck, title, heading, lines) {
  layout <- "Top Bar w/ Centerd Text"
  deck <- add_slide(deck, layout = layout, master = "SIUE Master Theme")
  deck <- ph_with(deck, title, ph_location_type(type = "title"))
  deck <- ph_with(deck, heading, ph_location_label(ph_label = "Text Placeholder 2"))
  ph_with(deck, lines, ph_location_label(ph_label = "Text Placeholder 59"))
}

# 1. Cover
deck <- text_slide(deck, bar_title, deck_title, c(presenter, occasion))

# 2. Outline
deck <- text_slide(deck, bar_title, "Outline", c("Question", "Data and method", "Findings", "What it means"))

# 3. Chart: the heading states the finding, and the chart sits inside UMC's
# safe area (the dashed guides in the template).
deck <- add_slide(deck, layout = "Top Bar w/ Centerd Text", master = "SIUE Master Theme")
deck <- ph_with(deck, bar_title, ph_location_type(type = "title"))
deck <- ph_with(deck, "Body mass rises with flipper length", ph_location_label(ph_label = "Text Placeholder 2"))
deck <- ph_with(
  deck, chart,
  location = ph_location(left = 0.92, top = 2.25, width = 11.5, height = 4.5),
  alt_text = chart_alt
)

# 4. Two columns
layout <- "Top Title Full Image Two Column"
deck <- add_slide(deck, layout = layout, master = "SIUE Master Theme")
deck <- ph_with(deck, bar_title, ph_location_type(type = "title"))
deck <- ph_with(deck, "Method and findings", ph_location_label(ph_label = "Text Placeholder 2"))
deck <- ph_with(
  deck, c("344 penguins", "Three species", "Three islands"),
  ph_location_id(id = placeholder_id(layout, "Text Placeholder 59", 1))
)
deck <- ph_with(
  deck, c("Longer flippers, heavier birds", "Gentoo penguins are largest"),
  ph_location_id(id = placeholder_id(layout, "Text Placeholder 59", 2))
)

# 5. Close
deck <- text_slide(deck, bar_title, "Questions?", presenter)

print(deck, target = output)
message("Wrote ", output, " in ", getwd())
