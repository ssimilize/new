--[[
	Rows: everything one can put on, found from the files themselves. A new file in Wear/<slot>/ of any system whose name begins
	with hero is a new piece here, in the book, in the parcels and in the short code; no line changes anywhere else.

		Rows.List          { row } in the order of slots, then tier, then name
		Rows.ById[path]    path = "wings/starfeather"
		Rows.Slot[slot]    the rows of one slot             Rows.Set[set]    the rows of one set, in the order they are found
		Rows.Sets          the sets that have pieces, in the order of Sets.List

	row = { path, id, slot, name, line?, set?, tier = 1..5, channels, first, icon, way = { kind, n?, world? }, sound? }
	sound      what one hears when she uses it (slot hand)
	first      its file says first = true: it leads its slot, and a new hero wears it
	way.kind   "start"     everybody has it
	           "parcel"    in a parcel over the world `world`, in the order of the set
	           "set"       comes when the rest of its set is found
	           "hearts"    n hearts of the ranch
	           "book"      n pieces in the book
	A file may say its own `way`; else it follows from set, slot and tier. The first piece of a slot that is never empty is always
	there from the start.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)
local Fabrics = require(script.Parent.Fabrics)
local Motions = require(script.Parent.Motions)
local Sets = require(script.Parent.Sets)
local Slots = require(script.Parent.Slots)

type Any = any

local Rows = {
	List = {} :: { Any },
	ById = {} :: { [string]: Any },
	Slot = {} :: { [string]: { Any } },
	Set = {} :: { [string]: { Any } },
	Sets = {} :: { Any },
}

local HEARTS = { 0, 15, 40, 90, 180 } -- of the ranch, by tier
local FINALE = { aura = true, entrance = true, awakening = true, halo = true }

local function way(row: Any): Any
	if row.tier <= 1 then
		return { kind = "start" }
	end
	local set = row.set and Sets.ById[row.set]
	if set then
		return if FINALE[row.slot] and row.tier >= 4
			then { kind = "set" }
			else { kind = "parcel", world = set.world }
	end
	return { kind = "hearts", n = HEARTS[math.min(row.tier, #HEARTS)] }
end

local function add(slot: string, id: string, from: Any)
	local row = {
		path = slot .. "/" .. id,
		id = id,
		slot = slot,
		name = from.name or (string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2)),
		line = if type(from.line) == "string" then from.line else nil, -- hair keeps its hairline there
		set = from.set,
		tier = math.clamp(from.tier or 1, 1, 5),
		channels = from.channels or {},
		first = from.first == true,
		sound = from.sound,
		icon = if type(from.icon) == "string" then from.icon else Slots.ById[slot].icon,
		way = nil :: Any,
	}
	row.way = from.way or way(row)
	assert(not Rows.ById[row.path], "two pieces are called " .. row.path)
	Rows.ById[row.path] = row
	table.insert(Rows.List, row)
end

for _, system in ReplicatedStorage.Systems:GetChildren() do
	local folder = string.sub(system.Name, 1, 4) == "Hero" and system:FindFirstChild("Wear")
	for _, slot in if folder then folder:GetChildren() else {} do
		if not Slots.ById[slot.Name] then
			warn("[HeroStudio] nobody knows the slot " .. slot.Name)
			continue
		end
		for _, file in slot:GetChildren() do
			if file:IsA("ModuleScript") then
				-- One broken file is one piece less, never a hero less.
				local fine, piece = pcall(require :: any, file)
				if fine and type(piece) == "table" and piece.hidden then
					continue -- it comes by itself (aura/glitter)
				elseif fine and type(piece) == "table" then
					add(slot.Name, file.Name, piece)
				else
					warn("[HeroStudio] left out " .. slot.Name .. "/" .. file.Name .. ": " .. tostring(piece))
				end
			end
		end
	end
end
-- What the face is painted with: rows of packages/Wear/Face, as soon as they are there.
for slot, list in
	{
		eyes = Wear.Face.EYES,
		pupils = Wear.Face.PUPILS,
		brows = Wear.Face.BROWS,
		marks = Wear.Face.MARKS,
		makeup = Wear.Face.MAKEUP,
		mouth = Wear.Face.SMILES,
	}
do
	for id, row in list :: Any do
		add(slot, id, if type(row) == "table" then row else {})
	end
end
for _, list in { Motions.List, Fabrics.List } do
	for _, row in list do
		add(row.slot, row.id, row)
	end
end

table.sort(Rows.List, function(a, b)
	if a.slot ~= b.slot then
		return Slots.ById[a.slot].number < Slots.ById[b.slot].number
	elseif a.first ~= b.first then
		return a.first
	elseif a.tier ~= b.tier then
		return a.tier < b.tier
	end
	return a.path < b.path
end)
for _, slot in Slots.LIST do
	Rows.Slot[slot.id] = {}
end
for _, row in Rows.List do
	table.insert(Rows.Slot[row.slot], row)
	if row.set and Sets.ById[row.set] then
		Rows.Set[row.set] = Rows.Set[row.set] or {}
		table.insert(Rows.Set[row.set], row)
	end
end
-- What she can never be without, everybody has one of.
for _, slot in Slots.LIST do
	local row = slot.must and Rows.Slot[slot.id][1]
	if row then
		row.way = { kind = "start" }
	end
end
for _, set in Sets.List do
	local list = Rows.Set[set.id]
	if list then
		-- Small things first, the great ones last.
		table.sort(list, function(a, b)
			return if a.tier == b.tier then a.path < b.path else a.tier < b.tier
		end)
		table.insert(Rows.Sets, set)
	end
end

return Rows
