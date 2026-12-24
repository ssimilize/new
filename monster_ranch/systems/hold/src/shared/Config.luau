--!strict
--[[
	Hold: who wants to be held how, what it loves to eat, and the seconds. The games themselves: Touch.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Foods = require(ReplicatedStorage.Content.Foods)
local Lines = require(ReplicatedStorage.Content.Lines)

-- Four different ones in Toon, where everybody learns them.
local GAMES: { [string]: { string } } = {
	rub = { "budling", "bubblin", "mochibun", "mossbun", "cindlet" }, -- its belly
	scratch = { "staticat", "pebblet", "brassling", "aurowl" }, -- behind the ear, and the place wanders
	rock = { "jellow", "drizzlet", "wyrmlet", "floelet", "orbiton" }, -- to and fro, slowly
	lift = { "tempestray", "scarabit", "pengling", "twinklet", "dawnling" }, -- up high, down, up again
	still = { "cometkit", "lodebug", "silklet", "frostfly" }, -- a quiet hand, nothing else
	tickle = { "mudpuff", "nullkit", "batterfly", "yetikit", "gravitoad" }, -- taps, where it wriggles
	hum = { "inklet", "tinselkit", "lanternling", "prismite" }, -- together with it, and breathe together
	look = { "gulperling", "castlet", "boolet", "eclipsette" }, -- shy: only while it looks away
}

local gameOf: { [string]: string } = {}
for id, lines in GAMES do
	for _, line in lines do
		gameOf[line] = id
	end
end

local Config = {
	GAMES = GAMES,
	LEAST = 2, -- seconds before a game can be over (server)
	MOST = 45, -- seconds: then it hops down by itself
	RIGHT = 50, -- percent: held right
	HEARTS = 3, -- so many one meeting can give
	EARLY = 10, -- stars when she lets it hop off before it is content: half of what a treat brings

	COMFORT = 3, -- so many real defeats by one family on one day are worth a heart, once a week
}

function Config.game(line: string): string
	return gameOf[line] or "rub"
end

-- It loves one of the three things that grow where its family is at home.
function Config.favourite(line: string): string
	local row = Lines.ById[line]
	local place = table.find(Lines.ByWorld[row.world], row) :: number
	local n = 0
	for _, food in Foods.List do
		if food.world == row.world then
			n += 1
			if n == (place - 1) % 3 + 1 then
				return food.id
			end
		end
	end
	error("nothing grows in " .. row.world)
end

return Config
