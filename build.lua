module = "slidemint"

sourcefiledir = "tex/latex/slidemint"
sourcefiles = { "*.sty" }
installfiles = { "*.sty" }
unpackfiles = { }

-- Every deck compiles with lualatex.
local decks = {
  "basic-deck",
  "features-deck",
  "macromint-before-theme-deck",
  "citations-deck",
  "citef-deck",
  "palette-latte",
  "palette-frappe",
  "palette-macchiato",
  "palette-mocha",
  "palette-minimalist",
}

-- Each palette deck with the base color of its palette, which one background
-- pixel of its content frame must have.
local palettes = {
  { "palette-latte", { 0xef, 0xf1, 0xf5 } },
  { "palette-frappe", { 0x30, 0x34, 0x46 } },
  { "palette-macchiato", { 0x24, 0x27, 0x3a } },
  { "palette-mocha", { 0x1e, 0x1e, 0x2e } },
  { "palette-minimalist", { 0xef, 0xf1, 0xf5 } },
}

-- The minimalist palette sets the colored emphasis and the list markers in the
-- color of the frame titles, Latte Lavender. Each region of the content frame
-- of its deck must hold a pixel of that color: the box of a word, or the space
-- left of a word on its line, where the marker of its list item is.
local latte_lavender = { 0x72, 0x87, 0xfd }
local minimalist_regions = {
  { "Minimalist", "box" },
  { "strong", "box" },
  { "emphasized", "box" },
  { "nested", "box" },
  { "Bullet.", "marker" },
  { "Number.", "marker" },
}

-- An option the theme does not declare stops, as does an unknown palette.
local error_decks = {
  { "option-error-check", "Unknown option 'bogus'" },
  { "palette-error-check", "Package slidemint Error: Unknown palette 'lattewhite'" },
}

-- What the features deck writes to its log: the palette reaches figmint, the
-- deck is widescreen, figures get the ratio of the theme, and the caption font
-- is the size the figures are drawn at.
local feature_checks = {
  "SLIDEMINT_FIGMINT_THEME theme=mocha",
  "SLIDEMINT_ASPECT_RATIO width=455.24408pt;height=256.0748pt",
  "SLIDEMINT_FIGMINT_RATIO value=0.48",
  "SLIDEMINT_CAPTION_FONT size=10",
}

local function read_file(path)
  local handle = io.open(path, "rb")
  if not handle then
    return nil
  end
  local content = handle:read("*a")
  handle:close()
  return content
end

-- A page of a PDF rendered through pdftoppm at a resolution in dots per inch.
local function render_page(harness, pdf, page, resolution)
  local prefix = "build/page"
  if harness.run("render " .. pdf, "pdftoppm -r " .. resolution .. " -f " .. page .. " -l " .. page
    .. " -singlefile " .. harness.quote(pdf) .. " " .. harness.quote(prefix)) ~= 0 then
    return nil
  end
  local data = read_file(prefix .. ".ppm")
  if not data then
    return nil
  end
  local width, offset = string.match(data, "^P6%s+(%d+)%s+%d+%s+%d+%s()")
  return { data = data, width = tonumber(width), offset = offset, pixels_per_point = resolution / 72 }
end

-- The color of a pixel of a rendered page.
local function pixel(image, x, y)
  local index = image.offset + 3 * (y * image.width + x)
  return { string.byte(image.data, index, index + 2) }
end

-- Whether a region of a rendered page, in points from the top left corner of
-- the page, holds a pixel of a color.
local function region_has_color(image, x_min, y_min, x_max, y_max, color)
  local scale = image.pixels_per_point
  for y = math.floor(y_min * scale), math.ceil(y_max * scale) - 1 do
    for x = math.floor(x_min * scale), math.ceil(x_max * scale) - 1 do
      local found = pixel(image, x, y)
      if found[1] == color[1] and found[2] == color[2] and found[3] == color[3] then
        return true
      end
    end
  end
  return false
end

local function palette_checks(harness)
  for _, palette in ipairs(palettes) do
    local name, expected = palette[1], palette[2]
    local image = render_page(harness, harness.output(name, "lualatex", "pdf"), 2, 36)
    if not image then
      return 1
    end
    local color = pixel(image, 2, 2)
    for channel = 1, 3 do
      if color[channel] ~= expected[channel] then
        print(name .. ": background " .. table.concat(color, ",")
          .. ", expected " .. table.concat(expected, ","))
        return 1
      end
    end
  end
  return 0
end

-- The words of a page with their boxes, through pdftotext, in points from the
-- top left corner of the page, in order of appearance on the page.
local function page_words(harness, pdf, page)
  local path = "build/words.html"
  if harness.run("pdftotext " .. pdf, "pdftotext -f " .. page .. " -l " .. page
    .. " -bbox-layout " .. harness.quote(pdf) .. " " .. harness.quote(path)) ~= 0 then
    return nil
  end
  local words = {}
  for x_min, y_min, x_max, y_max, text in string.gmatch(read_file(path),
    '<word xMin="([%d.]+)" yMin="([%d.]+)" xMax="([%d.]+)" yMax="([%d.]+)">([^<]+)</word>') do
    table.insert(words, { text = text, x_min = tonumber(x_min), y_min = tonumber(y_min),
      x_max = tonumber(x_max), y_max = tonumber(y_max) })
  end
  return words
end

-- The words of a page with a text, in order of appearance on the page.
local function find_words(words, text)
  local found = {}
  for _, word in ipairs(words) do
    if word.text == text then
      table.insert(found, word)
    end
  end
  return found
end

-- The bodies of the three blocks of the features deck start at the same
-- distance below their titles, although only "Example Block" has a descender.
local function block_checks(harness)
  local words = page_words(harness, harness.output("features-deck", "lualatex", "pdf"), 3)
  if not words then
    return 1
  end
  local titles = find_words(words, "Block")
  local bodies = find_words(words, "body.")
  if #titles ~= 3 or #bodies ~= 3 then
    print("features-deck: expected three block titles and three bodies, found "
      .. #titles .. " and " .. #bodies)
    return 1
  end
  local distances = {}
  for index = 1, 3 do
    distances[index] = bodies[index].y_min - titles[index].y_min
  end
  if math.max(table.unpack(distances)) - math.min(table.unpack(distances)) > 0.1 then
    print("features-deck: block bodies start " .. table.concat(distances, ", ")
      .. " below their titles")
    return 1
  end
  return 0
end

-- Every region of the minimalist deck that lacks the title color is reported.
local function minimalist_checks(harness)
  local pdf = harness.output("palette-minimalist", "lualatex", "pdf")
  local words = page_words(harness, pdf, 2)
  local image = render_page(harness, pdf, 2, 288)
  if not words or not image then
    return 1
  end
  local result = 0
  for _, region in ipairs(minimalist_regions) do
    local text, part = region[1], region[2]
    local found = find_words(words, text)
    if #found ~= 1 then
      print("palette-minimalist: expected one word " .. text .. ", found " .. #found)
      return 1
    end
    local word = found[1]
    local x_min, x_max = word.x_min, word.x_max
    if part == "marker" then
      x_min, x_max = 0, word.x_min
    end
    if not region_has_color(image, x_min, word.y_min, x_max, word.y_max, latte_lavender) then
      print("palette-minimalist: no pixel of the title color in the " .. part .. " of " .. text)
      result = 1
    end
  end
  return result
end

local function check(harness)
  local environment = {
    TEXINPUTS = harness.texinputs({
      "./tex/latex/slidemint",
      harness.require_sibling("macromint"),
      harness.require_sibling("figmint"),
      "./testfiles",
    }),
    BIBINPUTS = "./testfiles:",
    -- minted runs latexminted from the environment of this repository.
    PATH = "./.venv/bin:" .. os.getenv("PATH"),
  }

  for _, deck in ipairs(decks) do
    if harness.compile_test(environment, deck, "lualatex") ~= 0 then
      return 1
    end
  end

  for _, deck in ipairs(error_decks) do
    if harness.compile_error_test(environment, deck[1], "lualatex", deck[2]) ~= 0 then
      return 1
    end
  end

  local log = harness.output("features-deck", "lualatex", "log")
  for _, needle in ipairs(feature_checks) do
    if not harness.file_contains(log, needle) then
      print(log .. ": missing " .. needle)
      return 1
    end
  end

  if palette_checks(harness) ~= 0 or block_checks(harness) ~= 0
    or minimalist_checks(harness) ~= 0 then
    return 1
  end

  for _, deck in ipairs(decks) do
    if harness.scan_log(harness.output(deck, "lualatex", "log")) ~= 0 then
      return 1
    end
  end

  return 0
end

target_list.check.func = function()
  local path = "../figmint/harness.lua"
  local harness = loadfile(path)
  if not harness then
    print(path .. " is missing: the tests need a checkout of figmint next to this repository")
    return 1
  end
  return check(harness())
end
