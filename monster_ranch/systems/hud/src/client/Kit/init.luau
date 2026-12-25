--[[
	Kit: the screen is sewn from the cloth of the world. For every lane: local Kit = ctx:Get("Hud").Kit
	With pictures: README.md of systems/hud.

	What means what, everywhere:   chalk = not yet   thread = done, yours   golden bead = a light (Big)
	                               pin = a place     button = press         woven label = words

	  Kit.Patch{ Tone = "page"|"bit", Round, Seed, Stuff, Children } cloth to put things on; fills any Size. Stuff = always this one
	  Kit.Button{ Icon | Form | Text, Size = 56 | Width, Tone = "main"|"soft"|"no", Do, Hold, Off, Wants, New, Down, Up,
	              Fill = 0 to 1 }  off: grey, still answers with a shake (Off = a text says why). Fill: a thread sewn around it
	  Kit.Label{ Text, Tall, Icon }                                  a woven label over the world, as long as its words
	  Kit.Letters{ Text, Tall, On }                                  sewn capitals: a title, a number
	  Kit.Text{ Text, Style = "body"|"small"|"head", On }            words to read, on cloth
	  Kit.Icon(name, { Size, On, Chalk })                            a drawing of UI.Icons, cut from felt
	  Kit.Thread{ Value = 0 to 1, Width }                            progress: a seam that is being sewn
	  Kit.Ring{ Value = 0 to 1, Size }                               the same, once around something round
	  Kit.Outline{ Line, Form, Size, State = "now"|"can"|"no"|"chalk", Loop = colour }   a monster, cut from felt
	  Kit.Picture{ Line, Form, Size, Act, ... }                      a living critter in an embroidery hoop
	  Kit.Ladder{ Line, Size, Cap, Free, Tap }                       four sizes and the lights (Ladder.luau); big has it
	  Kit.Team{ Rows, Do }                                           the three with you (Team.luau); hud has it
	  Kit.Slide{ Value, Width }   Kit.Switch{ Value }   Kit.Pick{ Value, Width, Rows = { { id, text } } }   (Choice.luau) to set things
	  Kit.Page{ Title, Width, Height, Close, Children }              a page of the cloth book; its ribbon closes it
	  Kit.Bead{ Size, Free, Hollow }   Kit.Pin{ Size, Colour }   Kit.Needle{ Size }   Kit.Pennant{ Width, Height, Tone }
	  Kit.Corner{ Size, Which = 1 to 4 }   Kit.Line{ From, To, Bend, Sewn }   Kit.Quilt{ Size, Colours }

	Every option may be a Live value or a function that reads one. The place is given as for any instance: Position,
	AnchorPoint, LayoutOrder, ZIndex, Rotation, Visible, Name. On = the tone of what lies below, for the right colours.
	  Kit.Stuff() -> the row of Stuffs on the screen now (Live-aware)      Kit.Press(gui, down)    from a key
	  Kit.Attach(ctx)      once, by hud
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Live = require(ReplicatedStorage.Packages.Live)
local Core = Players.LocalPlayer.PlayerScripts:WaitForChild("Core") :: any
local Env = require(Core.UI.Env) :: any
local Make = require(Core.UI.Make) :: any
local Motion = require(Core.UI.Motion) :: any
local Say = require(Core.UI.Say) :: any
local Shapes = require(Core.UI.Shapes) :: any
local Pictures = require(Core.UI.Pictures) :: any

local Acts = require(script.Acts) :: any
local Forms = require(script.Forms)
local Letters = require(script.Letters)
local Loom = require(script.Loom)
local Painter = require(script.Painter) :: any
local Shape = require(script.Shape) :: any
local Stuffs = require(script.Stuffs) :: any

local Kit = { Loom = Loom, Painter = Painter, Shape = Shape, Alphabet = Letters, Forms = Forms }

local AIR = Painter.AIR
local CENTRE = Vector2.new(0.5, 0.5)
local MIDDLE = UDim2.fromScale(0.5, 0.5)
local FULL = UDim2.fromScale(1, 1)
local TOUCH = 44 -- no target is smaller
local read = Env.read

-- lands name their craft, stuffs name what it is made of
local STUFF = { toon = "ink", painted = "paint" }

local ctx: any = nil
Kit.Density = Live.Value(2)

function Kit.Stuff(): any
	local land = Env.World()
	return Stuffs.ById[STUFF[land] or land] or Stuffs.ById.ink
end

local function hex(colour: Color3): string
	return colour:ToHex()
end

local function place(props: any, own: any): any
	for _, key in { "Position", "AnchorPoint", "LayoutOrder", "ZIndex", "Visible", "Name", "Rotation", "Ref" } do
		if own[key] == nil then
			own[key] = props[key]
		end
	end
	return own
end

-- ─── Cloth ───────────────────────────────────────────────────────────────────────────

--[[
	A painted picture. what() -> { key, paint(density, pause) -> pixels, w, h, density?; air, at = Vector2? } or nil; Live-aware.
	air = points around the thing in the picture. The old one stays until the new one is ready.
]]
local function painted(what: () -> any, own: any?): any
	local label = Make("ImageLabel", own or {})
	label.Image = ""
	label.Visible = false
	local shown: any = nil
	Live.Cleanup(function()
		if shown then
			Loom.drop(shown)
			shown = nil
		end
	end)
	Live.Effect(function()
		local one = what()
		local density = Kit.Density()
		if not one or not Loom.On then
			label.Visible = false
			return
		end
		local piece = Loom.get(one.key .. "@" .. density, function(pause)
			local pixels, w, h, k = one.paint(density, pause)
			return pixels, w, h, k or density
		end)
		Loom.hold(piece, label)
		Live.Cleanup(function()
			Loom.drop(piece, label)
		end)
		if piece.ready() then
			if shown then
				Loom.drop(shown)
			end
			shown = piece
			Loom.hold(piece)
			label.ImageContent = piece.content
			local at = one.at or Vector2.zero
			label.Position = UDim2.fromOffset(at.X - one.air, at.Y - one.air)
			label.Size = UDim2.fromOffset(piece.size.X / piece.k, piece.size.Y / piece.k)
			label.Visible = true
		end
	end)
	return label
end
Kit.Painted = painted

-- A piece cut in a shape. shape() -> key, function that makes it
local function cloth(shape: () -> (string, any), look: () -> any, own: any?, stuff: string?): any
	return painted(function()
		local key, build = shape()
		if not key then
			return nil
		end
		local how = look()
		how.stuff = if stuff then Stuffs.ById[stuff] else Kit.Stuff()
		local parts = { key, how.stuff.id }
		for _, name in
			{ "tone", "kind", "seed", "chalk", "dim", "sewn", "inset", "pitch", "lift", "rim", "id" }
		do
			table.insert(parts, tostring(how[name]))
		end
		if how.thread then
			table.insert(parts, hex(how.thread))
		end
		return {
			key = table.concat(parts, "|"),
			air = AIR,
			paint = function(density: number, pause: any)
				local cut = build()
				-- no picture is larger than 1024
				local most = 1020 / (math.max(cut.w, cut.h) + AIR * 2)
				if density > most then
					density = most
				end
				local pixels, w, h = Painter.paint(cut, how, density, pause)
				return pixels, w, h, density
			end,
		}
	end, own)
end

local function rounds(number: number): number
	return math.max(4, math.floor(number + 0.5))
end

-- The size of a frame in points, Live: from its offsets, or measured when it depends on what is around it.
local function sizeOf(size: any): (any, (any) -> ())
	local now = Live.Value(Vector2.zero)
	local function given(value: any): boolean
		if typeof(value) == "UDim2" and value.X.Scale == 0 and value.Y.Scale == 0 then
			now(Vector2.new(rounds(value.X.Offset), rounds(value.Y.Offset)))
			return true
		end
		return false
	end
	local measured = false
	return now,
		function(frame)
			Live.Effect(function()
				measured = not given(read(size) or FULL)
			end)
			local turn = 0
			local function measure()
				if not measured then
					return
				end
				turn += 1
				local mine = turn
				local function take()
					local scale = 1
					local up = frame
					while up and up:IsA("GuiObject") do -- the real size, whatever it is scaled by right now
						for _, child in up:GetChildren() do
							if child:IsA("UIScale") then
								scale *= child.Scale
							end
						end
						up = up.Parent
					end
					local real = frame.AbsoluteSize / math.max(scale, 0.01)
					if real.X > 3 and real.Y > 3 then
						now(Vector2.new(rounds(real.X), rounds(real.Y)))
					end
				end
				if now().X == 0 then
					take()
				else
					Motion.after(0.1, function() -- not while it is still being pulled
						if mine == turn then
							take()
						end
					end)
				end
			end
			frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
			Live.Untrack(function()
				measure()
				return nil
			end)
		end
end

-- Small things are not there before their cloth is: show(true) when it is painted, or when this device paints none. A page is
-- there at once in plain colour: its words can already be read.
local PATIENCE = 4 -- seconds on the glass; after that plain colour is better than nothing. In a closed tray no time passes.
local GLANCE = 0.5
local function patient(
	art: any,
	small: () -> boolean,
	show: (painted: boolean, there: boolean) -> ()
): () -> ()
	local late = false
	local function look()
		show(art.Visible, art.Visible or late or not Loom.On or not small())
	end
	art:GetPropertyChangedSignal("Visible"):Connect(look)
	look()
	local waited, stop = 0, nil
	local function wait()
		stop = Motion.after(GLANCE, function()
			stop = nil
			if art.Visible then
				return
			end
			waited += if Loom.seen(art) then GLANCE else 0
			if waited >= PATIENCE then
				late = true
				look()
			else
				wait()
			end
		end)
	end
	if not art.Visible then
		wait()
		Live.Cleanup(function()
			if stop then
				stop()
			end
		end)
	end
	return look
end

-- Plain colour below a piece until it is painted, or for good where there are no pictures.
local function ground(tone: () -> any): any
	return function()
		return tone().base
	end
end

-- ─── Patch ───────────────────────────────────────────────────────────────────────────

function Kit.Patch(props: any): any
	local now, watch = sizeOf(props.Size)
	local function tone(): any
		return (if props.Stuff then Stuffs.ById[props.Stuff] else Kit.Stuff())[read(props.Tone) or "page"]
	end
	local seed, round = props.Seed or 1, props.Round or 16
	local art = cloth(function()
		local size = now()
		if size.X == 0 then
			return nil :: any, nil
		end
		return string.format("rect%d,%d,%d,%d", size.X, size.Y, round, seed),
			function()
				return Shape.rect(size.X, size.Y, round, seed)
			end
	end, function()
		return { tone = read(props.Tone) or "page", seed = seed, sewn = props.Sewn }
	end, { Name = "Cloth", ZIndex = 0 }, props.Stuff)
	local frame = Make(
		"Frame",
		place(props, {
			Size = props.Size or FULL,
			BackgroundColor3 = ground(tone),
			Active = props.Active,
			Children = {
				Make("UICorner", { CornerRadius = UDim.new(0, round) }),
				art,
				props.Children,
			},
		})
	)
	local look = patient(art, function()
		local size = Env.peek(now)
		return not props.Plain and math.min(size.X, size.Y) < 90
	end, function(painted, there)
		frame.BackgroundTransparency = if painted or not there then 1 else 0.06
	end)
	watch(frame)
	-- its size is known only now: a page has its paper before a word stands on it
	Live.Effect(function()
		now()
		Live.Untrack(function()
			look()
			return nil
		end)
	end)
	return frame
end

-- ─── Words ───────────────────────────────────────────────────────────────────────────

local STYLES = { small = 17, body = 19, head = 24 }
local LEAST = 15 -- points: a child on a phone reads nothing smaller; words that need less are too long
local HAND = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
Kit.Font = HAND

local ALIGN = {
	left = Enum.TextXAlignment.Left,
	center = Enum.TextXAlignment.Center,
	right = Enum.TextXAlignment.Right,
}

local function say(props: any): string
	return if props.Raw then tostring(read(props.Text) or "") else Say.resolve(props.Text)
end

Kit.Say = say -- the words of { Text, Raw? } in her language

local function inkOf(props: any): any
	return props.Colour or function()
		return Kit.Stuff()[read(props.On) or "page"].text
	end
end

--[[
	Large text (Roblox: Settings, Text Size). The engine makes plain text larger by itself; sewn capitals follow with
	Kit.Large. What no longer fits its box is shown as large as it does fit, never cut off.
]]
local LARGE = { 1, 1.12, 1.24, 1.36 }
Kit.Large = Live.Value(1)

local function snug(label: any)
	local function look()
		label.TextScaled = false
		if label.AbsoluteSize.Y > 1 and not label.TextFits then
			label.TextScaled = true
		end
	end
	for _, name in { "Text", "TextSize", "AbsoluteSize" } do
		label:GetPropertyChangedSignal(name):Connect(look)
	end
	Live.Effect(function()
		Kit.Large()
		look()
	end)
end

function Kit.Text(props: any): any
	local size = STYLES[props.Style or "body"] or error("Kit.Text: no style " .. tostring(props.Style), 2)
	local label = Make(
		"TextLabel",
		place(props, {
			Name = props.Name or "Text",
			Size = props.Size or UDim2.new(1, 0, 0, math.ceil(size * 1.3)),
			AutomaticSize = props.AutomaticSize,
			Text = function()
				return say(props)
			end,
			TextColor3 = inkOf(props),
			TextTransparency = props.Transparency,
			FontFace = HAND,
			TextSize = size,
			TextWrapped = props.Wrap ~= false,
			LineHeight = 0.94,
			TextXAlignment = ALIGN[props.Align or "center"],
			TextYAlignment = props.Top and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			Children = {
				Make("UITextSizeConstraint", { MinTextSize = LEAST, MaxTextSize = math.ceil(size * 1.5) }),
			},
		})
	)
	if not props.AutomaticSize then
		snug(label)
	end
	return label
end

--[[
	Sewn capitals. The words are also in the TextLabel, unseen, so translation, screen readers and tests find them; where a
	name has signs our alphabet does not know, they are shown as they are. width(points) is called with the length.
]]
function Kit.Letters(props: any): any
	local tall = (props.Tall or 18) * (if props.Most or props.Grow then Env.peek(Kit.Large) else 1)
	local width = Live.Value(0)
	local function words(): string
		return say(props)
	end
	local function sewn(): boolean
		return Loom.On and Letters.has(words())
	end
	local function colour(): Color3
		if props.Colour then
			return read(props.Colour)
		end
		return Kit.Stuff()[read(props.On) or "page"].text
	end
	-- a title too long for its place is sewn smaller, never cut off
	local function real(): number
		local most = read(props.Most)
		local wide = Letters.width(words(), tall)
		return if most and wide > most then math.max(11, math.floor(tall * most / wide * 2) / 2) else tall
	end
	local art = painted(function()
		if not sewn() then
			return nil
		end
		local text, high, stuff, ink = words(), real(), Kit.Stuff(), colour()
		if text == "" then
			return nil
		end
		return {
			key = string.format("word%s|%s|%s|%s", text, high, hex(ink), stuff.id),
			air = Letters.AIR,
			at = Vector2.new(0, -Letters.HAT * high),
			paint = function(density: number, pause: any)
				local most = 1020 / (Letters.width(text, high) + Letters.AIR * 2)
				local flat = props.Flat or stuff.edge == "ink"
				local k = math.min(density, most)
				local pixels, w, h = Letters.paint(text, high, ink, stuff.shade, k, { ink = flat }, pause)
				return pixels, w, h, k
			end,
		}
	end, { Name = "Sewn" })
	local align = if props.Align == "left" then 0 elseif props.Align == "right" then 1 else 0.5
	local label
	label = Make(
		"TextLabel",
		place(props, {
			Name = props.Name or "Letters",
			Size = function()
				local high = tall * 1.05
				if sewn() then
					return UDim2.fromOffset(math.ceil(Letters.width(words(), real())), real())
				end
				return UDim2.fromOffset(math.max(20, width()), high)
			end,
			AnchorPoint = props.AnchorPoint or Vector2.new(align, 0.5),
			Text = words,
			TextColor3 = colour,
			FontFace = HAND,
			TextSize = math.max(15, tall * 1.3),
			TextWrapped = false,
			Children = { art },
		})
	)
	local function bare()
		label.TextTransparency = if art.Visible then 1 else 0
	end
	art:GetPropertyChangedSignal("Visible"):Connect(bare)
	bare()
	label:GetPropertyChangedSignal("TextBounds"):Connect(function()
		width(math.ceil(label.TextBounds.X))
	end)
	width(math.ceil(label.TextBounds.X))
	return label
end

-- A woven label. It is as long as its words.
function Kit.Label(props: any): any
	local tall = (props.Tall or 12) * Env.peek(Kit.Large)
	local high = math.max(props.Height or 0, math.ceil(tall * 1.36 + 15))
	local lead = if props.Icon then high * 0.86 else 0
	local pad = math.ceil(high * 0.42)
	local long = Live.Value(20)
	local letters = Kit.Letters({
		Text = props.Text,
		Raw = props.Raw,
		Tall = props.Tall or 12,
		Grow = true,
		On = "tag",
		Flat = true,
		Most = props.Most and (props.Most - lead - pad * 2) or nil,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, pad + lead, 0.5, tall * 0.1),
		ZIndex = 2,
	})
	letters:GetPropertyChangedSignal("Size"):Connect(function()
		long(letters.Size.X.Offset)
	end)
	long(letters.Size.X.Offset)
	local seed = props.Seed or 1
	local art = cloth(function()
		local wide = rounds((long() + lead + pad * 2) / 4) * 4 -- in steps, so counting numbers use the same cloth
		return string.format("tag%d,%d,%d", wide, high, seed),
			function()
				return Shape.tag(wide, high, seed)
			end
	end, function()
		return { tone = "tag", kind = "tag", seed = seed }
	end, { Name = "Cloth", ZIndex = 0 })
	local frame = Make(
		"Frame",
		place(props, {
			Name = props.Name or "Label",
			Size = function()
				return UDim2.fromOffset(rounds((long() + lead + pad * 2) / 4) * 4, high)
			end,
			BackgroundColor3 = function()
				return Kit.Stuff().tag.base
			end,
			Children = {
				art,
				letters,
				props.Icon and Kit.Icon(props.Icon, {
					Size = high * 0.92,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, pad * 0.5 + lead * 0.55, 0.5, 0),
					Rotation = -6,
					ZIndex = 3,
					On = "tag",
				}) or nil,
			},
		})
	)
	patient(art, function()
		return true
	end, function(painted, there)
		frame.BackgroundTransparency = if painted or not there then 1 else 0.05
	end)
	return frame
end

-- ─── Felt ────────────────────────────────────────────────────────────────────────────

local LINES: any = nil -- systems/hud/src/shared/Outlines

local known: { [string]: any } = {}
local lately: { string } = {}

-- Unpacked bodies are 4096 numbers twice: only the last few stay.
local function keep(key: string, make: () -> any): any
	local form = known[key]
	if form == nil then
		form = make() or false
		known[key] = form
		table.insert(lately, key)
		if #lately > 12 then
			known[table.remove(lately, 1) :: string] = nil
		end
	end
	return form
end

local function rowOf(line: string, form: number): any
	local module = LINES and LINES:FindFirstChild(line)
	if not module then
		return nil
	end
	local rows = require(module) :: any
	return rows[math.min(form, #rows)]
end

Kit.Means = Acts.Means

function Kit.HasForm(line: string): boolean
	return LINES ~= nil and LINES:FindFirstChild(line) ~= nil
end

-- Signs only the hud needs. The same body, one step up or down (Trick.luau); a morning (the map). What acts is in Acts.luau.
local RAYS: { number } = {} -- one jagged disc: thin rays drown in their own outline at the size of a label
for i = 0, 19 do
	local a, r = i * math.pi / 10, if i % 2 == 0 then 46 else 31
	RAYS[i * 2 + 1], RAYS[i * 2 + 2] = math.cos(a) * r, math.sin(a) * r
end
local SIGNS: { [string]: any } = {
	equal = { "leaf", { { "cap", -28, -14, 28, -14, 11 }, { "cap", -28, 16, 28, 16, 11 } } },
	updown = {
		"leaf",
		{
			{ "poly", { -22, -44, 0, -14, -13, -14, -13, 22, -31, 22, -31, -14, -44, -14 }, 4 },
			{ "poly", { 22, 44, 0, 14, 13, 14, 13, -22, 31, -22, 31, 14, 44, 14 }, 4 },
		},
	},
	sun = { "gold", { { "poly", RAYS, 3 } } },
}

-- Is there a picture of this name? Who shows what others hand over asks first: Kit.Icon stops at a name it does not know.
function Kit.Has(name: any): boolean
	return type(name) == "string"
		and (Acts.Scenes[name] or Acts.Plain[name] or Pictures[name] or SIGNS[name]) ~= nil
end

-- How long these sewn capitals are, in points.
function Kit.Wide(text: string, tall: number): number
	return Letters.width(text, tall)
end

local function iconForm(name: string, on: string, stuff: any): any
	return keep("icon" .. name .. on .. stuff.id, function()
		local new = Acts.Plain[name]
		local drawing = if new
			then { "", new }
			else Pictures[name] or SIGNS[name] or error("Kit.Icon: there is no icon called " .. name)
		local tone = stuff[on]
		local own = tone.text
		if stuff.edge == "ink" and own.R + own.G + own.B < 1.2 then -- black on black ink is a blot: the red of the old comics
			own = stuff.main.base
		end
		local light = own:Lerp(tone.base, 0.45)
		-- the lines inside: dark on a light piece, light on a dark one
		local line = if own.R + own.G + own.B > 1.7 then tone.base:Lerp(stuff.shade, 0.75) else tone.base
		return Forms.icon(drawing[2], { own, light, line }, Shapes.raster)
	end)
end

-- State: "now" in full colour, "can" the same a little calmer, "no" in the shade, "chalk" only drawn.
-- loop = a colour: a loop of thread around it while it is "now".
local GOLD = Color3.fromRGB(255, 200, 60)
local RIM = 4.6 -- points of felt around a figure that stands on the world and not on a patch

local function felt(
	id: () -> (string?, any),
	size: () -> number,
	state: () -> string,
	own: any,
	loop: any?
): any
	return cloth(function()
		local key, form = id()
		local side = size()
		if not key then
			return nil :: any, nil
		end
		return string.format("%s,%d", key, side),
			function()
				local body = form()
				return Shape.mask(body.cover, body.side, side)
			end
	end, function()
		local key, form = id()
		local how = state()
		return {
			id = key,
			kind = "cut",
			tone = if not loop then "bit" elseif how == "now" then "main" else "page",
			sewn = how == "now" and loop ~= nil,
			inset = if loop then RIM / 2 else nil,
			rim = if loop and how ~= "chalk" then RIM else nil,
			thread = loop,
			chalk = how == "chalk",
			dim = if how == "no" then 0.72 elseif how == "asleep" then 0.2 else 0,
			lift = if how == "now" then 0.9 else 0.5,
			picture = if key and how ~= "chalk" then form() else nil,
		}
	end, own)
end

local function silhouette(props: any): any
	return function(): (string?, any)
		local line, form = read(props.Line), read(props.Form) or 1
		if not line then
			return nil, nil
		end
		local row = rowOf(line, form)
		if row then
			return line .. form,
				function()
					return keep(line .. form, function()
						return Forms.monster(row)
					end)
				end
		end
		local stuff = Kit.Stuff() -- not packed yet: a paw stands for it
		return "paw" .. stuff.id, function()
			return iconForm("paw", "bit", stuff)
		end
	end
end

function Kit.Outline(props: any): any
	local function side(): number
		return read(props.Size) or 48
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Outline",
			BackgroundTransparency = 1,
			Size = function()
				return UDim2.fromOffset(side(), side())
			end,
			Children = {
				felt(silhouette(props), side, function()
					return read(props.State) or "now"
				end, { Name = "Felt" }, props.Loop),
			},
		})
	)
end

-- A few figures that act something out, a second or two long, over and over (Acts.luau). With less movement they stand in their
-- clearest moment. props: State, Chalk, Still.
local function acting(which: string, scene: any, p: any, side: () -> number): any
	local gui: { any }, scales: { any } = {}, {}
	for n, one in scene.layers do
		local key = "act"
			.. one.draw
			.. (if one.flip then "<" else ">")
			.. hex(one.colours[1])
			.. hex(one.colours[2])
		local function small(): number
			return rounds(side() * one.size)
		end
		scales[n] = Make("UIScale", {})
		gui[n] = Make("Frame", {
			Name = one.draw,
			BackgroundTransparency = 1,
			AnchorPoint = CENTRE,
			ZIndex = n,
			Size = function()
				return UDim2.fromOffset(small(), small())
			end,
			Children = {
				felt(
					function(): (string?, any)
						return key,
							function()
								return keep(key, function()
									local parts = Acts.Draw[one.draw]
									if one.flip then
										parts = Acts.Mirror(parts)
									end
									return Forms.icon(parts, one.colours, Shapes.raster)
								end)
							end
					end,
					small,
					function()
						return if read(p.Chalk) or one.state == "chalk"
							then "chalk"
							else read(p.State) or "can"
					end,
					{ Name = "Felt" }
				),
				scales[n],
			},
		})
	end
	local function layer(n: number, x: number, y: number, turn: number?, size: number?, gone: boolean?)
		local one, own = scene.layers[n], gui[n]
		own.Visible = not gone
		if not gone then
			own.Position = UDim2.fromScale(0.5 + (one.x + x) / 100, 0.5 + (one.y + y) / 100)
			own.Rotation = turn or 0
			scales[n].Scale = math.max(0.01, size or 1)
		end
	end
	for n in scene.layers do
		layer(n, 0, 0)
	end
	scene.move(scene.still, layer)
	Live.Effect(function()
		if Env.moving() and not p.Still then
			local time = scene.still * scene.seconds
			Live.Cleanup(Motion.run(function(dt)
				time = (time + dt) % scene.seconds
				scene.move(time / scene.seconds, layer)
				return true
			end))
		else
			scene.move(scene.still, layer)
		end
	end)
	return Make("Frame", {
		Name = "Act_" .. which,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Children = gui,
	})
end

function Kit.Icon(name: any, props: any?): any
	local p = props or {}
	local function side(): number
		return rounds(read(p.Size) or 32)
	end
	local function scene(): any
		local which = read(name)
		return which and Acts.Scenes[which]
	end
	return Make(
		"Frame",
		place(p, {
			Name = p.Name or "Icon",
			BackgroundTransparency = 1,
			Size = function()
				return UDim2.fromOffset(side(), side())
			end,
			Children = {
				function()
					local act = scene()
					if not act then
						return nil
					end
					local which = read(name)
					return Live.Untrack(function()
						return acting(which, act, p, side)
					end)
				end,
				felt(
					function(): (string?, any)
						local which = read(name)
						if not which or scene() then
							return nil, nil
						end
						local stuff, on = Kit.Stuff(), read(p.On) or "main"
						return which .. on .. stuff.id,
							function()
								return iconForm(which, on, stuff)
							end
					end,
					side,
					function()
						return if read(p.Chalk) then "chalk" else read(p.State) or "now"
					end,
					{ Name = "Felt" }
				),
			},
		})
	)
end

-- The heart a monster would love to get (Hud:Heart): sewn all round, and somebody looks out of it. Always rose, in every stuff; on the
-- ladder one alone, never a row: it is no life. Dark: one that is still half open, with the needle in it (Wishes.luau, over the wild one).
local CHALK = Color3.fromRGB(255, 244, 222)
function Kit.Heart(props: any): any
	local size = props.Size or 20
	local which = if props.Dark then "wish" else "love"
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Heart",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				acting(which, Acts.Scenes[which], props, function()
					return size
				end),
			},
		})
	)
end

-- One of the four sizes: the body on a thread that is the ground, and always the same tiny child beside it, so what differs is the height.
-- "can" grows again and again out of the body below it, "no" lies asleep, "chalk" is only drawn, "now" wears its loop.
--     Kit.Size{ Line, Form = 1 to 4, Size, State, Loop, Mirror? }
local CHILD, GROUND = 19, 1.5 -- points
local SWELL = 4 -- seconds
function Kit.Size(props: any): any
	local own = props.Size or 48
	local form = props.Form or 1
	local state = props.State
	local shape = silhouette(props)
	local function is(): string
		return read(state) or "now"
	end
	local function foot(): number
		local line = read(props.Line)
		local row = line and rowOf(line, form)
		return if row then Forms.low(row) else 0.92
	end
	local scale = Make("UIScale", {})
	Live.Effect(function()
		scale.Scale = 1
		if is() ~= "can" or not Env.moving() then
			return
		end
		local time = SWELL * (0.55 - form * 0.11) -- one after the other
		Live.Cleanup(Motion.run(function(dt)
			time = (time + dt) % SWELL
			local u = time / 0.55
			-- it draws in to the body below, and is up again with a little too much
			scale.Scale = if u < 0.35
				then 1 - 0.26 * math.sin(u / 0.35 * math.pi / 2)
				elseif u < 2 then 1 - 0.26 * math.exp(-(u - 0.35) * 4) * math.cos((u - 0.35) * 7)
				else 1
			return true
		end))
	end)
	local side = if props.Mirror then 1 else 0
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Size",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(own, own),
			Children = {
				Make("Frame", {
					Name = "Body",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = function()
						return UDim2.new(0.5, 0, 1, math.floor(own * (1 - foot()) + 0.5))
					end,
					Size = UDim2.fromOffset(own, own),
					ZIndex = 2,
					Children = {
						felt(function(): (string?, any)
							local key, build = shape()
							if key and is() == "no" then
								return key .. "asleep",
									function()
										return keep(key .. "asleep", function()
											return Forms.asleep(build())
										end)
									end
							end
							return key, build
						end, function()
							return own
						end, function()
							return if is() == "no" then "asleep" else is()
						end, { Name = "Felt" }, props.Loop),
						scale,
					},
				}),
				Kit.Line({
					Name = "Ground",
					From = Vector2.new(-3, own + GROUND),
					To = Vector2.new(own + 3, own + GROUND),
					Pitch = 6,
					ZIndex = 1,
					Colour = CHALK,
				}),
				Make("Frame", {
					Name = "Child",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(side, if side == 0 then -1 else 1, 1, GROUND + 1),
					Size = UDim2.fromOffset(CHILD, CHILD),
					ZIndex = 3,
					Children = {
						felt(function(): (string?, any)
							return "child",
								function()
									return keep("child", function()
										return Forms.icon(Acts.Draw.child, Acts.Child, Shapes.raster)
									end)
								end
						end, function()
							return CHILD
						end, function()
							return "can"
						end, { Name = "Felt" }),
					},
				}),
				function()
					if is() ~= "no" then
						return nil
					end
					return Live.Untrack(function()
						return Kit.Icon("zed", {
							Name = "Sleeps",
							Size = math.max(13, math.floor(own * 0.3)),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.72 - side * 0.44, 0.24),
							ZIndex = 4,
						})
					end)
				end,
			},
		})
	)
end

-- A light is a firefly in a jar: one she can use shines in there; the empty jar stands open. One that is in her body is a bead of
-- gold, sewn in; one that is missing and asked for is a dark jar.
--     Kit.Jar{ Size, State = "free" | "empty" | "dark" | "sewn" }
function Kit.Jar(props: any): any
	local size = props.Size or 14
	local function is(): string
		return read(props.State) or "free"
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Jar",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				felt(function(): (string?, any)
					local how = is()
					if how == "sewn" then
						return nil, nil
					end
					local draw = if how == "free" then "jar" else "open"
					local dark = how == "dark"
					return draw .. (if dark then "dark" else ""),
						function()
							return keep("jar" .. draw .. tostring(dark), function()
								return Forms.icon(
									Acts.Draw[draw],
									if dark
										then Acts.Hollow
										elseif draw == "open" then Acts.Empty
										else Acts.Night,
									Shapes.raster
								)
							end)
						end
				end, function()
					return size
				end, function()
					return "can"
				end, { Name = "Glass" }),
				function()
					local how = is()
					if how ~= "free" and how ~= "sewn" then
						return nil
					end
					return Live.Untrack(function()
						local scale = Make("UIScale", {})
						if how == "free" then
							Live.Effect(function()
								local time = math.random() * 2
								scale.Scale = 1
								if Env.moving() then
									Live.Cleanup(Motion.run(function(dt)
										time += dt
										scale.Scale = 1 + 0.12 * math.sin(time * 5.2)
										return true
									end))
								end
							end)
						end
						return Make("Frame", {
							Name = "Fly",
							BackgroundTransparency = 1,
							AnchorPoint = CENTRE,
							Position = if how == "free" then UDim2.fromScale(0.5, 0.6) else MIDDLE,
							Size = UDim2.fromOffset(size, size),
							ZIndex = 2,
							Children = {
								Kit.Bead({
									Size = math.floor(size * (if how == "free" then 0.56 else 0.7)),
									Free = how == "free",
									AnchorPoint = CENTRE,
									Position = MIDDLE,
								}),
								if how == "free" and size > 24
									then Make("Frame", {
										Name = "Rays",
										BackgroundTransparency = 1,
										AnchorPoint = CENTRE,
										Position = MIDDLE,
										Size = UDim2.fromOffset(
											math.floor(size * 1.3),
											math.floor(size * 1.3)
										),
										ZIndex = 2,
										Children = {
											felt(function(): (string?, any)
												return "rays",
													function()
														return keep("rays", function()
															return Forms.icon(
																Acts.Draw.rays,
																Acts.Glow,
																Shapes.raster
															)
														end)
													end
											end, function()
												return math.floor(size * 1.3)
											end, function()
												return "can"
											end, { Name = "Felt" }),
										},
									})
									else nil,
								scale,
							},
						})
					end)
				end,
			},
		})
	)
end

-- A cloud of wool, whatever the stuff of the page is. Size = its width; it is as high as wide, most of it empty.
-- Dye = { bottom, middle, top }: what it is soaked in; Empty: only a breath of it. Both may be Live.
function Kit.Cloud(props: any): any
	local size = props.Size or 90
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Cloud",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				cloth(function()
					return "wool" .. size,
						function()
							local body = iconForm("cloud", "page", Stuffs.ById.fluff)
							return Shape.mask(body.cover, body.side, size)
						end
				end, function()
					return { kind = "cut", tone = "page", lift = 0.8, seed = 3 }
				end, {
					Name = "Cloth",
					ImageTransparency = function()
						return if read(props.Empty) then 0.5 else 0
					end,
					Children = {
						function()
							local dye = read(props.Dye)
							if not dye then
								return nil
							end
							return Make("UIGradient", {
								Rotation = 90,
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, dye[3]),
									ColorSequenceKeypoint.new(0.3, dye[3]),
									ColorSequenceKeypoint.new(0.5, dye[2]),
									ColorSequenceKeypoint.new(0.7, dye[1]),
									ColorSequenceKeypoint.new(1, dye[1]),
								}),
							})
						end,
					},
				}, "fluff"),
			},
		})
	)
end

-- ─── Small things ────────────────────────────────────────────────────────────────────

-- A light. Free: it shines. Not free: it is gold, sewn on. Hollow: its place.
function Kit.Bead(props: any): any
	local size = props.Size or 12
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Bead",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				painted(function()
					local how = if read(props.Dark)
						then "dark"
						elseif read(props.Hollow) then "hollow"
						elseif read(props.Free) == false then "gold"
						else "free"
					return {
						key = "bead" .. size .. how,
						air = size * 0.55,
						paint = function(density: number)
							return Painter.bead(size, {
								glow = if how == "free" then 1 else 0,
								hollow = how == "hollow",
								dark = how == "dark",
							}, density)
						end,
					}
				end),
			},
		})
	)
end

-- Light alone. Halo: a sun of stitches, Size across. Light: the tip of a finger, Size long, its tip at Position.
local function light(kind: string, props: any): any
	local size = props.Size or 60
	local wide = if kind == "finger" then size * 0.44 else size
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Light",
			BackgroundTransparency = 1,
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
			Size = UDim2.fromOffset(wide, size),
			Children = {
				painted(function()
					return {
						key = "light" .. kind .. size,
						air = 10,
						paint = function(density: number)
							return Painter.light(size, { kind = kind }, density)
						end,
					}
				end, { Name = "Glow" }),
			},
		})
	)
end

function Kit.Halo(props: any): any
	return light("halo", props)
end

function Kit.Light(props: any): any
	return light("finger", props)
end

-- 0 = there, 1 = gone. For a Halo and a Light.
function Kit.Fade(gui: any, gone: number)
	local glow = gui:FindFirstChild("Glow")
	if glow then
		glow.ImageTransparency = gone
	end
end

-- A dressmaker's pin: here. Its point is at the lower middle: AnchorPoint (0.5, 1).
function Kit.Pin(props: any): any
	local size = props.Size or 34
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Pin",
			BackgroundTransparency = 1,
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(size / 2, size),
			Children = {
				painted(function()
					local colour = read(props.Colour) or Kit.Stuff().main.base
					return {
						key = "pin" .. size .. hex(colour),
						air = 3,
						paint = function(density: number)
							return Painter.steel(size, { head = colour }, density)
						end,
					}
				end),
			},
		})
	)
end

function Kit.Needle(props: any): any
	local size = props.Size or 20
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Needle",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, 6),
			Children = {
				painted(function()
					return {
						key = "needle" .. size,
						air = 3,
						paint = function(density: number)
							return Painter.steel(size, {}, density)
						end,
					}
				end),
			},
		})
	)
end

-- A small flag on a thread.
-- A corner that holds a photo; Which = 1 upper left, clockwise.
function Kit.Corner(props: any): any
	local size, which = props.Size or 56, props.Which or 1
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Corner",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				cloth(function()
					return "corner" .. size .. "," .. which,
						function()
							return Shape.corner(size, which)
						end
				end, function()
					return { tone = read(props.Tone) or "main", kind = "tag", inset = 5 }
				end, { Name = "Cloth" }),
			},
		})
	)
end

function Kit.Pennant(props: any): any
	local wide, high = rounds(props.Width or 48), rounds(props.Height or 58)
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Pennant",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(wide, high),
			Children = {
				cloth(function()
					return "pennant" .. wide .. "," .. high,
						function()
							return Shape.pennant(wide, high)
						end
				end, function()
					return { tone = read(props.Tone) or "bit", kind = "tag", inset = 4.5 }
				end, { Name = "Cloth", ZIndex = 0 }),
				props.Children,
			},
		})
	)
end

local function wave(long: number, swing: number, middle: number): { number }
	local points = {}
	for i = 0, math.ceil(long / 2) do
		local x = math.min(long, i * 2)
		table.insert(points, x)
		table.insert(points, middle + math.sin(x * 0.075) * swing)
	end
	return points
end

--[[
	Progress: the seam is drawn in chalk first, then sewn, and the needle sits where the hand is now. The thread runs after
	its value; a jump back is there at once.
]]
function Kit.Thread(props: any): any
	local wide = props.Width or 160
	local high = 16
	local function seam(chalk: boolean): any
		return cloth(function()
			return "wave" .. wide,
				function()
					return Shape.line(wave(wide, 1.3, high / 2), wide, high)
				end
		end, function()
			local stuff = Kit.Stuff()
			return {
				kind = "thread",
				chalk = chalk,
				pitch = 9,
				thread = if props.Colour then read(props.Colour) else stuff[read(props.On) or "page"].thread,
			}
		end)
	end
	local far = Motion.follow(function()
		return math.clamp(read(props.Value) or 0, 0, 1)
	end, { speed = 1.6, damping = 0.9 })
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Thread",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(wide, high),
			Children = {
				seam(true),
				Make("Frame", {
					Name = "Sewn",
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.fromOffset(-2, -4),
					Size = function()
						return UDim2.fromOffset(far() * wide + 2, high + 8)
					end,
					Children = {
						Make("Frame", {
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(2, 4),
							Children = { seam(false) },
						}),
					},
				}),
				props.Needle ~= false and Kit.Needle({
					Visible = function()
						return far() < 0.999
					end,
					Position = function()
						local x = far() * wide
						return UDim2.fromOffset(x - 2, high / 2 + math.sin(x * 0.075) * 1.3 - 3)
					end,
					Rotation = -9,
				}) or nil,
			},
		})
	)
end

--[[
	A seam from one place to another inside its parent (points, Vector2), bent sideways by Bend points: what belongs
	together. Sewn (Live): thread; otherwise chalk.
]]
function Kit.Line(props: any): any
	local from, to, bend = props.From, props.To, props.Bend or 0
	local low = Vector2.new(math.min(from.X, to.X), math.min(from.Y, to.Y)) - Vector2.one * math.abs(bend)
	local size = Vector2.new(math.abs(from.X - to.X), math.abs(from.Y - to.Y))
		+ Vector2.one * math.abs(bend) * 2
	local way = to - from
	local side = Vector2.new(-way.Y, way.X).Unit * bend
	local points = {}
	local steps = math.max(3, math.ceil(way.Magnitude / 2))
	for i = 0, steps do
		local u = i / steps
		local p = from + way * u + side * (4 * u * (1 - u)) - low
		table.insert(points, p.X)
		table.insert(points, p.Y)
	end
	local art = cloth(function()
		return string.format("line%d,%d,%d,%d,%d", way.X, way.Y, bend, from.X - low.X, from.Y - low.Y),
			function()
				return Shape.line(points, size.X, size.Y)
			end
	end, function()
		return {
			kind = "thread",
			chalk = not read(props.Sewn),
			pitch = props.Pitch or 8,
			thread = if props.Colour then read(props.Colour) else nil,
			tone = "page",
		}
	end)
	return Make("Frame", {
		Name = props.Name or "Line",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(low.X, low.Y),
		Size = UDim2.fromOffset(size.X, size.Y),
		ZIndex = props.ZIndex,
		Children = { art },
	})
end

--[[
	A seam that is sewn once around something round, from the top: how much of a breath is back. One picture, and the part
	not sewn yet hidden in two halves. Never inside something that turns: a turned frame does not clip.
]]
function Kit.Ring(props: any): any
	local size = props.Size or 64
	local function half(name: string, right: boolean): any
		local art = cloth(function()
			return "ring" .. size, function()
				return Shape.disc(size)
			end
		end, function()
			return { kind = "thread", tone = "page", inset = 0, pitch = 7, thread = GOLD }
		end, { Name = "Seam" })
		local turn = Make("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.501, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = function()
				local value = math.clamp(read(props.Value) or 0, 0, 1)
				return if right then math.min(value, 0.5) * 360 else math.max(value, 0.5) * 360
			end,
			Parent = art,
		})
		assert(turn, "no gradient")
		local wide = size / 2 + AIR
		return Make("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromOffset(if right then size / 2 else -AIR, -AIR),
			Size = UDim2.fromOffset(wide, size + AIR * 2),
			Children = {
				Make("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(if right then -size / 2 else AIR, AIR),
					Size = UDim2.fromOffset(size, size),
					Children = { art },
				}),
			},
		})
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Ring",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = { half("Right", true), half("Left", false) },
		})
	)
end

-- ─── Buttons ─────────────────────────────────────────────────────────────────────────

local hands: { [any]: (boolean) -> () } = {}
local pulls: { [any]: (boolean) -> () } = {}

--[[
	What is pressed. build(on, state) -> root TextButton, art: art is what moves. It is sewn on a little loose: it dips under
	the finger, tilts towards the place that was touched and swings back when it is let go. It answers in the frame of the
	touch and acts when the finger lifts.
]]
function Kit.Pressable(props: any, build: (any) -> (any, any)): any
	local root, art
	local down, hover = false, false
	local breath, tilt = 1, 0
	local lean, sway = 0, 0
	local scale: any
	local turn, held = 0, false -- Hold
	local kept = false -- "tap, do not hold": the first tap goes down, the next one lets go
	local function taps(): boolean
		local Taps = Env.Prefs and Env.Prefs.Taps
		return props.Down ~= nil and props.Up ~= nil and Taps ~= nil and Env.peek(Taps) == true
	end

	local function off(): any
		return read(props.Off) or false
	end
	local depth = Motion.spring(0, 5.5, 0.38, function(p)
		lean = p
		if art then
			art.Position = UDim2.new(0.5, 0, 0.5, p * 2.5)
			scale.Scale = (1 - p * 0.07) * breath * (if hover then 1.04 else 1)
		end
	end)
	local swing = Motion.spring(0, 4, 0.16, function(degrees)
		sway = degrees
		if art then
			art.Rotation = degrees + tilt
		end
	end)
	local function look()
		art.Rotation = sway + tilt
		scale.Scale = (1 - lean * 0.07) * breath * (if hover then 1.04 else 1)
	end

	local function begin(input: any?)
		if down then
			return
		end
		down = true
		Env.Origin = { gui = root, at = os.clock() }
		depth:Jump(0.8)
		depth:To(1)
		if off() then
			Env.sound("error")
			return
		end
		if input and root.AbsoluteSize.X > 0 then
			local side = (input.Position.X - root.AbsolutePosition.X) / root.AbsoluteSize.X * 2 - 1
			swing:Kick(math.clamp(side, -1, 1) * 70)
		end
		Env.sound(props.Sound or "press", { pitch = props.Pitch })
		Env.buzz(if props.Heavy then "medium" else "light")
		if props.Down and not kept then
			props.Down(root)
		end
		if props.Hold then
			turn += 1
			local mine = turn
			held = false
			Motion.after(0.45, function()
				if down and mine == turn then
					held = true
					Env.buzz("medium")
					props.Hold(root)
				end
			end)
		end
	end
	local function finish()
		if not down then
			return
		end
		down = false
		depth:To(0)
		depth:Kick(-5)
		kept = not kept and taps()
		if props.Up and not kept then
			props.Up(root)
		end
	end
	local function act()
		if held then
			held = false
			return
		end
		Env.Origin = { gui = root, at = os.clock() }
		local why = off()
		if why then
			swing:Kick(150)
			if why ~= true then
				Kit.Tip(root, why)
			end
			if props.No then
				props.No(root)
			end
		elseif props.Do then
			props.Do(root)
		end
	end
	local function presses(input: InputObject): boolean
		local kind = input.UserInputType
		return kind == Enum.UserInputType.Touch
			or kind == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.ButtonA
			or input.KeyCode == Enum.KeyCode.Return
	end

	root, art = build({
		InputBegan = function(input: InputObject)
			if presses(input) then
				local kind = input.UserInputType
				-- a finger or a mouse has a place, a key has none
				begin(
					if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1
						then input
						else nil
				)
			end
		end,
		InputEnded = function(input: InputObject)
			if presses(input) then
				finish()
			end
		end,
		MouseEnter = function()
			hover = true
			look()
		end,
		MouseLeave = function()
			hover = false
			look()
			finish()
		end,
		Activated = act,
	})
	scale = Make("UIScale", { Parent = art })
	hands[root] = function(on: boolean)
		if on then
			begin()
		elseif down then
			finish()
			act()
		end
	end
	pulls[root] = function(on: boolean)
		if props.Pulled then
			props.Pulled(on)
		end
		if on then
			swing:Kick(160)
			Env.sound("press", { pitch = 0.8 })
		end
	end
	Live.Cleanup(function()
		hands[root], pulls[root] = nil, nil
		if (down or kept) and props.Up then
			props.Up(root)
		end
	end)
	-- something new behind it: it swings once on its threads, no red dot
	if props.New ~= nil then
		Live.Effect(function()
			if read(props.New) and Env.moving() then
				swing:Kick(200)
			end
		end)
	end
	-- "press me next": it breathes on the beat
	if props.Wants ~= nil then
		Live.Effect(function()
			if read(props.Wants) == true and not off() and Env.moving() then
				Motion.run(function()
					local beat = Env.beat()
					breath = 1 + 0.07 * math.max(0, math.sin(beat * math.pi))
					tilt = 2.4 * math.sin(beat * math.pi / 2)
					look()
					return true
				end)
				Live.Cleanup(function()
					breath, tilt = 1, 0
					look()
				end)
			end
		end)
	end
	return root
end

function Kit.Press(gui: any, down: boolean)
	local hand = hands[gui]
	if hand then
		hand(down)
	end
end

-- Half out, not yet let go: the first B on a way out that costs something.
function Kit.Pull(gui: any, on: boolean)
	local pull = pulls[gui]
	if pull then
		pull(on)
	end
end

-- Which button a pad or the keys stand on: a loop of thread around it, not Roblox's blue frame.
local function chosen(): any
	return Env.ClothRing
end

-- Only the button itself, without a finger on it: for what moves one (Choice).
function Kit.Disc(props: any): any
	local size = props.Size or 34
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Disc",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				cloth(function()
					return "disc" .. size .. "," .. size, function()
						return Shape.disc(size)
					end
				end, function()
					return { tone = read(props.Tone) or "main", kind = "button" }
				end, { Name = "Cloth" }),
				props.Children,
			},
		})
	)
end

function Kit.Button(props: any): any
	local long = props.Text ~= nil
	local high = props.Size or (if long then 46 else 56)
	assert(
		type(high) == "number",
		"Kit.Button: Size is one number, the height; Width is for buttons with words"
	)
	local tone = function(): string
		return if read(props.Off) then "no" else read(props.Tone) or (if long then "main" else "soft")
	end
	local tall = math.floor(high * 0.31)
	local lead = if long and (props.Icon or props.Form) then high * 0.72 else 0
	local wide = if long then props.Width or 160 else high
	local target = math.max(TOUCH, high)
	return Kit.Pressable(props, function(on)
		local art = Make("Frame", {
			Name = "Art",
			BackgroundColor3 = function()
				return Kit.Stuff()[tone()].base
			end,
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Size = UDim2.fromOffset(wide, high),
			Children = { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) },
		})
		local skin = cloth(function()
			return (if long then "toggle" else "disc") .. wide .. "," .. high,
				function()
					return if long then Shape.toggle(wide, high) else Shape.disc(high)
				end
		end, function()
			return { tone = tone(), kind = "button" }
		end, { Name = "Cloth", ZIndex = 0 })
		patient(skin, function()
			return true
		end, function(painted, there)
			art.BackgroundTransparency = if painted then 1 else 0
			art.Visible = there -- the drawing does not lie on nothing either
			Loom.waits[art] = if there then nil else true
		end)
		local inside = {}
		if props.Icon then
			table.insert(
				inside,
				Kit.Icon(props.Icon, {
					Size = if long then high * 0.62 else high * 0.66,
					On = tone,
					AnchorPoint = CENTRE,
					Position = if long then UDim2.new(0, 14 + lead * 0.5, 0.5, 0) else MIDDLE,
					ZIndex = 2,
				})
			)
		end
		if long then
			table.insert(
				inside,
				Kit.Letters({
					Text = props.Text,
					Raw = props.Raw,
					Tall = tall,
					On = tone,
					Most = wide - 36 - lead,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0.5, lead * 0.5, 0.5, 0),
					ZIndex = 2,
				})
			)
		end
		Make.adopt(art, { skin, inside, props.Children })
		local root = Make(
			"TextButton",
			place(props, {
				Name = props.Name or "Button",
				Size = UDim2.fromOffset(math.max(wide, target), target),
				Text = "",
				SelectionImageObject = chosen(),
				On = on,
				Children = {
					art,
					props.Fill and Kit.Ring({
						Size = high + 6,
						Value = props.Fill,
						AnchorPoint = CENTRE,
						Position = MIDDLE,
						ZIndex = 2,
						Visible = function()
							return (read(props.Fill) or 1) < 1
						end,
					}),
				},
			})
		)
		return root, art
	end)
end

-- ─── A few words at a thing of the screen ────────────────────────────────────────────

local endTip: (() -> ())? = nil

function Kit.Tip(gui: any, text: any)
	if endTip then
		endTip()
	end
	local layer = Kit.Layer or Env.Layer.Top
	local scale = layer:FindFirstChildWhichIsA("UIScale")
	local s = if scale then scale.Scale else 1
	local at = (gui.AbsolutePosition - layer.AbsolutePosition + Vector2.new(gui.AbsoluteSize.X / 2, 0)) / s
	local whole = layer.AbsoluteSize / s
	local destroy
	destroy = Make.mount(layer, function()
		local label = Kit.Label({
			Name = "Tip",
			Text = text,
			Most = whole.X - 40,
			ZIndex = 40,
			AnchorPoint = Vector2.new(0.5, 1),
		})
		local half = label.Size.X.Offset / 2 + 8
		local x = math.clamp(at.X, half, math.max(half, whole.X - half))
		local y = if at.Y < 60 then at.Y + gui.AbsoluteSize.Y / s + 44 else at.Y - 6
		local spring = Motion.spring(0, 3.4, 0.5, function(p)
			label.Position = UDim2.fromOffset(x, y + (1 - p) * 14)
			label.Rotation = (1 - p) * -7
		end)
		spring:To(1)
		return label
	end)
	local function stop()
		if endTip == stop then
			endTip = nil
		end
		destroy()
	end
	endTip = stop
	Motion.after(2, function()
		if endTip == stop then
			stop()
		end
	end)
end

-- ─── Pictures and pages ──────────────────────────────────────────────────────────────

--[[
	An embroidery hoop with a living critter in it. Costs a body in a ViewportFrame: a few on a page, never a grid of them
	(there Kit.Outline). Still = true: the felt piece instead of the critter, in the same hoop. Bare = true: no hoop.
]]
function Kit.Picture(props: any): any
	local size = props.Size or 96
	local ring = if props.Bare then 0 else size * 0.075
	local hoop = not props.Bare
			and painted(function()
				local stuff = Kit.Stuff()
				return {
					key = "hoop" .. size .. stuff.id,
					air = AIR,
					paint = function(density: number, pause: any)
						return Painter.hoop(size, { stuff = stuff }, density, pause)
					end,
				}
			end, { Name = "Hoop", ZIndex = 0 })
		or nil
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Picture",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				hoop,
				function()
					local line, form = read(props.Line), read(props.Form) or 1
					if not line then
						return nil
					end
					local inner = size - ring * 2.6
					local critter
					if props.Still or not ctx.Critters then
						critter = Kit.Outline({
							Line = line,
							Form = form,
							Size = rounds(inner * 0.8),
							State = props.State,
							AnchorPoint = CENTRE,
							Position = MIDDLE,
						})
					else
						critter = ctx.Critters.Portrait(line, form, {
							coat = props.Coat,
							stuff = props.Stuff,
							rank = props.Rank,
							outfit = props.Outfit,
							act = props.Act,
							turn = props.Turn,
							zoom = props.Zoom,
						})
						critter.AnchorPoint = CENTRE
						critter.Position = MIDDLE
						critter.Size = UDim2.fromOffset(inner, inner)
						Live.Cleanup(function()
							critter:Destroy()
						end)
					end
					critter.ZIndex = 2
					return critter
				end,
			},
		})
	)
end

--[[
	A page of the cloth book. Its title is sewn at the top; a ribbon hangs out at the upper right corner: a tap on it, B or
	Escape closes the page, on every page of the game at the same place. Children lie below the title, inside the seam.
]]
function Kit.Page(props: any): any
	local wide, high = props.Width or 480, props.Height or 270
	local head = if props.Title then 48 else 18
	return Kit.Patch(place(props, {
		Name = props.Name or "Page",
		Size = UDim2.fromOffset(wide, high),
		Round = 20,
		Seed = props.Seed or 3,
		Active = true,
		Children = {
			props.Title and Kit.Letters({
				Name = "Title",
				Text = props.Title,
				Raw = props.Raw,
				Tall = 20,
				Most = wide - 130,
				Colour = function()
					local stuff = Kit.Stuff()
					return stuff.page.text:Lerp(stuff.main.base, if stuff.edge == "ink" then 0 else 0.35)
				end,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(24, 30),
			}) or nil,
			Make("Frame", {
				Name = "Inside",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(20, head),
				Size = UDim2.fromOffset(wide - 40, high - head - 18),
				Children = props.Children,
			}),
			props.Close and Kit.Ribbon({
				Do = props.Close,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(1, -42, 0, -8),
				ZIndex = 9,
			}) or nil,
		},
	}))
end

-- A piece of cloth one taps, with something on it, instead of the card of the old kit. { Size (UDim2 in points), Do, Kind = "main"? (or a function),
-- Badge = fn() -> text?, Pad = 0, Children, .. }
function Kit.Card(props: any): any
	return Kit.Pressable(props, function(on)
		local pad, badge = props.Pad or 0, props.Badge
		local function tone(): string
			return if read(props.Kind) == "main" then "main" else "page"
		end
		local art = Kit.Patch({
			Name = "Art",
			Tone = tone,
			Round = 14,
			Seed = props.Seed,
			Size = props.Size,
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Children = {
				Make("Frame", {
					Name = "Inside",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(pad, pad),
					Size = UDim2.new(1, -2 * pad, 1, -2 * pad),
					ZIndex = 2,
					Children = props.Children,
				}),
				if badge
					then Kit.Letters({
						Text = function()
							return tostring(read(badge) or "")
						end,
						Raw = true,
						Tall = 12,
						On = tone,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -8, 1, -7),
						ZIndex = 3,
					})
					else nil,
			},
		})
		return Make(
			"TextButton",
			place(props, {
				Name = props.Name or "Card",
				Size = props.Size,
				Text = "",
				SelectionImageObject = chosen(),
				On = on,
				Children = { art },
			})
		),
			art
	end)
end

function Kit.Ribbon(given: any): any
	local props = table.clone(given)
	local out = Live.Value(0)
	props.Pulled = function(on: boolean)
		out(if on then 1 else 0)
	end
	return Kit.Pressable(props, function(on)
		local art = Make("Frame", {
			Name = "Art",
			BackgroundTransparency = 1,
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Size = UDim2.fromOffset(30, 58),
			Children = Make("Frame", {
				Name = "Hangs",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = function()
					return UDim2.fromOffset(0, 20 * math.max(read(props.Pull) or 0, out()))
				end,
				Children = {
					painted(function()
						local stuff = Kit.Stuff()
						return {
							key = "ribbon" .. stuff.id,
							air = AIR,
							paint = function(density: number, pause: any)
								return Painter.paint(Shape.ribbon(30, 58), {
									stuff = stuff,
									tone = "main",
									kind = "tag",
									inset = 3.4,
								}, density, pause)
							end,
						}
					end, { Name = "Cloth" }),
					Kit.Icon(props.Icon or "cross", {
						Size = 20,
						On = "main",
						AnchorPoint = CENTRE,
						Position = UDim2.new(0.5, 0, 0.5, 3),
						ZIndex = 2,
					}),
				},
			}),
		})
		return Make(
			"TextButton",
			place(props, {
				Name = props.Name or "Close",
				Size = UDim2.fromOffset(TOUCH + 4, 66),
				SelectionImageObject = chosen(),
				On = on,
				Children = { art },
			})
		),
			art
	end)
end

-- The quilt of all lands, small: nine scraps in one piece. colours[row * 3 + column + 1]
function Kit.Quilt(props: any): any
	local size = props.Size or 52
	local colours = props.Colours or {}
	if #colours == 0 then -- the nine lands themselves
		for i, row in Stuffs.List do
			colours[i] = row.main.base
		end
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Quilt",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				cloth(function()
					return "quilt" .. size, function()
						return Shape.rect(size, size, 9, 4)
					end
				end, function()
					local cells = table.create(144, 0)
					for i = 0, 143 do
						cells[i + 1] = i // 12 // 4 * 3 + i % 12 // 4 + 1
					end
					return {
						kind = "cut",
						tone = "page",
						inset = 3,
						lift = 0.9,
						picture = { side = 12, cells = cells, colours = colours },
					}
				end, { Name = "Cloth", ZIndex = 0 }),
				props.Children,
			},
		})
	)
end

-- ─── The ladder ──────────────────────────────────────────────────────────────────────

local ladder: any = nil

local function ladders(): any
	ladder = ladder
		or (require(script.Ladder) :: any)(
			Kit,
			Live,
			Make,
			Env,
			require(ReplicatedStorage.Content.Big),
			Motion
		)
	return ladder
end

function Kit.Ladder(props: any): any
	return ladders().build(props)
end

function Kit.Loved(size: number?)
	ladders().loved(size)
end

function Kit.Lit(size: number)
	ladders().lit(size)
end

-- { icon, pool } | nil: what would fill the one dark hole of the ladder (shared/Fits)
function Kit.Fits(one: any)
	ladders().fits(one)
end

-- May the ladder fold to the body she is (at home, nothing going on)? And: a size was asked for, open it.
function Kit.Fold(on: boolean)
	ladders().fold(on)
end

function Kit.Stir()
	ladders().poke()
end

function Kit.Team(props: any): any
	local Big = require(ReplicatedStorage.Content.Big)
	return (require(script.Team) :: any).build(Kit, { Live = Live, Make = Make, Env = Env, Big = Big }, props)
end

local choice: any = nil
for _, name in { "Slide", "Switch", "Pick" } do
	(Kit :: any)[name] = function(props: any): any
		choice = choice or (require(script.Choice) :: any)(Kit, Live, Make, Env, Motion, place)
		return choice[name](props)
	end
end

-- ─── Start ───────────────────────────────────────────────────────────────────────────

function Kit.Attach(context: any)
	ctx = context
	LINES = ReplicatedStorage.Systems.Hud:FindFirstChild("Outlines")
	ctx:OnStep(function()
		Loom.step()
	end, { name = "Hud.Loom" })
	local GuiService = game:GetService("GuiService")
	local function large()
		local ok, want = pcall(function()
			return (GuiService :: any).PreferredTextSize.Value
		end)
		Kit.Large(ok and LARGE[want] or 1)
	end
	pcall(function()
		GuiService:GetPropertyChangedSignal("PreferredTextSize" :: any):Connect(large)
	end)
	large()
	-- The thread around what the pad stands on: one for all, Roblox moves it.
	Env.ClothRing = Make("Frame", {
		Name = "Chosen",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 10, 1, 10),
		Position = UDim2.fromOffset(-5, -5),
		Children = {
			Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Make("UIStroke", {
				Color = Color3.fromRGB(255, 214, 92),
				Thickness = 3.5,
			}),
		},
	})
end

-- scale = points to pixels of the layer the kit lies on; small screens have more real pixels than they say
Kit.Screen = Vector2.new(568, 320) -- in points
function Kit.Fit(screen: Vector2, scale: number)
	Kit.Screen = screen / scale
	local want = if screen.X < 1000 then math.max(2, scale * 1.6) else scale * 1.1
	Kit.Density(math.clamp(math.ceil(want * 4) / 4, 1, 2.5))
end

return Kit
