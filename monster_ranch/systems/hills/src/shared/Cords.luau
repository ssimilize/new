--[[
	Cords: at the tenth heart a thread grows out of each of the ten beds of a land, and in their middle they twist into one cord with a tassel
	(design/wild/NUMBERS.md 22.20). Whoever pulls it wakes the land: its wonder begins two minutes later, for everybody. Pure.
	Many hands, one wonder: if the land cannot yet, her hand stays on the cord. The next wonder of the land is that of all who have a hand there.

		Cords.List, ById[land]     { land, x, z } in the world: where the cord hangs
		Cords.TOP, LOW, LONG       studs over the ground: where the ten threads meet, where the tassel ends; how tall the tassel is
		Cords.REACH[size + 1]      so near the body has hold of it
		Cords.HOLD                 seconds until it has been pulled
		Cords.NEAR                 the server's word for near
		Cords.soonest(now, land, last) -> at
			the first moment it may begin: after the notice, REST after any other, SAME after the same. last = { till, land = { [land] = till } }
		Cords.first(now, hands, free) -> land | nil     which one is next: of those that may begin right after the notice, the one with the
		                           most hands. hands = { [land] = { user } }, free(land) -> unix
		Cords.TREATS               so many flowers a day are worth a treat for whoever has pulled; FOLK = so many come at least, the folk
		                           bring what is missing
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

type Last = { till: number, land: { [string]: number } }

local Cords = {
	TOP = 132,
	LOW = 4,
	LONG = 30, -- as tall as a house: one sees it from the border
	REACH = { 13, 17, 28, 60 },
	HOLD = 1.8,
	NEAR = 90,

	NOTICE = 120,
	REST = 660, -- a gong with its quiet fits in between
	SAME = 1800,
	STAYS = 45, -- a guest who has been there so long leaves a flower at the cord
	TREATS = 5,
	FOLK = 5,
	List = {} :: { { land: string, x: number, z: number } },
	ById = {} :: { [string]: { land: string, x: number, z: number } },
}

-- From the middle of the land: over the paw lake and the dog around it; on the zip between the cushions; in the lagoon.
for _, one in { { "toon", 0, 20 }, { "plush", 77, 0 }, { "jelly", 0, 0 } } :: { { any } } do
	local land = Lands.ById[one[1]]
	local row = { land = one[1], x = land.x + one[2], z = land.z + one[3] }
	table.insert(Cords.List, row)
	Cords.ById[row.land] = row
end

function Cords.soonest(now: number, land: string, last: Last): number
	return math.max(now + Cords.NOTICE, last.till + Cords.REST, (last.land[land] or -math.huge) + Cords.SAME)
end

function Cords.first(now: number, hands: { [string]: { number } }, free: (string) -> number): string?
	local best, most = nil, 0
	for _, row in Cords.List do
		local n = #(hands[row.land] or {})
		if n > most and free(row.land) <= now + Cords.NOTICE + 1 then
			best, most = row.land, n
		end
	end
	return best
end

return Cords
