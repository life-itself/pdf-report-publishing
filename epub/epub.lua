--[[
Pandoc filter: a Seeds of Renaissance paper's Markdown -> EPUB 3.

Reads the same conventions as scripts/sor.lua (the PDF's filter; spec in the
papers repo, docs/paper-markup.md) but writes plain HTML structure with a few
classes for epub/epub.css. Differences from the PDF, on purpose:

  - a paper without "## Annotated contents" or "## Contents" gets a plain contents page
  - no back cover; the typefaces line of the credits is dropped (it is
    about the PDF)

## becomes h1 (one file each), ### h2, #### h3.
]]

local stringify = pandoc.utils.stringify
local SITE = "https://seedsofrenaissance.org"

-- ---- Helpers ---------------------------------------------------------------

local function is_space(x) return x.t == "Space" or x.t == "SoftBreak" or x.t == "LineBreak" end

local function trim(inl)
  inl = pandoc.List(inl)
  while #inl > 0 and is_space(inl[1]) do inl:remove(1) end
  while #inl > 0 and is_space(inl[#inl]) do inl:remove(#inl) end
  return inl
end

local function strip_dash(inl)
  inl = trim(inl)
  if #inl > 0 and inl[1].t == "Str" then
    local s = inl[1].text:gsub("^—", ""):gsub("^―", ""):gsub("^–", ""):gsub("^%-+", "")
    if s == "" then inl:remove(1) else inl[1] = pandoc.Str(s) end
  end
  return trim(inl)
end

local function strip_trailing_dash(inl)
  inl = trim(inl)
  if #inl > 0 and inl[#inl].t == "Str" then
    local s = inl[#inl].text:gsub("—$", ""):gsub("―$", ""):gsub("–$", ""):gsub("%-+$", "")
    if s == "" then inl:remove(#inl) else inl[#inl] = pandoc.Str(s) end
  end
  return trim(inl)
end

local function starts_with_dash(s)
  return s:match("^—") or s:match("^―") or s:match("^–") or s:match("^%-")
end

local function div(class, blocks, attrs) return pandoc.Div(blocks, pandoc.Attr("", { class }, attrs or {})) end
local function span(class, inl) return pandoc.Span(inl, pandoc.Attr("", { class })) end
local function words(s) return pandoc.Inlines(s) end
local function norm(s) return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""):lower()) end

-- A figure's title is at most 12 words (as in sor.lua).
local function is_long(x)
  local _, n = stringify(x):gsub("%S+", "")
  return n > 12
end

-- Text of a block without its footnotes.
local function plain(x)
  return stringify(x:walk({ Note = function() return {} end }))
end

-- "> [!type] title" on a blockquote's first line: type and the blocks without it.
local function callout(b)
  if b.t ~= "BlockQuote" or #b.content == 0 or b.content[1].t ~= "Para" then return nil end
  local first = b.content[1].content
  if #first == 0 or first[1].t ~= "Str" then return nil end
  local kind = first[1].text:match("^%[!(%w+)%][+-]?$")
  if not kind then return nil end
  local k = 2
  while k <= #first and first[k].t ~= "SoftBreak" and first[k].t ~= "LineBreak" do k = k + 1 end
  local rest = pandoc.List()
  for j = k + 1, #first do rest:insert(first[j]) end
  local blocks = pandoc.List()
  if #trim(rest) > 0 then blocks:insert(pandoc.Para(trim(rest))) end
  for j = 2, #b.content do blocks:insert(b.content[j]) end
  return kind:lower(), blocks
end

local function in_brief(blocks)
  blocks = pandoc.Blocks(blocks):walk({ Strong = function(s) return s.content end })
  blocks:insert(1, div("label", { pandoc.Para(words("In brief")) }))
  return div("in-brief", blocks)
end

-- ---- Metadata, title page, imprint -------------------------------------------

local MONTHS = { january = "01", february = "02", march = "03", april = "04", may = "05", june = "06",
  july = "07", august = "08", september = "09", october = "10", november = "11", december = "12" }

local LICENCES = {
  ["CC BY 4.0"] = {
    text = "Published under a Creative Commons Attribution 4.0 International licence (CC BY 4.0): you may share and adapt this work for any purpose, provided you credit the authors and link to the licence.",
    url = "https://creativecommons.org/licenses/by/4.0/",
  },
}

local function and_list(xs)
  if #xs < 3 then return table.concat(xs, " and ") end
  return table.concat(xs, ", ", 1, #xs - 1) .. " and " .. xs[#xs]
end

local function cite_name(n)
  return n:match("(%S+)$") .. ", " .. n:match("^[%z\1-\127\194-\244][\128-\191]*") .. "."
end

local function front(meta)
  -- an absent, null or empty field is nil
  local function get(k, from)
    local v = (from or meta)[k]
    if v == nil then return nil end
    local s = stringify(v)
    if s == "" or s == "null" or s == "~" then return nil end
    return s
  end
  local function need(k) return get(k) or error("front matter: '" .. k .. "' is missing") end
  local pdf = type(meta.pdf) == "table" and meta.pdf or {}

  local f = { title = need("title"), subtitle = get("subtitle"), series = need("series"),
    number = need("series_number"), org = need("organisation"), year = need("year"),
    published = need("published"), version = need("version"), licence = get("licence"),
    url = get("url") or (SITE .. "/papers"), lang = get("lang") or "en-GB", blurb = get("blurb"), note = get("version_note") }
  f.part = get("subseries") and (get("subseries") .. (get("part") and (" · Part " .. get("part")) or ""))
  f.authors = {}
  for _, a in ipairs(meta.authors or error("front matter: 'authors' is missing")) do table.insert(f.authors, stringify(a)) end
  f.about, f.thanks, f.credits = get("series_about", pdf), get("thanks", pdf), get("credits", pdf)
  if f.credits then
    -- "Set in <typefaces>." is true of the PDF only
    f.credits = f.credits:gsub("%s*Set in [^.]*%.", ""):gsub("^%s+", "")
    if f.credits == "" then f.credits = nil end
  end
  return f
end

local function epub_meta(f, identifier)
  local m = {}
  m.title = { { type = "main", text = f.title } }
  if f.subtitle then table.insert(m.title, { type = "subtitle", text = f.subtitle }) end
  m.creator = {}
  for _, a in ipairs(f.authors) do table.insert(m.creator, { role = "author", text = a }) end
  m.publisher = f.org
  m.lang = f.lang
  m.description = f.blurb
  m.identifier = { { text = identifier } }
  m["belongs-to-collection"] = f.series
  m["group-position"] = f.number
  local month = MONTHS[(f.published:match("%a+") or ""):lower()]
  m.date = (f.published:match("%d%d%d%d") or f.year) .. (month and ("-" .. month) or "")
  local l = f.licence and LICENCES[f.licence]
  m.rights = "© " .. f.year .. " the authors." .. (f.licence and (" " .. f.licence .. (l and (", " .. l.url) or "")) or "")
  return pandoc.Meta(m)
end

local function title_page(f)
  local function line(class, s) return div(class, { pandoc.Para(words(s)) }) end
  local out = pandoc.List({
    pandoc.Header(1, words(f.title), pandoc.Attr("sor-title-page", { "unnumbered", "unlisted", "paper-title" }, { ["epub:type"] = "titlepage" })),
  })
  if f.subtitle then out:insert(line("paper-subtitle", f.subtitle)) end
  out:insert(line("paper-series", f.series .. " · No. " .. f.number))
  if f.part then out:insert(line("paper-part", f.part)) end
  if f.note then out:insert(line("paper-part", "v" .. f.version .. " · " .. f.published .. " · " .. f.note)) end
  out:insert(line("paper-authors", and_list(f.authors)))
  out:insert(line("paper-org", f.org))
  return out
end

local function imprint(f)
  local out = pandoc.List({
    pandoc.Header(1, words("About this edition"), pandoc.Attr("sor-imprint", { "unnumbered", "imprint-title" }, { ["epub:type"] = "copyright-page" })),
  })
  local rows = pandoc.List()
  local function row(label, inl)
    local c = pandoc.List({ pandoc.Strong(words(label)), pandoc.LineBreak() })
    c:extend(inl)
    rows:insert(pandoc.Para(c))
  end
  if f.about then rows:insert(pandoc.Para(words(f.about))) end
  row("Edition", words("Version " .. f.version .. ". First published " .. f.published .. " by " .. f.org .. "." .. (f.note and (" " .. f.note .. ".") or "")))
  row("Authors", words(and_list(f.authors)))
  if f.thanks then row("Thanks", words(f.thanks)) end
  if f.credits then row("Credits", words(f.credits)) end
  if f.licence then
    local l = LICENCES[f.licence]
    local inl = words("© " .. f.year .. " the authors. " .. (l and l.text or f.licence))
    if l then
      inl:insert(pandoc.Space())
      inl:insert(pandoc.Link(words((l.url:gsub("^https?://", ""):gsub("/$", ""))), l.url))
    end
    row("Licence", inl)
  end
  local names = {}
  for _, a in ipairs(f.authors) do table.insert(names, cite_name(a)) end
  local cite = words(and_list(names) .. " (" .. f.year .. "). ")
  cite:insert(pandoc.Emph(words(f.title .. (f.subtitle and (": " .. f.subtitle) or "") .. ".")))
  cite:extend(words(" " .. f.series .. " No. " .. f.number .. ". " .. f.org .. "."))
  row("Cite as", cite)
  row("Online", { pandoc.Link(words((f.url:gsub("^https?://", ""))), f.url) })
  out:insert(div("imprint-text", rows))
  return out
end

-- ---- Headings and contents -----------------------------------------------------

local FRONT = { ["summary"] = "abstract", ["synopsis"] = "abstract", ["preface"] = "preface" }
local BACK = { ["further reading"] = "bibliography", ["bibliography"] = "bibliography", ["appendices"] = "appendix" }
local MAIN = { ["introduction"] = "introduction", ["conclusion"] = "conclusion" }

-- "1. Title: after" in three spans, so the stylesheet can break the line;
-- the text itself is unchanged for the contents and for plain readers.
local function chapter_title(h)
  local text = stringify(h.content)
  local num, rest = text:match("^(%d+)%.%s+(.*)$")
  local rich = false
  h.content:walk({ Note = function() rich = true end, Emph = function() rich = true end, Link = function() rich = true end })
  if not num or rich then return h.content end
  local title, after = rest:match("^(.-):%s+(.*)$")
  local colon = title ~= nil
  if not title then title, after = rest:match("^(.-%?)%s+(.*)$") end
  local out = pandoc.List({ span("chapter-number", words(num .. ".")), pandoc.Space() })
  out:extend(words(title or rest))
  if colon then out:insert(span("chapter-colon", words(":"))) end
  if after then out:insert(pandoc.Space()); out:insert(span("chapter-after", words(after))) end
  return out
end

local function is_contents(h)
  local key = plain(h):lower()
  return key == "annotated contents" or key == "contents"
end

local function contents_header()
  return pandoc.Header(1, words("Contents"), pandoc.Attr("sor-contents", { "unnumbered", "unlisted" }, { ["epub:type"] = "preamble" }))
end

-- "[Title](#x) — summary": the summary on a line of its own.
local function annotated(list)
  return list:walk({
    Plain = function(p)
      local out, rest, seen = pandoc.List(), pandoc.List(), false
      for _, x in ipairs(p.content) do
        if not seen and #out > 0 and x.t == "Str" and (x.text == "—" or x.text == "–") then seen = true
        elseif seen then rest:insert(x) else out:insert(x) end
      end
      if not seen then return nil end
      out = trim(out)
      out:insert(pandoc.Space())
      out:insert(span("contents-summary", trim(rest)))
      return pandoc.Plain(out)
    end,
  })
end

local function plain_contents(blocks)
  local items = pandoc.List()
  for _, b in ipairs(blocks) do
    if b.t == "Header" and (b.level == 2 or b.level == 3) then
      local link = pandoc.Plain({ pandoc.Link(words(plain(b)), "#" .. b.identifier) })
      if b.level == 2 or #items == 0 then
        items:insert({ link })
      else
        local last = items[#items]
        if last[2] then last[2].content:insert({ link }) else last[2] = pandoc.BulletList({ { link } }) end
      end
    end
  end
  return pandoc.BulletList(items)
end

-- ---- Notes ---------------------------------------------------------------------

-- Pandoc's own EPUB notes restart in every chapter and print neither number
-- nor way back, so a reading app without pop-ups could not use them. These
-- are numbered through the paper, as in the PDF and on the web, and sit at
-- the end of their chapter's file, where a pop-up can find them.
local function place_notes(blocks)
  local out, pending, n = pandoc.List(), pandoc.List(), 0
  local function flush()
    if #pending == 0 then return end
    out:insert(pandoc.RawBlock("html", '<section class="notes" epub:type="footnotes">'))
    out:extend(pending)
    out:insert(pandoc.RawBlock("html", "</section>"))
    pending = pandoc.List()
  end
  for _, b in ipairs(blocks) do
    if b.t == "Header" then
      if b.level == 1 then flush() end
      b:walk({ Note = function() error("a note in a heading breaks the contents; move it into the text: " .. plain(b)) end })
    end
    out:insert(b:walk({
      Note = function(note)
        n = n + 1
        local back = pandoc.RawInline("html", string.format('<a class="note-back" href="#fnref%d" role="doc-backlink">%d.</a> ', n, n))
        local first = note.content[1]
        if first and (first.t == "Para" or first.t == "Plain") then
          first.content:insert(1, back)
          note.content[1] = first
        else
          note.content:insert(1, pandoc.Para({ back }))
        end
        pending:insert(pandoc.RawBlock("html", string.format('<aside id="fn%d" epub:type="footnote" role="doc-footnote">', n)))
        pending:extend(note.content)
        pending:insert(pandoc.RawBlock("html", "</aside>"))
        return pandoc.RawInline("html", string.format(
          '<sup><a class="note-ref" id="fnref%d" href="#fn%d" epub:type="noteref" role="doc-noteref">%d</a></sup>', n, n, n))
      end,
    }))
  end
  flush()
  return out
end

-- ---- Main pass -------------------------------------------------------------------

function Pandoc(doc)
  local f = front(doc.meta)
  local blocks = doc.blocks
  local out = title_page(f)
  out:extend(imprint(f))

  local has_contents, body_parts = false, {}
  for _, b in ipairs(blocks) do
    if b.t == "Header" and b.level == 2 and is_contents(b) then has_contents = true end
    if not callout(b) then body_parts[#body_parts + 1] = stringify(b) end
  end
  local body_text = norm(table.concat(body_parts, " "))
  if not has_contents then
    out:insert(contents_header())
    out:insert(div("contents", { plain_contents(blocks) }))
  end

  -- A displayed quotation at blocks[idx]: its paragraphs, source, next index.
  local function take_quote(idx)
    local b = blocks[idx]
    if not b or callout(b) then return nil end
    if b.t == "BlockQuote" then
      local paras = pandoc.List(b.content)
      local last, source = paras[#paras], nil
      if #paras >= 2 and last.t == "Para" and starts_with_dash(stringify(last)) then
        source = strip_dash(last.content)
        paras:remove(#paras)
      end
      return paras, source, idx + 1
    end
    -- the Google Docs form: *“quote”* then "― Name", or a one-item list
    if b.t ~= "Para" then return nil end
    local c = trim(b.content)
    if #c == 0 or c[1].t ~= "Emph" then return nil end
    local first = stringify(c[1]):gsub("^%s+", "")
    if not (first:match("^“") or first:match('^"') or first:match("^%.%.%.") or first:match("^…")) then return nil end
    local q, source = strip_trailing_dash(c[1].content), pandoc.List()
    local dash = #q < #trim(c[1].content) or stringify(q) ~= stringify(trim(c[1].content))
    for k = 2, #c do
      if c[k].t == "Note" and #trim(source) == 0 then q:insert(c[k]) else source:insert(c[k]) end
    end
    -- text on the same line without a dash is a sentence that opens with a
    -- quotation, not a source
    if #trim(source) > 0 and not (dash or source[1].t == "SoftBreak" or source[1].t == "LineBreak"
        or starts_with_dash(stringify(trim(source)))) then return nil end
    source = strip_dash(source)
    local nxt = blocks[idx + 1]
    if #source == 0 and nxt and nxt.t == "BulletList" and #nxt.content == 1 and #nxt.content[1] == 1 then
      source, idx = strip_dash(nxt.content[1][1].content), idx + 1
    end
    if #source == 1 and source[1].t == "Emph" then source = source[1].content end
    return pandoc.List({ pandoc.Para(q) }), source, idx + 1
  end

  local function quote(class, paras, source)
    local inner = pandoc.List(paras)
    if source and #source > 0 then inner:insert(div("source", { pandoc.Para(source) })) end
    return div(class, { pandoc.BlockQuote(inner) }, class == "epigraph" and { ["epub:type"] = "epigraph" } or nil)
  end

  local i, in_refs, figs = 1, false, 0
  while i <= #blocks do
    local b = blocks[i]

    if b.t == "RawBlock" and b.text:match("^<!%-%-") then
      i = i + 1

    elseif b.t == "RawBlock" and b.text:match('^<aside class="section%-summary">') then
      local inner = pandoc.List()
      i = i + 1
      while i <= #blocks and not (blocks[i].t == "RawBlock" and blocks[i].text:match("^</aside>")) do
        inner:insert(blocks[i]); i = i + 1
      end
      if i > #blocks then error("section-summary aside is never closed") end
      i = i + 1
      out:insert(in_brief(inner))

    elseif callout(b) then
      local kind, inner = callout(b)
      if kind == "summary" then
        out:insert(in_brief(inner))
      elseif kind == "pull" then
        local w = stringify(inner):gsub("^“", ""):gsub('^"', ""):gsub("”$", ""):gsub('"$', "")
        if not body_text:find(norm(w):gsub("[%.,;:!?]+$", ""), 1, true) then
          error("pull quote not found verbatim in the body: " .. w)
        end
        out:insert(div("pull", inner, { ["epub:type"] = "pullquote", role = "doc-pullquote" }))
      else
        error("unrecognised callout: [!" .. kind .. "]")
      end
      i = i + 1

    elseif b.t == "Header" and b.level == 2 then
      local key = plain(b):lower()
      local back = BACK[key] or (key:match("^appendix%f[%A]") and "appendix")
      in_refs = back == "bibliography"
      if is_contents(b) then
        local j = i + 1
        while blocks[j] and blocks[j].t ~= "BulletList" do j = j + 1 end
        if not blocks[j] then error("annotated contents: no list") end
        out:insert(contents_header())
        out:insert(div("contents", { annotated(blocks[j]) }))
        i = j + 1
      else
        local attr = pandoc.Attr(b.identifier, {}, { ["epub:type"] = FRONT[key] or back or MAIN[key] or "chapter" })
        out:insert(pandoc.Header(1, chapter_title(b), attr))
        i = i + 1
        if not FRONT[key] and not back then
          local paras, source, nxt = take_quote(i)
          if paras then out:insert(quote("epigraph", paras, source)); i = nxt end
        end
      end

    elseif b.t == "Header" then
      if b.level == 1 then error("a paper has no # heading (the title is front matter): " .. stringify(b)) end
      b.level = b.level - 1
      out:insert(b)
      i = i + 1

    elseif b.t == "Para" and #b.content == 1 and b.content[1].t == "Image" then
      local img = b.content[1]
      i = i + 1
      local num, title, rest = nil, nil, nil
      local nxt = blocks[i]
      local em = nxt and nxt.t == "Para" and nxt.content[1].t == "Emph" and nxt.content[1]
      if em and stringify(em):match("^Fig%.?%s*%d+") then
        -- "*Fig 1: Title. Caption*" in the next paragraph
        num = stringify(em):match("^Fig%.?%s*(%d+)")
        rest = pandoc.List(em.content)
        for k = 2, #nxt.content do rest:insert(nxt.content[k]) end
        -- drop "Fig N:", one or two words
        local head = rest:remove(1).text
        if not head:match("%d") then rest = trim(rest); rest:remove(1) end
        rest = trim(rest)
        -- the title runs to the first full stop; a long one is all caption
        title = pandoc.List()
        for _, x in ipairs(rest) do
          title:insert(x)
          if x.t == "Str" and x.text:match("%.$") then break end
        end
        if is_long(title) then title = nil
        else for _ = 1, #title do rest:remove(1) end end
        figs = figs + 1
        i = i + 1
      elseif em and #trim(nxt.content) == 1 and not take_quote(i) then
        -- "*Perugino, 1481: linear perspective*": a caption without a number
        rest = em.content
        i = i + 1
      elseif #img.caption > 0 and not is_long(img.caption) then
        figs = figs + 1
        num, rest = tostring(figs), img.caption
      end -- a long alt text is a description: the figure stands bare
      local cap = pandoc.List()
      if num then cap:extend({ span("fig-number", words("Fig. " .. num)), pandoc.Space() }) end
      if title then cap:insert(pandoc.Strong(title)) end
      if rest then cap:extend(rest) end
      out:insert(pandoc.Figure({ pandoc.Plain({ img }) }, { long = #cap > 0 and { pandoc.Plain(cap) } or {} }))

    elseif b.t == "Table" then
      -- column widths come from the source's dashes; let the reader decide
      for k, spec in ipairs(b.colspecs) do b.colspecs[k] = { spec[1], nil } end
      out:insert(b)
      i = i + 1

    else
      local paras, source, nxt = take_quote(i)
      if paras then
        out:insert(quote("quotation", paras, source))
        i = nxt
      elseif in_refs and b.t == "Para" and stringify(b):sub(1, 80):match("%d%d%d%d") then
        out:insert(div("reference", { b }))
        i = i + 1
      else
        out:insert(b)
        i = i + 1
      end
    end
  end

  local function no_raw(x)
    if x.text:match("^<!%-%-") then return {} end
    if x.t == "RawInline" and x.text:match("^<br%s*/?>$") then return pandoc.LineBreak() end -- in a table cell, as in the PDF
    error("raw HTML is not part of the paper markup: " .. x.text:sub(1, 80))
  end
  out = pandoc.Blocks(out):walk({ RawInline = no_raw, RawBlock = no_raw })

  local result = pandoc.Pandoc(place_notes(out), epub_meta(f, stringify(doc.meta["epub-identifier"])))
  return result:walk({
    Image = function(img)
      local png = img.src:match("%.svg$") and io.open((os.getenv("EPUB_ASSETS") or ".") .. "/" .. img.src .. ".png")
      if png then png:close(); img.src = img.src .. ".png"; return img end
    end,
    Link = function(l)
      if l.target:match("^/") then l.target = SITE .. l.target; return l end
      if not (l.target:match("^#") or l.target:match("^%a[%w+.-]*:")) then
        error("link that will not work in an EPUB: " .. l.target)
      end
    end,
  })
end
