--[[
Pandoc filter: a Seeds of Renaissance paper's Markdown -> calls into the
sor Typst style (typst/lib/styles/sor.typ).

The paper's Markdown is plain enough to read on GitHub, so its structure is
carried by convention rather than markup. This filter recovers it, and fails
loudly where a convention is broken rather than guessing:

  ## N. Title: after       numbered chapter (opening page, recto)
  ## Title                 unnumbered part: prelims (Summary, Synopsis,
                           Preface), back matter (Further reading,
                           Bibliography, Appendices, Appendix A); any other
                           is an unnumbered chapter
  ### / ####               section / sub-section
  > [!summary]             summary box ("In brief"): a callout, the
  > text                   preferred form; the older
                           <aside class="section-summary"> ... </aside>
                           still works
  > [!pull]                pull quote: words lifted from the body; the build
  > text                   fails if they are not in the body verbatim
  > quote                  displayed quotation (the preferred form): a blockquote,
  >                        whose last paragraph, if it opens with a dash
  > — Name                 ("— Name"), is the attribution
  *“quote”* + attribution  the same, as Google Docs exports it: an italic
                           paragraph; the attribution is the next line
                           ("― Name") or a one-item list ("- Name")
  first such quotation directly under a chapter heading
                           the chapter's epigraph
  image + "*Fig N: Title. Caption*"
                           figure as a plate; with no caption line, a short
                           alt text is its title, and a long one (a
                           description) is not printed: the figure is bare
  image + "*Caption*"      the same without a number: an all-italic paragraph
  "*Table N: Title*" + table
                           table with its title; long cells make it wide;
                           <br> breaks a line inside a cell
  annotated contents list  the paper's contents page, with page numbers
  <!-- ... -->             dropped

See docs/styles/sor.md for what each becomes on the page.
]]

local stringify = pandoc.utils.stringify

-- Where the build copies the paper's assets, root-absolute for Typst.
local ASSET_PREFIX = os.getenv("SOR_ASSET_PREFIX") or "/typst/build/paper/"

-- ---- Typst emission ------------------------------------------------------

local function typst_inlines(inlines)
  -- Render inlines to Typst markup by round-tripping through the writer.
  local doc = pandoc.Pandoc({ pandoc.Plain(inlines) })
  -- One line: a heading that wraps in the Typst source loses its second half.
  return (pandoc.write(doc, "typst", { wrap_text = "none" }):gsub("%s+$", ""))
end

local function typst_blocks(blocks)
  return (pandoc.write(pandoc.Pandoc(blocks), "typst"):gsub("%s+$", ""))
end

local function str_lit(s)
  return '"' .. s:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"'
end

local function raw(s) return pandoc.RawBlock("typst", s) end

-- ---- Inline helpers ------------------------------------------------------

local function trim_inlines(inl)
  inl = pandoc.List(inl)
  while #inl > 0 and (inl[1].t == "Space" or inl[1].t == "SoftBreak" or inl[1].t == "LineBreak") do inl:remove(1) end
  while #inl > 0 and (inl[#inl].t == "Space" or inl[#inl].t == "SoftBreak" or inl[#inl].t == "LineBreak") do inl:remove(#inl) end
  return inl
end

-- Strip a leading dash used to introduce an attribution: "- ", "– ", "― ".
local function strip_dash(inl)
  inl = trim_inlines(inl)
  if #inl > 0 and inl[1].t == "Str" then
    local s = inl[1].text:gsub("^[-–—―]+", "")
    if s == "" then inl:remove(1) else inl[1] = pandoc.Str(s) end
  end
  return trim_inlines(inl)
end

-- Strip a trailing dash inside a quotation (`*“…” –*Name`).
local function strip_trailing_dash(inl)
  inl = trim_inlines(inl)
  if #inl > 0 and inl[#inl].t == "Str" then
    local s = inl[#inl].text:gsub("[-–—―]+$", "")
    if s == "" then inl:remove(#inl) else inl[#inl] = pandoc.Str(s) end
  end
  return trim_inlines(inl)
end

-- Emphasis is the source's only marker of a displayed quotation, so a
-- quotation is a paragraph that opens with an Emph whose text opens with a
-- quotation mark. Returns quote inlines and any trailing inlines (an
-- attribution set on the same line or after a line break).
local function quote_parts(para)
  if para.t ~= "Para" then return nil end
  local c = trim_inlines(para.content)
  if #c == 0 or c[1].t ~= "Emph" then return nil end
  local first = stringify(c[1].content):gsub("^%s+", "")
  if not (first:match("^“") or first:match("^\"") or first:match("^%.%.%.")) then return nil end
  local rest = pandoc.List()
  for i = 2, #c do rest:insert(c[i]) end
  return c[1].content, rest
end

-- Footnote marks hanging off the end of a quotation belong to it, not to
-- the attribution.
local function split_notes(rest)
  local notes, other = pandoc.List(), pandoc.List()
  for _, x in ipairs(rest) do
    if x.t == "Note" and #trim_inlines(other) == 0 then notes:insert(x) else other:insert(x) end
  end
  return notes, other
end

-- A figure's title is a few words; anything longer is a caption or, in an
-- alt text, a description.
local TITLE_WORDS = 12
local function is_long(x)
  local _, words = stringify(x):gsub("%S+", "")
  return words > TITLE_WORDS
end

local function unstrong(blocks)
  return pandoc.Blocks(blocks):walk({ Strong = function(s) return s.content end })
end

-- ---- Headings ------------------------------------------------------------

-- "1. Decision-making the modern way: questions of quantity"
--   -> "1", "Decision-making the modern way", "questions of quantity"
local function chapter_parts(header)
  local text = stringify(header.content)
  local num, rest = text:match("^(%d+)%.%s+(.*)$")
  if not num then return nil end
  local title, after = rest:match("^(.-):%s+(.*)$")
  if not title then
    title, after = rest:match("^(.-%?)%s+(.*)$")
  end
  return num, title or rest, after
end

local FRONT = { ["summary"] = true, ["synopsis"] = true, ["preface"] = true }
local BACK_NEW_PAGE = { ["further reading"] = true, ["bibliography"] = true, ["appendices"] = true }
-- parts whose paragraphs are entries in a list of references
local REFERENCES = { ["further reading"] = true, ["bibliography"] = true }

-- ---- Annotated contents --------------------------------------------------

local function contents_entries(list, level, out)
  for _, item in ipairs(list.content) do
    local para = item[1]
    local link, summary = nil, pandoc.List()
    local seen_dash = false
    for _, x in ipairs(para.content) do
      if not link and x.t == "Link" then
        link = x
      elseif link and not seen_dash and x.t == "Str" and (x.text == "—" or x.text == "–") then
        seen_dash = true
      elseif seen_dash then
        summary:insert(x)
      end
    end
    if not link then error("annotated contents: list item without a link: " .. stringify(para)) end
    local target = link.target:gsub("^#", "")
    local s = trim_inlines(summary)
    -- "1. Title" -> number "1", title "Title"
    local title, number = link.content, "none"
    local n, rest = stringify(link.content):match("^(%d+)%.%s+(.*)$")
    if n then title, number = pandoc.Inlines(rest), str_lit(n) end
    out:insert(string.format("(level: %d, target: %s, number: %s, title: [%s], summary: %s)",
      level, str_lit(target), number, typst_inlines(title),
      #s > 0 and ("[" .. typst_inlines(s) .. "]") or "none"))
    for i = 2, #item do
      if item[i].t == "BulletList" then contents_entries(item[i], level + 1, out) end
    end
  end
  return out
end

-- ---- Main pass -----------------------------------------------------------

-- "> [!type] optional title" as the first line of a blockquote: returns
-- type and the blockquote's blocks with that marker removed.
local function callout(b)
  if b.t ~= "BlockQuote" or #b.content == 0 or b.content[1].t ~= "Para" then return nil end
  local first = b.content[1].content
  if #first == 0 or first[1].t ~= "Str" then return nil end
  local kind = first[1].text:match("^%[!(%w+)%][+-]?$")
  if not kind then return nil end
  -- drop the marker and the rest of its line (a title, unused in print)
  local k = 2
  while k <= #first and first[k].t ~= "SoftBreak" and first[k].t ~= "LineBreak" do k = k + 1 end
  local rest = pandoc.List()
  for j = k + 1, #first do rest:insert(first[j]) end
  local blocks = pandoc.List()
  if #trim_inlines(rest) > 0 then blocks:insert(pandoc.Para(trim_inlines(rest))) end
  for j = 2, #b.content do blocks:insert(b.content[j]) end
  return kind:lower(), blocks
end

-- A table, with its title where a "*Table N: Title*" line stands above it.
-- Where cells run to paragraphs it takes the side column too.
local WIDE_CELL = 150 -- characters
local function table_call(tbl, title)
  local longest = 0
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do
      for _, c in ipairs(row.cells) do longest = math.max(longest, utf8.len(stringify(c.contents)) or 0) end
    end
  end
  tbl = tbl:walk({
    RawInline = function(x) if x.format == "html" and x.text:match("^<br%s*/?>$") then return pandoc.LineBreak() end end,
  })
  return string.format("#data-table(title: %s, wide: %s)[\n%s\n]",
    title and ("[" .. typst_inlines(title) .. "]") or "none", tostring(longest > WIDE_CELL), typst_blocks({ tbl }))
end

local function is_table_title(b)
  return b and b.t == "Para" and #b.content == 1 and b.content[1].t == "Emph"
    and stringify(b.content):match("^Table%s+%d+")
end

local function word_count(s)
  local _, n = s:gsub("%S+", "")
  return n
end

local function norm(s)
  return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""):lower())
end

local function header_label(h)
  return h.identifier ~= "" and (" <" .. h.identifier .. ">") or ""
end

function Pandoc(doc)
  local blocks = doc.blocks
  local out = pandoc.List()
  local i = 1
  local in_refs, in_bib = false, false
  local in_body = false -- past the prelims: arabic page numbers have started
  local in_back = false -- back matter: quotations are set at the smaller size
  local fig_seen = 0

  -- The body's text, callouts left out, to check each pull quote against.
  local body_parts = {}
  for _, b in ipairs(blocks) do
    if not callout(b) then body_parts[#body_parts + 1] = stringify(b) end
  end
  local body_text = norm(table.concat(body_parts, " "))

  local function attribution_after(idx)
    -- A one-item list straight after the quotation is its attribution.
    local nxt = blocks[idx]
    if nxt and nxt.t == "BulletList" and #nxt.content == 1 and #nxt.content[1] == 1 then
      return nxt.content[1][1].content, idx + 1
    end
    return nil, idx
  end

  local function quote_call(fn, q, attr, notes)
    local body = q.blocks and typst_blocks(q.blocks) or nil
    q = q.blocks and pandoc.Inlines(stringify(q.blocks)) or strip_trailing_dash(q)
    body = (body or typst_inlines(q)) .. (notes and #notes > 0 and typst_inlines(notes) or "")
    local a = attr and #attr > 0 and ("[" .. typst_inlines(strip_dash(attr)) .. "]") or "none"
    -- Past a few lines a quotation is set smaller: a pull quote's size
    -- does not hold over a paragraph.
    local long = (fn == "quotation" and (in_back or word_count(stringify(q)) > 60)) and ", long: true" or ""
    return string.format("#%s(attribution: %s%s)[%s]", fn, a, long, body)
  end

  -- Parse a quotation at blocks[idx]; returns quote, attribution, notes, next index.
  local function take_quote(idx)
    local b = blocks[idx]
    if b and callout(b) then return nil end -- a callout is never a quotation
    if b and b.t == "BlockQuote" then
      -- "> quote" … "> — Name": the last paragraph is the attribution when it opens with a dash
      local paras = pandoc.List(b.content)
      local attr = pandoc.List()
      local last = paras[#paras]
      if #paras >= 2 and last.t == "Para" and stringify(last.content):match("^[-–—―]") then
        attr = strip_dash(last.content)
        paras:remove(#paras)
      end
      local q = pandoc.List()
      -- a quotation holding more than paragraphs (a list) keeps its blocks
      if paras:find_if(function(x) return x.t ~= "Para" end) then
        return { blocks = paras }, attr, pandoc.List(), idx + 1
      end
      for k, para in ipairs(paras) do
        if k > 1 then q:insert(pandoc.LineBreak()); q:insert(pandoc.LineBreak()) end
        for _, x in ipairs(para.content or {}) do q:insert(x) end
      end
      return q, attr, pandoc.List(), idx + 1
    end
    local q, rest = quote_parts(b)
    if not q then return nil end
    local notes, after = split_notes(rest)
    local attr = strip_dash(after)
    -- running text after the quoted words: a paragraph, not a quotation
    if word_count(stringify(attr)) > 20 then return nil end
    local nxt = idx + 1
    if #attr == 0 then
      local a, n = attribution_after(idx + 1)
      if a then attr, nxt = pandoc.List(a), n end
    end
    -- An attribution in italics is still an attribution.
    if #attr == 1 and attr[1].t == "Emph" then attr = attr[1].content end
    return q, attr, notes, nxt
  end

  while i <= #blocks do
    local b = blocks[i]

    if b.t == "RawBlock" and b.format == "html" and b.text:match("^<!%-%-") then
      -- comment: drop
      i = i + 1

    elseif b.t == "RawBlock" and b.format == "html" and b.text:match('^<aside class="section%-summary">') then
      local inner = pandoc.List()
      i = i + 1
      while i <= #blocks and not (blocks[i].t == "RawBlock" and blocks[i].text:match("^</aside>")) do
        inner:insert(blocks[i]); i = i + 1
      end
      if i > #blocks then error("section-summary aside is never closed") end
      i = i + 1
      out:insert(raw("#summary[\n" .. typst_blocks(unstrong(inner)) .. "\n]"))

    elseif callout(b) then
      local kind, inner = callout(b)
      if kind == "summary" then
        out:insert(raw("#summary[\n" .. typst_blocks(unstrong(inner)) .. "\n]"))
      elseif kind == "pull" then
        local words = stringify(inner):gsub("^[“\"]", ""):gsub("[”\"]$", "")
        -- the closing stop may differ from the body's ("logics:" -> "logics.")
        if not body_text:find(norm(words):gsub("[%.,;:!?]+$", ""), 1, true) then
          error("pull quote not found verbatim in the body: " .. words)
        end
        out:insert(raw("#pull-quote[" .. typst_blocks(inner) .. "]"))
      else
        error("unrecognised callout: [!" .. kind .. "]")
      end
      i = i + 1

    elseif b.t == "Header" and b.level == 2 then
      local key = stringify(b.content):lower()
      if key == "annotated contents" or key == "contents" then
        -- the list that follows becomes the contents page
        local j = i + 1
        while blocks[j] and blocks[j].t ~= "BulletList" do j = j + 1 end
        if not blocks[j] then error("annotated contents: no list") end
        local entries = contents_entries(blocks[j], 1, pandoc.List())
        out:insert(raw("#contents-page((\n  " .. table.concat(entries, ",\n  ") .. ",\n))"))
        i = j + 1
      else
        local num, title, after = chapter_parts(b)
        local kind
        if num then
          kind = "chapter"
        elseif FRONT[key] then
          kind = "prelim"
        elseif key == "introduction" then
          kind = "introduction"
        elseif key == "conclusion" then
          kind = "conclusion"
        elseif BACK_NEW_PAGE[key] or key:match("^appendix%f[%A]") then
          kind = "back"
        else
          kind = "unnumbered"
          -- named in the build's output, so a misspelt "Bibliography" is noticed
          io.stderr:write("unnumbered chapter: " .. stringify(b.content) .. "\n")
        end
        in_refs = REFERENCES[key] or false
        in_bib = key == "bibliography"
        in_back = kind == "back"
        i = i + 1
        -- An opening quotation directly under a chapter title is its epigraph.
        local epigraph = "none"
        if kind ~= "prelim" and kind ~= "back" then
          local q, attr, notes, nxt = take_quote(i)
          if q then
            epigraph = quote_call("epigraph", q, attr, notes):gsub("^#", "")
            i = nxt
            -- a second blockquote straight after is an epigraph too
            while blocks[i] and blocks[i].t == "BlockQuote" and not callout(blocks[i]) do
              q, attr, notes, nxt = take_quote(i)
              epigraph = epigraph .. " + " .. quote_call("epigraph", q, attr, notes):gsub("^#", "")
              i = nxt
            end
          end
        end
        local args = { "kind: " .. str_lit(kind), "epigraph: " .. epigraph }
        -- the first part after the prelims is page 1
        if kind ~= "prelim" and not in_body then
          in_body = true
          table.insert(args, "first: true")
        end
        if num then
          table.insert(args, "number: " .. num)
          table.insert(args, "title: [" .. typst_inlines(pandoc.Inlines(title)) .. "]")
          if after then table.insert(args, "after: [" .. typst_inlines(pandoc.Inlines(after)) .. "]") end
        else
          table.insert(args, "title: [" .. typst_inlines(b.content) .. "]")
        end
        local full = num and (num .. ". " .. stringify(b.content):gsub("^%d+%.%s+", "")) or stringify(b.content)
        out:insert(raw(string.format("#opening(%s)[#heading(level: 1)[%s]%s]",
          table.concat(args, ", "), typst_inlines(pandoc.Inlines(full)), header_label(b))))
      end

    elseif b.t == "Header" and (b.level == 3 or b.level == 4) then
      out:insert(raw(string.rep("=", b.level - 1) .. " " .. typst_inlines(b.content) .. header_label(b)))
      i = i + 1

    elseif b.t == "Table" then
      out:insert(raw(table_call(b)))
      i = i + 1

    elseif is_table_title(b) and blocks[i + 1] and blocks[i + 1].t == "Table" then
      out:insert(raw(table_call(blocks[i + 1], b.content[1].content)))
      i = i + 2

    elseif b.t == "Figure" or (b.t == "Para" and #b.content == 1 and b.content[1].t == "Image") then
      local img
      if b.t == "Figure" then
        b:walk({ Image = function(x) img = img or x end })
      else
        img = b.content[1]
      end
      local src = img.src:gsub("^%./", "")
      i = i + 1
      local num, title, caption = nil, nil, nil
      -- "*Fig 1: Wisdom Gap. A rapidly growing gap …*" on the next line
      local nxt = blocks[i]
      if nxt and nxt.t == "Para" and #trim_inlines(nxt.content) >= 1 and nxt.content[1].t == "Emph"
          and stringify(nxt.content[1]):match("^Fig%.?%s*%d+") then
        local inl = pandoc.List()
        for _, x in ipairs(nxt.content[1].content) do inl:insert(x) end
        for k = 2, #nxt.content do inl:insert(nxt.content[k]) end
        -- drop "Fig N:" (up to three Str tokens)
        local head = stringify(inl[1])
        local n = head:match("^Fig%.?(%d+)")
        if n then
          inl:remove(1)
        else
          inl:remove(1); while #inl > 0 and inl[1].t == "Space" do inl:remove(1) end
          n = stringify(inl[1]):match("^(%d+)"); inl:remove(1)
        end
        num = n
        fig_seen = fig_seen + 1
        inl = trim_inlines(inl)
        -- title: up to the first token ending in a full stop
        local t = pandoc.List()
        while #inl > 0 do
          local x = inl:remove(1)
          t:insert(x)
          if x.t == "Str" and x.text:match("%.$") then break end
        end
        title, caption = t, trim_inlines(inl)
        if is_long(title) then
          if #caption > 0 then title:insert(pandoc.Space()) end
          title:extend(caption)
          title, caption = nil, title
        end
        i = i + 1
      elseif nxt and nxt.t == "Para" and #trim_inlines(nxt.content) == 1 and nxt.content[1].t == "Emph"
          and not quote_parts(nxt) and not is_table_title(nxt) then
        -- "*Perugino, 1481: linear perspective*": a caption without a number
        title = nxt.content[1].content
        if is_long(title) then title, caption = nil, title end
        i = i + 1
      else
        title = pandoc.Inlines(img.caption and #img.caption > 0 and img.caption or pandoc.Inlines(stringify(img)))
        if b.t == "Figure" and #b.caption.long > 0 then title = pandoc.utils.blocks_to_inlines(b.caption.long) end
        if is_long(title) then title = nil else fig_seen = fig_seen + 1; num = tostring(fig_seen) end
      end
      out:insert(raw(string.format("#plate(%s, number: %s, title: %s, caption: %s)",
        str_lit(ASSET_PREFIX .. src), num and str_lit(num) or "none",
        title and ("[" .. typst_inlines(title) .. "]") or "none",
        caption and #caption > 0 and ("[" .. typst_inlines(caption) .. "]") or "none")))

    else
      local q, attr, notes, nxt = take_quote(i)
      if q then
        out:insert(raw(quote_call("quotation", q, attr, notes)))
        i = nxt
      elseif in_refs and b.t == "Para" and (in_bib or stringify(b.content):sub(1, 80):match("%d%d%d%d")) then
        -- all of a bibliography is entries; in further reading an entry has
        -- its year near the start, and anything else is prose
        -- reading lists and references hang their second lines
        out:insert(raw("#reference[" .. typst_inlines(b.content) .. "]"))
        i = i + 1
      else
        out:insert(b)
        i = i + 1
      end
    end
  end

  doc.blocks = out
  return doc
end
