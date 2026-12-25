--[[
	Hud: everything on the screen while playing, in one place, so nothing overlaps and everything can step aside.

		local remove = Hud:Add{ id = "jar", slot = "topLeft", order = 1, modes = { "ranch" }, build = function() return ... end }
		Hud:Mode("flight")          ranch flight show off: what does not belong to the mode slides out
		Hud:Aside("hatch", true)    everything steps aside as long as somebody asks for it, whatever the mode
		Hud.Current()               the mode (Live)
		Hud:Find("jar")             the control, for things that fly into it
		Hud:Only("opening", { "jump" })   nothing but these, in the modes they have; nil gives the rest back. Keys leave the
		                                  things of the world alone meanwhile (Touch), but for those named here
		Hud.Wants("jump") -> boolean       is this one named by everybody who asked for Only?

	Slots: topLeft top topRight left right bottomLeft bottom bottomRight. The corner under the thumb puts its first
	control into the corner, the second beside it, the third above. For left-handed players left and right change
	places, except on the top edge. topRight and what stands on the right are one column. In a column what is not to be
	seen takes no room, and none comes down onto the thumb: where it would touch, the next column begins beside it.

	The controls of the two screens every flight has:
		Hud.Height{ Metres = live, From = live, To = live, Icon = "flag" }     the climb, big, in the middle on top
		Hud.Chain{ Value = live, Goal = 10 }                                    rings in a row
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)
local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local Blocks = require(script.Parent.Blocks)
local Env = require(script.Parent.Env)
local Label = require(script.Parent.Label)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Say = require(script.Parent.Say)
local Skins = require(script.Parent.Skins)
local Sticker = require(script.Parent.Sticker)

local Hud = { Now = Live.Value("ranch") } :: any
Hud.Current = Hud.Now

local CENTRE = Vector2.new(0.5, 0.5)
local SWAP = { left = "right", right = "left", bottomLeft = "bottomRight", bottomRight = "bottomLeft" }
local NAME = 14 -- so far the name of a round button hangs under it
local TOP = 62 -- what Roblox's own bar keeps on the left

-- anchor, and which way things slide out
local SLOTS = {
	topLeft = { anchor = Vector2.new(0, 0), out = Vector2.new(0, -110), across = true },
	top = { anchor = Vector2.new(0.5, 0), out = Vector2.new(0, -140) },
	topRight = { anchor = Vector2.new(1, 0), out = Vector2.new(0, -110) },
	left = { anchor = Vector2.new(0, 0), out = Vector2.new(-130, 0) },
	right = { anchor = Vector2.new(1, 0), out = Vector2.new(130, 0) },
	bottomLeft = { anchor = Vector2.new(0, 1), out = Vector2.new(0, 210), thumb = true },
	bottom = { anchor = Vector2.new(0.5, 1), out = Vector2.new(0, 150) },
	bottomRight = { anchor = Vector2.new(1, 1), out = Vector2.new(0, 210), thumb = true },
}

local items: { [string]: any } = {}
local aside: { [string]: boolean } = {}
local only: { [string]: { string } } = {}
local layer: any = nil
local arrange: () -> ()

-- How much bigger everything is on a bigger screen.
function Hud.scale(size: Vector2): number
	return math.clamp(math.min(size.Y / 320, size.X / 568) ^ 0.42, 0.85, 2.2)
end

function Hud.Wants(id: string): boolean
	for _, ids in only do
		if not table.find(ids, id) then
			return false
		end
	end
	return true
end

local function visible(item: any, mode: string): boolean
	return Hud.Wants(item.id)
		and mode ~= "off"
		and next(aside) == nil
		and (item.modes == nil or table.find(item.modes, mode) ~= nil)
end

local function slotOf(item: any): string
	local left = Env.Prefs and Env.peek(Env.Prefs.LeftHanded)
	return if left then SWAP[item.slot] or item.slot else item.slot
end

local function build(item: any)
	item.destroy = Make.mount(nil, function()
		item.holder = Make("Frame", { Name = "Hud_" .. item.id, BackgroundTransparency = 1, Parent = layer })
		item.spring = Motion.spring(1, 2.6, 0.62, function(out)
			item.out = out
			local at = item.at
			if at then
				local way = SLOTS[slotOf(item)].out * out
				item.holder.Position = at + UDim2.fromOffset(way.X, way.Y)
			end
			item.holder.Visible = out < 0.985
		end)
		item.root = item.build()
		item.root.Parent = item.holder
		for _, what in { "AbsoluteSize", "Visible" } do
			item.root:GetPropertyChangedSignal(what):Connect(function()
				arrange()
			end)
		end
	end)
end

local function sizeOf(item: any): Vector2
	local size = item.root.Size
	if size.X.Scale == 0 and size.Y.Scale == 0 and item.root.AutomaticSize == Enum.AutomaticSize.None then
		return Vector2.new(size.X.Offset, size.Y.Offset)
	end
	return item.root.AbsoluteSize / math.max(0.01, layer.UIScale.Scale)
end

-- What lies under a thumb comes first: the columns go round it.
local ORDER = { "bottomLeft", "bottomRight", "bottom", "top", "topLeft", "topRight", "left", "right" }
local COLUMN = { topRight = true, left = true, right = true }

function arrange()
	if not layer then
		return
	end
	local mode = Hud.Now()
	local scale = layer.UIScale.Scale
	local whole = layer.AbsoluteSize / scale
	local margin = math.clamp(whole.Y * 0.03, 10, 22)
	local bar = Env.topbar()
	local slots: { [string]: { any } } = {}
	for _, item in items do
		if item.root and visible(item, mode) then
			local slot = slotOf(item)
			slots[slot] = slots[slot] or {}
			table.insert(slots[slot], item)
		end
	end

	-- Under the thumbs, as seen from its own edge: x from and to, and how high it reaches.
	local under: { [string]: { any } } = { left = {}, right = {} }
	-- Where the column of a side goes on: x from the edge, y from the top, and how wide it is so far.
	local columns: { [string]: any } = {}
	local function stack(side: string, size: Vector2, top: number): (number, number)
		local column = columns[side] or { x = margin, y = 0, wide = 0 }
		columns[side] = column
		local function fits(): boolean
			local low = whole.Y - margin
			for _, one in under[side] do
				if column.x < one.to + 6 and column.x + size.X > one.from - 6 then
					low = math.min(low, whole.Y - one.high - 4)
				end
			end
			return math.max(top, column.y) + size.Y + NAME <= low
		end
		while not fits() and column.x + size.X < whole.X * 0.6 do
			column.x += if column.wide > 0 then column.wide + 14 else 14
			column.y, column.wide = 0, 0
		end
		local y = math.max(top, column.y)
		column.y = y + size.Y + 9
		column.wide = math.max(column.wide, size.X)
		return column.x, y
	end

	for _, name in ORDER do
		local list = slots[name] or {}
		table.sort(list, function(a, b)
			return if a.order ~= b.order then a.order < b.order else a.id < b.id
		end)
		local slot = SLOTS[name]
		local anchor = slot.anchor
		local along = 0
		local first: Vector2? = nil
		for index, item in list do
			local size = sizeOf(item)
			local seen = item.root.Visible and size.X > 0 and size.Y > 0
			local x, y
			if slot.thumb then
				-- The corner, beside it, above both: where a thumb goes without the hand moving.
				first = first or size
				local corner = first :: Vector2
				if index == 1 then
					x, y = 0, 0
				elseif index == 2 then
					x, y = corner.X + 14, 0
				else
					x, y = (corner.X + 14) * (0.5 + (index - 3)), corner.Y + 12
				end
				x, y = margin + x, margin + y
				if seen then
					table.insert(
						under[if anchor.X == 0 then "left" else "right"],
						{ from = x, to = x + size.X, high = y + size.Y }
					)
				end
			elseif slot.across then
				x, y = math.max(margin, bar.Min.X / scale + 6) + along, 8
				along += size.X + 10
			elseif anchor.Y == 1 then
				x, y = if anchor.X == 0.5 then 0 else margin, margin + along
				along += size.Y + 8
			elseif COLUMN[name] then
				local top = if name == "topRight" then 8 else math.max(TOP, bar.Height / scale + 6)
				if seen then
					x, y = stack(if anchor.X == 0 then "left" else "right", size, top)
				else
					x, y = margin, top
				end
			else
				x, y = 0, 8 + along
				along += size.Y + 9
			end
			item.at = UDim2.new(
				anchor.X,
				if anchor.X == 1 then -x else x,
				anchor.Y,
				if anchor.Y == 1 then -y else y
			)
			item.holder.AnchorPoint = anchor
			item.holder.Size = UDim2.fromOffset(size.X, size.Y)
			local out = slot.out * (item.out or 0)
			item.holder.Position = item.at + UDim2.fromOffset(out.X, out.Y)
		end
	end
end

local function refresh()
	if not layer then
		return
	end
	local mode = Hud.Now()
	for _, item in items do
		local shown = visible(item, mode)
		if shown and not item.root then
			local ok, err = xpcall(build, Trace, item)
			if not ok then
				warn(string.format("[UI] the HUD part %s cannot be built: %s", item.id, tostring(err)))
				item.modes = {}
			end
		end
	end
	arrange()
	for _, item in items do
		if item.spring then
			local shown = visible(item, mode)
			item.spring.Body.Speed = if shown then 2.4 else 3.4
			item.spring.Body.Damping = if shown then 0.62 else 1
			item.spring:To(if shown then 0 else 1)
		end
	end
end

function Hud.Add(_, spec: any): () -> ()
	assert(type(spec) == "table" and type(spec.id) == "string", "UI.Hud:Add needs an id")
	assert(SLOTS[spec.slot], "UI.Hud:Add: there is no slot " .. tostring(spec.slot))
	assert(type(spec.build) == "function", "UI.Hud:Add needs build")
	assert(items[spec.id] == nil, "UI.Hud: added twice: " .. spec.id)
	local modes = spec.modes or { "ranch" }
	local item: any = {
		id = spec.id,
		slot = spec.slot,
		order = spec.order or 1,
		modes = if type(modes) == "string" then { modes } else modes,
		build = spec.build,
		out = 1,
	}
	items[spec.id] = item
	refresh()
	local function remove()
		if items[spec.id] == item then
			items[spec.id] = nil
			if item.destroy then
				item.destroy()
			end
			arrange()
		end
	end
	if Live.IsOwned() then
		Live.Cleanup(remove)
	end
	return remove
end

function Hud.Mode(_, mode: string)
	assert(
		mode == "ranch" or mode == "flight" or mode == "show" or mode == "off",
		"UI.Hud:Mode knows ranch, flight, show and off"
	)
	if Hud.Now() ~= mode then
		Hud.Now(mode)
		refresh()
	end
end

function Hud.Aside(_, who: string, on: boolean)
	local before = next(aside) ~= nil
	aside[who] = if on then true else nil
	if (next(aside) ~= nil) ~= before then
		refresh()
	end
end

function Hud.Only(_, who: string, ids: { string }?)
	if only[who] ~= ids then
		only[who] = ids
		refresh()
	end
end

function Hud.Find(_, id: string): any
	return items[id] and items[id].root
end

-- Called by init: `parent` is the scaled layer.
function Hud.attach(parent: any)
	layer = parent
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	Live.Effect(function()
		Env.Prefs.LeftHanded()
		Live.Untrack(function()
			arrange()
			return nil
		end)
	end)
	refresh()
end

-- ─── The climb ──────────────────────────────────────────────────────────────────────

local function metres(value: number): string
	local text = tostring(math.floor(value + 0.5))
	local comma = if Say.language() == "en" then "," else "."
	local grouped = string.gsub(string.reverse(text), "(%d%d%d)", "%1" .. comma)
	return (string.gsub(string.reverse(grouped), "^[,.]", ""))
end

function Hud.Height(props: any): any
	local share = Live.Map(function()
		local from, to = props.From and props.From() or 0, props.To and props.To() or nil
		return if to and to > from then math.clamp((props.Metres() - from) / (to - from), 0, 1) else 1
	end)
	local near = Live.Map(function()
		return share() > 0.86 and share() < 1
	end)
	local flag = Label.Icon(props.Icon or "flag", {
		Size = 34,
		AnchorPoint = Vector2.new(0.35, 0.8),
		Position = UDim2.new(1, 0, 0.5, 4),
		ZIndex = 5,
	})
	-- The next world is close: its flag cannot wait.
	Live.Effect(function()
		if near() and Env.moving() then
			Motion.run(function()
				local beat = Env.beat()
				flag.Rotation = math.sin(beat * math.pi * 2) * 11
				return true
			end)
			Live.Cleanup(function()
				flag.Rotation = 0
			end)
		end
	end)
	return Make("Frame", {
		Name = "Height",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(250, 82),
		Children = {
			Make("Frame", {
				Name = "Number",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 56),
				Children = {
					Make("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 5),
					}),
					Label.Text({
						Text = function()
							return metres(props.Metres())
						end,
						Raw = true,
						Style = "huge",
						Scale = 1.1,
						On = "sky",
						LayoutOrder = 1,
						Size = UDim2.fromScale(0, 1),
						AutomaticSize = Enum.AutomaticSize.X,
					}),
					Label.Text({
						Text = "m",
						Raw = true,
						Style = "title",
						On = "sky",
						LayoutOrder = 2,
						Size = UDim2.fromOffset(0, 42),
						Upright = Enum.TextYAlignment.Bottom,
						AutomaticSize = Enum.AutomaticSize.X,
					}),
				},
			}),
			props.To and Make("Frame", {
				Name = "Way",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(30, 58),
				Size = UDim2.new(1, -70, 0, 18),
				Children = { Blocks.Bar({ Value = share, Tall = 18 }), flag },
			}),
		},
	})
end

function Hud.Chain(props: any): any
	local goal = props.Goal or 10
	local value = props.Value
	local fever = Live.Map(function()
		return value() >= goal
	end)
	local beads = {}
	for index = 1, goal do
		local on = Live.Map(function()
			return value() >= index
		end)
		local size = Motion.follow(function()
			return if on() then 1 else 0.6
		end, { speed = 5, damping = 0.35 })
		beads[index] = Make("Frame", {
			Name = "Bead",
			AnchorPoint = CENTRE,
			-- hanging like beads on a string
			Position = UDim2.new(
				(index - 0.5) / goal,
				0,
				0,
				9 + 9 * math.sin((index - 0.5) / goal * math.pi)
			),
			Size = function()
				return UDim2.fromOffset(11 * size(), 11 * size())
			end,
			BackgroundColor3 = function()
				local skin = Env.Skin()
				return if on() then skin.tones.main.top else skin.tones.well.top
			end,
			Children = {
				Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				function()
					local skin = Env.Skin()
					return Skins.stroke(if skin.line > 0 then skin.ink else skin.tones.main.side, 2)
				end,
			},
		})
	end
	local tag, sticker = Sticker({
		Kind = function()
			return if fever() then "main" else "dark"
		end,
		Shape = "tag",
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 0, 44),
		Children = Label.Count({
			Value = value,
			Format = function(n)
				return "×" .. math.floor(n + 0.5)
			end,
			Style = "title",
			On = function()
				return if fever() then "main" else "dark"
			end,
			Speed = 5,
			AnchorPoint = CENTRE,
			Position = UDim2.new(0.5, 10, 0.5, 1),
		}),
	})
	local pop = Motion.spring(1, 5, 0.3, function(s)
		sticker.swell(s)
	end)
	local before = Env.peek(value)
	Live.Effect(function()
		local now = value()
		if now > before then
			pop:Kick(5)
		end
		before = now
	end)
	return Make("Frame", {
		Name = "Chain",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(126, 74),
		Visible = function()
			return value() > 0
		end,
		Children = {
			tag,
			Label.Icon("ring", { Size = 52, Position = UDim2.fromOffset(-4, -6), ZIndex = 3 }),
			Make("Frame", {
				Name = "Beads",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, 48),
				Size = UDim2.new(1, 0, 0, 24),
				Children = beads,
			}),
		},
	})
end

-- For specs and hot restarts: nothing is on the screen any more.
function Hud.reset()
	for _, item in items do
		if item.destroy then
			item.destroy()
		end
	end
	table.clear(items)
	table.clear(only)
	layer = nil
	Hud.Now("ranch")
end

return Hud
