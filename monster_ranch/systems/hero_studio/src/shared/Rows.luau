--[[
	Rows: everything one can put on, found from the files themselves. A new file in Wear/<slot>/ of any system whose name begins
	with hero is a new piece here, in the book, in the parcels and in the short code; no line changes anywhere else.
	What is said here of a piece stands in Index.luau, so that nobody loads 650 of them to know their names: a piece itself is
	loaded when somebody wears it (core/client/Hero/Make). After a new piece, or another name, set or tier:
		lune run systems/hero_studio/tools/index
	A file that is not in the index yet is read here, so it is never lost.

		Rows.List          { row } in the order of slots, then tier, then name
		Rows.ById[path]    path = "wings/starfeather"
		Rows.Slot[slot]    the rows of one slot             Rows.Set[set]    the rows of one set, in the order they are found
		Rows.Sets          the sets that have pieces, in the order of Sets.List
		Rows.From[id]      the rows of one source of content/Wardrobe, in the order in which they come
		Rows.use(game)     "wild": the ways are those of the open world (content/Wardrobe); "sky": those of the old game. Both
		                   sides say it when they start
		Rows.files() -> { [path] = ModuleScript }      every file        Rows.read(piece) -> what the index keeps of it

	row = { path, id, slot, name, line?, set?, tier = 1..5, channels, first, icon, way = { kind, n?, world? }, sound? }
	sound      what one hears when she uses it (slot hand)
	first      its file says first = true: it leads its slot, and a new hero wears it
	way.kind   "start"     everybody has it                    "set"    comes when the rest of its set is found
	           in the open world: "tailor" "dream" "hill" "sewn" "friend" "wonder" "sky" "camp" "shop", with from = id of its source and n = what
	           it costs there
	           in the old game:
	           "parcel"    in a parcel over the world `world`, in the order of the set
	           "hearts"    n hearts of the ranch
	           "book"      n pieces in the book
	There a file may say its own `way`; else it follows from set, slot and tier. The first piece of a slot that is never empty is always
	there from the start.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Release = require(ReplicatedStorage.Content.Release)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local Shelf = require(ReplicatedStorage.Packages.Shelf)
local Wear = require(ReplicatedStorage.Packages.Wear)
local Fabrics = require(script.Parent.Fabrics)
local Index = require(script.Parent.Index) :: any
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
	From = {} :: { [string]: { Any } },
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
	row.sky = from.way or way(row)
	assert(not Rows.ById[row.path], "two pieces are called " .. row.path)
	Rows.ById[row.path] = row
	table.insert(Rows.List, row)
end

function Rows.files(): { [string]: ModuleScript | false } -- false: on a shelf (packages/Shelf)
	local out: { [string]: ModuleScript | false } = {}
	for _, system in ReplicatedStorage.Systems:GetChildren() do
		local folder = string.sub(system.Name, 1, 4) == "Hero" and system:FindFirstChild("Wear")
		for _, slot in if folder then folder:GetChildren() else {} do
			if not Slots.ById[slot.Name] then
				warn("[HeroStudio] nobody knows the slot " .. slot.Name)
				continue
			end
			for _, name in Shelf.names(slot) do -- most lie on a shelf until somebody wears them; they are all in the index
				local file = slot:FindFirstChild(name)
				if not file or file:IsA("ModuleScript") then
					local path = slot.Name .. "/" .. name
					assert(out[path] == nil, "two pieces are called " .. path)
					out[path] = file or false
				end
			end
		end
	end
	return out
end

function Rows.read(piece: Any): Any
	return {
		name = piece.name,
		line = if type(piece.line) == "string" then piece.line else nil,
		set = piece.set,
		tier = piece.tier,
		channels = piece.channels,
		first = piece.first,
		sound = piece.sound,
		icon = if type(piece.icon) == "string" then piece.icon else nil,
		way = piece.way,
		hidden = piece.hidden,
	}
end

for path, file in Rows.files() do
	local piece = Index[path]
	if not piece then
		-- One broken file is one piece less, never a hero less.
		local fine, made = pcall(require :: any, file)
		if fine and type(made) == "table" then
			piece = Rows.read(made)
		else
			warn("[HeroStudio] left out " .. path .. ": " .. tostring(made))
		end
	end
	if piece and not piece.hidden then -- hidden: it comes by itself (aura/glitter)
		add(string.match(path, "^%w+") :: any, string.match(path, "/(.+)$") :: any, piece)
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
		row.sky = { kind = "start" }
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

-- ─── Where they come from in the open world ──────────────────────────────────────────

for _, from in Wardrobe.List do
	local list = {}
	Rows.From[from.id] = list
	for _, path in from.pieces do
		local row = Rows.ById[path]
		if row and not Wardrobe.free(path, row.slot, row.tier, row.set) then
			table.insert(list, row)
			row.wild =
				{ kind = from.kind, from = from.id, n = if from.kind == "shop" then Wardrobe.STARS else nil }
		end
	end
	for _, set in from.sets or {} do
		for _, row in Rows.Set[set] or {} do
			if not Wardrobe.free(row.path, row.slot, row.tier, set) and not Wardrobe.FINALE[row.slot] then
				table.insert(list, row)
				row.wild = {
					kind = from.kind,
					from = from.id,
					n = if from.kind == "tailor"
						then Wardrobe.STUFF[row.tier]
						elseif from.kind == "shop" then Wardrobe.STARS
						else nil,
				}
			end
		end
	end
end
for _, row in Rows.List do
	if row.wild then
		continue
	elseif Wardrobe.free(row.path, row.slot, row.tier, row.set) or row.sky.kind == "start" then
		row.wild = { kind = "start" }
	elseif row.set and Wardrobe.FINALE[row.slot] and Rows.Set[row.set] then
		row.wild = { kind = "set" }
	else -- a new piece nobody has given a place yet (the spec names it): the shop has it, so that it is not lost
		row.wild = { kind = "shop", from = "shop", n = Wardrobe.STARS, lost = true }
		table.insert(Rows.From.shop, row)
	end
end

function Rows.use(game: string)
	for _, row in Rows.List do
		row.way = if game == "wild" then row.wild else row.sky
	end
end
Rows.use(Release.Set)

return Rows
