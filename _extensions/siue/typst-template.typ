// SIUE document layout for Quarto's Typst output.
// Palette and type follow the SIUE Visual Identity Requirements (v6, pp. 25-29):
// text is black, SIUE Red appears only as a rule, and the faces are
// Source Sans 3 (headings) and Source Serif 4 (body), both SIL OFL.
// No SIUE logo, wordmark, or signature line is drawn (see BRAND-PENDING-UMC.md).

#let siue-red = rgb("#E5182D")
#let siue-ink = rgb("#000000")
#let sans = ("Source Sans 3", "Arial")
#let serif = ("Source Serif 4", "Times New Roman")

#let siue-doc(
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  abstract: none,
  lang: "en",
  fontsize: 12pt,
  footer: none,
  body,
) = {
  // PDF/UA-1 needs a real document title, so a missing one stops the build.
  assert(title != none, message: "The siue format needs a title: line in the YAML header.")
  set document(title: title)
  // A unitless fontsize (fontsize: 11) is read as points.
  let fontsize = if type(fontsize) == length { fontsize } else { fontsize * 1pt }
  set page(
    paper: "us-letter",
    margin: 1in,
    numbering: "1",
    footer: context {
      set text(font: sans, size: 9pt, fill: siue-ink)
      if footer != none { footer }
      h(1fr)
      counter(page).display("1")
    },
  )
  set text(font: serif, size: fontsize, fill: siue-ink, lang: lang)
  set par(justify: false, leading: 0.75em, spacing: 1.1em)

  show heading: set text(font: sans, fill: siue-ink)
  // The title block draws its own level-1 heading; sections normally start at `##`.
  show heading.where(level: 1): set text(size: 1.75em, weight: "bold")
  show heading.where(level: 2): set text(size: 1.5em, weight: "bold")
  show heading.where(level: 3): set text(size: 1.25em, weight: "semibold")
  show heading.where(level: 4): set text(size: 1.05em, weight: "bold")
  show heading: set block(above: 1.4em, below: 0.7em)

  show link: underline
  show figure.caption: set text(font: sans, size: 0.85em)
  show table.cell.where(y: 0): set text(font: sans, weight: "bold")
  set table(stroke: (x, y) => if y == 0 { (bottom: 0.8pt + siue-ink) } else { none })

  if title != none {
    block(width: 100%, below: 1.6em, {
      show heading.where(level: 1): set text(size: 24pt, weight: "bold")
      show heading.where(level: 1): set block(above: 0pt, below: 10pt)
      show heading.where(level: 1): set par(leading: 0.35em)
      heading(level: 1, outlined: false, title)
      if subtitle != none {
        text(font: sans, size: 14pt, subtitle)
      }
      if authors.len() > 0 or date != none {
        v(0.6em)
        set text(font: sans, size: 0.95em)
        authors.map(a => a.name).join(", ")
        if authors.len() > 0 and date != none { [ · ] }
        if date != none { date }
      }
      v(0.6em)
      line(length: 100%, stroke: 2pt + siue-red)
    })
  }

  if abstract != none {
    block(inset: (left: 1em, right: 1em), below: 1.4em, {
      text(font: sans, weight: "bold", [Abstract])
      linebreak()
      abstract
    })
  }

  body
}
