--[[
	Cords: at the tenth heart a thread grows out of each of the ten beds of a land, and in their middle they twist into one cord with a tassel
	(design/wild/NUMBERS.md 22.20). Whoever pulls it wakes the land: its wonder begins two minutes later, for everybody. Pure.
	Ten threads, many hands (D163): each thread belongs to one kind of heart, and every hand on the cord lights the threads of those SHE has. When
	all ten are lit the wonder falls, and it is that of all whose hands are there: a full patch does it alone, two friends together. If the land
	cannot yet, the hands stay on the cord.

		Cords.List, ById[land]     { land, x, z } in the world: where the cord hangs
		Cords.TOP, LOW, LONG       studs over the ground: where the ten threads meet, where the tassel ends; how tall the tassel is
		Cords.HOOP                 studs from the cord to where the toys of the ten hearts hang
		Cords.REACH[size + 1]      so near the body has hold of it
		Cords.HOLD                 seconds until it has been pulled
		Cords.NEAR                 the server's word for near
		Cords.soonest(now, land, last) -> at
			the first moment it may begin: after the notice, REST after any other, SAME after the same. last = { till, land = { [land] = till } }
		Cords.first(now, hands, free) -> land | nil     which one is next: of those that may begin right after the notice, the one with the
		                           most hands. hands = { [land] = { user } } of the lands whose ten threads are lit, free(land) -> unix
		Cords.KINDS[n]             the kind of heart of thread n (content/Hearts, "champion" for champion1 to 3); ALL = the bits of all ten
		Cords.lit(sewn) -> bits    sewn = the bits of her patch of that land: thread n is lit when she has a whole heart of its kind; ten hearts light
		                           all of them, whichever four are missing
		Cords.has(bits, n) -> boolean
		Cords.TREATS               so many flowers a day are worth a treat for whoever has pulled; FOLK = so many come at least, the folk
		                           bring what is missing
]]

local Hearts = require(game:GetService("ReplicatedStorage").Content.Hearts)
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

type Last = { till: number, land: { [string]: number } }

local Cords = {
	TOP = 132,
	LOW = 4,
	LONG = 30, -- as tall as a house: one sees it from the border
	HOOP = 30, -- as wide as the hoop is, half; under the knot, with the ten hearts on it
	REACH = { 13, 17, 28, 60 },
	HOLD = 1.8,
	NEAR = 90,

	NOTICE = 120,
	REST = 660, -- a gong with its quiet fits in between
	SAME = 1800,
	STAYS = 45, -- a guest who has been there so long leaves a flower at the cord
	TREATS = 5,
	FOLK = 5,
	KINDS = { "baron", "wrong", "champion", "family", "hole", "hill", "game", "shape", "rain", "dream" },
	ALL = 2 ^ 10 - 1,
	List = {} :: { { land: string, x: number, z: number } },
	ById = {} :: { [string]: { land: string, x: number, z: number } },
}

-- From the middle of the land: over the paw lake and the dog around it; on the zip between the cushions; over the bell of Medusa in the lagoon.
for _, one in { { "toon", 0, 20 }, { "plush", 77, 0 }, { "jelly", 0, 0 } } :: { { any } } do
	local land = Lands.ById[one[1]]
	local row = { land = one[1], x = land.x + one[2], z = land.z + one[3] }
	table.insert(Cords.List, row)
	Cords.ById[row.land] = row
end

local HEART = 12 -- twelfths

function Cords.lit(sewn: number): number
	if Hearts.count(sewn) >= Hearts.ENOUGH then
		return Cords.ALL
	end
	local has: { [string]: number } = {}
	for _, piece in Hearts.List do
		if Hearts.has(sewn, piece.id) then
			local kind = string.match(piece.id, "^%a+") :: string
			has[kind] = (has[kind] or 0) + piece.twelfths
		end
	end
	local bits = 0
	for n, kind in Cords.KINDS do
		if (has[kind] or 0) >= HEART then
			bits += 2 ^ (n - 1)
		end
	end
	return bits
end

function Cords.has(bits: number, n: number): boolean
	return bit32.btest(bits, 2 ^ (n - 1))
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
