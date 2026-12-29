// The TALOS style for a PDF made with Typst (https://typst.app). In a document:
//
//     #import "/submodules/talos-style/pdf/talos.typ": *
//     #show: talos.with(title: "The manual", subtitle: "Version 2")
//     #cover("The manual", subtitle: "Version 2")
//
// The colours come from tokens.json each time the document is made. Fonts: pdf/fonts, given to Typst as a font path.

#let tokens = json("../tokens.json")

/// '#rrggbb' or 'rgb(r g b / a)' of tokens.json as a colour.
#let parse(text) = {
  if text.starts-with("#") { return rgb(text) }
  let n = text.matches(regex("[\d.]+")).map(m => float(m.text))
  rgb(int(n.at(0)), int(n.at(1)), int(n.at(2)), n.at(3) * 100%)
}
#let colour = tokens.colour.pairs().map(((k, v)) => ((k): parse(v))).join()
#let weight-text = tokens.weight.text
#let weight-title = tokens.weight.title
#let round = tokens.size.round-row * 0.5pt
#let sans = ("Manrope", "DejaVu Sans Mono")
#let mono-font = "DejaVu Sans Mono"

// Code in the colours that the documentation sites have (mkdocs/material.css)
#let code-theme = {
  let part(scope, value) = "<dict><key>scope</key><string>" + scope + "</string><key>settings</key><dict><key>foreground</key><string>" + value + "</string></dict></dict>"
  bytes(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>name</key><string>TALOS</string><key>settings</key><array><dict><key>settings</key><dict><key>foreground</key><string>#ebebeb</string></dict></dict>"
      + part("comment", "#999999")
      + part("keyword, storage", tokens.colour.blue)
      + part("string", "#a8e6b8")
      + part("constant", tokens.colour.amber)
      + part("entity, support", tokens.colour.cyan)
      + "</array></dict></plist>",
  )
}

/// A panel: glass, as far as paper has it.
#let panel(body, inset: 10pt, width: 100%, ..args) = block(
  width: width, inset: inset, radius: round, fill: colour.list.transparentize(45%), stroke: 0.6pt + colour.line, ..args, body,
)

/// The first page.
#let cover(title, subtitle: none, facts: none, note: none, picture: none) = {
  v(if picture == none { 5.2cm } else { 2.6cm })
  block(below: 14pt, text(32pt, weight: weight-title, tracking: -0.02em, title))
  if subtitle != none { block(below: 18pt, text(15pt, fill: colour.soft, subtitle)) }
  line(length: 2.4cm, stroke: (paint: colour.amber, thickness: 2.4pt, cap: "round"))
  if facts != none { block(above: 18pt, facts) }
  if picture != none { block(above: 22pt, clip: true, radius: round * 1.4, picture) }
  v(1fr)
  if note != none { text(8pt, fill: colour.soft, note) }
  pagebreak(weak: true)
}

/// Pages, text, headings, tables and code of the whole document.
#let talos(title: none, subtitle: none, paper: "a4", size: 9pt, body) = {
  let back = colour.back
  set page(
    paper: paper,
    margin: (top: 2.2cm, bottom: 2cm, x: 2cm),
    fill: back,
    // a little light behind the page, as on the documentation sites
    background: {
      place(top + right, dx: 5cm, dy: -7cm, circle(radius: 9cm, fill: gradient.radial(back.mix((rgb(46, 84, 104), 38%)), back)))
      place(bottom + left, dx: -7cm, dy: 5cm, circle(radius: 9cm, fill: gradient.radial(back.mix((rgb(27, 60, 82), 28%)), back)))
    },
    header: context if counter(page).get().first() > 1 {
      set text(7.5pt, fill: colour.soft)
      [#title #h(1fr) #subtitle]
      v(-5pt)
      line(length: 100%, stroke: 0.5pt + colour.line)
    },
    footer: context {
      set text(7.5pt, fill: colour.soft)
      h(1fr)
      counter(page).display("1 of 1", both: true)
    },
  )
  set text(font: sans, size: size, weight: weight-text, fill: colour.ink)
  set par(leading: 0.68em)
  set line(stroke: 0.5pt + colour.line)
  show strong: set text(weight: weight-title)
  // Manrope has no italics
  show emph: it => text(fill: colour.cyan, style: "normal", it.body)
  show heading: set text(weight: weight-title, tracking: -0.01em)
  show heading.where(level: 1): set text(19pt)
  show heading.where(level: 1): set block(above: 24pt, below: 13pt)
  show heading.where(level: 2): set text(14pt)
  show heading.where(level: 2): set block(above: 18pt, below: 9pt)
  show heading.where(level: 3): set text(11pt)
  show heading.where(level: 3): set block(above: 14pt, below: 7pt)
  show link: set text(fill: colour.blue)
  set outline.entry(fill: text(fill: colour.line, repeat[.#h(2pt)]))
  set list(marker: text(fill: colour.cyan)[•])
  set enum(numbering: n => text(fill: colour.cyan, weight: weight-title)[#n.])
  set raw(theme: code-theme)
  show raw: set text(font: mono-font, size: 1.08em, ligatures: false)
  show raw.where(block: false): it => highlight(fill: colour.well, radius: 2pt, extent: 1.2pt, top-edge: 0.86em, bottom-edge: -0.24em, it)
  show raw.where(block: true): it => panel(inset: 8pt, above: 8pt, below: 10pt, it)
  set table(
    stroke: (_, y) => (bottom: if y == 0 { 0.8pt + colour.cyan.transparentize(45%) } else { 0.5pt + colour.line }),
    fill: (_, y) => if y > 0 and calc.even(y) { white.transparentize(96%) },
    inset: (x: 6pt, y: 5pt),
  )
  show table: set par(justify: false)
  // the first row is the header; a table without one can set it back to colour.ink and weight-text
  show table.cell.where(y: 0): set text(fill: colour.cyan, weight: weight-title)
  show figure.caption: set text(8pt, fill: colour.soft)
  body
}
