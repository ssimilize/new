--[[
	Ways: how one gets a piece, as a sign and as few words as fit on one line in every language.

		Ways.icon(row) -> icon         Ways.how(row) -> what UI.Text takes        Ways.buy(row) -> boolean     it can be bought here
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Sets = require(ReplicatedStorage.Systems.HeroStudio.Sets)

local ICONS = {
	hearts = "heart",
	parcel = "gift",
	set = "crown",
	book = "book",
	tailor = "fabric",
	dream = "moon",
	hill = "flag",
	sewn = "heart",
	friend = "friends",
	wonder = "aurora",
	sky = "aurora",
	shop = "star",
}
-- What of a land's patch it hangs on (content/Hearts), by the first letters of the piece.
local SEWN = {
	{ "champion", "trophy", "A champion wears it" },
	{ "turned", "trophy", "A champion wears it" },
	{ "hole", "magnet", "In a mouse hole" },
	{ "run", "magnet", "In a mouse hole" },
	{ "game", "ring", "The game of this land" },
}

local Ways = {}

local function sewn(way: any): any
	local from = Wardrobe.ById[way.from]
	for _, one in SEWN do
		if from and from.key and string.sub(from.key, 1, #one[1]) == one[1] then
			return one
		end
	end
	return nil
end

function Ways.icon(row: any): string
	local one = row.way.kind == "sewn" and sewn(row.way)
	return if one then one[2] else ICONS[row.way.kind] or "gift"
end

function Ways.how(row: any): any
	local way = row.way
	local from = way.from and Wardrobe.ById[way.from]
	local land = from and from.land and Lands.ById[from.land]
	if way.kind == "hearts" then
		return { "%s hearts", tostring(way.n) }
	elseif way.kind == "book" then
		return { "%s pieces", tostring(way.n) }
	elseif way.kind == "set" then
		return Sets.ById[row.set].name
	elseif way.kind == "shop" then
		return { "%s stars", tostring(way.n) }
	elseif way.kind == "friend" then
		return "Make a new friend"
	elseif way.kind == "hill" then
		return "Help a waking Hill"
	elseif way.kind == "sky" then
		return if from.n then { "%s thanks for your weather", tostring(from.n) } else "Wring out a cloud"
	elseif way.kind == "dream" then
		return if Worlds.ById[from.place] then Worlds.ById[from.place].name else "Dream worlds"
	elseif way.kind == "sewn" then
		local one = sewn(way)
		return if one then one[3] else land.name
	elseif land then
		return land.name
	end
	local world = Worlds.ById[way.world]
	return if world then world.name else "Dream worlds"
end

-- (The shops of the open world are not built yet: until then the mirror sells what they will have. The tailor sews in his land.)
function Ways.buy(row: any): boolean
	return row.way.kind == "hearts" or row.way.kind == "shop"
end

return Ways
