// The Seeds of Renaissance Manifesto.
//
// Built by `typst/build-manifesto.sh`, which reads the text from the papers
// repo (manifesto/manifesto.md), converts it with manifesto.lua and puts
// the result, the front matter and the seed marks in typst/build/manifesto/.
// It compiles this file twice, `--input variant=a` and `variant=b`; the two
// looks are in manifesto-style.typ. This file holds no text of its own.

#import "/typst/papers/manifesto-style.typ": manifesto

#let fm = yaml("/typst/build/manifesto/meta.yaml")

#show: manifesto.with(meta: (
  title: fm.title,
  description: fm.description,
  url: fm.url.replace(regex("^https?://"), ""),
))

#include "/typst/build/manifesto/content.typ"
