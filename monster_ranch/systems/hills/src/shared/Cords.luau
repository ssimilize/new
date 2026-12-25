--[[
	Cords: at the tenth heart a thread grows out of each of the ten beds of a land, and in their middle they twist into one cord with a tassel
	(design/wild/NUMBERS.md 22.20). Whoever pulls it wakes the land: its wonder begins two minutes later, for everybody. Pure.

		Cords.List, ById[land]     { land, x, z } in the world: where the cord hangs
		Cords.TOP, LOW, LONG       studs over the ground: where the ten threads meet, where the tassel ends; how tall the tassel is
		Cords.REACH[size + 1]      so near the body has hold of it
		Cords.HOLD                 seconds until it has been pulled
		Cords.NEAR                 the server's word for near
		Cords.soonest(now, land, last) -> at
			the first moment it may begin: after the notice, REST after any other, SAME after the same. last = { till, land = { [land] = till } }
		Cords.WAIT                 whoever would have to wait longer has not pulled, and keeps her pull for today
		Cords.TREATS               so many guests a day are worth a treat
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

type Last = { till: number, land: { [string]: number } }

local Cords = {
	TOP = 118,
	LOW = 4,
	LONG = 15,
	REACH = { 9, 13, 24, 60 },
	HOLD = 1.8,
	NEAR = 90,

	NOTICE = 120,
	REST = 600,
	SAME = 1800,
	WAIT = 600,
	STAYS = 45, -- a guest who has been there so long leaves a flower at the cord
	TREATS = 5,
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

return Cords
