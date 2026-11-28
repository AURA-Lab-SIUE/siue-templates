# Brand items pending University Marketing and Communications

Nothing in this repository displays an SIUE mark. Each item below is held back until UMC rules on it.

| Item | Where it would go | What restores it |
|---|---|---|
| SIUE signature line on the PDF title page | `_extensions/siue/typst-template.typ`, title block, in its own band above the title with its own height of clearspace (guide pp. 7, 19) | UMC consent to use the signature line in a redistributed template; official PNG from the UMC download page, never redrawn |
| SIUE signature line in the web header | `_extensions/siue/siue.scss` and a header partial | Same |
| PowerPoint template | `pptx/` | UMC either approves a Quarto-compatible copy of its `general.pptx` or supplies one (see `pptx/README.md`) |
| AURA Lab lockup | Nowhere yet | The lockup UMC is building from the 2026-10-30 intake request (requested for 2026-12-18) |
| Package and extension names that contain "SIUE" (`ggsiue`, `siue`) | Package and extension metadata | UMC confirmation that a name in plain text does not read as an official UMC product |

## Already compliant, do not revert

- Palette limited to p. 25 colors plus the grays in UMC's own PowerPoint theme.
- Text is black on white; red never carries text.
- Fonts are the p. 28 digital faces with the guide's own fallbacks.
- The PDF is tagged and checked against PDF/UA-1 at compile time.
