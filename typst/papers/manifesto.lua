--[[
Pandoc filter: the Seeds of Renaissance Manifesto's Markdown -> calls into
typst/papers/manifesto-style.typ. Used only by typst/build-manifesto.sh.

The source (papers repo, manifesto/manifesto.md) is plain Markdown. Its
layout is read from conventions, listed in that folder's README, and the
filter fails where one is broken rather than guessing:

  # Title, then the subtitle in italics     dropped: the cover sets them from the front matter
  ***bold italic line*** before the first ##  the dedication
  ## Title                                  a part
  ### N. Title                              a numbered section
  ### Colophon + the next paragraph         a colophon
  > quote ... > — Name                      an epigraph and its source
  first paragraph of the Introduction       drop cap
  paragraph whose lines end in "\"          displayed lines: the statements straight
                                            under "## Manifesto", verse elsewhere
  front matter pdf.verse (opening words)    a one-line paragraph set as verse
  ordered list                              the litany
  paragraph all in italics                  straight under a section heading, its
                                            question; anywhere else, a note
  ![](assets/x.svg) alone                   a seed mark
  <!-- ... -->                              dropped

Pull quotes are not in the source. They are named, verbatim, in
typst/papers/manifesto.editorial.txt (MANIFESTO_EDITORIAL); each must be a
whole run of text inside exactly one paragraph. It is set before that
paragraph, or after the next one where it is the paragraph's opening words.
]]

local stringify = pandoc.utils.stringify
local ASSET_PREFIX = os.getenv("MANIFESTO_ASSET_PREFIX") or "/typst/build/manifesto/"
local SITE = "https://seedsofrenaissance.org"
-- Links between files in the papers repo, as the PDF should carry them.
local LINKS = { ["art-manifesto.md"] = SITE .. "/art/manifesto" }

local function typst_inlines(inlines)
  return (pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "typst"):gsub("%s+$", ""))
end
local function typst_blocks(blocks)
  return (pandoc.write(pandoc.Pandoc(blocks), "typst"):gsub("%s+$", ""))
end
local function str_lit(s) return '"' .. s:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"' end
local function raw(s) return pandoc.RawBlock("typst", s) end

local function trim(inl)
  inl = pandoc.List(inl)
  local function ws(x) return x.t == "Space" or x.t == "SoftBreak" or x.t == "LineBreak" end
  while #inl > 0 and ws(inl[1]) do inl:remove(1) end
  while #inl > 0 and ws(inl[#inl]) do inl:remove(#inl) end
  return inl
end

-- Split inlines at hard line breaks.
local function lines_of(inl)
  local lines, cur = pandoc.List(), pandoc.List()
  for _, x in ipairs(inl) do
    if x.t == "LineBreak" then lines:insert(trim(cur)); cur = pandoc.List() else cur:insert(x) end
  end
  lines:insert(trim(cur))
  return lines
end
local function has_break(inl)
  for _, x in ipairs(inl) do if x.t == "LineBreak" then return true end end
  return false
end
local function array(lines)
  local parts = {}
  for _, l in ipairs(lines) do table.insert(parts, "[" .. typst_inlines(l) .. "]") end
  return "(" .. table.concat(parts, ", ") .. ",)"
end

-- A paragraph that is one emphasis run (optionally bold as well).
local function sole(para, kind)
  local c = trim(para.content)
  if #c == 1 and c[1].t == kind then return c[1].content end
  return nil
end

local function read_pullquotes()
  local path, quotes = os.getenv("MANIFESTO_EDITORIAL"), {}
  if not path then return quotes end
  local f = assert(io.open(path), "cannot read " .. path)
  for line in f:lines() do
    local q = line:match("^pullquote:%s*(.-)%s*$")
    if q and q ~= "" then table.insert(quotes, { text = q, used = 0 }) end
  end
  f:close()
  return quotes
end

function Pandoc(doc)
  local meta_pdf = doc.meta.pdf or {}
  local verse_openings = {}
  for _, v in ipairs(meta_pdf.verse or {}) do table.insert(verse_openings, { text = stringify(v), used = 0 }) end
  local pullquotes = read_pullquotes()

  local blocks = doc.blocks:walk({
    Link = function(l)
      if LINKS[l.target] then l.target = LINKS[l.target]; return l end
      if not l.target:match("^https?://") then error("link the PDF cannot follow: " .. l.target) end
    end,
  })

  local parts = pandoc.List()   -- { title, id, blocks }
  local front = pandoc.List()   -- before the first part
  local cur = nil
  local function emit(b) if cur then cur.blocks:insert(b) else front:insert(b) end end

  local dedication = nil
  local want_dropcap, after_part_heading = false, false
  local after_section = false
  local held_pull = nil
  local i = 1
  while i <= #blocks do
    local b = blocks[i]
    local part_key = cur and stringify(cur.title):lower() or nil
    local fresh = after_part_heading
    after_part_heading = false
    local under_section = after_section
    after_section = false

    if b.t == "RawBlock" and b.format == "html" and b.text:match("^<!%-%-") then
      i = i + 1
      after_part_heading = fresh

    elseif b.t == "RawBlock" then
      error("raw " .. b.format .. " in the source: " .. b.text:sub(1, 60))

    elseif b.t == "Header" and b.level == 1 then
      if cur then error("a second # heading: " .. stringify(b.content)) end
      -- the title, and the subtitle under it: the cover has both
      i = i + 1
      if blocks[i] and blocks[i].t == "Para" and sole(blocks[i], "Emph") then i = i + 1 end

    elseif b.t == "Header" and b.level == 2 then
      cur = { title = b.content, id = b.identifier, blocks = pandoc.List() }
      parts:insert(cur)
      want_dropcap = stringify(b.content):lower() == "introduction"
      after_part_heading = true
      i = i + 1

    elseif b.t == "Header" and b.level == 3 then
      if not cur then error("section before any part: " .. stringify(b.content)) end
      local text = stringify(b.content)
      if text:lower() == "colophon" then
        local nxt = blocks[i + 1]
        local body = nxt and nxt.t == "Para" and sole(nxt, "Emph")
        if not body then error("### Colophon must be followed by one paragraph in italics") end
        i = i + 2
        -- a seed mark straight after the colophon stays with it
        local mark, s = "none", blocks[i]
        if s and s.t == "Para" and #s.content == 1 and s.content[1].t == "Image" then
          mark = str_lit(ASSET_PREFIX .. s.content[1].src:gsub("^%./", ""))
          i = i + 1
        end
        emit(raw(string.format("#colophon(label: [%s], seed-mark: %s)[%s]", typst_inlines(b.content), mark, typst_inlines(body))))
      else
        local num, title = text:match("^(%d+)%.%s+(.*)$")
        if not num then error("section heading without a number: " .. text) end
        -- drop the "N. " from the inlines, keeping any markup in the title
        local inl = pandoc.List(b.content)
        inl:remove(1)
        emit(raw(string.format("#section(number: %s, title: [%s])[#heading(level: 2)[%s] <%s>]",
          str_lit(num), typst_inlines(trim(inl)), typst_inlines(b.content), b.identifier)))
        after_section = true
        i = i + 1
      end

    elseif b.t == "Header" then
      error("heading level " .. b.level .. " is not used in the manifesto: " .. stringify(b.content))

    elseif b.t == "BlockQuote" then
      local paras = pandoc.List(b.content)
      local attr = nil
      local last = paras[#paras]
      if #paras >= 2 and last.t == "Para" and stringify(last.content):match("^[—―–-]") then
        local a = trim(last.content)
        a[1] = pandoc.Str((a[1].text:gsub("^[—―–-]+", "")))
        attr = trim(a)
        paras:remove(#paras)
      end
      local lines = pandoc.List()
      for _, p in ipairs(paras) do
        if p.t ~= "Para" then error("epigraph holds something other than text") end
        lines:extend(lines_of(p.content))
      end
      emit(raw(string.format("#epigraph(attribution: %s, %s)",
        attr and ("[" .. typst_inlines(attr) .. "]") or "none", array(lines))))
      i = i + 1
      after_part_heading = fresh -- the drop cap follows the Introduction's epigraph

    elseif b.t == "Para" and #b.content == 1 and b.content[1].t == "Image" then
      emit(raw("#seed(" .. str_lit(ASSET_PREFIX .. b.content[1].src:gsub("^%./", "")) .. ")"))
      i = i + 1

    elseif b.t == "Figure" then
      error("figure in the source; a seed mark is an image alone on its line with no caption")

    elseif b.t == "OrderedList" then
      local items = pandoc.List()
      for _, item in ipairs(b.content) do
        if #item ~= 1 then error("litany item with more than one paragraph") end
        items:insert(item[1].content)
      end
      i = i + 1
      -- a seed mark straight after the litany stays with its last line
      local mark, s = "none", blocks[i]
      if s and s.t == "Para" and #s.content == 1 and s.content[1].t == "Image" then
        mark = str_lit(ASSET_PREFIX .. s.content[1].src:gsub("^%./", ""))
        i = i + 1
      end
      emit(raw("#litany(seed-mark: " .. mark .. ", " .. array(items) .. ")"))

    elseif b.t == "Para" then
      local text = stringify(b.content)
      local strong_em = sole(b, "Strong") or sole(b, "Emph")
      local is_verse = false
      local release_pull = held_pull
      for _, v in ipairs(verse_openings) do
        if text:sub(1, #v.text) == v.text then v.used = v.used + 1; is_verse = true end
      end
      for _, q in ipairs(pullquotes) do
        if text:find(q.text, 1, true) then
          q.used = q.used + 1
          local call = raw("#pullquote[" .. typst_inlines(pandoc.Inlines(q.text)) .. "]")
          -- never right beside its own sentence: where the paragraph opens
          -- with it, the pull quote waits until after the next paragraph
          if text:sub(1, #q.text) == q.text then held_pull = call else emit(call) end
        end
      end

      if not cur then
        -- only the dedication stands before the first part
        local inner = strong_em
        if inner and #inner == 1 and (inner[1].t == "Emph" or inner[1].t == "Strong") then inner = inner[1].content end
        if not inner or dedication then error("text before the first part that is not the dedication: " .. text:sub(1, 60)) end
        dedication = inner
        front:insert(raw("#dedication[" .. typst_inlines(inner) .. "]"))
      elseif has_break(b.content) then
        local fn = (fresh and part_key == "manifesto") and "statements" or "verse"
        emit(raw("#" .. fn .. "(" .. array(lines_of(b.content)) .. ")"))
      elseif is_verse then
        emit(raw("#verse(" .. array({ b.content }) .. ")"))
      elseif sole(b, "Emph") then
        local fn = under_section and "lead-in" or "note"
        emit(raw("#" .. fn .. "[" .. typst_inlines(sole(b, "Emph")) .. "]"))
      elseif want_dropcap then
        emit(raw("#opening-par[" .. typst_inlines(b.content) .. "]"))
        want_dropcap = false
      else
        emit(b)
        if release_pull then emit(release_pull); held_pull = nil end
      end
      i = i + 1

    else
      error("block the manifesto build does not know: " .. b.t)
    end
  end

  if held_pull then error("a pull quote that opens its paragraph needs a plain paragraph after it") end
  if not dedication then error("no dedication before the first part") end
  if want_dropcap then error("the Introduction has no paragraph to open with a drop cap") end
  for _, v in ipairs(verse_openings) do
    if v.used ~= 1 then error("pdf.verse: found " .. v.used .. " paragraphs opening: " .. v.text) end
  end
  for _, q in ipairs(pullquotes) do
    if q.used ~= 1 then error("pull quote found in " .. q.used .. " paragraphs, wanted 1: " .. q.text) end
  end

  local out = pandoc.List(front)
  for n, p in ipairs(parts) do
    out:insert(raw(string.format("#part(index: %d, title: [%s], [#heading(level: 1)[%s] <%s>])[\n%s\n]",
      n, typst_inlines(p.title), typst_inlines(p.title), p.id, typst_blocks(p.blocks))))
  end
  doc.blocks = out
  return doc
end
