# PowerPoint: plan, not yet built

UMC already publishes official PowerPoint templates on its Resources for Download page: `general.pptx` (modified 2026-10-15) and `general-2.pptx` (modified 2026-01-09). AURA Lab should build on them, not offer a rival deck.

## What a PowerPoint user needs

Nothing from AURA Lab. They download UMC's `general.pptx` and use it as UMC's instructions say.

## What a Quarto user needs

Quarto writes PowerPoint through pandoc, which looks for seven layouts by name: Title Slide, Title and Content, Section Header, Two Content, Comparison, Content with Caption, and Blank. UMC's `general.pptx` has 43 layouts under other names ("Top Bar Blank", "Spotlight Left", and so on). Tested 2026-11-28 with pandoc 3.9: all seven were reported missing and every slide fell back to pandoc's plain default layouts, so the output did not look like UMC's deck.

Making it work means adding or renaming seven layouts in UMC's slide master. UMC's own instruction slide says "Do not modify the master slides, only inserted slides," and the file carries the signature line. So the Quarto-ready copy needs UMC's approval, or UMC builds it.

## Proposed route

1. Ask UMC whether it will approve, or produce, a copy of `general.pptx` with the seven pandoc layout names mapped onto its existing designs.
2. Until then, PowerPoint users use UMC's file directly. The `siue` extension has document formats only (PDF and web); a slide format is not built.
3. Charts for either deck come from the `ggsiue` R package, whose palette follows the chart colors in UMC's deck (SIUE Red first, then grays).
