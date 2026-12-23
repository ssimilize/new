--[[
	Label: words, numbers and pictures.

		Label.Text{ Text = "Feed", Style = "head", On = "main", Align = "left" }     see Say.resolve for Text
		Label.Count{ Value = live, Format = Text.stars, Style = "title" }            digits that roll
		Label.Icon("star", { Size = 32, On = "main" })

	Text shrinks to fit its box, never below 15 px; give long texts a box of two lines or more.
	`On` names the surface under it, for the right colour: a tone of the skin, or "sky" for the open world.
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)
local Format = require(game:GetService("ReplicatedStorage").Packages.Text)

local Env = require(script.Parent.Env)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Paint = require(script.Parent.Paint)
local Say = require(script.Parent.Say)

local Label = {}

-- Calls apply(width) with the width a label with AutomaticSize takes, and again when it changes. Measured against its
-- own known height, so it is right under any UIScale, also while a screen is still growing.
function Label.measure(label: any, height: number, apply: (number) -> ())
	local function measure()
		local size = label.AbsoluteSize
		if size.Y > 0 then
			apply(math.ceil(size.X / size.Y * height))
		end
	end
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
	measure()
end

local STYLES = {
	huge = { size = 46, head = true, stroke = 4 },
	title = { size = 28, head = true, stroke = 3 },
	head = { size = 22, head = true, stroke = 2.5 },
	body = { size = 18, stroke = 2 },
	small = { size = 15, stroke = 2 },
}
Label.Styles = STYLES

local ALIGN = {
	left = Enum.TextXAlignment.Left,
	center = Enum.TextXAlignment.Center,
	right = Enum.TextXAlignment.Right,
}

local WHITE = Color3.new(1, 1, 1)

local read = Env.read

local function surface(on: any): (string, any, any)
	local skin = Env.Skin()
	local name = read(on) or "paper"
	return name, skin, skin.tones[name]
end

local function font(style: any): any
	return function()
		local skin = Env.Skin()
		local row = if style.head then skin.head else skin.body
		return Font.new(
			"rbxasset://fonts/families/" .. row[1] .. ".json",
			if row[2] >= 700 then Enum.FontWeight.Bold else Enum.FontWeight.Regular
		)
	end
end

local function pixels(style: any, factor: number): number
	local skin = Env.Skin()
	return math.max(
		15,
		math.floor(style.size * factor * (if style.head then skin.head[3] else skin.body[3]) + 0.5)
	)
end

local function colour(props: any): any
	return props.Colour
		or function()
			local name, _, tone = surface(props.On)
			if name == "sky" then
				return WHITE
			end
			return if props.Muted then tone.text:Lerp(tone.bottom, 0.3) else tone.text
		end
end

-- Light letters get an outline in the dark of what they lie on, so they read on anything.
local function outline(props: any, style: any): any
	return function()
		local name, skin, tone = surface(props.On)
		local line, thick
		if name == "sky" then
			line, thick = skin.ink, style.stroke * 1.15
		elseif tone.text.R + tone.text.G + tone.text.B > 2.4 and skin.craft ~= "moon" and style.head then
			line, thick = if skin.line > 0 then skin.ink else tone.side, style.stroke
		else
			return nil
		end
		return Make("UIStroke", {
			Color = line,
			Thickness = thick,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = if name == "sky" then 0 else 0.05,
		})
	end
end

function Label.Text(props: any): any
	local style = STYLES[props.Style or "body"] or error("UI.Text: no style " .. tostring(props.Style), 2)
	local factor = props.Scale or 1
	local built: any = {
		Name = props.Name or "Text",
		Size = props.Size or UDim2.new(1, 0, 0, math.ceil(style.size * factor * 1.2)),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Rotation = props.Rotation,
		Visible = props.Visible,
		TextTransparency = props.Transparency,
		AutomaticSize = props.AutomaticSize,
		Text = function()
			return if props.Raw then tostring(read(props.Text)) else Say.resolve(props.Text)
		end,
		TextColor3 = colour(props),
		FontFace = font(style),
		TextXAlignment = ALIGN[props.Align or "center"],
		TextYAlignment = props.Upright or Enum.TextYAlignment.Center,
		TextWrapped = props.Wrap ~= false and props.AutomaticSize == nil,
		Changed = props.Changed,
		Ref = props.Ref,
		Children = { outline(props, style) },
	}
	if props.AutomaticSize then
		built.TextSize = function()
			return pixels(style, factor)
		end
	else
		built.TextScaled = true
		table.insert(
			built.Children,
			Make("UITextSizeConstraint", {
				MinTextSize = 15,
				MaxTextSize = function()
					return pixels(style, factor)
				end,
			})
		)
	end
	return Make("TextLabel", built)
end

-- ─── Rolling digits ─────────────────────────────────────────────────────────────────

local function letters(text: string): { string }
	local list = {}
	for _, code in utf8.codes(text) do
		table.insert(list, utf8.char(code))
	end
	return list
end

--[[
	The shown number runs after the true one; a digit that changes rolls over its neighbour below while it runs
	slowly, and simply flips while it races. Counted from the right, so the ones stay the ones.
]]
function Label.Count(props: any): any
	local style = STYLES[props.Style or "head"] or error("UI.Count: no style " .. tostring(props.Style), 2)
	local factor = props.Scale or 1
	local format = props.Format or Format.stars
	local height = math.ceil(style.size * factor * 1.2)
	local shown =
		Motion.follow(props.Value, { speed = props.Speed or 1.6, damping = 1, near = 0.4, from = props.From })
	local cells: { any } = {}
	local clock = 0

	local row
	local function letter(parent: any, measured: boolean): any
		return Make("TextLabel", {
			Name = "Letter",
			Size = UDim2.fromScale(if measured then 0 else 1, 1),
			AutomaticSize = if measured then Enum.AutomaticSize.X else nil,
			FontFace = font(style),
			TextColor3 = colour(props),
			TextSize = function()
				return pixels(style, factor)
			end,
			Children = { outline(props, style) },
			Parent = parent,
		})
	end
	local function cell(index: number): any
		local made: any = { char = "", since = -1 }
		local holder
		made.destroy = Make.mount(row, function()
			holder = Make("Frame", {
				Name = "Digit",
				BackgroundTransparency = 1,
				LayoutOrder = -index,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X, -- as wide as the letter in it
			})
			made.holder, made.now, made.old = holder, letter(holder, true), letter(holder, false)
			made.old.Visible = false
			return holder
		end)
		cells[index] = made
		return made
	end
	-- `up`: the number is growing, so the new digit comes from below.
	local function show(made: any, char: string, up: boolean)
		if made.char == char then
			return
		end
		local rolls = made.char ~= "" and clock - made.since > 0.14 and not Env.calm()
		made.since = clock
		local old = made.char
		made.char = char
		made.now.Text = char
		-- A label with nothing but a space in it measures no width.
		local gap = if char == " " or char == "\u{A0}" then math.ceil(style.size * factor * 0.28) else 0
		made.now.Size = UDim2.new(0, gap, 1, 0)
		made.holder.Visible = char ~= ""
		if made.stop then
			made.stop()
			made.stop = nil
		end
		if not rolls then
			made.now.Position = UDim2.new()
			made.now.TextTransparency = 0
			made.old.Visible = false
			return
		end
		made.old.Text = old
		made.old.Visible = true
		local way = if up then 1 else -1
		made.stop = Motion.tween(0.22, function(u)
			local ease = 1 - (1 - u) ^ 3
			made.now.Position = UDim2.fromScale(0, way * 0.55 * (1 - ease))
			made.now.TextTransparency = 1 - math.min(1, u * 2.5)
			made.old.Position = UDim2.fromScale(0, -way * 0.55 * ease)
			made.old.TextTransparency = math.min(1, u * 2.5)
		end, function()
			made.old.Visible = false
		end)
	end

	row = Make("Frame", {
		Name = props.Name or "Count",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 0, 0, height),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		AutomaticSize = props.AutomaticSize,
		Children = {
			Make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = if props.Align == "left"
					then Enum.HorizontalAlignment.Left
					elseif props.Align == "right" then Enum.HorizontalAlignment.Right
					else Enum.HorizontalAlignment.Center,
			}),
		},
	})
	local before = Env.peek(shown)
	Live.Cleanup(function()
		for _, made in cells do
			if made.stop then
				made.stop()
			end
			made.destroy()
		end
	end)
	Motion.watch(function()
		return shown(), Say.language()
	end, function()
		clock = os.clock()
		local value = Env.peek(shown)
		local list = letters(format(math.max(0, value)))
		for index = 1, math.max(#list, #cells) do
			show(cells[index] or cell(index), list[#list - index + 1] or "", value >= before)
		end
		before = value
	end)
	return row
end

-- ─── Icons ──────────────────────────────────────────────────────────────────────────

-- Signs that stand in where the device gives no images.
local SIGNS = {
	cross = "✕",
	check = "✓",
	plus = "+",
	star = "★",
	heart = "♥",
	music = "♪",
	note = "♪",
	question = "?",
	arrowLeft = "◀",
	arrowRight = "▶",
	arrowUp = "▲",
	arrowDown = "▼",
	list = "≡",
	jump = "▲",
	feed = "★",
}

--[[
	A drawn picture. options: Size (pixels, default 32), Position, AnchorPoint, ZIndex, Rotation, LayoutOrder,
	Shadow (true: only the dark shape, for what is not found yet), Faded, Colour (instead of its own).
	`name` may be Live.
]]
function Label.Icon(name: any, options: any?): any
	local o = options or {}
	local size = o.Size or 32
	return Make("Frame", {
		Name = o.Name or "Icon",
		Size = if typeof(size) == "UDim2" then size else UDim2.fromOffset(size, size),
		Position = o.Position,
		AnchorPoint = o.AnchorPoint,
		ZIndex = o.ZIndex,
		Rotation = o.Rotation,
		LayoutOrder = o.LayoutOrder,
		Visible = o.Visible,
		BackgroundTransparency = 1,
		Ref = o.Ref,
		Children = {
			function()
				local skin = Env.Skin()
				local which = read(name)
				if not which then
					return nil
				end
				local own = Label.IconColour(which, skin)
				local picture = Paint.picture(which)
				if not picture then
					return Make("TextLabel", {
						Size = UDim2.fromScale(1, 1),
						Text = SIGNS[which] or string.upper(string.sub(which, 1, 1)),
						TextScaled = true,
						TextColor3 = own,
						FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"),
						Children = { Make("UIStroke", { Color = skin.iconLine, Thickness = 2 }) },
					})
				end
				local shadow, faded = read(o.Shadow), read(o.Faded)
				local dark = skin.ink:Lerp(skin.tones.paper.bottom, 0.45)
				local tints = { read(o.Colour) or own, skin.iconLight, skin.iconLine }
				local layers = {}
				for index = 1, 3 do
					layers[index] = Make("ImageLabel", {
						Size = UDim2.fromScale(1, 1),
						ImageContent = picture.content,
						ImageRectOffset = picture.at[index],
						ImageRectSize = picture.size,
						ImageColor3 = if shadow then dark else tints[index],
						ImageTransparency = if shadow then 0.35 elseif faded then 0.5 else 0,
						ZIndex = index,
					})
				end
				return layers
			end,
		},
	})
end

local Pictures = require(script.Parent.Pictures)

function Label.IconColour(name: string, skin: any?): Color3
	local picture = (Pictures :: any)[name]
	assert(picture, "UI.Icon: there is no icon called " .. tostring(name))
	return (skin or Env.Skin()).icons[picture[1]]
end

return Label
