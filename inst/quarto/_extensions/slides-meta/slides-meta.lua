--[[
slides-meta.lua

Computes the "derived" metadata fields used by the title slide and the footer,
so that they don't need to be written (as inline R code) in the YAML of each
deck. The footer itself is still assembled in the YAML (in '_quarto.yml') from
these pieces, using '{{< meta ... >}}'; thus, the order and content of the
footer are changed there, not here.

Fields created:
  - date-as-string          the date in long form (title slide), e.g. "11 December 2026"
  - shortdate               the date in short form (footer), e.g. "11 Dec 2026"
  - shorttitle-string       "<shorttitle> | "      (empty if there's no shorttitle)
  - shortconference-string  "<shortconference> | " (empty if there's no shortconference)
  - slides-url              " | (i) Slides available at <url>" (only if slidesurl.show: true)
  - <field>-link            the footer link (icon) for each contact field listed
                            in 'footer_links' below, e.g. 'linkedin-link'
                            (empty if that field isn't in the YAML)
  - course-link             " | <home icon>" linked to 'course-url' (only if
                            'course-url' is in the YAML, e.g. for a course)
  - dropdown                left empty if not in the YAML (it is set by
                            'assets/dropdown.yml' for a course)

Each field is only created if it isn't already in the YAML; thus, any of them
can still be set by hand in a specific deck.

The date is shown unless 'show-date: false' is set in the YAML: then both
'date-as-string' and 'shortdate' are left empty (so the date is removed from the
title slide and the footer) and the last of 'shorttitle-string' and
'shortconference-string' has no separator after it (as there is no date after it).

The date is taken from 'date' in the YAML: if empty, today's date is used;
otherwise it can be given as e.g. 2026-10-21 or "21 October 2026".

NB: 'date' must be an actual date, because Quarto parses it before this filter
    runs (e.g. "Term 2" becomes 1 February 2001). To show some text instead,
    set 'date-as-string' (e.g. date-as-string: "Term 2"): it is then used in
    the footer too, unless 'shortdate' is also set.

NB: This runs before Quarto's own filters, so '{{< meta shortdate >}}' etc. in
    the footer already see the values computed here.
--]]


-- ============================== SETTINGS ==================================
-- These are the only things that should need changing

-- Separator placed after the short title and short conference (and before the
-- link to the slides). Written in markdown, as it would be in the YAML
local separator = "&nbsp; | &nbsp;"

-- Formats of the dates, using the same codes as R's format():
--   %d day (01-31), %B full month name, %b abbreviated month name,
--   %m month as a number (01-12), %Y year (4 digits), %y year (2 digits)
local long_date_format = "%d %B %Y"     -- e.g. 11 December 2026 (title slide)
local short_date_format = "%d %b %Y"    -- e.g. 11 Dec 2026 (footer)

-- If true, removes the leading zero from days 1-9 (e.g. "1 December" rather
-- than "01 December")
local drop_leading_zero = true

-- Text and icon placed before the link to the slides (slidesurl.url).
-- The icon is a fontawesome name, as in {{< fa circle-info >}}; set the group
-- to "brands" for brand icons (e.g. github) or url_icon = "" for no icon
local url_label = "Slides available at"
local url_icon = "circle-info"
local url_icon_group = "solid"

-- Footer links. For each contact field in the YAML (e.g. 'linkedin'), the
-- filter creates '<field>-link' (e.g. 'linkedin-link'): the fontawesome icon
-- 'icon' (written as in '{{< fa ... >}}', e.g. "brands linkedin"), linked
-- to 'url' and with 'title' shown on hover. In 'url', '{name}' is replaced by
-- the value of 'name' in that field (e.g. {handle} by linkedin.handle); for
-- fields written as lists (e.g. github, url), the first item is used. If the
-- field (or any of the values used in 'url') is missing, '<field>-link' is
-- empty; thus, '{{< meta linkedin-link >}}' etc. can be put in the footer and
-- only the links present in the YAML (e.g. of a lecturer) are shown
local footer_links = {
  {field = "linkedin",  url = "https://www.linkedin.com/in/{handle}/",
   icon = "brands linkedin",              title = "Follow me on LinkedIn"},
  {field = "mastodon",  url = "https://{server}/@{handle}",
   icon = "brands mastodon",              title = "Follow me on Mastodon"},
  {field = "x-twitter", url = "https://x.com/{handle}",
   icon = "brands x-twitter",             title = "Follow me on X"},
  {field = "github",    url = "https://github.com/{handle}",
   icon = "brands github",                title = "Check out my repos"},
  {field = "email",     url = "mailto:{address}",
   icon = "envelope",                     title = "Email me"},
  {field = "url",       url = "{link}",
   icon = "brands firefox",               title = "Visit my website"},
}
-- Placed after each footer link (to space them out)
local footer_link_spacer = "&nbsp;"

-- Link back to the webpage of a course (only if 'course-url' is in the YAML):
-- fontawesome icon (as for the footer links) and text shown on hover
local course_icon = "home"
local course_title = "Back to the course webpage"
-- ===========================================================================


-- Converts a field from the YAML into plain text
local stringify = pandoc.utils.stringify

-- Month names, used to read dates written as e.g. "21 October 2026" (this is
-- also how Quarto passes on the date when 'date-format' is set in the YAML)
local months = {"January","February","March","April","May","June","July",
                "August","September","October","November","December"}

-- TRUE if a field is missing from the YAML or is empty
local function is_empty(x)
  return x == nil or stringify(x) == ""
end

-- The html for a fontawesome icon, written as in '{{< fa ... >}}' (e.g.
-- "brands linkedin"): shortcodes are not resolved in the fields made here
local function fa_icon(spec)
  local group, name = spec:match("^(%S+)%s+(%S+)$")
  if not group then group, name = "solid", spec end
  return pandoc.RawInline("html", '<i class="fa-' .. group .. ' fa-' .. name ..
    '" aria-label="' .. name .. '"></i>')
end

-- Converts a piece of markdown text (e.g. the separator) into the format that
-- pandoc uses inside the document (a list of "inlines")
local function md(text)
  local doc = pandoc.read(text, "markdown")
  if #doc.blocks == 0 then return pandoc.Inlines{} end
  return doc.blocks[1].content
end

-- Reads the date from the YAML and returns it in the long and short formats.
-- 'd' is the date as text ("" means today)
local function format_date(d)
  local day, month, year
  if d == "" then
    -- No date given: use today
    local t = os.date("*t")
    day, month, year = t.day, t.month, t.year
  else
    -- Date given as e.g. 2026-10-21
    local y, m, dd = d:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)")
    if y then
      day, month, year = tonumber(dd), tonumber(m), tonumber(y)
    else
      -- Date given as e.g. "21 October 2026" (or "21 Oct 2026")
      local dd2, mname, y2 = d:match("^(%d+)%s+(%a+)%s+(%d%d%d%d)$")
      if dd2 then
        for i, name in ipairs(months) do
          if name:lower():sub(1, #mname) == mname:lower() then month = i end
        end
        if month then day, year = tonumber(dd2), tonumber(y2) end
      end
    end
  end
  -- Anything else: used as it is (in practice Quarto has already turned it
  -- into a date or "Invalid Date"; see the NB at the top)
  if not day then return d, d end

  -- Formats the date with the formats set in SETTINGS (midday avoids any
  -- issue with time zones or daylight saving)
  local t = os.time({year = year, month = month, day = day, hour = 12})
  local function fmt(f)
    local s = os.date(f, t)
    if drop_leading_zero then
      s = s:gsub("^0(%d)", "%1"):gsub("(%s)0(%d)", "%1%2")
    end
    return s
  end
  return fmt(long_date_format), fmt(short_date_format)
end

-- This is the function that pandoc runs on the metadata of the document
function Meta(meta)

  -- 1. Dates (long form for the title slide, short form for the footer).
  --    If 'date-as-string' is set by hand, it is also used for 'shortdate'.
  --    With 'show-date: false', both are left empty
  local sd = meta["show-date"]
  local show_date = not (sd == false or (sd ~= nil and stringify(sd) == "false"))
  if not show_date then
    meta["date-as-string"] = pandoc.MetaInlines{}
    meta.shortdate = pandoc.MetaInlines{}
  else
    local long, short = format_date(is_empty(meta.date) and "" or stringify(meta.date))
    local by_hand = not is_empty(meta["date-as-string"])
    if not by_hand then
      meta["date-as-string"] = pandoc.MetaInlines(md(long))
    end
    if is_empty(meta.shortdate) then
      meta.shortdate = by_hand and meta["date-as-string"] or pandoc.MetaInlines(md(short))
    end
  end

  -- 2. Short title and short conference, each followed by the separator
  --    (left empty if the corresponding field isn't in the YAML). Without the
  --    date, the last of the two has no separator (nothing follows it)
  local last = nil
  if not show_date then
    if not is_empty(meta.shortconference) then
      last = "shortconference"
    elseif not is_empty(meta.shorttitle) then
      last = "shorttitle"
    end
  end
  for _, key in ipairs({"shorttitle", "shortconference"}) do
    local target = key .. "-string"
    if is_empty(meta[target]) then
      if is_empty(meta[key]) then
        meta[target] = pandoc.MetaInlines{}
      elseif key == last then
        meta[target] = pandoc.MetaInlines(pandoc.Inlines(meta[key]))
      else
        local inl = pandoc.Inlines(meta[key])
        inl:insert(pandoc.Space())
        inl:extend(md(separator))
        meta[target] = pandoc.MetaInlines(inl)
      end
    end
  end

  -- 3. Link to the online slides (only if slidesurl.show is true in the YAML)
  if is_empty(meta["slides-url"]) then
    local su = meta.slidesurl
    if su and su.show == true and not is_empty(su.url) then
      local content = pandoc.Inlines{}
      -- The icon: the same html that {{< fa ... >}} produces (the fontawesome
      -- css is already loaded by the fa shortcodes in the footer and title slide)
      if url_icon ~= "" then
        content:insert(pandoc.RawInline("html",
          '<i class="fa-' .. url_icon_group .. ' fa-' .. url_icon .. '" aria-hidden="true"></i>'))
        content:insert(pandoc.Space())
      end
      -- The text and then the link itself
      content:extend(md(url_label))
      content:insert(pandoc.Space())
      content:extend(pandoc.Inlines(su.url))
      -- Font size from slidesurl.size (if given)
      local attr = {}
      if not is_empty(su.size) then
        attr = {style = "font-size:" .. stringify(su.size) .. ";"}
      end
      -- Separator, then the whole thing wrapped in a span with that font size
      local inl = pandoc.Inlines(md(separator))
      inl:insert(pandoc.Space())
      inl:insert(pandoc.Span(content, attr))
      meta["slides-url"] = pandoc.MetaInlines(inl)
    else
      meta["slides-url"] = pandoc.MetaInlines{}
    end
  end

  -- 4. Footer links (one for each field in 'footer_links'; empty if missing)
  for _, fl in ipairs(footer_links) do
    local target = fl.field .. "-link"
    if is_empty(meta[target]) then
      local value = meta[fl.field]
      -- Lists (e.g. github, url): use the first item
      if type(value) == "table" and value[1] ~= nil then value = value[1] end
      -- Fills in {handle} etc. from the field; 'ok' becomes false if any is missing
      local ok = value ~= nil
      local url = fl.url:gsub("{([%w%-]+)}", function(name)
        local v = ok and value[name] or nil
        if is_empty(v) then ok = false; return "" end
        return stringify(v)
      end)
      if ok then
        local inl = pandoc.Inlines{pandoc.Link({fa_icon(fl.icon)}, url, "", {title = fl.title})}
        inl:insert(pandoc.Space())
        inl:extend(md(footer_link_spacer))
        meta[target] = pandoc.MetaInlines(inl)
      else
        meta[target] = pandoc.MetaInlines{}
      end
    end
  end

  -- 5. Course extras: link back to the course webpage and dropdown menu
  if is_empty(meta["course-link"]) then
    if is_empty(meta["course-url"]) then
      meta["course-link"] = pandoc.MetaInlines{}
    else
      local inl = pandoc.Inlines(md(separator))
      inl:insert(pandoc.Space())
      inl:insert(pandoc.Link({fa_icon(course_icon)}, stringify(meta["course-url"]),
        "", {title = course_title}))
      meta["course-link"] = pandoc.MetaInlines(inl)
    end
  end
  if meta.dropdown == nil then
    meta.dropdown = pandoc.MetaInlines{}
  end

  return meta
end
