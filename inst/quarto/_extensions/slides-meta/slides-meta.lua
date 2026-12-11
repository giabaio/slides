--[[
slides-meta.lua: computes the "derived" metadata fields used by the title slide
and the footer, so they don't need to be written (as inline R code) in the YAML

Fields created (only if not already set in the YAML, so they can still be
overridden by hand):
  - date-as-string          the date in long form, e.g. "11 December 2026"
  - shortdate               the date in short form, e.g. "11 Dec 2026"
  - shorttitle-string       "<shorttitle> | "      (empty if no shorttitle)
  - shortconference-string  "<shortconference> | " (empty if no shortconference)
  - slides-url              " | (i) Slides available at <url>" (only if slidesurl.show: true)

The date is taken from 'date' in the YAML: empty means today; otherwise either
ISO (2026-10-21) or long form ("21 October 2026"). Anything else is used as is.

NB: This runs before Quarto's own filters, so '{{< meta shortdate >}}' etc. in
    the footer see the values set here
--]]

local stringify = pandoc.utils.stringify

local months = {"January","February","March","April","May","June","July",
                "August","September","October","November","December"}

-- TRUE if the field is missing or empty
local function is_empty(x)
  return x == nil or stringify(x) == ""
end

-- Inlines for " | " with non-breaking spaces (as '&nbsp; | &nbsp;' in markdown)
local function separator()
  return {pandoc.Str("\u{a0}"), pandoc.Space(), pandoc.Str("|"), pandoc.Space(), pandoc.Str("\u{a0}")}
end

-- Returns the long and short form of the date
local function format_date(d)
  local day, month, year
  if d == "" then
    local t = os.date("*t")
    day, month, year = t.day, t.month, t.year
  else
    local y, m, dd = d:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)")
    if y then
      day, month, year = tonumber(dd), tonumber(m), tonumber(y)
    else
      local dd2, mname, y2 = d:match("^(%d+)%s+(%a+)%s+(%d%d%d%d)$")
      if dd2 then
        for i, name in ipairs(months) do
          if name:lower():sub(1, #mname) == mname:lower() then month = i end
        end
        if month then day, year = tonumber(dd2), tonumber(y2) end
      end
    end
  end
  if not day then return d, d end
  return string.format("%d %s %d", day, months[month], year),
         string.format("%d %s %d", day, months[month]:sub(1, 3), year)
end

function Meta(meta)
  -- Dates
  local long, short = format_date(is_empty(meta.date) and "" or stringify(meta.date))
  if is_empty(meta["date-as-string"]) then meta["date-as-string"] = pandoc.MetaInlines{pandoc.Str(long)} end
  if is_empty(meta.shortdate) then meta.shortdate = pandoc.MetaInlines{pandoc.Str(short)} end

  -- Short title and short conference, each followed by the separator
  for _, key in ipairs({"shorttitle", "shortconference"}) do
    local target = key .. "-string"
    if is_empty(meta[target]) then
      if is_empty(meta[key]) then
        meta[target] = pandoc.MetaInlines{}
      else
        local inl = pandoc.Inlines(meta[key])
        inl:insert(pandoc.Space())
        inl:extend(separator())
        meta[target] = pandoc.MetaInlines(inl)
      end
    end
  end

  -- Link to the online slides
  if is_empty(meta["slides-url"]) then
    local su = meta.slidesurl
    if su and su.show == true and not is_empty(su.url) then
      -- Same icon that {{< fa circle-info >}} would produce (the fontawesome css is
      -- loaded by the fa shortcodes used in the footer and title slide)
      local content = pandoc.Inlines{pandoc.RawInline("html", '<i class="fa-solid fa-circle-info" aria-hidden="true"></i>'),
                                     pandoc.Space(), pandoc.Str("Slides"), pandoc.Space(),
                                     pandoc.Str("available"), pandoc.Space(), pandoc.Str("at"), pandoc.Space()}
      content:extend(pandoc.Inlines(su.url))
      local attr = {}
      if not is_empty(su.size) then attr = {style = "font-size:" .. stringify(su.size) .. ";"} end
      local inl = separator()
      table.insert(inl, pandoc.Space())
      table.insert(inl, pandoc.Span(content, attr))
      meta["slides-url"] = pandoc.MetaInlines(inl)
    else
      meta["slides-url"] = pandoc.MetaInlines{}
    end
  end

  return meta
end
