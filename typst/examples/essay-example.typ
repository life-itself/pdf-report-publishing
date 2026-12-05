// Example document for the ESSAY style.
//
// Real content: three chapters of Life Itself's "What is the Second
// Renaissance?" essay, lightly abridged, with the editorial devices used
// as they are meant to be used. The standfirsts are the essay's own
// bolded claim paragraphs; the pull quotes are sentences lifted verbatim
// from the prose beside them. Choosing *which* sentence to lift is an
// editorial judgement, not a template one — which is why a template that
// only offers the device is not finished.
//
// The last chapter is from a second paper, to show a table, in-text
// citations and the reference list: see the comment above it.

#import "../lib/styles/essay.typ": (
  blockquote, dfn, dtable, fig, figrow, opening, palette, pullquote, report, standfirst,
)

#show: report.with(
  title: "The Second Renaissance",
  subtitle: "A time of civilizational crisis and awakening",
  authors: "Sylvie Barbier, Rosie Bell and Rufus Pollock",
  date: "Draft v1.0-r1, published May 2024",
  epigraph: [
    "Two young fish are swimming along and they meet an older fish swimming
    the other way. The older fish nods at them and says 'Morning, boys.
    How's the water?' The two young fish swim on for a while. Then one of
    them looks over at the other and goes 'What the hell is water?'"

    #h(1fr) — David Foster Wallace
  ],
  colophon: [
    Set in the #emph[Essay] style — Fraunces over Literata, 120mm measure,
    mirrored margins. Specified in `docs/styles/essay.md`. This excerpt
    reproduces three chapters of the essay for typesetting purposes.
  ],
)

= Introduction

#standfirst[
  The Second Renaissance is both a period and a movement: a "time between
  worlds", and a growing movement of people working to build shared
  understanding towards a radically wiser future.
]

#opening[From the climate crisis to populism, from rising inequality to AI risk, visible and growing cracks are appearing in planetary civilization. Accurate diagnosis is vital if we are not only to address the symptoms but heal, transform and transcend our interconnected crises. The stakes are high — never before has human civilization risked collapse on a global scale.]

Here we will suggest that these growing cracks go to the foundations of our
societies: to the way we see ourselves, each other and the world. At the
very root of the challenges we face is a dying cultural paradigm:
Modernity. The modern era was itself a period of extraordinary human
achievement and advance, initiated by a cultural Renaissance or rebirth.
However like any paradigm, Modernity casts a long shadow, and ultimately
contained the seeds of its own decline.

#pullquote[
  Whatever its gifts, today Modernity is exhausted. We find ourselves
  unable to address our current crises through the Modern logic and value
  systems that created them.
]

We need profound shifts in our ways of being, thinking, feeling and
acting: a Second Renaissance. And we need proactive people willing to
dedicate themselves to imagining collectively what this might look like.
By becoming aware of where we are standing within the long view of history
and examining how we got here, we can begin to imagine where we might go
next, and how we might avoid repeating the same mistakes.

Here we will introduce a provisional model for understanding cultural
evolution at a foundational level, and a set of tools for navigating our
cultural landscape — and exploring new territory. We will propose that a
wholesome transition must prioritize the human inner world as well as the
outer structures of society. And we will suggest that creating pragmatic
ways to embody and enact new ideas in our lives together is every bit as
important as the ideas themselves.#footnote[This essay refers broadly to
"we" and to "our world", without intending to reduce the plurality of human
experience to any single or simple thing. Similarly we discuss globally
dominant structures of thought that coalesced at a particular time in
Europe, without implying that they are absolute or consented to by all.]

== On the word "renaissance"

We have adopted the imperfect term "Second Renaissance" in the
understanding that no one term will universally feel appropriate, or do
justice to the variety of transformation taking place. In particular, we
recognize the eurocentric nature of the term — and encourage readers, if
they wish, to substitute a term more relevant to their own cultural
context.

At the same time, the term has certain useful resonances. The current
dominant cultural paradigm of modernity was born in the first renaissance
in Europe, though we emphasize that this next transition will have many
roots all over the world. In addition, the basic meaning of the term —
rebirth — seems appropriate to this "time between worlds", and offers a
framing of possibility whilst also implicitly acknowledging the risks of
breakdown and collapse. Birth and death are profoundly intertwined.

= Modern Civilization: Cracks in the Walls

#standfirst[
  If our solutions are failing, it is worth interrogating whether we are
  misdiagnosing the problems.
]

#opening[From poverty and spiraling inequality to ecological breakdown, rising authoritarianism and social fragmentation, globalized modern civilisation faces major threats. For the good of all life, we urgently require meaningful solutions. But we have known this for a while, and thus far our interventions are not working very well.]

Let's start with a metaphor. You've lived in your house for a number of
years and everything about it has seemed more or less fine. A few years ago
you had to do some damp-proofing, perhaps. And there was that time a bunch
of tiles slid off the roof — but nothing serious. Recently however, you've
started noticing cracks appearing in some of the walls. You're no slacker,
and you already plastered over them, but rather alarmingly they just came
back — and they're getting bigger. Now the upstairs doors won't close
properly and yesterday a little bit of ceiling-plaster fell into the bath.

Are these co-occurring breakdowns a coincidence? Do you just carry on with
the Polyfilla? Or is it time to start asking whether there's a common
source problem coming from somewhere deeper — most likely the foundations?

#fig(
  "/typst/assets/modernity-in-decline-cracks-diagram.png",
  caption: [The visible crises are not independent. Read as symptoms of a
  common foundational problem, they stop looking like a list and start
  looking like a diagnosis.],
  source: [Life Itself],
  width: 88%,
)

We don't #emph[want] our problems to be foundational. Going so deep, with
so much complicated stuff layered on top of them, they're hard to access.
To fix them properly, large parts of our house might need to be rebuilt
entirely. We may even need to pack up and move.

#pullquote[
  It's tempting to keep plastering over each crack as best we can. But
  those symptoms will keep showing up, and getting worse.
]

If our foundations are flawed, our only real option is to deal with the
root of the problems — to start in the basement. The alternative is to keep
fixing the wrong problems as our house collapses around us: gradually, then
perhaps all at once.

= What Are the Foundations of Civilization?

#standfirst[
  Among the most fundamental aspects of a built structure are the core
  ideas that guided its construction, and that continue to motivate the
  people who maintain it.
]

#opening[If we're in agreement, then it might be time to examine the foundations of civilization. But where are they, exactly? Like most metaphors, our house is imperfect and radically oversimplified — if human civilization were bricks and mortar we wouldn't be struggling so hard to fix it.]

Complex interdependencies entail that no aspect of a system is
foundational in any simple sense. However we might argue that among the
most fundamental aspects of a built structure are the core #emph[ideas]
that guided its construction. Terminology varies — but whether we talk
about worldviews, cultural paradigms, belief systems, or similar, we're
essentially pointing to the deep structures of views and values that
underpin individual choices and societal norms.

#dfn[Views][core frameworks of assumptions about the nature of reality: what
the world is, how it works, and humanity's place within it.]

#dfn[Values][core beliefs about what #emph[matters]: what is good,
meaningful and desirable.]

Views and values are mutually implicit, and always operating within human
choice and behaviour at individual and societal levels.

== Why they are hard to shift

A number of characteristics suggest views and values as foundational in
civilization. Importantly, these structures of thought tend to be more
resistant to change than technological and institutional structures. Over
time a feedback mechanism emerges: we co-create structures and institutions
that formalise certain views, and in channelling societal life through
those structures we entrench the values they embody.

The intransigence of views and values arises in part from their close
relationship with personal and group identity. Because core beliefs about
what's right or real are typically experienced as indistinguishable from
"who I am", challenges to views can be received as a personal or cultural
attack — attracting strong resistance and redoubled attachment to existing
beliefs.

#blockquote(attribution: [David Foster Wallace, after a Chinese proverb])[
  Two young fish are swimming along and they meet an older fish swimming
  the other way. The older fish nods at them and says "Morning, boys. How's
  the water?" The two young fish swim on for a while. Then one of them
  looks over at the other and goes "What the hell is water?"
]

Like the fish, unaware of the water it's swimming in, we perceive reality
without awareness of the mental models that deliver it to our perception —
and particular views and values are often most visible to those living
outside them in some way. As well as speaking to their foundational nature,
this invisibility reinforces the difficulty we may have in shifting views
and values, and our related tendency to neglect their importance when
diagnosing societal challenges.

#figrow(
  (
    ("/typst/assets/cimabue-pre-perspective.png", [Cimabue, before linear perspective: space is symbolic, not measured.]),
    ("/typst/assets/perugino-linear-perspective.png", [Perugino: one vanishing point, one correct place to stand.]),
    ("/typst/assets/picasso-plural-perspective.png", [Picasso: several viewpoints held at once, none privileged.]),
  ),
  caption: [Three ways of rendering space, six centuries apart. The
  paradigm is not what is depicted but what counts as depicting
  correctly — which is exactly the kind of assumption that is invisible
  from inside it.],
)

// ---- Citations and a table -------------------------------------------
// The 2R essay has neither, so the style is shown them on a second real
// text: the case study from "Wisdom and Wanting What's Good" (Pollock and
// Bell 2026, CC BY 4.0), which has the paper's one table and cites by
// author and year. Converted from the same Markdown the SoR example builds
// from (typst/examples/sor-example/essay.md).

= Case Study: The Work of Christopher Alexander

#standfirst[
  The 'timeless way' of Architect Christopher Alexander is a theory of design that embodies decision-making beyond measurement. Alexander argued that beauty and goodness in design are real, discernible qualities - not mere subjective preferences - rooted in a timeless, life-giving pattern.
]

Recall that we don't mean to supplant reason as a way of making choices - rather to integrate our ways of knowing towards a flourishing (let's say) #emph[trans]rational capacity. One visionary modern figure pioneered just such an approach, demonstrating how deeper forms of value might be recognised within contemporary civic decision-making.

The life's work of the architect Christopher Alexander embodied a profound commitment to real value, and ways of discerning and developing it concretely in the world. A major figure in post-WWII architecture and a fierce champion of human-centered design, Harvard-trained Alexander might be considered an unsung meta-modern pioneer operating in a post-modern environment. #strong[Among contemporaries influenced by modern abstraction and post-moder value relativism, Alexander #link("https://github.com/nature-of-order/pattern-language/blob/main/harvard-debate-alexander-eisenman.md")[rebelled,] asserting that the good and the beautiful in architecture throughout history are not simply matters of opinion but objectively real, expressed through manifold forms and cultures throughout time:]

#blockquote[
"There is one timeless way of building. It is thousands of years old, and the same today as it has always been. The great traditional buildings of the past, the villages and tents and temples in which man and woman feels at home have always been made by people who were very close to the center of this way. It is not possible to make great buildings or great towns, beautiful places, places where you feel yourself, places where you feel alive, except by following this way… this way will lead anyone who looks for it to buildings which are themselves as ancient in their form as the trees and hills, and as our faces are." @alexander1979
]

For Alexander, the 'timeless way' of designing buildings that seem to be #emph[alive, whole#footnote['without inner contradiction' @alexander1979.], comfortable, free, exact, egoless,] and #emph[eternal] rests on a nameless quality that is 'objective and precise, but which cannot be named.' (Appendix III gives Alexander's own words, and his account of the assumptions that hide it.) Each building expresses the quality differently; materially manifest, but never reducible to fixed material properties - Alexander lists both tents and temples as possessing this quality.

Alexander was writing and designing during a period in which postmodern scepticism overshadowed the "common-sense sacred axioms" @temple2023 that underpinned a cultural commitment to beauty in earlier modern times. As shared intuitions about the good fell into doubt, architecture was among many fields left with a reduced account of real value. Over time, architectural theory became "functionalised" and reduced to technical rules, treating aesthetic judgement as merely subjective @perezgomez1983[4]. Contemporary regulatory frameworks reflect this same shift: overwhelmingly quantitative, focused on structural and functional metrics, with even relationship with nature reduced to spatial indices such as square metres of green space.

While many of these measurable standards are essential to a functioning society - #emph[how strong are our buildings; how safe and durable? How well ventilated, efficiently heated and sanitary…] they exclude subtler, deeply consequential aspects of human experience. How do the buildings we inhabit tend to shape our inner world, at the scale of lifetimes? To what extent do they invite community?

Many architects today are guided by a commitment to humane and life-giving spaces. However, this sense of the good rarely arrives intact at the place where civic decision-making meets the built environment. In principle, #emph[policy] should function to carry design vision and an understanding of wholesome functionality into decisions on the ground. But policy must be expressed in evidence-based terms, with many values erased the moment they are rendered measurable. At the level of implementation, value is further abstracted by developers; financially driven and adept at building to the letter but not the spirit of the law.#footnote[Often supported by consultants with policy backgrounds, monetising their fluency to 'get around' vestigial value-preserving regulations to extract maximum profit.] The result is a funnel - rich architectural intuition tightening into bureaucratic metrics, then again into cost-driven implementation; squeezing value out of the equation.

As a consequence we typically enforce, down to the metre, how far a building must sit from the pavement, but risk ignoring whether the people who use it as a place of work are likely to find it wholesome or beautiful -- and be kinder to each other as a result.
Without attention to such qualities, Alexander asserts, consequences for the built environment and on human life have been injurious:

#blockquote[
"We've been taught that there is no objective difference between good buildings and bad, good towns and bad. The fact is that the difference between a good building and a bad building, between a good town and a bad town is an objective matter. It is the difference between health and sickness, wholeness and dividedness, self maintenance and self-destruction. In a world which is healthy, whole, alive, and self-maintaining people themselves can be alive and self-creating. In a world which is unwhole and self-destroying, People cannot be alive, they will inevitably themselves be self-destroying, and miserable."
]

Alexander's work gives reality to beauty as patterns of relationship with a particular coherence, recognised through concrete forms, places and experiences. Thus #emph[A Pattern Language] (1977) explicitly lays out a flexible "grammar" of spatial solutions @alexander1977. Temple's (2023) idea of a "universal grammar of value" offers a similar account, treating value as shared, but expressed differently in different contexts. More formula than form.

From the point of view of post-modern scepticism, the 'timeless quality' thesis may still be difficult to accept. However, #strong[for the purposes of consciously imagining a future society, whether such a pattern is perfectly 'real' doesn't entirely matter. In wondering whether it is, we risk getting drawn back into an abstract, modern way of looking. In the service of loosening old mindsets, and prioritising experience over the abstract, we might begin simply by #emph[behaving as if] this quality or value were (somewhat) real, and observing what happens when we do.] Alexander himself advocated this approach; preferring design to emerge from real human needs, and prove itself through use. In the passage above, he identifies the timeless quality by its consequences - a built environment that's observably healthy, rather than poor.

== The timeless quality in practice
Alexander intends nothing less than to suggest a "complete working alternative to our present ideas about architecture, building and planning." His book #emph[The Process of Creating Life,] features a case study - an actual house built in Berkeley in the 1990s - that exemplifies the "living process" of designing-while-building. In contrast to modern abstract planning, this experience-led, generative process is based on respect for 'unfolding wholeness', through a sequence of 'structure-preserving transformations'. #strong[This quality of wholeness is co-created in real time, a participatory interaction between the architect(s) and the evolving built space, led by lived experience and observation]. This is not a quaint suggestion of built structures that emulate the appearance of natural objects, but rather a radical view of building #emph[as] nature; as life - interdependent with humans and human creation, and subject to universal creative principles.

Adopting such a template for building would mean codifying a particular sequence of participatory, experiential steps - rather than prescribing a measurable outcome. Its scalability is unproven - however its tendency to produce wholesome and harmonious buildings is supported by Alexander's output.

On Alexander's view, for society to become well, we must set our sights on a visionary future, with a renewed view of structure that sees living process as the origin of all life @alexander1979[570]. #strong[Importantly, such a process does not reject reason or measurement, but includes and transcends these important dimensions of modern decision-making.]

#dtable(
  columns: (auto, 1fr, 1fr),
  aligns: (left, left, left),
  [], [Institutional mode], [The timeless way],
  [#strong[What matters?]], [Measurable, functional, compliant, tangible], [Alive, whole, comfortable, beautiful, fitting],
  [#strong[How do we know?]], [Metrics, plans, regulation, abstract expertise], [Embodied experience, local knowledge, felt coherence],
  [#strong[How do we make it?]], [Bureaucratic process, formal approval, abstract, fixed design], [Living process, iteration, unfolding, structure-preserving transformations],
  [#strong[Who shapes it?]], [Developers, officials, surveyors, consultants], [Residents, communities and practitioners working together],
  [#strong[What do we get?]], [A technically complete object], [A place that belongs, endures and feels alive],
)

#bibliography("references.bib")
