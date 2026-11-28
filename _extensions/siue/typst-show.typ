#show: siue-doc.with(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(by-author)$
  authors: (
$for(by-author)$
    ( name: [$it.name.literal$] ),
$endfor$
  ),
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(abstract)$
  abstract: [$abstract$],
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$endif$
$if(footer)$
  footer: [$footer$],
$endif$
$if(siue-heading-font-typst)$
  heading-font: $siue-heading-font-typst$,
$endif$
$if(siue-body-font-typst)$
  body-font: $siue-body-font-typst$,
$endif$
$if(siue-signature-typst)$
  signature: $siue-signature-typst$,
  signature-width: $siue-signature-width-typst$,
  signature-alt: $siue-signature-alt-typst$,
$endif$
)
