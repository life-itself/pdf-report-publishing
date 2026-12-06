#!/usr/bin/env python3
"""Quick checks on a built EPUB: every page parses, ids are unique, every internal link, image and note
resolves, every image has alt text. Not a replacement for epubcheck."""
import posixpath, sys, zipfile
import xml.etree.ElementTree as ET
from urllib.parse import unquote

X, E = "{http://www.w3.org/1999/xhtml}", "{http://www.idpf.org/2007/ops}"
z = zipfile.ZipFile(sys.argv[1])
names, bad = set(z.namelist()), []
first = z.infolist()[0]
if first.filename != "mimetype" or first.compress_type != zipfile.ZIP_STORED:
    bad.append("mimetype is not the first, uncompressed entry")

pages, ids = {}, {}
for n in sorted(names):
    if n.endswith((".xhtml", ".opf", ".ncx", ".svg", ".xml")):
        try:
            root = ET.fromstring(z.read(n))
        except ET.ParseError as e:
            bad.append(f"{n}: not well-formed: {e}")
            continue
        if n.endswith(".xhtml"):
            found = [e.get("id") for e in root.iter() if e.get("id")]
            bad += [f"{n}: duplicate id {i}" for i in set(found) if found.count(i) > 1]
            pages[n], ids[n] = root, set(found)

refs = notes = images = 0
for n, root in pages.items():
    for e in root.iter():
        if e.tag == X + "img":
            images += 1
            if not (e.get("alt") or "").strip():
                bad.append(f"{n}: image without alt text: {e.get('src')}")
        link = e.get("href") or e.get("src")
        if not link or ":" in link.split("/")[0]:
            continue
        path, _, frag = unquote(link).partition("#")
        target = posixpath.normpath(posixpath.join(posixpath.dirname(n), path)) if path else n
        if target not in names:
            bad.append(f"{n}: missing file {link}")
        elif frag and target in ids and frag not in ids[target]:
            bad.append(f"{n}: link to nothing: {link}")
        if e.get(E + "type") == "noteref":
            refs += 1
            if target != n:
                bad.append(f"{n}: note {link} is in another file, so it will not pop up")
    notes += sum(e.get(E + "type") == "footnote" for e in root.iter())
if refs != notes:
    bad.append(f"{refs} note marks but {notes} notes")

print("\n".join(bad) if bad else f"check-epub: ok ({len(pages)} pages, {notes} notes, {images} images)")
sys.exit(bool(bad))
