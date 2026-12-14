
// ==================================================
// M.Tech AI & Data Science Engineering
// Professional A4 Academic Notes Template
// ==================================================

// --------------------------------------------------
// 1. PAGE CONFIGURATION
// --------------------------------------------------

#set page(
  paper: "a4",
  margin: (
    top: 20mm,
    bottom: 19mm,
    left: 17mm,
    right: 17mm,
  ),
  numbering: none,

  // Running header
  header: context {
    if counter(page).get().first() > 1 {
      align(right)[
        #text(
          size: 8pt,
          fill: luma(110),
        )[M.Tech | AI & Data Science Engineering]
      ]
    }
  },

  // Dynamic page numbering
  footer: context {
    align(center)[
      #text(size: 8pt, fill: luma(110))[
        #counter(page).display("1 / 1", both: true)
      ]
    ]
  },
)

// --------------------------------------------------
// 2. GLOBAL TYPOGRAPHY
// --------------------------------------------------

#set text(
  font: "New Computer Modern",
  size: 10.5pt,
  fill: rgb("#202938"),
)

#set par(
  justify: true,
  leading: 0.72em,
  spacing: 0.55em,
  first-line-indent: 0pt,
)

// --------------------------------------------------
// 3. HEADING STYLES
// --------------------------------------------------

// Main topic heading
#show heading.where(level: 1): it => {
  set block(
    above: 1.2em,
    below: 0.7em,
  )
  set text(
    size: 19pt,
    weight: "bold",
    fill: rgb("#17365D"),
  )
  it
}

// Main sections
#show heading.where(level: 2): it => {
  set block(
    above: 1.1em,
    below: 0.5em,
  )
  set text(
    size: 14pt,
    weight: "bold",
    fill: rgb("#24558A"),
  )
  it
}

// Subsections
#show heading.where(level: 3): it => {
  set block(
    above: 0.8em,
    below: 0.35em,
  )
  set text(
    size: 11.5pt,
    weight: "bold",
    fill: rgb("#34495E"),
  )
  it
}

// --------------------------------------------------
// 4. BLOCKQUOTES / CALLOUTS
// --------------------------------------------------

// Pandoc's Typst writer emits #blockquote[...], #horizontalrule and
// #endnote(...); because this template replaces Pandoc's default
// template, those helpers must be defined here.

#let blockquote(body) = block(
  fill: luma(246),
  stroke: (
    left: 3pt + rgb("#3978B9"),
  ),
  inset: 10pt,
  radius: 3pt,
  width: 100%,
  above: 0.7em,
  below: 0.7em,
)[
  #set text(size: 9.5pt)
  #body
]

#let horizontalrule = line(
  length: 100%,
  stroke: 0.5pt + luma(200),
)

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

// Definition lists (Pandoc emits #terms)
#show terms: it => {
  it.children
    .map(child => [
      #strong[#child.term]
      #block(inset: (left: 1.5em, top: -0.4em))[#child.description]
    ])
    .join()
}

// --------------------------------------------------
// 5. CODE BLOCKS
// --------------------------------------------------

#show raw.where(block: true): it => block(
  fill: luma(247),
  stroke: 0.5pt + luma(220),
  inset: 9pt,
  radius: 3pt,
  width: 100%,
  above: 0.5em,
  below: 0.5em,
)[
  #text(
    font: "DejaVu Sans Mono",
    size: 8pt,
    fill: rgb("#253247"),
  )[#it]
]

// --------------------------------------------------
// 6. INLINE CODE
// --------------------------------------------------

#show raw.where(block: false): it => box(
  fill: luma(242),
  inset: (x: 3pt, y: 1.5pt),
  radius: 2pt,
)[
  #text(
    font: "DejaVu Sans Mono",
    size: 8.5pt,
    fill: rgb("#24558A"),
  )[#it]
]

// --------------------------------------------------
// 7. LISTS
// --------------------------------------------------

#set list(
  indent: 1.2em,
  body-indent: 0.4em,
  spacing: 0.35em,
)

#set enum(
  indent: 1.2em,
  body-indent: 0.4em,
  spacing: 0.35em,
)

// --------------------------------------------------
// 8. TABLES
// --------------------------------------------------

#show table: set table(
  stroke: 0.5pt + luma(210),
  inset: 6pt,
  align: left,
)

// --------------------------------------------------
// 9. LINKS
// --------------------------------------------------

#show link: set text(
  fill: rgb("#2563A6"),
)

// --------------------------------------------------
// 10. DOCUMENT CONTENT
// --------------------------------------------------

$body$
