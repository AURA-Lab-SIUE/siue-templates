# Brand items pending University Marketing and Communications

No SIUE artwork is in this repository. Each item below waits on University Marketing and Communications (UMC).

| Item | State now | What moves it |
|---|---|---|
| University signature line in the PDF and web formats | Built as an option that is off by default (`siue-signature:`). It shows a file the user downloads from UMC and adds nothing when unset. | UMC's answer on whether a shared template may show the signature line by default, and whether students may use it on course work. UMC's download page says all parties need UMC's consent to use the signature line and marks, and the guide asks for UMC review of third-party platforms that use SIUE branding (p. 39). |
| Signature line artwork inside this repository | Not included, and `.gitignore` skips UMC's file names | UMC's consent to redistribute its artwork. The guide says artwork must come directly from UMC, not from another website (p. 11). |
| AURA Lab lockup | Not included | The lockup UMC is building from the 2026-10-30 intake request (requested for 2026-12-18). It goes in the same slot: `siue-signature:` with the lockup file and `siue-signature-alt:` with its wording. |
| UMC's PowerPoint template inside this repository | Not included. `pptx/make-deck.R` builds a starter deck from the copy each user downloads from UMC, and leaves UMC's master slides, layouts, and artwork unchanged. | UMC's answer on whether its template, or a starter deck made from it, may be redistributed. Neither the file nor UMC's pages state terms, and the file holds the signature line. |
| Signature line on the research poster (`pptx/siue-poster-36x48.pptx`) | Not included. The poster is black text on white with one SIUE Red rule and no SIUE artwork. | UMC's answer on what it requires for the signature line on a student research poster, or a UMC poster template. The only SIUE poster file found is ITS Production Services' 2018 sheet, which predates the guide. |
| Quarto slides | Not offered | Quarto needs seven layout names that UMC's template does not have, and UMC's rule is not to modify its master slides |
| Package and extension names that contain "SIUE" (`ggsiue`, `siue`) | In use | UMC confirmation that a name in plain text does not read as an official UMC product |

## Already compliant, do not revert

- Every brand color is the guide's hex value (p. 25): Red `#E5182D`, Gold `#B9975B`, Gray `#CDD0CF`, and Black. SIUE Red stays `#E5182D`, the value in the guide and on the instruction slide of UMC's PowerPoint template, although that template's color theme stores `#E5182C`.
- The default chart colors are SIUE Red, then grays, the order of the charts in UMC's PowerPoint template. Gold is not in a default palette (its swatch note in the guide points to mascot use).
- The only other colors are white, grays from the color theme of UMC's own PowerPoint template, and one shade of SIUE Red for the dark end of the gradient (p. 25: gradients go darker). Two of the grays are data colors (`#343433` and `#898A89`), and `#343433` is also the poster's heading bar. The poster file's color theme lists four more of UMC's grays (`#4B4C4B`, `#6D6E6C`, `#A9AAA8`, and `#CACBCA`); nothing on the poster uses them.
- Text is black on white, or white on Dark Gray in the poster's heading bars (12.5:1); red is never used for text.
- Document fonts are the guide's digital faces (p. 28), Source Sans and Source Serif, with the guide's own fallbacks, Arial and Times New Roman. Slides and posters use Arial, as UMC's PowerPoint template does. The licensed print faces are not included.
- The signature line slot uses official artwork only, at the upper left, alone, with clear space equal to its height on every side (pp. 6, 8, and 19). Nothing in the code recolors, crops, or redraws it.
- The PDF is tagged and checked against PDF/UA-1 at compile time.
