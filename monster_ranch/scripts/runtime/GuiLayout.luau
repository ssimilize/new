--[[
	GuiLayout: where every GuiObject is on the screen, and how its text breaks, by the engine's rules. RobloxMock
	answers AbsoluteSize, AbsolutePosition, TextBounds and the like from here, and the snapshot tool draws from it,
	so a spec, the game code and a picture all see the same numbers.

		GuiLayout.new(world, records) -> layout
		layout:Box(rec) -> { x, y, w, h, scale, canvasW?, canvasH?, contentW?, contentH?, cellW?, cellH?, sx, sy }
		layout:Text(rec) -> { size, lines = { { x, y, w, runs } }, w, h, fits, ascent }   x, y inside the box
		layout:Measure(text, family, weight, italic, size, width, rich?) -> w, h
		layout:Dirty()                      something moved; the next question lays everything out again

	Done: Size, Position, AnchorPoint, SizeConstraint, AutomaticSize, UIScale, UIPadding, UIListLayout (wrap and flex),
	UIGridLayout, UIPageLayout (the current page only), UITableLayout (plain rows), UISizeConstraint, UIAspectRatioConstraint,
	UITextSizeConstraint, ScrollingFrame canvases, screen insets, rich text, wrapping, TextScaled, truncation.
	Letters are measured without kerning. A font the Roblox install does not hold is measured as Montserrat.
]]

local FontMetrics = require("./FontMetrics")

local GuiLayout = {}
GuiLayout.__index = GuiLayout

-- What the bar on top takes from a ScreenGui that does not ask for the whole screen (GuiService:GetGuiInset).
GuiLayout.TopInset = 58

-- ─── Fonts ──────────────────────────────────────────────────────────────────────────

-- Cloud families and old names, drawn with the nearest one that is on this PC.
local ALIAS = {
	GothamSSm = "Montserrat",
	Gotham = "Montserrat",
	Arial = "Arimo",
	LegacyArial = "Arimo",
	SourceSans = "SourceSansPro",
}

local charIndex: { [number]: number } = {}
do
	local i = 0
	for code in string.gmatch(FontMetrics.Chars, "%d+") do
		i += 1
		charIndex[tonumber(code) :: number] = i
	end
end

local faceCache = {}
local function face(family: string, weight: number, italic: boolean)
	local key = family .. weight .. (if italic then "i" else "")
	local cached = faceCache[key]
	if cached then
		return cached
	end
	local name = string.match(family, "([%w_]+)%.json$") or family
	local list = FontMetrics.Families[name] or FontMetrics.Families[ALIAS[name] or ""]
	local known = list ~= nil
	list = list or FontMetrics.Families.Montserrat
	local best, bestCost = nil, math.huge
	for _, item in list do
		local cost = math.abs(item[1] - weight) + (if item[2] == italic then 0 else 1000)
		if cost < bestCost then
			best, bestCost = item, cost
		end
	end
	local widths = {}
	for text in string.gmatch(best[6] .. ",", "([^,]*),") do
		table.insert(widths, tonumber(text) or -1)
	end
	local made = {
		file = best[3],
		ascent = best[4],
		height = best[4] + best[5],
		widths = widths,
		known = known,
	}
	faceCache[key] = made
	return made
end
GuiLayout.Face = face

-- Width of a string in thousandths of the em.
local function units(f, text: string): number
	local total = 0
	for _, code in utf8.codes(text) do
		local index = charIndex[code]
		local w = if index then f.widths[index] else nil
		if w == nil or w < 0 then
			-- Not in the font: marks and joiners take no room, everything else about an emoji's.
			w = if code == 0xFE0F or code == 0x200D or code == 10 then 0 else 1000
		end
		total += w
	end
	return total
end

-- ─── Rich text ──────────────────────────────────────────────────────────────────────

local ENTITIES = { lt = "<", gt = ">", quot = '"', apos = "'", amp = "&" }

local function unescape(text: string): string
	return (string.gsub(text, "&(%a+);", ENTITIES))
end

local function parseColor(text: string): { number }?
	local r, g, b = string.match(text, "rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)")
	if r then
		return { tonumber(r) / 255, tonumber(g) / 255, tonumber(b) / 255 }
	end
	local hex = string.match(text, "^#?(%x%x%x%x%x%x)$")
	if hex then
		local n = tonumber(hex, 16) :: number
		return { n // 65536 / 255, n // 256 % 256 / 255, n % 256 / 255 }
	end
	return nil
end

local WEIGHTS = {
	thin = 100,
	extralight = 200,
	light = 300,
	regular = 400,
	medium = 500,
	semibold = 600,
	bold = 700,
	extrabold = 800,
	heavy = 900,
}

-- text with tags -> { { text, family, weight, italic, size?, color?, transparency?, under?, strike?, stroke?, mark? } }
local function parseRich(text: string, base): { any }
	local runs = {}
	local stack = { base }
	local at = 1
	local function push(piece: string)
		if piece == "" then
			return
		end
		local style = table.clone(stack[#stack])
		style.text = unescape(piece)
		if style.upper then
			style.text = string.upper(style.text)
		end
		table.insert(runs, style)
	end
	while at <= #text do
		local from, to, close, tag, rest = string.find(text, "<(/?)(%a+)([^<>]*)>", at)
		if not from then
			push(string.sub(text, at))
			break
		end
		push(string.sub(text, at, from - 1))
		at = to + 1
		local name = string.lower(tag)
		if name == "br" then
			push("\n")
		elseif close == "/" then
			if #stack > 1 then
				table.remove(stack)
			end
		else
			local style = table.clone(stack[#stack])
			local attributes = {}
			for key, value in string.gmatch(rest, "(%a+)%s*=%s*[\"']([^\"']*)[\"']") do
				attributes[string.lower(key)] = value
			end
			if name == "b" then
				style.weight = 700
			elseif name == "i" then
				style.italic = true
			elseif name == "u" then
				style.under = true
			elseif name == "s" then
				style.strike = true
			elseif name == "uc" or name == "uppercase" then
				style.upper = true
			elseif name == "font" then
				style.color = attributes.color and parseColor(attributes.color) or style.color
				style.size = tonumber(attributes.size) or style.size
				style.transparency = tonumber(attributes.transparency) or style.transparency
				style.family = attributes.family or attributes.face or style.family
				if attributes.weight then
					style.weight = tonumber(attributes.weight)
						or WEIGHTS[string.lower(attributes.weight)]
						or style.weight
				end
			elseif name == "stroke" then
				style.stroke = {
					color = parseColor(attributes.color or "") or { 0, 0, 0 },
					thickness = tonumber(attributes.thickness) or 1,
					transparency = tonumber(attributes.transparency) or 0,
				}
			elseif name == "mark" then
				style.mark = {
					color = parseColor(attributes.color or "") or { 1, 1, 0 },
					transparency = tonumber(attributes.transparency) or 0,
				}
			end
			table.insert(stack, style)
		end
	end
	return runs
end

-- ─── Breaking lines ─────────────────────────────────────────────────────────────────

--[[
	runs -> lines. `size` is the size of plain text in pixels, `scale` what a rich size is multiplied with.
	A line is { w, h, words = { { text, run, w } } }. width = nil: only line breaks in the text break it.
]]
local function breakLines(runs, size: number, scale: number, width: number?)
	local lines = {}
	local line = { w = 0, h = 0, words = {} }
	local longest = 0 -- the widest single word
	local function finish()
		-- A space at the end of a line takes no room.
		while #line.words > 0 and line.words[#line.words].space do
			local last = table.remove(line.words)
			line.w -= last.w
		end
		if line.h == 0 then
			line.h = size
		end
		table.insert(lines, line)
		line = { w = 0, h = 0, words = {} }
	end
	-- Pieces without a space between them (two styles inside one word) stay together.
	local word = {}
	local wordWidth = 0
	local function flush()
		if #word == 0 then
			return
		end
		longest = math.max(longest, wordWidth)
		if width and line.w + wordWidth > width + 0.01 and #line.words > 0 then
			finish()
		end
		for _, piece in word do
			table.insert(line.words, piece)
			line.w += piece.w
			line.h = math.max(line.h, piece.size)
		end
		word, wordWidth = {}, 0
	end
	for _, run in runs do
		local px = if run.size then run.size * scale else size
		local f = face(run.family, run.weight, run.italic == true)
		local em = px / f.height -- pixels per thousandth
		for piece in string.gmatch(run.text, "[^ \n]*[ \n]?") do
			local body = string.match(piece, "^[^ \n]*") :: string
			local last = string.sub(piece, #body + 1)
			if body ~= "" then
				local w = units(f, body) * em
				if width and wordWidth + w > width and wordWidth + w > 0 then
					-- A word wider than the box is cut between letters.
					local part = ""
					for _, code in utf8.codes(body) do
						local letter = utf8.char(code)
						local wide = units(f, part .. letter) * em
						if part ~= "" and wordWidth + wide > width then
							longest = math.max(longest, width + 1)
							table.insert(
								word,
								{ text = part, run = run, w = units(f, part) * em, size = px, face = f }
							)
							wordWidth += units(f, part) * em
							flush()
							part = letter
						else
							part ..= letter
						end
					end
					body = part
					w = units(f, body) * em
				end
				table.insert(word, { text = body, run = run, w = w, size = px, face = f })
				wordWidth += w
			end
			if last == " " then
				flush()
				local w = units(f, " ") * em
				table.insert(line.words, { text = " ", run = run, w = w, size = px, face = f, space = true })
				line.w += w
				line.h = math.max(line.h, px)
			elseif last == "\n" then
				flush()
				line.h = math.max(line.h, px)
				finish()
			end
		end
	end
	flush()
	finish()
	return lines, longest
end

local function measure(lines, lineHeight: number): (number, number)
	local w, h = 0, 0
	for _, line in lines do
		w = math.max(w, line.w)
		h += line.h * lineHeight
	end
	return w, h
end

-- ─── Properties ─────────────────────────────────────────────────────────────────────

local function get(rec, key: string)
	local value = rec.props[key]
	if value == nil then
		return rec.class.defaults[key]
	end
	return value
end

local function name(value): string?
	return if value == nil then nil else value.Name
end

local ALIGN = { Left = 0, Top = 0, Center = 0.5, Right = 1, Bottom = 1 }

local HELPERS = {
	UIListLayout = "layout",
	UIGridLayout = "layout",
	UIPageLayout = "layout",
	UITableLayout = "layout",
	UIPadding = "padding",
	UIScale = "scale",
	UISizeConstraint = "limits",
	UIAspectRatioConstraint = "aspect",
	UITextSizeConstraint = "textSize",
	UIFlexItem = "flex",
}

local function helpersOf(self, rec)
	local out = { objects = {} }
	for _, child in rec.children do
		local c = self.records[child]
		local kind = HELPERS[c.class.Name]
		if kind then
			out[kind] = out[kind] or c
		elseif c.class.isA.GuiObject then
			table.insert(out.objects, c)
		end
	end
	return out
end

-- ─── Text of one label ──────────────────────────────────────────────────────────────

local function runsOf(rec)
	local font = get(rec, "FontFace")
	local base = {
		family = if font then font.Family else "Montserrat",
		weight = if font then font.Weight.Value else 400,
		italic = font ~= nil and font.Style.Name == "Italic",
	}
	local text = get(rec, "Text") or ""
	if text == "" and rec.class.Name == "TextBox" then
		text = get(rec, "PlaceholderText") or ""
	end
	local shown = get(rec, "MaxVisibleGraphemes") or -1
	if get(rec, "RichText") then
		return parseRich(text, base), shown
	end
	local run = table.clone(base) :: any
	run.text = text
	return { run }, shown
end

local function textSize(rec, helpers, scale: number): (number, number, number)
	local size = get(rec, "TextSize") or 14
	local low, high = 1, 100
	if helpers.textSize then
		low = math.max(1, get(helpers.textSize, "MinTextSize") or 1)
		high = math.min(100, get(helpers.textSize, "MaxTextSize") or 100)
	end
	return math.min(size, 100) * scale, low * scale, high * scale
end

-- width, height: the room for the text in pixels (nil: as much as it wants).
local function layText(rec, helpers, scale: number, width: number?, height: number?)
	local runs, shown = runsOf(rec)
	local lineHeight = get(rec, "LineHeight") or 1
	local size, low, high = textSize(rec, helpers, scale)
	local scaled = get(rec, "TextScaled") == true
	local wrapped = get(rec, "TextWrapped") == true or scaled
	local lines
	if scaled and width and height then
		size = low
		local a, b = math.ceil(low), math.max(math.ceil(low), math.floor(math.min(high, height / lineHeight)))
		while a <= b do -- the largest whole size that fits
			local try = (a + b) // 2
			local got, longest = breakLines(runs, try, scale, width)
			local _, h = measure(got, lineHeight)
			if h <= height + 0.5 and longest <= width + 0.01 then
				size, lines = try, got
				a = try + 1
			else
				b = try - 1
			end
		end
	end
	lines = lines or breakLines(runs, size, scale, if wrapped then width else nil)
	local w, h = measure(lines, lineHeight)
	local fits = (width == nil or w <= width + 0.5) and (height == nil or h <= height + 0.5)

	local truncate = name(get(rec, "TextTruncate"))
	if height and wrapped and not scaled then
		-- Lines that do not fit in the box are not drawn.
		local used, keep = 0, 0
		for _, line in lines do
			used += line.h * lineHeight
			if used > height + 0.5 then
				break
			end
			keep += 1
		end
		if keep < #lines then
			lines = table.move(lines, 1, keep, 1, {})
			if truncate == "AtEnd" and keep > 0 then
				lines[keep].cut = true
			end
		end
	end
	if width and truncate and truncate ~= "None" then
		for _, line in lines do
			if line.w > width + 0.5 or line.cut then
				local last = line.words[#line.words]
				local dots = units(last.face, "…") * last.size / last.face.height
				while #line.words > 0 and line.w + dots > width do
					local piece = line.words[#line.words]
					local count = utf8.len(piece.text) or 1
					line.w -= piece.w
					if count <= 1 then
						table.remove(line.words)
					else
						piece.text = string.sub(piece.text, 1, (utf8.offset(piece.text, count) :: number) - 1)
						piece.w = units(piece.face, piece.text) * piece.size / piece.face.height
						line.w += piece.w
					end
				end
				table.insert(
					line.words,
					{ text = "…", run = last.run, w = dots, size = last.size, face = last.face }
				)
				line.w += dots
			end
		end
	end
	return {
		size = size,
		raw = lines,
		lineHeight = lineHeight,
		w = w,
		h = h,
		fits = fits,
		shown = shown,
	}
end

-- ─── Boxes ──────────────────────────────────────────────────────────────────────────

local function clampSize(helpers, w: number, h: number, parentW: number, parentH: number, scale: number)
	local aspect = helpers.aspect
	if aspect then
		local ratio = get(aspect, "AspectRatio") or 1
		if name(get(aspect, "AspectType")) == "ScaleWithParentSize" then
			w, h = parentW, parentH
			if w / math.max(h, 1e-6) > ratio then
				w = h * ratio
			else
				h = w / ratio
			end
		elseif w / math.max(h, 1e-6) > ratio then
			w = h * ratio
		else
			h = w / ratio
		end
	end
	local limits = helpers.limits
	if limits then
		local min, max = get(limits, "MinSize"), get(limits, "MaxSize")
		if max then
			w, h = math.min(w, max.X * scale), math.min(h, max.Y * scale)
		end
		if min then
			w, h = math.max(w, min.X * scale), math.max(h, min.Y * scale)
		end
	end
	return math.max(0, w), math.max(0, h)
end

-- Padding in pixels: left, top, right, bottom.
local function paddingOf(helpers, w: number, h: number, scale: number): (number, number, number, number)
	local pad = helpers.padding
	if not pad then
		return 0, 0, 0, 0
	end
	local function side(key: string, length: number): number
		local value = get(pad, key)
		return if value then value.Scale * length + value.Offset * scale else 0
	end
	return side("PaddingLeft", w), side("PaddingTop", h), side("PaddingRight", w), side("PaddingBottom", h)
end

local sizeOf

-- The room the children of `rec` want when its own content area is w × h: used by AutomaticSize and canvases.
local function contentSize(self, helpers, w: number, h: number, scale: number): (number, number)
	local shown = {}
	for _, child in helpers.objects do
		if get(child, "Visible") ~= false then
			table.insert(shown, child)
		end
	end
	if helpers.layout then
		local placed = self:_arrange(helpers.layout, shown, 0, 0, w, h, scale)
		return placed.w, placed.h
	end
	local right, bottom = 0, 0
	for _, child in shown do
		local cw, ch = sizeOf(self, child, w, h, scale)
		local pos, anchor = get(child, "Position"), get(child, "AnchorPoint")
		local ax, ay = if anchor then anchor.X else 0, if anchor then anchor.Y else 0
		local x = if pos then pos.X.Scale * w + pos.X.Offset * scale - ax * cw else 0
		local y = if pos then pos.Y.Scale * h + pos.Y.Offset * scale - ay * ch else 0
		right, bottom = math.max(right, x + cw), math.max(bottom, y + ch)
	end
	return right, bottom
end

-- Size in pixels of a GuiObject whose parent offers w × h; also its own scale and helpers.
function sizeOf(
	self,
	rec,
	parentW: number,
	parentH: number,
	parentScale: number
): (number, number, number, any)
	local helpers = self._helpers[rec]
	if not helpers then
		helpers = helpersOf(self, rec)
		self._helpers[rec] = helpers
	end
	local own = if helpers.scale then get(helpers.scale, "Scale") or 1 else 1
	local scale = parentScale * own
	local size = get(rec, "Size")
	local bw, bh = parentW, parentH
	local relative = name(get(rec, "SizeConstraint"))
	if relative == "RelativeXX" then
		bh = parentW
	elseif relative == "RelativeYY" then
		bw = parentH
	end
	local w = if size then size.X.Scale * bw * own + size.X.Offset * scale else 0
	local h = if size then size.Y.Scale * bh * own + size.Y.Offset * scale else 0
	local auto = name(get(rec, "AutomaticSize")) or "None"
	if auto ~= "None" then
		local autoX, autoY = auto == "X" or auto == "XY", auto == "Y" or auto == "XY"
		local maxW = nil
		if helpers.limits and autoX then
			local max = get(helpers.limits, "MaxSize")
			if max and max.X < 1e6 then
				maxW = max.X * scale
			end
		end
		local left, top, right, bottom = paddingOf(helpers, w, h, scale)
		local cw, ch = 0, 0
		if rec.class.props.Text and rec.class.props.TextSize then
			local wrapped = get(rec, "TextWrapped") == true
			local room = if autoX then maxW else w
			local text = layText(
				rec,
				helpers,
				scale,
				if room and (wrapped or not autoX) then math.max(0, room - left - right) else nil,
				nil
			)
			if (get(rec, "Text") or "") ~= "" then
				cw, ch = math.ceil(text.w), text.h
			end
		end
		if #helpers.objects > 0 then
			local kw, kh = contentSize(
				self,
				helpers,
				math.max(0, (if autoX and maxW then math.max(w, maxW) else w) - left - right),
				math.max(0, h - top - bottom),
				scale
			)
			cw, ch = math.max(cw, kw), math.max(ch, kh)
		end
		if autoX then
			w = math.max(w, cw + left + right)
		end
		if autoY then
			h = math.max(h, ch + top + bottom)
		end
	end
	w, h = clampSize(helpers, w, h, parentW * own, parentH * own, scale)
	return w, h, scale, helpers
end

local function sorted(layout, list)
	local byName = name(get(layout, "SortOrder")) == "Name"
	local keyed = {}
	for i, rec in list do
		table.insert(keyed, {
			rec = rec,
			key = if byName then rec.props.Name else get(rec, "LayoutOrder") or 0,
			i = i,
		})
	end
	table.sort(keyed, function(a, b)
		if a.key ~= b.key then
			return a.key < b.key
		end
		return a.i < b.i
	end)
	for i, item in keyed do
		keyed[i] = item.rec
	end
	return keyed
end

-- How free room along a line is given out: start offset and extra gap.
local function justify(mode: string?, align: number, free: number, count: number): (number, number)
	if mode == "SpaceBetween" and count > 1 and free > 0 then
		return 0, free / (count - 1)
	elseif mode == "SpaceAround" and free > 0 then
		return free / count / 2, free / count
	elseif mode == "SpaceEvenly" and free > 0 then
		return free / (count + 1), free / (count + 1)
	end
	return free * align, 0
end

local function arrangeList(self, layout, list, x, y, w, h, scale)
	local row = name(get(layout, "FillDirection")) == "Horizontal"
	local padding = get(layout, "Padding")
	local length, breadth = if row then w else h, if row then h else w
	local gap = if padding then padding.Scale * length + padding.Offset * scale else 0
	local ha, va =
		name(get(layout, "HorizontalAlignment")) or "Left", name(get(layout, "VerticalAlignment")) or "Top"
	local along, across = ALIGN[if row then ha else va], ALIGN[if row then va else ha]
	local flex = name(get(layout, if row then "HorizontalFlex" else "VerticalFlex")) or "None"
	local crossFlex = name(get(layout, if row then "VerticalFlex" else "HorizontalFlex")) or "None"
	local lineAlign = name(get(layout, "ItemLineAlignment")) or "Automatic"
	local wraps = get(layout, "Wraps") == true

	local lines = { { used = 0, breadth = 0, items = {} } }
	for _, rec in list do
		local cw, ch, _, helpers = sizeOf(self, rec, w, h, scale)
		local item = {
			rec = rec,
			length = if row then cw else ch,
			breadth = if row then ch else cw,
			flex = helpers.flex,
		}
		local line = lines[#lines]
		if wraps and #line.items > 0 and line.used + gap + item.length > length + 0.01 then
			line = { used = 0, breadth = 0, items = {} }
			table.insert(lines, line)
		end
		line.used += item.length + (if #line.items > 0 then gap else 0)
		line.breadth = math.max(line.breadth, item.breadth)
		table.insert(line.items, item)
	end

	local boxes = {}
	local total, longest = -gap, 0
	for _, line in lines do
		total += line.breadth + gap
		longest = math.max(longest, line.used)
	end
	total = math.max(0, total)
	local lineStart, lineGap = justify(
		if wraps then crossFlex else nil,
		across,
		breadth - (if wraps then total else breadth),
		#lines
	)
	local at = if wraps then lineStart else 0
	for _, line in lines do
		local free = length - line.used
		-- Items that grow or shrink to fill the line.
		local grow, shrink = 0, 0
		for _, item in line.items do
			local mode = item.flex and name(get(item.flex, "FlexMode")) or "None"
			item.grow = if mode == "Grow" or mode == "Fill"
				then 1
				elseif mode == "Custom" then get(item.flex, "GrowRatio") or 0
				elseif item.flex == nil and flex == "Fill" then 1
				else 0
			item.shrink = if mode == "Shrink" or mode == "Fill"
				then 1
				elseif mode == "Custom" then get(item.flex, "ShrinkRatio") or 0
				elseif item.flex == nil and flex == "Fill" then 1
				else 0
			grow += item.grow
			shrink += item.shrink * item.length
		end
		if free > 0 and grow > 0 then
			for _, item in line.items do
				item.length += free * item.grow / grow
			end
			free = 0
		elseif free < 0 and shrink > 0 then
			for _, item in line.items do
				item.length = math.max(0, item.length + free * item.shrink * item.length / shrink)
			end
			free = 0
		end
		local room = if wraps then line.breadth else breadth
		local start, extra = justify(flex, along, free, #line.items)
		local cursor = start
		for _, item in line.items do
			local align = across
			local own = item.flex and name(get(item.flex, "ItemLineAlignment")) or "Automatic"
			local mode = if own ~= "Automatic" then own else lineAlign
			local size = item.breadth
			if mode == "Stretch" or (mode == "Automatic" and crossFlex == "Fill") then
				size, align = room, 0
			elseif mode == "Start" then
				align = 0
			elseif mode == "Center" then
				align = 0.5
			elseif mode == "End" then
				align = 1
			end
			local offset = at + (room - size) * align
			boxes[item.rec] = if row
				then { x + cursor, y + offset, item.length, size }
				else { x + offset, y + cursor, size, item.length }
			cursor += item.length + gap + extra
		end
		at += line.breadth + gap + lineGap
	end
	return {
		boxes = boxes,
		w = if row then longest else total,
		h = if row then total else longest,
	}
end

local function arrangeGrid(self, layout, list, x, y, w, h, scale)
	local size, pad = get(layout, "CellSize"), get(layout, "CellPadding")
	local cw, ch = size.X.Scale * w + size.X.Offset * scale, size.Y.Scale * h + size.Y.Offset * scale
	local px, py = pad.X.Scale * w + pad.X.Offset * scale, pad.Y.Scale * h + pad.Y.Offset * scale
	cw, ch = clampSize(helpersOf(self, layout), cw, ch, w, h, scale)
	local row = name(get(layout, "FillDirection")) ~= "Vertical"
	local length = if row then w else h
	local step = if row then cw + px else ch + py
	local count = math.max(1, math.floor((length + (if row then px else py) + 0.01) / math.max(step, 1e-3)))
	local most = get(layout, "FillDirectionMaxCells") or 0
	if most > 0 then
		count = math.min(count, most)
	end
	local lines = math.ceil(#list / count)
	local inLine = math.min(count, #list)
	local cols, rows = if row then inLine else lines, if row then lines else inLine
	local gw, gh = math.max(0, cols * (cw + px) - px), math.max(0, rows * (ch + py) - py)
	local ha, va =
		ALIGN[name(get(layout, "HorizontalAlignment")) or "Left"],
		ALIGN[name(get(layout, "VerticalAlignment")) or "Top"]
	local corner = name(get(layout, "StartCorner")) or "TopLeft"
	local boxes = {}
	for i, rec in list do
		local along, line = (i - 1) % count, (i - 1) // count
		-- The last, shorter line is aligned by itself.
		local here = if line == lines - 1 then #list - line * count else inLine
		local col, r = if row then along else line, if row then line else along
		if string.find(corner, "Right") then
			col = (if row then here else cols) - 1 - col
		end
		if string.find(corner, "Bottom") then
			r = (if row then rows else here) - 1 - r
		end
		local lw = if row then here * (cw + px) - px else gw
		local lh = if row then gh else here * (ch + py) - py
		boxes[rec] = {
			x + (w - lw) * ha + col * (cw + px),
			y + (h - lh) * va + r * (ch + py),
			cw,
			ch,
		}
	end
	return { boxes = boxes, w = gw, h = gh, cellW = cw, cellH = ch }
end

local function arrangePage(self, layout, list, x, y, w, h, scale)
	local current = get(layout, "CurrentPage")
	local at = 1
	for i, rec in list do
		if rec.proxy == current then
			at = i
		end
	end
	local boxes = {}
	local row = name(get(layout, "FillDirection")) ~= "Vertical"
	local padding = get(layout, "Padding")
	local gap = if padding then padding.Scale * (if row then w else h) + padding.Offset * scale else 0
	for i, rec in list do
		local cw, ch = sizeOf(self, rec, w, h, scale)
		local shift = (i - at) * ((if row then w else h) + gap)
		boxes[rec] = {
			x + (w - cw) * ALIGN[name(get(layout, "HorizontalAlignment")) or "Left"] + (if row
				then shift
				else 0),
			y
				+ (h - ch) * ALIGN[name(get(layout, "VerticalAlignment")) or "Top"]
				+ (if row then 0 else shift),
			cw,
			ch,
		}
	end
	return { boxes = boxes, w = w, h = h }
end

function GuiLayout:_arrange(layout, list, x, y, w, h, scale)
	list = sorted(layout, list)
	local kind = layout.class.Name
	if kind == "UIGridLayout" then
		return arrangeGrid(self, layout, list, x, y, w, h, scale)
	elseif kind == "UIPageLayout" then
		return arrangePage(self, layout, list, x, y, w, h, scale)
	end
	return arrangeList(self, layout, list, x, y, w, h, scale)
end

-- ─── The pass ───────────────────────────────────────────────────────────────────────

-- fixed: { x, y, w, h } given by the parent's layout.
function GuiLayout:_place(rec, x: number, y: number, w: number, h: number, scale: number, helpers)
	local box = { x = x, y = y, w = w, h = h, scale = scale }
	self._boxes[rec] = box
	helpers = helpers or self._helpers[rec]
	if not helpers then
		helpers = helpersOf(self, rec)
		self._helpers[rec] = helpers
	end
	local cx, cy, cw, ch = x, y, w, h
	if rec.class.Name == "ScrollingFrame" then
		local canvas = get(rec, "CanvasSize")
		local kw = if canvas then canvas.X.Scale * w + canvas.X.Offset * scale else 0
		local kh = if canvas then canvas.Y.Scale * h + canvas.Y.Offset * scale else 0
		local auto = name(get(rec, "AutomaticCanvasSize")) or "None"
		local bar = (get(rec, "ScrollBarThickness") or 12) * 1
		local ww, wh = w, h
		if auto ~= "None" then
			local l, t, r, b = paddingOf(helpers, w, h, scale)
			local iw, ih = contentSize(self, helpers, math.max(0, w - l - r), math.max(0, h - t - b), scale)
			if auto ~= "Y" then
				kw = math.max(kw, iw + l + r)
			end
			if auto ~= "X" then
				kh = math.max(kh, ih + t + b)
			end
		end
		local function inset(key: string, needed: boolean): number
			local mode = name(get(rec, key))
			return if mode == "Always" or (mode == "ScrollBar" and needed) then bar else 0
		end
		ww -= inset("VerticalScrollBarInset", kh > h + 0.5)
		wh -= inset("HorizontalScrollBarInset", kw > w + 0.5)
		cw, ch = math.max(kw, ww), math.max(kh, wh)
		local scroll = get(rec, "CanvasPosition")
		box.sx = math.clamp(if scroll then scroll.X else 0, 0, math.max(0, cw - ww))
		box.sy = math.clamp(if scroll then scroll.Y else 0, 0, math.max(0, ch - wh))
		box.canvasW, box.canvasH, box.windowW, box.windowH = cw, ch, ww, wh
		cx, cy = x - box.sx, y - box.sy
	end
	local left, top, right, bottom = paddingOf(helpers, cw, ch, scale)
	cx, cy, cw, ch = cx + left, cy + top, math.max(0, cw - left - right), math.max(0, ch - top - bottom)
	box.cx, box.cy, box.cw, box.ch = cx, cy, cw, ch
	local flow = {}
	for _, child in helpers.objects do
		if helpers.layout and get(child, "Visible") ~= false then
			table.insert(flow, child)
		else
			self:_free(child, cx, cy, cw, ch, scale)
		end
	end
	if helpers.layout then
		local placed = self:_arrange(helpers.layout, flow, cx, cy, cw, ch, scale)
		self._contents[helpers.layout] = placed
		for child, at in placed.boxes do
			local own = self._helpers[child] and self._helpers[child].scale
			local k = if own then get(own, "Scale") or 1 else 1
			self:_place(child, at[1], at[2], at[3], at[4], scale * k)
		end
	end
end

function GuiLayout:_free(rec, px: number, py: number, pw: number, ph: number, parentScale: number)
	local w, h, scale, helpers = sizeOf(self, rec, pw, ph, parentScale)
	local pos, anchor = get(rec, "Position"), get(rec, "AnchorPoint")
	local x = px + (if pos then pos.X.Scale * pw + pos.X.Offset * parentScale else 0)
	local y = py + (if pos then pos.Y.Scale * ph + pos.Y.Offset * parentScale else 0)
	if anchor then
		x -= anchor.X * w
		y -= anchor.Y * h
	end
	self:_place(rec, x, y, w, h, scale, helpers)
end

-- The rectangle of a LayerCollector: x, y, w, h.
function GuiLayout:Root(rec): (number, number, number, number)
	local view = self.world.viewport
	local class = rec.class.Name
	if class == "ScreenGui" then
		local insets = name(get(rec, "ScreenInsets")) or "CoreUISafeInsets"
		if get(rec, "IgnoreGuiInset") == true or insets == "None" or insets == "DeviceSafeInsets" then
			-- Positions count from below the top bar, so the whole screen begins above zero.
			return 0, -GuiLayout.TopInset, view.X, view.Y
		end
		return 0, 0, view.X, view.Y - GuiLayout.TopInset
	elseif class == "SurfaceGui" then
		if name(get(rec, "SizingMode")) == "PixelsPerStud" then
			local part = get(rec, "Adornee") or rec.parent
			local p = part and self.records[part]
			if p and p.class.isA.BasePart then
				local size = get(p, "Size")
				local face = name(get(rec, "Face")) or "Front"
				local k = get(rec, "PixelsPerStud") or 50
				local w = if face == "Left" or face == "Right" then size.Z else size.X
				local h = if face == "Top" or face == "Bottom" then size.Z else size.Y
				return 0, 0, w * k, h * k
			end
		end
		local canvas = get(rec, "CanvasSize")
		return 0, 0, if canvas then canvas.X else 800, if canvas then canvas.Y else 600
	elseif class == "BillboardGui" then
		local size = get(rec, "Size")
		local perStud = self:PixelsPerStud(rec)
		return 0, 0, size.X.Offset + size.X.Scale * perStud, size.Y.Offset + size.Y.Scale * perStud
	end
	return 0, 0, view.X, view.Y
end

-- Where a BillboardGui hangs, in the world.
function GuiLayout:BillboardPoint(rec): any?
	local adornee = get(rec, "Adornee") or rec.parent
	local a = adornee and self.records[adornee]
	if not a then
		return nil
	end
	local cf = nil
	if a.class.isA.BasePart then
		cf = adornee.CFrame
	elseif a.class.isA.Attachment then
		cf = adornee.WorldCFrame
	elseif a.class.isA.Model then
		cf = adornee:GetPivot()
	end
	return cf
end

function GuiLayout:PixelsPerStud(rec): number
	local cf = self:BillboardPoint(rec)
	local camera = get(self.records[self.world.workspace], "CurrentCamera")
	if not cf or not camera then
		return 50
	end
	local depth = -camera.CFrame:PointToObjectSpace(cf.Position).Z
	local least, most = get(rec, "DistanceLowerLimit") or 0, get(rec, "DistanceUpperLimit") or -1
	depth = math.max(depth, least, 0.1)
	if most > 0 then
		depth = math.min(depth, most)
	end
	return self.world.viewport.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2) / depth
end

function GuiLayout.new(world, records)
	return setmetatable({
		world = world,
		records = records,
		_dirty = true,
		_roots = {},
		_boxes = {},
		_helpers = {},
		_contents = {},
		_texts = {},
	}, GuiLayout)
end

function GuiLayout:Dirty()
	self._dirty = true
end

function GuiLayout:_fresh()
	if self._dirty then
		self._dirty = false
		self._roots, self._boxes, self._helpers, self._contents, self._texts = {}, {}, {}, {}, {}
	end
end

function GuiLayout:Box(rec)
	self:_fresh()
	local box = self._boxes[rec]
	if box then
		return box
	end
	local root = rec
	while
		root.parent
		and not root.class.isA.LayerCollector
		and self.records[root.parent].class.isA.GuiBase2d
	do
		root = self.records[root.parent]
	end
	if not self._roots[root] then
		self._roots[root] = true
		if root.class.isA.LayerCollector then
			local x, y, w, h = self:Root(root)
			local helpers = helpersOf(self, root)
			local scale = if helpers.scale then get(helpers.scale, "Scale") or 1 else 1
			self:_place(root, x, y, w, h, scale, helpers)
		elseif root.class.isA.GuiObject then
			self:_free(root, 0, 0, self.world.viewport.X, self.world.viewport.Y, 1)
		end
	end
	return self._boxes[rec] or { x = 0, y = 0, w = 0, h = 0, scale = 1 }
end

-- What a UIListLayout or UIGridLayout filled: w, h, cellW?, cellH?.
function GuiLayout:Content(layoutRec)
	self:_fresh()
	if layoutRec.parent then
		self:Box(self.records[layoutRec.parent])
	end
	return self._contents[layoutRec] or { w = 0, h = 0 }
end

function GuiLayout:Text(rec)
	local box = self:Box(rec)
	local cached = self._texts[rec]
	if cached then
		return cached
	end
	local helpers = self._helpers[rec] or helpersOf(self, rec)
	local width, height = box.cw or box.w, box.ch or box.h
	local text = layText(rec, helpers, box.scale, width, height)
	local tx = ALIGN[name(get(rec, "TextXAlignment")) or "Center"]
	local ty = ALIGN[name(get(rec, "TextYAlignment")) or "Center"]
	local total = 0
	for _, line in text.raw do
		total += line.h * text.lineHeight
	end
	local left, top = (box.cx or box.x) - box.x, (box.cy or box.y) - box.y
	local y = top + (height - total) * ty
	local lines = {}
	local left_ = text.shown
	for _, line in text.raw do
		local x = left + (width - line.w) * tx
		local high = line.h * text.lineHeight
		local ascent = 0
		for _, word in line.words do
			ascent = math.max(ascent, word.size * word.face.ascent / word.face.height)
		end
		local out = { x = x, y = y, w = line.w, h = high, base = y + (high - line.h) / 2 + ascent, runs = {} }
		local open = nil
		for _, word in line.words do
			local piece = word.text
			if left_ >= 0 then
				local count = utf8.len(piece) or #piece
				if count > left_ then
					piece = if left_ == 0
						then ""
						else string.sub(piece, 1, (utf8.offset(piece, left_ + 1) :: number) - 1)
				end
				left_ -= math.min(count, left_)
			end
			if open and open.run == word.run then
				open.text ..= piece
				open.w += word.w
			else
				open = {
					x = x,
					text = piece,
					run = word.run,
					size = word.size,
					w = word.w,
					file = word.face.file,
				}
				open.em = word.size * 1000 / word.face.height
				table.insert(out.runs, open)
			end
			x += word.w
		end
		table.insert(lines, out)
		y += high
	end
	local result = { size = text.size, lines = lines, w = text.w, h = text.h, fits = text.fits }
	self._texts[rec] = result
	return result
end

-- TextService: how big a text is without a label.
function GuiLayout:Measure(
	text: string,
	family: string,
	weight: number,
	italic: boolean,
	size: number,
	width: number?,
	rich: boolean?
)
	local base = { family = family, weight = weight, italic = italic }
	local runs
	if rich then
		runs = parseRich(text, base)
	else
		local run = table.clone(base) :: any
		run.text = text
		runs = { run }
	end
	return measure((breakLines(runs, size, 1, width)), 1)
end

return GuiLayout
