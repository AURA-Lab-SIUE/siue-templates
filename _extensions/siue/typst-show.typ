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
)
