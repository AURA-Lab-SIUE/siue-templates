# SIUE templates from AURA Lab

An R plotting theme, a Quarto document template, a slide deck starter, and a research poster in the colors and typefaces of the SIUE Visual Identity Requirements (University Marketing and Communications, version 092326v6, 2026-10-05). Built by AURA Lab in the Department of Mass Communications at Southern Illinois University Edwardsville.

This repository holds no SIUE logo, wordmark, or signature line. A document or poster made with it shows none unless you add one (see "University signature line" below), and a slide deck shows the signature line only where UMC's own PowerPoint template places it. `BRAND-PENDING-UMC.md` lists what waits on University Marketing and Communications (UMC).

| Folder | What it is |
|---|---|
| `r/ggsiue/` | R package: `theme_siue()`, `scale_fill_siue()`, `scale_color_siue()`, two continuous scales, and the palette |
| `_extensions/siue/` | Quarto extension with a web format (`siue-html`) and a PDF format (`siue-typst`) |
| `template.qmd` | A sample document that uses both |
| `pptx/` | Slides and posters: an R script that starts a deck from UMC's own PowerPoint template, and a 36 by 48 inch poster file (`pptx/README.md`) |

## Install

The R package, from the R console:

```r
remotes::install_github("AURA-Lab-SIUE/siue-templates", subdir = "r/ggsiue")
```

The Quarto extension, from a terminal open in your project folder (needs Quarto 1.9 or later):

```bash
quarto add AURA-Lab-SIUE/siue-templates --no-prompt
```

## Use

In R, add the theme and a scale to any ggplot:

```r
library(tidyverse)
library(ggsiue)

ggplot(penguins, aes(x = species, fill = species)) +
  geom_bar(color = "black") +
  scale_fill_siue() +
  theme_siue()
```

In a Quarto document, change the format in the header at the top:

```yaml
format: siue-html
```

Use `siue-typst` instead for a PDF.

Set `warning: false` in the chunk options, as `template.qmd` does, to keep "built under R version" warnings out of the document.

## Colors

Every brand color is the guide's own hex value (printed p. 25).

| Color | Hex | The guide's job for it (p. 25) | Where these templates use it |
|---|---|---|---|
| Black | `#000000` | Typography, contrast, and emphasis | All text, axis lines, table rules, and outlines |
| SIUE Red | `#E5182D` | The accent, used on purpose and not in large areas | The rule under the title, the first data color |
| Gray | `#CDD0CF` | Secondary information, backgrounds, rules, and supporting graphics | Chart gridlines, page rules, callout title bars, a data color |
| Gold | `#B9975B` | A supporting accent; its swatch note says it is used mainly for Eddie the Cougar and mascot work | Not used by default; in the R package as `siue_colors[["gold"]]` |
| White | `#FFFFFF` | Openness and breathing room | Every background |

Two more grays appear as data colors: Dark Gray `#343433` and Middle Gray `#898A89`. Dark Gray is also the heading bar on the poster, behind white text. They are not in the guide. They come from the color theme of UMC's own PowerPoint template (`general.pptx` on UMC's [Resources for Download](https://www.siue.edu/marketing-and-communications/services/graphic-design/wordmarks-for-download.shtml) page, theme colors Dark 2 and Accent 4, last modified 2026-10-15), whose chart slides draw their series in SIUE Red and those grays. A chart needs dark neutrals, and this is where UMC supplies them.

| Scale | Colors | Why |
|---|---|---|
| Groups in bars and boxes (`scale_fill_siue()`) | Red, Dark Gray, Middle Gray, Gray | Red first and grays after, as in UMC's PowerPoint charts; distinct under the three common forms of color blindness |
| Groups in lines and points (`scale_color_siue()`) | Red, Dark Gray, Middle Gray | Each at least 3:1 against white, since a line cannot take an outline |
| Gradients (`scale_fill_siue_c()`) | SIUE Red to a shade of SIUE Red (40% red, 60% black), or Middle Gray to Dark Gray | Guide p. 25: gradients from SIUE Red go to a darker shade, never a lighter tint |

Text is black on white (white on Dark Gray in the poster's heading bars), following UMC's guidance that text is black or white where contrast is a concern. SIUE Red is 4.67:1 against white, so it is never used for text here. Gray falls below 3:1 against white, so give filled marks a black outline. Pair color with a second cue (shape, linetype, facets, or direct labels) so a chart reads without color (p. 25: "Never rely on color alone").

Code keeps Quarto's own syntax colors, which are not part of the brand palette.

## Fonts

Source Sans and Source Serif are the guide's digital typefaces (p. 28). Both use the SIL Open Font License, so they ship with the Quarto extension (`_extensions/siue/fonts/`, licenses beside them).

| Output | Typeface | Fallback named by the guide |
|---|---|---|
| PDF (`siue-typst`) | Source Sans 3 for headings, Source Serif 4 for the body, both embedded | Arial and Times New Roman (p. 27) |
| Web (`siue-html`) | Source Sans 3, embedded in the page | Arial, then Helvetica (the web font stack, p. 39) |
| Charts (`theme_siue()`) | Source Sans 3 where it is installed on the computer | Arial, then the graphics device's own font |
| Slides and posters (`pptx/`) | Arial, the font of UMC's PowerPoint template | Arial is itself the guide's fallback for presentations and Office files (p. 28) |

`theme_siue()` never stops a plot over a font. Where Source Sans 3 is not installed, it uses Arial and says so once per R session. Source Sans 3 is free at [Google Fonts](https://fonts.google.com/specimen/Source+Sans+3); install it and restart R to use it in charts. For a chart that goes on a slide or a poster, set `options(ggsiue.font = "Arial")` so it matches UMC's PowerPoint template.

Base R's `pdf()` device, which `ggsave("plot.pdf")` uses, cannot embed an installed font. There the chart text is drawn in Helvetica. To embed the brand font in a PDF chart, use `ggsave("plot.pdf", device = cairo_pdf)`.

### The licensed print faces

URW Grotesk and ITC Slimbach are the guide's primary print typefaces (p. 27). They are licensed, so this repository cannot include them. If they are installed on your computer, switch them on with the family names exactly as your font menu lists them:

```r
options(ggsiue.font = "URW Grotesk T")   # charts, set before theme_siue()
```

```yaml
siue-heading-font: "URW Grotesk T"   # Quarto header, PDF and web
siue-body-font: "ITC Slimbach"
```

A name that is not installed falls back to Source Sans and Source Serif in the PDF and to Source Sans on the web. A reader of the web page sees your font only if it is installed on their own computer.

## University signature line (optional, off by default)

UMC decides who may use the signature line:

- UMC's [Resources for Download](https://www.siue.edu/marketing-and-communications/services/graphic-design/wordmarks-for-download.shtml) page says "All parties must gain consent to use the SIUE signature line and marks through" UMC.
- The guide says to use only official artwork that comes directly from UMC, and never to redraw it, alter it, or copy it from another website (pp. 6, 11, and 22). That is why no artwork is in this repository.

When your use is one UMC allows, the Quarto formats can place the signature line for you:

1. Download a signature line file from UMC's Resources for Download page. Choose a version that the page marks for a white background.
2. Put the file in the same folder as your `.qmd` document.
3. Add one line to the document's header, with the file's exact name:

```yaml
siue-signature: "Signature_Left_SIUE_R.png"
```

The format then puts the signature line at the upper left, above the title, 2.5 inches wide, with nothing beside it and clear space on every side equal to its own height (pp. 8 and 19). It does not recolor, crop, or redraw the file.

- `siue-signature-width: 3in` changes the width. A width under 1.5 inches is refused so the letters stay legible. (The guide asks for a legible size and sets no number, p. 20.)
- `siue-signature-alt:` changes the text a screen reader speaks. The default is "Southern Illinois University Edwardsville".
- Remove the line, or write `siue-signature: false`, to turn it off.

Keep the artwork out of any public repository of your own. This one's `.gitignore` skips files named `Signature_*`.

## Accessibility

- The PDF format writes a tagged PDF and checks it against PDF/UA-1 as it builds, so a missing title, a skipped heading level, or a figure with no alt text stops the render. Give every figure a `fig-alt`.
- Every text color in the R theme and the web format clears 5:1 against its background, above the WCAG 2.1 AA minimum of 4.5:1 that the guide requires (p. 25).
- Long code lines wrap in the web format, so no code block needs sideways scrolling.

## License

Code: MIT (`r/ggsiue/LICENSE`, `LICENSE`). Fonts: SIL Open Font License 1.1 (`_extensions/siue/fonts/`).
