-- siue.lua: options for the siue Quarto formats.
--
--   siue-heading-font / siue-body-font
--       Put a font you have installed in front of the brand guide's digital
--       faces. This is the switch for the licensed print faces, URW Grotesk
--       and ITC Slimbach, which this extension cannot ship.
--   siue-signature / siue-signature-width / siue-signature-alt
--       Show the University signature line from a file you got from
--       University Marketing and Communications. Off unless you set it. No
--       SIUE artwork ships with this extension.
--
-- In web output the filter also embeds Source Sans 3, the guide's digital
-- face (SIUE Visual Identity Requirements v6, printed pp. 28 and 39).

local default_alt = "Southern Illinois University Edwardsville"
local default_width = "2.5in"
local min_width_in = 1.5
local per_inch = { ["in"] = 1, cm = 2.54, mm = 25.4, pt = 72 }

local function stop(message)
  io.stderr:write("\nERROR (siue format): " .. message .. "\n\n")
  os.exit(1)
end

-- A YAML value as a plain string; nil when it is missing, empty, or false.
local function option(meta, key)
  local value = meta[key]
  if value == nil or type(value) == "boolean" then return nil end
  local text = pandoc.utils.stringify(value)
  if text == "" or text == "false" then return nil end
  return text
end

-- pandoc reads YAML values as Markdown, which curls quotes and joins dashes.
-- A file name must come back exactly as it was typed.
local function plain(text)
  if text == nil then return nil end
  return (text:gsub("\u{2013}", "--"):gsub("\u{2014}", "---"):gsub("\u{2026}", "...")
    :gsub("\u{201C}", '"'):gsub("\u{201D}", '"')
    :gsub("\u{2018}", "'"):gsub("\u{2019}", "'"))
end

local function typst_string(text)
  return pandoc.RawInline("typst",
    '"' .. text:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"')
end

local function css_family(text)
  return '"' .. text:gsub('[\\"<>]', "") .. '"'
end

local function html_attribute(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- "2.5in" -> 2.5, "in". Stops the render on anything else.
local function parse_width(text)
  local number, unit = text:match("^%s*(%d*%.?%d+)%s*(%a+)%s*$")
  number = tonumber(number)
  if number == nil or per_inch[unit] == nil then
    stop('siue-signature-width must be a number and a unit, such as "2.5in" or ' ..
         '"6cm" (units: in, cm, mm, pt). It is "' .. text .. '".')
  end
  if number / per_inch[unit] < min_width_in then
    stop("siue-signature-width is " .. text .. ". Keep the signature line at " ..
         "least 1.5in wide so its letters stay legible (brand guide, p. 20).")
  end
  return number, unit
end

-- Height over width of the image file, read from the file itself.
local function height_ratio(path)
  local handle = io.open(path, "rb")
  if handle == nil then
    stop('siue-signature: cannot find the file "' .. path .. '". Put the ' ..
         "signature line file from University Marketing and Communications " ..
         "in the same folder as this document, and write its name exactly.")
  end
  local bytes = handle:read("a")
  handle:close()
  local ok, size = pcall(pandoc.image.size, bytes)
  if ok and size and size.width and size.width > 0 then
    return size.height / size.width
  end
  -- Size unreadable: assume the tallest of UMC's files so the space is never short.
  return 251 / 1155
end

function Meta(meta)
  local is_html = quarto.doc.is_format("html:js")
  local is_typst = quarto.doc.is_format("typst")
  if not (is_html or is_typst) then return meta end

  local heading_font = option(meta, "siue-heading-font")
  local body_font = option(meta, "siue-body-font")
  local signature = plain(option(meta, "siue-signature"))
  local width_text = option(meta, "siue-signature-width") or default_width
  local signature_alt = option(meta, "siue-signature-alt") or default_alt

  if is_typst then
    if heading_font then meta["siue-heading-font-typst"] = typst_string(heading_font) end
    if body_font then meta["siue-body-font-typst"] = typst_string(body_font) end
    if signature then
      local ratio = height_ratio(signature)
      local number, unit = parse_width(width_text)
      -- The 1in page margin is the clear space above and beside the mark, so
      -- the mark may not be taller than 1in (brand guide, p. 19).
      if number / per_inch[unit] * ratio > 1 then
        stop("siue-signature-width is " .. width_text .. ", which makes the " ..
             "signature line taller than the 1in page margin, so its clear " ..
             "space would be short. Use a smaller width.")
      end
      meta["siue-signature-typst"] = typst_string(signature)
      meta["siue-signature-alt-typst"] = typst_string(signature_alt)
      meta["siue-signature-width-typst"] = pandoc.RawInline("typst", number .. unit)
    end
    return meta
  end

  quarto.doc.add_html_dependency({
    name = "siue-source-sans",
    version = "3.052",
    stylesheets = { "siue-fonts.css" },
    resources = {
      { name = "SourceSans3VF-Upright.ttf.woff2", path = "fonts/SourceSans3VF-Upright.ttf.woff2" },
      { name = "SourceSans3VF-Italic.ttf.woff2", path = "fonts/SourceSans3VF-Italic.ttf.woff2" },
    },
  })

  local css = {}
  if heading_font then
    css[#css + 1] = "h1, h2, h3, h4, h5, h6, .title, .subtitle { font-family: " ..
      css_family(heading_font) ..
      ', "Source Sans 3", "Source Sans Pro", Arial, Helvetica, sans-serif; }'
  end
  if body_font then
    -- The page embeds Source Sans 3 only, so that is the fallback a reader
    -- without the chosen font actually gets.
    css[#css + 1] = "body { font-family: " .. css_family(body_font) ..
      ', "Source Sans 3", "Source Sans Pro", Arial, Helvetica, sans-serif; }'
  end
  if #css > 0 then
    quarto.doc.include_text("in-header",
      "<style>\n" .. table.concat(css, "\n") .. "\n</style>")
  end

  if signature then
    local ratio = height_ratio(signature)
    local number, unit = parse_width(width_text)
    local width = number .. unit
    -- Clear space on every side is at least the height of the mark (brand
    -- guide, p. 19). The extra 15% absorbs pixel rounding in the browser. On
    -- a narrow screen the mark shrinks, so the space shrinks with it (the vw
    -- term) and the mark keeps most of the width.
    local space = string.format("min(%.4f%s, %.2fvw)",
      number * ratio * 1.15, unit, ratio * 1.15 * 100)
    quarto.doc.include_text("before-body",
      '<div class="siue-signature" style="padding: ' .. space .. ';">' ..
      '<img src="' .. html_attribute(signature) .. '" alt="' ..
      html_attribute(signature_alt) .. '" style="width: ' .. width .. ';"></div>')
  end
  return meta
end
