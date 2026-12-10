// The Seeds of Renaissance Manifesto: its own layout, an A5 booklet, in two
// variants.
//
// The manifesto is not a paper, so it does not use the sor style's paper
// anatomy (title page, imprint, chapters, back cover). It borrows that
// style's tokens (colours, faces) and nothing else; sor.typ is not changed
// for it. Both variants are proposals for the design repo.
//
//   a  after Sylvie Barbier's 2024 booklet of the Art of the Second
//      Renaissance manifesto: a white cover with the title large in Restora
//      extra light, a line in red and the mark at the foot; inside, one
//      centred column and titles in the same light Restora
//   b  bold: night cover in Polyamine, a narrow rail with section numerals,
//      pull quotes, the Manifesto part on sunlight, a night back page
//
// Chosen with `--input variant=a|b`. Content arrives from manifesto.lua as
// calls to the devices below.

#import "/typst/lib/util.typ": dropcap
#import "/typst/lib/styles/sor.typ": TRACK, colour as sor-colour, lead

#let variant = sys.inputs.at("variant", default: "a")
#assert(variant in ("a", "b"), message: "variant must be a or b")
#let B = variant == "b"

// ---- Tokens ---------------------------------------------------------------
// sunlight is in the design system's tokens.css; the sor print style has no
// use for it, so it is not in sor.typ.
#let colour = sor-colour + (sunlight: rgb("#fbefc4"))

// Restora's licensed TTFs have an empty family name, which is how Typst
// lists them: "" selects them. "Restora" comes first for a machine where
// the family is named properly. Fraunces is the tokens' fallback.
#let fonts = (
  display: "Polyamine",
  quote: ("Restora", "", "Fraunces"),
  body: "Bricolage Grotesque Text",
  label: "Apfel Grotezk",
)

#let ASSETS = "/typst/build/manifesto/assets/"

// ---- Geometry: A5 ---------------------------------------------------------
#let PAGE = (width: 148mm, height: 210mm)
#let EDGE = 14mm // variant b: outer margin, both sides
#let RAIL = 13mm // variant b: the column left of the text, for numerals
#let GUT = 4mm
#let MEASURE = if B { PAGE.width - 2 * EDGE - RAIL - GUT } else { 102mm }
#let FULL = RAIL + GUT + MEASURE // variant b: rail and text together
#let margin = if B {
  (left: EDGE + RAIL + GUT, right: EDGE, top: 22mm, bottom: 21mm)
} else {
  (left: (PAGE.width - MEASURE) / 2, right: (PAGE.width - MEASURE) / 2, top: 23mm, bottom: 27mm)
}
#let BODY = 9.5pt
#let LH = 13.5pt
#let size = (
  part: if B { 34pt } else { 27pt },
  section: 14.5pt,
  epigraph: 11.5pt,
  note: 8pt,
  label: 6.5pt,
)

// ---- Small pieces ---------------------------------------------------------
#let lbl(body, fill: colour.muted, weight: 400) = text(
  font: fonts.label,
  size: size.label,
  tracking: TRACK,
  weight: weight,
  fill: fill,
  number-type: "lining",
  hyphenate: false,
  upper(body),
)
#let quote-face(body, ..args) = text(font: fonts.quote, weight: 400, hyphenate: false, ..args, body)
#let display-face(body, ..args) = text(font: fonts.display, hyphenate: false, ..args, body)
// The titling face: a's is the light Restora of the art manifesto booklet,
// b's is Polyamine, the design system's display face.
#let title-face(body, ..args) = if B { display-face(body, ..args) } else { quote-face(body, weight: 200, ..args) }
#let wordmark(sz, fill: colour.ink) = text(font: fonts.display, size: sz, fill: fill)[Seeds #text(
    font: fonts.quote,
    style: "italic",
    size: 0.82em,
  )[of] Renaissance]

// A seed drawing, recoloured for a dark ground where asked.
#let seed-image(name, width, fill: none) = {
  let path = if name.starts-with("/") { name } else { ASSETS + name + ".svg" }
  if fill == none { image(path, width: width) } else {
    image(bytes(read(path).replace("#1b1916", fill.to-hex())), format: "svg", width: width)
  }
}

// In variant b, set something across the rail and the text column.
#let full-width(above: 0pt, below: 0pt, body) = block(above: above, below: below, breakable: false, if B {
  move(dx: -(RAIL + GUT), block(width: FULL, body))
} else { body })
// In variant b, hang something in the rail, level with what follows.
#let in-rail(body, dy: 0pt) = place(top + left, dx: -(RAIL + GUT), dy: dy, box(width: RAIL, align(right, body)))

// ---- Furniture ------------------------------------------------------------
#let part-name = state("mf-part", none)
#let opening-mark = [#metadata(none) <mf-opening>]
#let bare-mark = [#metadata(none) <mf-bare>]

#let furniture(title) = context {
  let pg = here().page()
  if query(<mf-bare>).any(m => m.location().page() == pg) { return }
  let folio = lbl(fill: colour.ink, counter(page).display("1"))
  let opening = query(<mf-opening>).any(m => m.location().page() == pg)
  let part = part-name.get()
  if B {
    if not opening {
      place(top + left, dx: EDGE, dy: 10mm, box(width: FULL, {
        lbl(title)
        h(1fr)
        if part != none { lbl(part) }
      }))
    }
    place(top + left, dx: EDGE, dy: PAGE.height - 12mm, box(width: FULL, align(right, folio)))
  } else {
    if not opening and part != none {
      place(top + left, dy: 11mm, box(width: PAGE.width, align(center, lbl(part))))
    }
    place(top + left, dy: PAGE.height - 13mm, box(width: PAGE.width, align(center, folio)))
  }
}

// ---- Covers ---------------------------------------------------------------
#let cover(meta) = if B {
  page(margin: 0pt, fill: colour.night, {
    bare-mark
    set par(first-line-indent: 0pt, justify: false)
    place(top + left, dx: EDGE, dy: 17mm, wordmark(11pt, fill: colour.chalk))
    place(top + left, dx: EDGE, dy: 50mm, block(width: PAGE.width - 2 * EDGE, {
      set par(leading: 0.16em)
      display-face(size: 50pt, fill: colour.chalk, meta.title)
    }))
    place(top + left, dx: EDGE, dy: 128mm, block(width: 100mm, quote-face(
      size: 14pt,
      style: "italic",
      weight: 300,
      fill: colour.chalk,
      meta.description,
    )))
    place(bottom + left, dx: EDGE - 1.5mm, dy: -16mm, grid(
      columns: 3,
      column-gutter: 4mm,
      ..("sunflower", "wheat", "acorn").map(s => seed-image(s, 12mm, fill: colour.chalk)),
    ))
    place(bottom + right, dx: -EDGE, dy: -17mm, lbl(fill: colour.night-muted, meta.url))
  })
} else {
  // The composition of the art manifesto's cover: title large and light at
  // the top left, one line in red below the middle, the mark at the foot.
  page(margin: 0pt, {
    bare-mark
    set par(first-line-indent: 0pt, justify: false)
    place(top + left, dx: 17mm, dy: 22mm, block(width: 114mm, {
      set par(leading: 0.3em)
      title-face(size: 44pt, meta.title)
    }))
    place(top + left, dx: 17mm, dy: 124mm, block(width: 110mm, quote-face(
      size: 14pt,
      fill: colour.red,
      meta.description,
    )))
    place(bottom + left, dx: 17mm, dy: -19mm, lbl(meta.url))
    place(bottom + right, dx: -17mm, dy: -15mm, image("/typst/sor-assets/sor-mark.png", width: 15mm))
  })
}

// The last word: where the manifesto lives. b closes on night.
#let closing(meta) = if B {
  page(margin: 0pt, fill: colour.night, {
    bare-mark
    set par(first-line-indent: 0pt, justify: false)
    place(bottom + left, dx: EDGE, dy: -16mm, grid(
      columns: (17mm, auto),
      column-gutter: 3mm,
      align: horizon,
      image("/typst/sor-assets/sor-mark-inverted.png", width: 17mm),
      {
        set par(leading: 2pt)
        text(font: fonts.display, size: 14pt, fill: colour.chalk)[Seeds #text(
            font: fonts.quote,
            style: "italic",
            size: 0.82em,
          )[of] \ Renaissance]
      },
    ))
    place(bottom + right, dx: -EDGE, dy: -17mm, lbl(fill: colour.night-muted, meta.url))
  })
} else {
  page(margin: 0pt, {
    bare-mark
    place(bottom + center, dy: -17mm, {
      set align(center)
      image("/typst/sor-assets/sor-mark.png", width: 15mm)
      v(2.5mm)
      wordmark(11pt)
      v(1.5mm)
      lbl(meta.url)
    })
  })
}

// ---- Devices --------------------------------------------------------------

#let dedication(body) = if B {
  page(margin: 0pt, {
    bare-mark
    place(bottom + left, dx: EDGE, dy: -28mm, block(width: 108mm, {
      set par(justify: false, leading: 0.34em)
      quote-face(size: 24pt, style: "italic", weight: 300, body)
    }))
  })
} else {
  page({
    bare-mark
    v(1fr)
    align(center, block(width: 66mm, {
      set par(justify: false, leading: 0.5em)
      quote-face(size: 14.5pt, style: "italic", weight: 300, body)
    }))
    v(1.4fr)
  })
}

// A part: Preface, Introduction, Manifesto, Essay, the principles. Each
// starts a page. In variant b the Manifesto part sits on sunlight.
#let part(index: 1, title: [], head, body) = {
  set page(fill: colour.sunlight) if B and title == [Manifesto]
  pagebreak(weak: true)
  part-name.update(title)
  opening-mark
  head
  if B {
    v(1mm)
    full-width({
      line(length: 100%, stroke: 0.8pt + colour.ink)
      v(4mm)
      set par(justify: false, leading: 0.2em)
      title-face(size: size.part, title)
    })
    v(9mm)
  } else {
    v(9mm)
    align(center, block(width: 100%, {
      set par(justify: false, leading: 0.3em)
      title-face(size: size.part, title)
    }))
    v(10mm)
  }
  body
}

// Lines of even length: the text is set in the narrowest width that still
// takes as few lines as the full width would, so no word is left alone on
// the last line. For short centred or display text only.
#let balanced(body) = layout(size => context {
  let full = size.width
  let h = measure(block(width: full, body)).height
  // the narrowest width that keeps the same number of lines
  let (lo, hi) = (full * 0.3, full)
  for _ in range(12) {
    let mid = (lo + hi) / 2
    if measure(block(width: mid, body)).height > h { lo = mid } else { hi = mid }
  }
  block(width: hi + 1pt, body)
})

// A numbered section of the essay or the principles.
#let section(number: "", title: [], head) = block(above: LH * 1.9, below: LH * 0.75, sticky: true, {
  head
  set par(justify: false, first-line-indent: 0pt, leading: lead(size.section, 18.5pt))
  if B {
    context {
      let num = quote-face(size: 20pt, weight: 300, number-type: "lining", top-edge: "cap-height", bottom-edge: "baseline", number)
      // sit the numeral's baseline on the title's first baseline
      in-rail(num, dy: size.section * 0.8 - measure(num).height)
    }
    quote-face(size: size.section, title)
  } else {
    balanced(quote-face(size: size.section, weight: 300)[#number. #title])
  }
})

// An epigraph under a heading: one or more lines, and perhaps a source.
#let epigraph(attribution: none, lines) = {
  let fs = size.epigraph
  block(above: LH, below: LH * 1.2, width: 100%, breakable: false, sticky: true, {
    set par(justify: false, first-line-indent: 0pt, leading: lead(fs, 16pt))
    quote-face(size: fs, style: "italic", fill: if B { colour.ink } else { colour.muted }, lines.join(linebreak()))
    if attribution != none {
      v(6pt, weak: true)
      block(lbl(attribution))
    }
  })
}

// The Introduction's first paragraph: a three-line capital. Polyamine in b;
// in a, the light Restora of the titles.
#let opening-par(body) = if B {
  dropcap(body, lines: 3, font: fonts.display, fill: colour.ink, gap: 0.4em)
} else {
  dropcap(body, lines: 3, font: fonts.quote, fill: colour.ink, gap: 0.3em)
}

// The four statements that open the Manifesto part.
#let statements(lines) = if B {
  full-width(below: 8mm, {
    set par(justify: false, leading: 0.22em, spacing: 4mm)
    for l in lines { par(display-face(size: 18.5pt, l)) }
  })
} else {
  block(above: 0pt, below: LH * 1.75, width: 100%, stroke: (y: 0.5pt + colour.ink), inset: (y: 6.5mm), align(center, {
    set par(justify: false, leading: lead(13pt, 17.5pt), spacing: 9pt)
    for l in lines { par(quote-face(size: 13pt, l)) }
  }))
}

// Lines set alone, in the poetic voice.
#let verse(lines) = {
  let fs = if B { 14.5pt } else { 12.5pt }
  let body = {
    set par(justify: false, leading: lead(fs, fs * 1.34))
    show emph: it => it.body // all of it is italic already
    quote-face(size: fs, style: "italic", weight: 300, lines.join(linebreak()))
  }
  if B { full-width(above: LH * 1.4, below: LH * 1.4, body) } else {
    block(above: LH * 1.4, below: LH * 1.4, width: 100%, breakable: false,
      align(center, if lines.len() == 1 { balanced(body) } else { body }))
  }
}

// A seed mark closes a part.
#let seed(path) = block(above: 6.5mm, below: 0pt, width: 100%, if B {
  seed-image(path, 10mm)
} else {
  align(center, seed-image(path, 10mm))
})

// The litany of 21: numbered like verses, the numerals large, light and
// muted in their own column; the last line in the titling face.
#let litany(seed-mark: none, items) = {
  let nsize = if B { 18pt } else { 16pt }
  let col = if B { RAIL + GUT } else { 10mm }
  let last = items.len()
  let gap = if B { LH * 0.88 } else { LH * 0.7 }
  let one(i, item) = {
    let final = i == last
    let fs = if final { if B { 21pt } else { 18pt } } else { BODY }
    block(above: if final { LH * 1.3 } else { gap }, below: 0pt, width: 100%, breakable: false, {
      context {
        let num = quote-face(
          size: nsize,
          style: "italic",
          weight: 300,
          fill: colour.muted,
          number-type: "lining",
          top-edge: "cap-height",
          bottom-edge: "baseline",
          str(i),
        )
        place(top + left, dx: -col, dy: fs * 0.8 - measure(num).height, box(
          width: col - (if B { GUT } else { 3mm }),
          align(right, num),
        ))
      }
      if final {
        set par(justify: false, leading: 0.28em)
        title-face(size: fs, item)
        // the seed mark that closes the part stays with the last line
        if seed-mark != none { seed(seed-mark) }
      } else { item }
    })
  }
  // the last lines go over a page together: the final one never stands alone
  let tail = calc.min(4, last)
  for (i, item) in items.slice(0, last - tail).enumerate(start: 1) { one(i, item) }
  block(above: gap, below: 0pt, width: 100%, breakable: false, {
    for (k, item) in items.slice(last - tail).enumerate() { one(last - tail + k + 1, item) }
  })
  v(LH)
}

// An italic paragraph straight under a section heading: the section's question.
#let lead-in(body) = block(above: LH * 0.5, below: LH, sticky: true, emph(body))

#let note(body) = block(above: LH, below: LH, {
  set text(size: size.note, style: "italic", fill: colour.muted)
  set par(leading: lead(size.note, 11.5pt))
  body
})

// A colophon, kept in one piece with the seed mark that follows it, if any.
#let colophon(label: [], seed-mark: none, body) = block(above: 8mm, below: LH, width: 100%, breakable: false, {
  block(width: 100%, stroke: (top: 0.5pt + colour.rule), inset: (top: 4mm), {
    block(below: 5pt, lbl(fill: colour.ink, label))
    set text(size: size.note, style: "italic", fill: colour.muted)
    set par(leading: lead(size.note, 12pt))
    body
  })
  if seed-mark != none { seed(seed-mark) }
})

// A sentence lifted from the paragraph that follows it. Variant b only.
#let pullquote(body) = if B {
  full-width(above: LH * 1.4, below: LH * 1.4, block(width: 100%, stroke: (y: 0.8pt + colour.ink), inset: (y: 5mm), {
    set par(justify: false, leading: lead(16pt, 20pt))
    quote-face(size: 16pt, body)
  }))
}

// ---- The template ---------------------------------------------------------
// meta: the front matter (title, description, url).
#let manifesto(meta: (:), doc) = {
  set document(title: meta.title, description: meta.description)
  set page(
    width: PAGE.width,
    height: PAGE.height,
    fill: colour.page,
    margin: margin,
    foreground: furniture(meta.title),
  )
  set text(
    font: fonts.body,
    size: BODY,
    weight: 350,
    fill: colour.ink,
    lang: "en",
    region: "GB",
    hyphenate: false, // ragged right, and a text to be read aloud: no broken words
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    number-type: "old-style",
  )
  set par(
    justify: false,
    leading: lead(BODY, LH),
    spacing: lead(BODY, LH) + LH * 0.5, // half a line between paragraphs
    first-line-indent: 0pt,
  )
  show strong: set text(weight: 600)
  // red for links out, as in the papers
  show link: it => if type(it.dest) == str { text(fill: colour.red, it) } else { it }
  // headings are bookmarks and link targets; the devices draw the titles
  show heading: it => block(height: 0pt, above: 0pt, below: 0pt, hide(it.body))

  cover(meta)
  doc
  // A stitched booklet has a multiple of four pages: blank pages go before
  // the closing page, which is the back cover.
  [#metadata(none) <mf-end>]
  context {
    let last = locate(<mf-end>).page()
    let pad = calc.rem(4 - calc.rem(last + 1, 4), 4)
    for _ in range(pad) { page(bare-mark + hide[.]) }
  }
  closing(meta)
}
