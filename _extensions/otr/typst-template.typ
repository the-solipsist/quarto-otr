// OTR Symposium 2026 Conference Proceedings — Typst template
// Mirrors organiser-materials/Template - OTR Symposium 2026 Conference Proceedings.docx

#let otr-proceedings(
  title: none,
  authors: none,
  affiliations: none,
  abstract: none,
  keywords: none,
  doi: "XXX",
  published: "XXX",
  logo: "otr-proceedings-logo.png",
  body,
) = {
  set document(
    title: if title != none { title } else { "" },
    author: if authors != none {
      authors.map(a => if type(a) == dictionary { a.name } else { str(a) })
    } else { () },
  )

  set page(
    paper: "a4",
    margin: (
      top: 3.4cm,
      bottom: 3.2cm,
      left: 1.27cm,
      right: 1.27cm,
    ),
    header-ascent: 0.7cm,
    footer-descent: 1.1cm,
    header: context {
      if counter(page).get().first() == 1 {
        block(width: 100%, {
          grid(
            columns: (auto, 1fr),
            align: (left + horizon, right + top),
            image(logo, width: 3.4cm),
            stack(
              dir: ttb,
              spacing: 4pt,
              text(size: 7pt, font: "Raleway", [
                #emph(strong[DOI: ])#strong[#doi]
              ]),
              v(2pt),
              text(size: 7pt, font: "Raleway", weight: "bold")[Proceedings of the OTR Symposium 2026],
              text(size: 7pt, font: "Raleway", weight: "bold")[Open Technology Research (OTR) \ 26 October to 27 October 2026],
              text(size: 7pt, font: "Raleway", weight: "bold")[Universitat de Barcelona | Barcelona, Catalonia, Spain],
            ),
          )
          v(6pt)
          line(length: 100%, stroke: 0.6pt + black)
        })
      } else {
        grid(
          columns: (auto, 1fr),
          align: (left + horizon, right + horizon),
          image(logo, width: 3.4cm),
          text(size: 7pt, font: "Raleway", [
            #emph(strong[DOI: ])#doi
          ]),
        )
      }
    },
    footer: context {
      if counter(page).get().first() == 1 {
        set text(size: 7pt, font: "Raleway")
        set par(leading: 0.45em)
        align(left, stack(
          dir: ttb,
          spacing: 3pt,
          [#emph(strong[Published: ])#strong[#published]],
          [#emph(strong[©2026 published by ])#strong[Open Technology Research]#emph(strong[ on behalf of the authors under ])#link("https://creativecommons.org/licenses/by/4.0/")[#text(fill: rgb("#1155cc"))[#underline[CC-BY-4.0 license]]]],
        ))
      } else {
        align(center, text(size: 9pt, font: "Raleway", counter(page).display("1")))
      }
    },
  )

  set text(
    font: "Raleway",
    size: 10pt,
    fill: black,
    lang: "en",
  )

  set par(
    justify: false,
    leading: 0.58em,
    spacing: 0.9em,
  )

  // Headings: Level 1 is 11pt bold ALL CAPS (numbered so @sec-* cross-refs resolve)
  set heading(numbering: "1.1")

  show heading.where(level: 1): it => {
    v(15pt, weak: true)
    let num = if it.numbering != none {
      counter(heading).display(it.numbering) + ". "
    } else { "" }
    block(
      sticky: true,
      below: 9pt,
      text(size: 11pt, weight: "bold", [#num#upper(it.body)]),
    )
  }

  show heading.where(level: 2): it => {
    v(12pt, weak: true)
    let num = if it.numbering != none {
      counter(heading).display(it.numbering) + " "
    } else { "" }
    block(
      sticky: true,
      below: 6pt,
      text(size: 10.5pt, weight: "bold", [#num#it.body]),
    )
  }

  show heading.where(level: 3): it => {
    v(9pt, weak: true)
    let num = if it.numbering != none {
      counter(heading).display(it.numbering) + " "
    } else { "" }
    block(
      sticky: true,
      below: 4pt,
      text(size: 10pt, weight: "bold", style: "italic", [#num#it.body]),
    )
  }

  // Tables & figures
  show table: set text(size: 9pt)
  show figure.caption: set text(size: 9pt, style: "italic")

  // Footnotes
  set footnote.entry(indent: 0pt)
  show footnote.entry: set text(size: 8.5pt)

  // --- Title block ---
  if title != none {
    block(below: 10pt, text(size: 18pt, weight: "regular", title))
  }

  if authors != none and authors.len() > 0 {
    let author-parts = ()
    let aff-lines = ()
    let seen-affs = ()
    let aff-counter = 0
    for (idx, a) in authors.enumerate() {
      if type(a) == dictionary {
        let affs = if "affiliations" in a and a.affiliations != none {
          a.affiliations
        } else { () }

        let nums = ()
        for (aidx, aff) in affs.enumerate() {
          let aff-text = if type(aff) == dictionary { aff.text } else { str(aff) }
          let n = if type(aff) == dictionary and "number" in aff and aff.number != "" {
            str(aff.number)
          } else {
            aff-counter += 1
            str(aff-counter)
          }
          nums.push(n)

          if not seen-affs.contains(n) {
            seen-affs.push(n)
            if aidx == 0 {
              let contact-items = ()
              if "email" in a and a.email != none and a.email != "" {
                let em = a.email.replace("\\@", "@")
                contact-items.push(link("mailto:" + em)[#em])
              }
              if "orcid" in a and a.orcid != none and a.orcid != "" {
                let orcid-url = "https://orcid.org/" + a.orcid
                contact-items.push(
                  link(orcid-url)[#box(baseline: 15%, image("_extensions/otr/orcid-icon.svg", height: 0.95em))#h(0.25em)#orcid-url]
                )
              } else if "url" in a and a.url != none and a.url != "" {
                contact-items.push(link(a.url)[#a.url])
              }
              if contact-items.len() > 0 {
                aff-lines.push([#super[#emph[#n]] #aff-text#"; "#contact-items.join(", ")])
              } else {
                aff-lines.push([#super[#emph[#n]] #aff-text])
              }
            } else {
              aff-lines.push([#super[#emph[#n]] #aff-text])
            }
          }
        }

        let is-corr = ("corresponding" in a and a.corresponding == true)
        let mark = nums.join(",") + (if is-corr { ",*" } else { "" })
        if mark != "" {
          author-parts.push([#a.name#super[#mark]])
        } else {
          author-parts.push([#a.name])
        }
      } else {
        author-parts.push([#a])
      }
    }

    block(below: 8pt, text(size: 10pt, weight: "bold", author-parts.join(", ")))
    if aff-lines.len() > 0 {
      block(below: 16pt, {
        set text(size: 8pt)
        set par(leading: 0.45em, spacing: 0.35em)
        for line in aff-lines {
          block(below: 2pt, line)
        }
      })
    }
  }

  // --- Abstract ---
  if abstract != none {
    v(10pt)
    align(center, text(size: 11pt, weight: "bold")[ABSTRACT])
    v(6pt)
    pad(x: 1.27cm, {
      set par(justify: true, leading: 0.55em)
      set text(size: 10pt)
      abstract
    })
    v(10pt)
  }

  // --- Keywords ---
  if keywords != none and keywords.len() > 0 {
    let kw-text = if type(keywords) == array { keywords.join("; ") } else { str(keywords) }
    block(below: 10pt, [
      #text(size: 11pt, weight: "bold")[KEYWORDS: ]#text(size: 10pt)[#kw-text.]
    ])
  }

  // --- Body ---
  body
}
