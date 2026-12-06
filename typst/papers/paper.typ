// Any Seeds of Renaissance paper without an entry file of its own.
//
// Built by `typst/build-paper.sh <name>`, which reads the text from the
// papers repo (<name>/essay.md), converts it with scripts/sor.lua and puts
// the result, the frontmatter and the figures in typst/build/paper/.
//
// Optional frontmatter (subseries, part, licence, url, blurb, pdf:) is
// left out of the pages where a paper does not have it.
//
// Everything written comes from the essay's frontmatter: title-page fields
// at the top level, text only the PDF uses under `pdf:`. This file holds
// no text of its own.

#import "/typst/lib/styles/sor.typ": paper

#let fm = yaml("/typst/build/paper/meta.yaml")
#let pdf = fm.at("pdf", default: (:))
#let opt(k) = fm.at(k, default: none)
#let meta = (
  title: fm.title,
  subtitle: fm.subtitle,
  series-number: str(fm.series_number),
  subseries: opt("subseries"),
  part: str(fm.at("part", default: "")),
  authors: fm.authors,
  organisation: fm.organisation,
  running-title: fm.at("running_title", default: fm.title),
  version-note: if opt("version_note") != none { "v" + str(fm.version) + " · " + fm.published + " · " + fm.version_note },
)
#let year = str(fm.year)
#let site = fm.at("url", default: "https://seedsofrenaissance.org/papers")
#let url = site.replace(regex("^https?://"), "")
#let cover = sys.inputs.at("cover", default: none)

// "Rufus Pollock" -> "Pollock, R."
#let cite-name(n) = {
  let parts = n.split(" ")
  parts.last() + ", " + parts.first().first() + "."
}
// "A", "A and B", "A, B and C"
#let and-list(xs) = if xs.len() < 3 { xs.join(" and ") } else { xs.slice(0, -1).join(", ") + " and " + xs.last() }
#let licences = (
  "CC BY 4.0": [© #year the authors. Published under a Creative Commons Attribution 4.0 International licence (CC BY 4.0): you may share and adapt this work for any purpose, provided you credit the authors and link to the licence. #link("https://creativecommons.org/licenses/by/4.0/")[creativecommons.org/licenses/by/4.0]],
)
// Plain text from YAML: blank lines separate paragraphs.
#let paras(s) = s.trim().split(regex("\n\s*\n")).map(p => par(p.trim())).join()
// The series description leads with the series name in ink.
#let series-about = {
  let s = pdf.at("series_about", default: "")
  if s.starts-with(fm.series) {
    text(fill: rgb("#1b1916"), weight: 600, fm.series) + s.slice(fm.series.len())
  } else { s }
}

#show: paper.with(
  meta: meta,
  cover: cover,
  figures: json("/typst/build/paper/figure-bounds.json"),
  wide: pdf.at("wide_figures", default: ()),
  figure-height: pdf.at("figure_height", default: none),
  imprint: (
    about: series-about,
    rows: (
      ("Edition", [Version #fm.version. First published #fm.published by #meta.organisation#if opt("version_note") != none [. #fm.version_note]]),
      ("Authors", and-list(meta.authors.map(a => {
        // "affiliations:" in the frontmatter, besides the organisation
        let aff = fm.at("affiliations", default: (:)).at(a, default: none)
        if aff != none { a + " (also " + aff + ")" } else { a }
      }))),
      // rows with nothing to say are left out
      ..if pdf.at("thanks", default: none) != none { (("Thanks", pdf.thanks),) },
      ..if pdf.at("credits", default: none) != none { (("Credits", pdf.credits),) },
      ..if opt("licence") != none { (("Licence", licences.at(fm.licence, default: fm.licence)),) },
      ("Cite as", [#and-list(meta.authors.map(cite-name)) (#year). _#meta.title: #meta.subtitle._ #fm.series No. #meta.series-number. #meta.organisation.]),
      ("Online", link(site, url)),
    ),
  ),
  back: (
    blurb: pdf.at("back_blurb", default: fm.at("blurb", default: "")),
    about: paras(pdf.at("back_about", default: "")),
    colophon: (
      fm.series + " · No. " + meta.series-number,
      (if meta.subseries != none { meta.subseries + " · Part " + meta.part + " · " } else { "" }) + "v" + str(fm.version) + " · " + year,
      url,
    ),
  ),
)

#include "/typst/build/paper/content.typ"
