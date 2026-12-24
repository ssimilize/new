--[[
	Past: what a sleeper has really lived turns up in its dream. One of its first times stands in a room of each floor, small and a little wrong:
	the sleeper as it was that day, and a thing from the land where it was. Whoever stops there is remembered (hearts, once a floor).

	  Past.bring(memories, rng) -> { { kind, land, size } }        the server: at most three of a monster, for the row of the dream
	  Past.of(row, made) -> { sleeper = index, kind, land, size, room, side } | nil      the same everywhere, from the seed
	  Past.act(kind) -> what the little one does there (Critters: Do)
	  Past.AHEAD, Past.SIDE        where in the room it stands
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)

local Past = { AHEAD = 24, SIDE = 58 }

local ACTS = {
	jump = "jump",
	seesaw = "jump",
	swim = "bump",
	bath = "shake",
	rain = "shake",
	view = "proud",
	giant = "proud",
	cup = "proud",
	photo = "proud",
	house = "proud",
	night = "lie",
	nap = "sleep",
	dream = "sleep",
	deep = "sleep",
	fight = "shove",
	rival = "shove",
	duet = "dance",
	hill = "dance",
	friend = "wave",
	visitor = "wave",
	rescue = "wave",
	snack = "eat",
	hole = "peek",
	grass = "peek",
	hollow = "peek",
	egg = "curl",
	race = "hop",
	herd = "hop",
	power = "trick",
	work = "stretch",
}

function Past.act(kind: string): string
	return ACTS[kind] or "cheer"
end

function Past.bring(memories: any, rng: any): { any }
	local kinds = {}
	for kind in memories or {} do
		table.insert(kinds, kind)
	end
	table.sort(kinds) -- the order of a table is no seed
	local list = {}
	while #kinds > 0 and #list < 3 do
		local kind = table.remove(kinds, rng:Int(1, #kinds)) :: string
		-- "<land> <size> <day>" (friends)
		local land, size = string.match(tostring(memories[kind]), "^(%S+) (%d)")
		if land then
			table.insert(list, { kind = kind, land = land, size = tonumber(size) })
		end
	end
	return list
end

function Past.of(row: any, made: any): any
	local all = {}
	for index, sleeper in row.sleepers do
		for _, one in sleeper.past or {} do
			table.insert(all, { index, one })
		end
	end
	if #all == 0 then
		return nil
	end
	local rng = Rng.new(Rng.seed(row.seed, "past", row.first))
	rng:Shuffle(all)
	local pick = all[(made.floor - row.first) % #all + 1]
	local one = pick[2]
	return {
		sleeper = pick[1],
		kind = one.kind,
		land = one.land,
		size = one.size,
		-- Not beside the thing of the wish.
		room = made.hide.room % #made.rooms + 1,
		side = -made.hide.side,
	}
end

return Past
