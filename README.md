# SIUE templates from AURA Lab

An R plotting theme and a Quarto document template in the colors and typefaces of the SIUE Visual Identity Requirements (University Marketing and Communications, version 092326v6, 2026-10-05). Built by AURA Lab in the Department of Mass Communications at Southern Illinois University Edwardsville.

These files carry no SIUE logo, wordmark, or signature line. `BRAND-PENDING-UMC.md` lists what waits on University Marketing and Communications.

| Folder | What it is |
|---|---|
| `r/ggsiue/` | R package: `theme_siue()`, `scale_fill_siue()`, `scale_color_siue()`, two continuous scales, and the palette |
| `_extensions/siue/` | Quarto extension with a web format (`siue-html`) and a PDF format (`siue-typst`) |
| `template.qmd` | A sample document that uses both |
| `pptx/` | Notes on PowerPoint; no file yet |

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

## Color rules

| Role | Color | Source |
|---|---|---|
| Text | Black on white | UMC guidance that text is black or white where contrast is a concern |
| Rules and accents | SIUE Red `#E5182D` | Guide p. 25: red is an accent; 4.67:1 on white |
| Groups in bars and boxes (`scale_fill_siue()`) | Red, Dark Gray `#343433`, Gold `#B9975B`, Gray `#CDD0CF` | Palette p. 25 plus the darkest gray in UMC's PowerPoint template; distinct under the three common forms of color blindness |
| Groups in lines and points (`scale_color_siue()`) | Red, Dark Gray `#343433`, Middle Gray `#898A89` | Each at least 3:1 against white, since a line cannot take an outline |
| Gradients | SIUE Red to dark red, or middle gray to dark gray | Guide p. 25: red gradients go darker, never lighter |

Gold and Gray fall below 3:1 against white, so give filled marks in those colors a black outline. Pair color with a second cue (shape, linetype, facets, or direct labels) so a chart reads without color.

## Fonts

Source Sans 3 and Source Serif 4 are the guide's digital typefaces (p. 28). Both use the SIL Open Font License, so the Quarto extension includes them for the PDF format (`_extensions/siue/fonts/`, licenses beside them). The web format uses the guide's system font stack: Source Sans where it is installed, then Arial. In R, `theme_siue(base_family = siue_font())` uses Source Sans or Arial with graphics devices that read installed fonts, such as 'ragg'.

URW Grotesk and ITC Slimbach are licensed typefaces and are not included.

## Accessibility

- The PDF format writes a tagged PDF and checks it against PDF/UA-1 as it builds, so a missing title, a skipped heading level, or a figure with no alt text stops the render. Give every figure a `fig-alt`.
- Every text color in the R theme clears 5:1 against its background.

## License

Code: MIT (`r/ggsiue/LICENSE`, `LICENSE`). Fonts: SIL Open Font License 1.1 (`_extensions/siue/fonts/`).
