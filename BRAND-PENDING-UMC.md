# Brand items pending University Marketing and Communications

No SIUE artwork is in this repository. Each item below waits on University Marketing and Communications (UMC).

| Item | State now | What moves it |
|---|---|---|
| University signature line in the PDF and web formats | Built as an option that is off by default (`siue-signature:`). It shows a file the user downloads from UMC and adds nothing when unset. | UMC's answer on whether a shared template may show the signature line by default, and whether students may use it on course work. UMC's download page says all parties need UMC's consent to use the signature line and marks, and the guide asks for UMC review of third-party platforms that use SIUE branding (p. 39). |
| Signature line artwork inside this repository | Not included, and `.gitignore` skips UMC's file names | UMC's consent to redistribute its artwork. The guide says artwork must come directly from UMC, not from another website (p. 11). |
| AURA Lab lockup | Not included | The lockup UMC is building from the 2026-10-30 intake request (requested for 2026-12-18). It goes in the same slot: `siue-signature:` with the lockup file and `siue-signature-alt:` with its wording. |
| PowerPoint template | Not built (`pptx/README.md`) | UMC either approves a Quarto-compatible copy of its `general.pptx` or supplies one |
| Package and extension names that contain "SIUE" (`ggsiue`, `siue`) | In use | UMC confirmation that a name in plain text does not read as an official UMC product |

## Already compliant, do not revert

- Every brand color is the guide's hex value (p. 25): Red `#E5182D`, Gold `#B9975B`, Gray `#CDD0CF`, and Black.
- The only other colors are white, two data grays from UMC's own PowerPoint theme (`#343433` and `#898A89`), and one shade of SIUE Red for the dark end of the gradient (p. 25: gradients go darker).
- Text is black on white; red is never used for text.
- Fonts are the guide's digital faces (p. 28), Source Sans and Source Serif, with the guide's own fallbacks, Arial and Times New Roman. The licensed print faces are not included.
- The signature line slot uses official artwork only, at the upper left, alone, with clear space equal to its height on every side (pp. 6, 8, and 19). Nothing in the code recolors, crops, or redraws it.
- The PDF is tagged and checked against PDF/UA-1 at compile time.
