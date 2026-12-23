--[[
	Lists: Grid and List, keyed: a thing that stays keeps its instances and slides to its new place, a new one lands
	with a bounce, a gone one leaves.

		Grid{ Items = live list, Key = function(item) return item.id end, Cell = Vector2.new(92, 96), Gap = 8,
		      Build = function(item, key, index) return UI.Card{...} end }      item and index are Live
		List{ ..., Tall = 56 }                one below the other, as wide as the list
		List{ ..., Across = true, Cell }      one row that scrolls sideways

	The height follows the number of items, so it can stand in a Panel's scrolling content.
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Env = require(script.Parent.Env)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)

local Lists = {}

local CENTRE = Vector2.new(0.5, 0.5)
local ROD = 1000

local read = Env.read

local function keyed(props: any, layout: (number, number, number) -> (Vector2, Vector2, Vector2)): any
	local width = Live.Value(0)
	local entries: { [any]: any } = {}
	local first = true
	local resized, before = false, 0 -- another width: everything stands at once

	local root = Make("Frame", {
		Name = props.Name or "Grid",
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.fromScale(1, 0),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
	})
	-- The width without the UIScales above it: measured against a rod of known length. A panel that is still growing
	-- already has the columns it will have when it stands.
	local rod = Make("Frame", {
		Name = "Rod",
		Visible = false,
		Size = UDim2.fromOffset(ROD, 0),
		Parent = root,
	})
	local function measure()
		local length = rod.AbsoluteSize.X
		if length > 0 then
			width(math.floor(root.AbsoluteSize.X / length * ROD + 0.5))
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
	measure()

	local function move(entry: any, index: number, count: number, wide: number)
		local at, cell = layout(index, count, wide)
		entry.holder.Size = UDim2.fromOffset(cell.X, cell.Y)
		entry.holder.LayoutOrder = index
		local goal = at + cell / 2
		if entry.placed and not resized then
			entry.position:To(goal)
		else
			entry.placed = wide > 0
			entry.position:Set(goal)
		end
	end

	local function add(item: any, key: any, index: number): any
		local entry: any = { item = Live.Value(item), index = Live.Value(index) }
		entry.destroy = Make.mount(root, function()
			entry.holder = Make("Frame", {
				Name = tostring(key),
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
			})
			local scale = Make("UIScale", { Parent = entry.holder })
			entry.position = Motion.spring(Vector2.zero, 3.4, 0.68, function(p)
				entry.holder.Position = UDim2.fromOffset(p.X, p.Y)
			end)
			entry.position.Near = 0.3
			entry.size = Motion.spring(1, 3.6, 0.45, function(s)
				scale.Scale = math.max(0.01, s)
			end)
			if not Env.calm() and not (first and props.Quiet) then
				entry.size:Set(0.01)
				-- One after the other when a list opens, at once when a single thing arrives.
				Motion.after(if first then 0.03 * math.min(index, 14) else 0.01, function()
					entry.size:To(1)
				end)
			end
			Make.adopt(entry.holder, props.Build(entry.item, key, entry.index))
			return entry.holder
		end)
		return entry
	end

	local function leave(entry: any)
		if Env.calm() then
			entry.destroy()
			return
		end
		entry.gone = true
		entry.holder.ZIndex = -1
		Motion.tween(0.16, function(u)
			entry.size:Set(1 - u * 0.98)
			entry.holder.Rotation = 14 * u
		end, function()
			if entry.gone then
				entry.gone = false
				entry.destroy()
			end
		end)
	end
	local leaving: { [any]: boolean } = {}
	Live.Cleanup(function()
		for _, entry in entries do
			entry.destroy()
		end
		for entry in leaving do
			entry.destroy()
		end
	end)

	Motion.watch(function()
		return read(props.Items), width()
	end, function()
		Live.Untrack(function()
			local items = read(props.Items) or {}
			local wide = width()
			local count = #items
			resized, before = wide ~= before, wide
			local kept: { [any]: any } = {}
			for index, item in items do
				local key = if props.Key then props.Key(item) else item
				assert(kept[key] == nil, "UI.Grid: two items have the key " .. tostring(key))
				local entry = entries[key]
				if entry then
					entry.item(item)
					entry.index(index)
				else
					entry = add(item, key, index)
				end
				kept[key] = entry
				move(entry, index, count, wide)
			end
			for key, entry in entries do
				if not kept[key] then
					leaving[entry] = true
					local destroy = entry.destroy
					entry.destroy = function()
						leaving[entry] = nil
						destroy()
					end
				end
			end
			for entry in table.clone(leaving) do
				if not entry.gone then
					leave(entry)
				end
			end
			entries = kept
			if count > 0 then
				first = false
			end
			local _, _, whole = layout(count, count, wide)
			if props.Across then
				root.Size = UDim2.fromOffset(whole.X, whole.Y)
			elseif not props.Size then
				root.Size = UDim2.new(1, 0, 0, whole.Y)
			end
			return nil
		end)
	end)
	return root
end

function Lists.Grid(props: any): any
	local cell, gap = props.Cell, props.Gap or 10
	assert(typeof(cell) == "Vector2", "UI.Grid: Cell must be a Vector2")
	return keyed(props, function(index, count, wide)
		local columns = math.max(1, (wide + gap) // (cell.X + gap))
		-- What is left over goes between the columns, so both edges are straight.
		local spread = if columns > 1
			then math.min((wide - columns * cell.X) / (columns - 1), cell.X * 0.5)
			else gap
		if wide <= 0 then
			spread = gap
		end
		local column, row = (index - 1) % columns, (index - 1) // columns
		local rows = math.max(1, math.ceil(count / columns))
		return Vector2.new(column * (cell.X + spread), row * (cell.Y + gap)),
			cell,
			Vector2.new(wide, rows * (cell.Y + gap) - gap)
	end)
end

function Lists.List(props: any): any
	local gap = props.Gap or 8
	if props.Across then
		local cell = props.Cell
		return keyed(props, function(index, count)
			return Vector2.new((index - 1) * (cell.X + gap), 0),
				cell,
				Vector2.new(math.max(0, count * (cell.X + gap) - gap), cell.Y)
		end)
	end
	local tall = props.Tall or 56
	return keyed(props, function(index, count, wide)
		return Vector2.new(0, (index - 1) * (tall + gap)),
			Vector2.new(wide, tall),
			Vector2.new(wide, math.max(0, count * (tall + gap) - gap))
	end)
end

return Lists
