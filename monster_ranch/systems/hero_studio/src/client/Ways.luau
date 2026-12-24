--[[
	Ways: how one gets a piece, as a sign and as few words as fit on one line in every language.

		Ways.icon(row) -> icon         Ways.how(row, today?) -> what UI.Text takes; today: does the shop have it now
		Ways.place(row) -> { x, z }?   where one goes for it, when that is always the same place: then a wish puts a mark there
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Sets = require(ReplicatedStorage.Systems.HeroStudio.Sets)
local Tailors = require(ReplicatedStorage.Systems.HeroStudio.Tailors)

local Say = require(Players.LocalPlayer.PlayerScripts.Core.UI.Say) :: any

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
	camp = "flame",
	shop = "star",
}
-- What of a land's patch it hangs on (content/Hearts), by the first letters of the piece.
local SEWN = {
	{ "champion", "trophy", "A champion wears it" },
	{ "turned", "trophy", "Beat a champion again" },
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

-- The land it comes from lies folded under cloud in this build.
local function folded(row: any): boolean
	local from = row.way.from and Wardrobe.ById[row.way.from]
	return from ~= nil and from.land ~= nil and not Lands.open(from.land)
end
-- A line with a name in it, both in the language of now.
local function with(line: string, name: string): () -> any
	return function()
		return { line, Say.text(name) }
	end
end

function Ways.icon(row: any): string
	if folded(row) then
		return "cloud"
	end
	local one = row.way.kind == "sewn" and sewn(row.way)
	return if one then one[2] else ICONS[row.way.kind] or "gift"
end

function Ways.how(row: any, today: boolean?): any
	local way = row.way
	local from = way.from and Wardrobe.ById[way.from]
	local land = from and from.land and Lands.ById[from.land]
	if folded(row) then
		return "This land still sleeps under a cloud"
	elseif way.kind == "hearts" then
		return { "%s hearts", tostring(way.n) }
	elseif way.kind == "book" then
		return { "%s pieces", tostring(way.n) }
	elseif way.kind == "set" then
		return Sets.ById[row.set].name
	elseif way.kind == "shop" then
		return if today == false then "In the shop another day" else { "%s stars", tostring(way.n) }
	elseif way.kind == "friend" then
		return with("Make friends with %s", Lines.ById[from.line].name)
	elseif way.kind == "hill" then
		return with("Help a Hill: %s", land.name)
	elseif way.kind == "camp" then
		return "Win at a camp fire"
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

function Ways.place(row: any): any
	local from = row.way.from and Wardrobe.ById[row.way.from]
	return if not from or folded(row)
		then nil
		elseif from.kind == "tailor" then Tailors.ById[from.land]
		else nil
end

return Ways
