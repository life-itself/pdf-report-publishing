#!/usr/bin/env python3
"""Check a manifesto PDF carries the approved wording, word for word.

    typst/papers/manifesto-textcheck.py <reference.md> <manifesto.pdf> [editorial.txt]

The reference is Markdown, with or without the site's HTML (the approved
copy is sor-website src/page/manifesto.md). Both sides are reduced to a
sequence of words: markup, punctuation, case and one- and two-digit
numbers (list and section numerals, folios) are dropped. From the PDF the
cover and closing page, the running heads and (with --pulls) the pull
quotes named in the editorial file are left out, since they repeat text
rather than carry it. Word spaces lost in extraction are forgiven: the
letters must still match in order.
Exits non-zero and prints the differences if the sequences differ.
"""
import difflib, re, subprocess, sys

def words(text):
    text = text.replace("­", "").replace("’", "'").replace("‘", "'")
    toks = re.findall(r"[A-Za-zÀ-ÿ0-9']+", text)
    toks = [t.strip("'").lower() for t in toks]
    return [t for t in toks if t and not re.fullmatch(r"\d{1,2}", t)]

def reference(path):
    md = open(path).read()
    fm, body = md.split("\n---\n", 1)
    title = re.search(r"^title:\s*(.*)$", fm, re.M).group(1)
    sub = re.search(r"^description:\s*(.*)$", fm, re.M).group(1)
    body = re.sub(r"<!--.*?-->", "", body, flags=re.S)
    body = re.sub(r"<nav.*?</nav>", "", body, flags=re.S)          # site contents line
    body = re.sub(r'<p class="mf-end">.*?</p>', "", body, flags=re.S)  # site button
    body = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", body)                 # seed marks
    body = re.sub(r"\]\([^)]*\)", "]", body)                         # link targets
    body = re.sub(r"<[^>]+>", " ", body)                             # remaining tags
    # the title and subtitle are on the cover, which is left out of the PDF side
    body = re.sub(r"^# .*\n+\*[^*\n]+\*\n", "", body.lstrip(), count=1)
    return words(body), words(title + " " + sub)

def pdf(path, heads, pulls, ref_words):
    n = int(re.search(r"Pages:\s+(\d+)", subprocess.run(["pdfinfo", path], capture_output=True, text=True).stdout).group(1))
    out = []
    for p in range(2, n):  # not the cover, not the closing page
        t = subprocess.run(["pdftotext", "-f", str(p), "-l", str(p), "-raw", path, "-"], capture_output=True, text=True).stdout
        # the running head and folio are drawn last, so they end the page's text
        lines = [l for l in t.splitlines() if l.strip()]
        while lines and (lines[-1].strip().lower() in heads or re.fullmatch(r"\d{1,2}", lines[-1].strip())):
            lines.pop()
        out.append(" ".join(lines))
    text = " ".join(out)
    seq = words(text)
    for q in pulls:  # each pull quote is in the PDF twice; drop the copy that is not in the running text
        qw = words(q)
        at = [i for i in range(len(seq) - len(qw) + 1) if seq[i:i + len(qw)] == qw]
        if len(at) != 2:
            sys.exit(f"pull quote found {len(at)} times in the PDF, wanted 2: " + q)
        def without(i): return seq[:i] + seq[i + len(qw):]
        seq = max((without(i) for i in at), key=lambda s: difflib.SequenceMatcher(None, ref_words, s, autojunk=False).ratio())
    return seq

ref, title = reference(sys.argv[1])
pulls = []
if len(sys.argv) > 3:
    pulls = [l.split(":", 1)[1].strip() for l in open(sys.argv[3]) if l.startswith("pullquote:")]
heads = {"seeds of renaissance manifesto", "preface", "introduction", "manifesto", "essay", "our safeguarding principles",
         "seeds of renaissance manifesto preface", "seeds of renaissance manifesto introduction",
         "seeds of renaissance manifesto manifesto", "seeds of renaissance manifesto essay",
         "seeds of renaissance manifesto our safeguarding principles"}
got = pdf(sys.argv[2], heads, pulls if "--pulls" in sys.argv else [], ref)
sm = difflib.SequenceMatcher(None, ref, got, autojunk=False)
# pdftotext sometimes loses a word space or splits off the drop cap; those
# are the same letters in the same order, so they do not count
bad = [op for op in sm.get_opcodes() if op[0] != "equal" and "".join(ref[op[1]:op[2]]) != "".join(got[op[3]:op[4]])]
for tag, i1, i2, j1, j2 in bad:
    print(f"{tag}: reference[{i1}:{i2}] {' '.join(ref[max(0,i1-3):i2+3])!r}  |  pdf[{j1}:{j2}] {' '.join(got[max(0,j1-3):j2+3])!r}")
print(f"{sys.argv[2]}: {len(ref)} reference words, {len(got)} in the PDF, {len(bad)} differences")
sys.exit(1 if bad else 0)
