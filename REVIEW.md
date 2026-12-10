Delete this file before merging.

# Review: manifesto PDF (two A5 variants), then citations, bibliography and tables in every style

Branch `manifesto-pdf` here; branch `manifesto-print-source` in the papers repo (pushed, not merged). No PR opened, nothing merged, no Beads state changed.

## Decided: variant A

Rufus chose **variant A**, the plainer one (10 Dec). Since then A has balanced lines in its verse and section headings (no word alone on a last line) and is padded to 24 pages, a multiple of four for a stitched booklet (a blank page before the back cover). B still builds and is kept as a reference. Recorded in `docs/decisions.md`.

## Look at first

1. Variant A, all pages below. For reference, the two covers and the Manifesto opening: `output/manifesto-a.pdf` (quiet, after Sylvie's Art manifesto booklet) and `output/manifesto-b.pdf` (night cover, Polyamine, sunlight pages for the Manifesto part, pull quotes). Pages are all pasted below.
2. Part B: the last pages of `output/style-review.pdf`, `style-essay.pdf`, `style-brief.pdf` and the new `output/style-sor.pdf`.

## Was this already typeset? (Rufus asked mid-run)

No typeset of the Seeds of Renaissance Manifesto turned up. What exists is Sylvie's booklet of the **Art** manifesto: "Manifesto and Essay - Art of a Second Renaissance.pdf", made by hand in Affinity Publisher 2 (Sep 2024), 16 pages, A5, Restora extra-light heads over Adobe Caslon, white cover with a large light title top left, a red line and a small red mark bottom right. Two cover images of hers from Nov 2025 are on the site (`public/assets/img/art/manifesto-cover*.png`). Searched: the papers, design and sor-website repos, the local disk (Spotlight) and Drive by title. So this build is the first for the Seeds manifesto; variant A's cover and A5 format follow her booklet.

## How to run

```sh
# fonts once: copy Polyamine and Restora (design repo, fonts/) into fonts/licensed/ (git-ignored)
typst/build-manifesto.sh ../papers/manifesto     # both variants -> output/manifesto-a.pdf, -b.pdf
python3 typst/papers/manifesto-textcheck.py <approved.md> output/manifesto-a.pdf
python3 typst/papers/manifesto-textcheck.py <approved.md> output/manifesto-b.pdf typst/papers/manifesto.editorial.txt --pulls
typst/build-examples.sh                          # the four style examples, part B
```

The text is read from the papers repo, `manifesto/manifesto.md` on branch `manifesto-print-source` (plain Markdown; its README lists the conventions the build reads). `typst/papers/manifesto.lua` fails on anything it does not recognise. The two looks are in `typst/papers/manifesto-style.typ`; `typst/lib/styles/sor.typ` was not changed for the manifesto.

## Text: identical to the approved wording

The site copy (`sor-website`, `src/page/manifesto.md` on `origin/main`) is the approved text. Compared with the papers copy, one wording difference: the dedication. Site: "whose hearts burn"; papers had "whose heart burns". The print source now has the approved "whose hearts burn". Everything else differed only in markup (site HTML against Markdown).

Word-by-word comparison of the approved site copy against the text extracted from each PDF (cover and closing page left out, running heads and folios stripped, the second copy of each pull quote dropped in B):

```
output/manifesto-a.pdf: 4120 reference words, 4118 in the PDF, 0 differences
output/manifesto-b.pdf: 4120 reference words, 4119 in the PDF, 0 differences
```

The word counts differ by one or two because text extraction joins a word across a line end; the check compares letters in order, so those do not count. A deliberate error (the old dedication) makes the check fail, so it does detect changes. Fonts embedded: Polyamine, Restora (regular, light, italics), Bricolage Grotesque Text, Apfel Grotezk. Page size 148 × 210 mm, 24 pages each.

## Variant A: every page (80 dpi)

|   |   |   |   |
|---|---|---|---|
| ![a-01](review/manifesto/a-01.png) | ![a-02](review/manifesto/a-02.png) | ![a-03](review/manifesto/a-03.png) | ![a-04](review/manifesto/a-04.png) |
| ![a-05](review/manifesto/a-05.png) | ![a-06](review/manifesto/a-06.png) | ![a-07](review/manifesto/a-07.png) | ![a-08](review/manifesto/a-08.png) |
| ![a-09](review/manifesto/a-09.png) | ![a-10](review/manifesto/a-10.png) | ![a-11](review/manifesto/a-11.png) | ![a-12](review/manifesto/a-12.png) |
| ![a-13](review/manifesto/a-13.png) | ![a-14](review/manifesto/a-14.png) | ![a-15](review/manifesto/a-15.png) | ![a-16](review/manifesto/a-16.png) |
| ![a-17](review/manifesto/a-17.png) | ![a-18](review/manifesto/a-18.png) | ![a-19](review/manifesto/a-19.png) | ![a-20](review/manifesto/a-20.png) |
| ![a-21](review/manifesto/a-21.png) | ![a-22](review/manifesto/a-22.png) | ![a-23](review/manifesto/a-23.png) | ![a-24](review/manifesto/a-24.png) |

## Variant B: every page (80 dpi)

|   |   |   |   |
|---|---|---|---|
| ![b-01](review/manifesto/b-01.png) | ![b-02](review/manifesto/b-02.png) | ![b-03](review/manifesto/b-03.png) | ![b-04](review/manifesto/b-04.png) |
| ![b-05](review/manifesto/b-05.png) | ![b-06](review/manifesto/b-06.png) | ![b-07](review/manifesto/b-07.png) | ![b-08](review/manifesto/b-08.png) |
| ![b-09](review/manifesto/b-09.png) | ![b-10](review/manifesto/b-10.png) | ![b-11](review/manifesto/b-11.png) | ![b-12](review/manifesto/b-12.png) |
| ![b-13](review/manifesto/b-13.png) | ![b-14](review/manifesto/b-14.png) | ![b-15](review/manifesto/b-15.png) | ![b-16](review/manifesto/b-16.png) |
| ![b-17](review/manifesto/b-17.png) | ![b-18](review/manifesto/b-18.png) | ![b-19](review/manifesto/b-19.png) | ![b-20](review/manifesto/b-20.png) |
| ![b-21](review/manifesto/b-21.png) | ![b-22](review/manifesto/b-22.png) | ![b-23](review/manifesto/b-23.png) | ![b-24](review/manifesto/b-24.png) |

## Checked against the design principles

Looked at every page of both. No overfull lines (text is ragged right, hyphenation off). No heading at the foot of a page: section heads, their epigraphs and questions are kept with the text after them. The litany's last four lines move to a new page together so "Our work is life as an art" never stands alone. Seed marks and colophons stay with what they close. Pull quotes never sit beside their own sentence.

Still imperfect, left as is:

- B only: the verse "What was your face…" ends with "child?" alone; in A it is now balanced.
- B only: a few two-line section headings end on a single word; A's are balanced.
- Short pages where a heading and its quote moved on together: A p17 (the essay's last lines plus colophon), B p11, and the litany's last page (p8) in both.
- Bleed and crop marks for print are not done. Both variants are now 24 pages (a blank before the back cover).

A critique by a second agent was run on the first (A4) pages; its points that still applied at A5 were fixed: pull quotes next to their own sentence (moved, and one that repeated a whole paragraph dropped), Polyamine section numerals in B's rail reading as "I" and "IO" (now Restora), the stranded last line of the litany.

## Part B: citations, bibliography and tables in every style

Each style now sets author–year citations (Chicago author–date) and a bibliography from a `.bib`, and each has a real document with a table: tasks `prp-y9c` and `prp-84g`.

| Style | Document | Table | Citations and list |
|---|---|---|---|
| Review | its example (this repo's study of three reports) | already there ("Three positions on the same problem") | new paragraph in "Measure first"; "Bibliography" as back matter |
| Essay | new last chapter: the Christopher Alexander case study from the Wisdom paper | the paper's table | the paper's author–year references as citations; "References" |
| Brief | its example (the pipeline recommendation) | new: the three styles compared | Typst and line-breaking sources; "References" |
| SoR | `typst/examples/sor-example/`: summary plus the same case study from the Wisdom paper, built from Markdown like any paper | the paper's table | `[@key]` in Markdown, `references.bib` beside it, listed under `## Bibliography` |

The bib entries (`typst/examples/references.bib`) are real works; the Wisdom ones are taken from that paper's own bibliography. The Wisdom excerpt is published text under CC BY 4.0. The full Wisdom paper still builds unchanged (40 pages).

### Review (pages 6–9)

|   |   |   |   |
|---|---|---|---|
| ![review-6](review/styles/review-6.png) | ![review-7](review/styles/review-7.png) | ![review-8](review/styles/review-8.png) | ![review-9](review/styles/review-9.png) |

### Essay (pages 9–13)

|   |   |   |   |
|---|---|---|---|
| ![essay-09](review/styles/essay-09.png) | ![essay-10](review/styles/essay-10.png) | ![essay-11](review/styles/essay-11.png) | ![essay-12](review/styles/essay-12.png) |
| ![essay-13](review/styles/essay-13.png) |   |   |   |

### Brief (all pages)

|   |   |   |   |
|---|---|---|---|
| ![brief-1](review/styles/brief-1.png) | ![brief-2](review/styles/brief-2.png) | ![brief-3](review/styles/brief-3.png) | ![brief-4](review/styles/brief-4.png) |

### SoR (all pages)

|   |   |   |   |
|---|---|---|---|
| ![sor-01](review/styles/sor-01.png) | ![sor-02](review/styles/sor-02.png) | ![sor-03](review/styles/sor-03.png) | ![sor-04](review/styles/sor-04.png) |
| ![sor-05](review/styles/sor-05.png) | ![sor-06](review/styles/sor-06.png) | ![sor-07](review/styles/sor-07.png) | ![sor-08](review/styles/sor-08.png) |
| ![sor-09](review/styles/sor-09.png) | ![sor-10](review/styles/sor-10.png) |   |   |

## Defaults taken, and the alternatives

- **A5, not A4.** The brief said A4; Rufus said A5 mid-run. Alternative: A4 is a change of four numbers at the top of `manifesto-style.typ` plus re-tuning.
- **Variant A follows Sylvie's booklet:** title in Restora extra-light, subtitle in red, the red mark. That departs from the SoR system (Polyamine for titles, red for links only). Variant B keeps to the system. Both are proposals for the design repo, not changes to it.
- **Covers are typographic only**, with the existing seed marks and the SoR mark. Alternative: Sylvie's own cover art.
- **Pull quotes (B only) are an editorial choice**, three sentences named in `typst/papers/manifesto.editorial.txt`; change or delete lines freely.
- **Only what the web page has:** no contents page, no imprint, no authors on the cover. The cover counts as page 1.
- **Its own build script** (`typst/build-manifesto.sh`) rather than `build-paper.sh`, which expects a paper's front matter and structure.
- **The manifesto PDFs are committed** under `output/` as the brief asks, although AGENTS.md says SoR paper PDFs are not.
- **Restora on this Mac:** the licensed files have an empty family name, so Typst cannot find them as "Restora". The manifesto style asks for the empty name as well and builds with `--ignore-system-fonts`. The font files were not altered. The shared `sor` style has the same problem here and falls back to whatever Restora cuts are installed; worth a task (not created).
- **Citations use Typst's own bibliography** (`.bib` + `chicago-author-date`), in all four styles, rather than pandoc's citeproc. In SoR a paper gets them by putting `references.bib` beside `essay.md`.
- **Essay and SoR table/citation example is a Wisdom excerpt**, because the 2R essay has neither a table nor references. Alternative: a different real essay.
- **Small fixes needed along the way:** `build-paper.sh` now builds a paper with no figures or no `assets/`; `build-examples.sh` copies the example images itself (it failed in a fresh checkout) and builds `style-sor.pdf`.
- `output/style-comparison.pdf` is unchanged (rebuilt identical apart from metadata, so not committed).

## Open questions

1. Should Sylvie's cover art replace A's typographic cover?
2. Print: bleed, and who prints it.
3. Should variant A's departures (light Restora titles, red subtitle) go to the design repo as a "booklet" form, or stay one-off?
4. In the pandoc route (SoR) a citation prefix such as "see e.g." is dropped by pandoc's Typst writer; write it in the sentence instead.

## Beads tasks this covers (state not changed)

`prp-y9c` (bibliography and citations in the styles) and `prp-84g` (tables in a real document). No task exists for the manifesto PDF itself.
