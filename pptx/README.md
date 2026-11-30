# Slides and posters

## Slides: start from UMC's PowerPoint template

University Marketing and Communications (UMC) publishes SIUE's PowerPoint template on its [Resources for Download](https://www.siue.edu/marketing-and-communications/services/graphic-design/wordmarks-for-download.shtml) page in two versions:

| Link on UMC's page | File | Last changed |
|---|---|---|
| General - Option 1 | `general.pptx` | 2026-10-15 |
| General - Option 2 | `general-2.pptx` | 2026-01-09 |

Use Option 1. It is the newer file, and the only one changed since the brand guide's 2026-10-05 revision. Both share one color theme and the same 43 layouts.

This repository does not include either file. UMC prefers that users get the template from its page, so that they always have the current version. Download the file there.

What UMC's template sets:

- **Font:** Arial, for headings and body.
- **Colors:** SIUE Red first, then grays. Charts in the template draw their series in that order.
- **Signature line:** already placed by UMC, in the red bar at the top of most layouts or on a red tag in a corner. Leave it where UMC put it.
- **One rule,** from the template's first slide: "Do not modify the master slides, only inserted slides."

### Make a starter deck with R

`make-deck.R` builds a five-slide deck on UMC's own layouts: a cover, an outline, a chart made with `ggsiue`, a two-column slide, and a closing slide. It reads UMC's file and writes a new one. It does not change UMC's file, its master slides, its layouts, or its artwork.

1. Download "General - Option 1" from UMC's Resources for Download page. The file is named `general.pptx`.
2. Put `general.pptx` and `make-deck.R` in the same folder, and open that folder in VS Code.
3. Install the packages once, from the R console:

   ```r
   install.packages(c("officer", "ggplot2", "remotes"))
   remotes::install_github("AURA-Lab-SIUE/siue-templates", subdir = "r/ggsiue")
   ```

4. Open `make-deck.R`, change the four lines under "Change these", and run the whole script.
5. Open the new file, `my-deck.pptx`, in PowerPoint, and edit the slides there.

The script stops if `my-deck.pptx` is already in the folder, so it cannot replace a deck you have edited. To make another starter deck, rename the first one.

For any other chart that goes on a slide, set the font to Arial and make the text large enough to read from the back of a room:

```r
library(ggplot2)
library(ggsiue)
options(ggsiue.font = "Arial")

ggplot(penguins, aes(x = species, fill = species)) +
  geom_bar(color = "black") +
  scale_fill_siue() +
  theme_siue(base_size = 20)
```

### Quarto slides are not offered

Quarto writes PowerPoint through pandoc, which looks for seven layouts by name (Title Slide, Title and Content, Section Header, Two Content, Comparison, Content with Caption, and Blank). UMC's template uses other names, so pandoc falls back to its own plain layouts (tested 2026-11-28 with pandoc 3.9). Renaming UMC's layouts would change the master slides, which UMC's rule forbids. The R script above works with UMC's layouts as they are.

## Poster: 36 by 48 inches

`siue-poster-36x48.pptx` is a research poster starter from AURA Lab: 48 inches wide and 36 inches tall, four columns, and a heading bar for each section. Open it in PowerPoint and type over the prompts.

- **Size and columns** follow the 36 by 48 inch sheet from ITS Production Services, which prints student posters ([Student Poster Printing](https://kb.siue.edu/page.php?id=78504)). ITS asks for text of at least 24 points and headings of at least 36 points; the starter uses 32 and 54.
- **Colors and font** follow the brand guide (p. 25) and UMC's PowerPoint template: Arial, black text on white, white text on Dark Gray heading bars, and one SIUE Red rule under the title. The file's color theme lists SIUE Red and the grays of UMC's PowerPoint theme, so a shape or chart added in PowerPoint starts in those colors.
- **The title** has room for two lines. A longer title shrinks to fit when you type it in PowerPoint.
- **No SIUE logo or signature line** is in the file. UMC decides who may use the signature line; see "University signature line" in the main README. A version with the signature line will be added after UMC's Artwork Review.

Make a chart for the poster 22 inches wide and 14 inches tall, with text as large as the poster's own:

```r
library(ggplot2)
library(ggsiue)
options(ggsiue.font = "Arial")

chart <- ggplot(penguins, aes(x = species, fill = species)) +
  geom_bar(color = "black") +
  scale_fill_siue() +
  theme_siue(base_size = 32)

ggsave("chart.png", chart, width = 22, height = 14, dpi = 300)
```

Before you send the poster to print, save it as a PDF (File, then Save As, then PDF) and check the PDF at full size.

`build-poster.py` is the script that made the poster file, kept here so the file can be rebuilt.
