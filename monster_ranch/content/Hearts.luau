--!strict
--[[
	Hearts: the patch of a land is sewn out of thirty-two pieces, each of them once (design/wild/NUMBERS.md 13.1, 19.1, 20.13). All of them are
	fourteen hearts, ten are enough: four may be left out. When the land has given its light the same patch is sewn a second time, in
	silver: ten more (13.10).

	  Hearts.List     { { id, twelfths, by } }          by = the system that sews it with Story:Sew
	  Hearts.Silver   { { id, by } }
	  Hearts.sew(bits, id) -> bits, new                 bits = what is sewn, one number in the save, 0 at the start
	  Hearts.has(bits, id) -> boolean                   id of either list; the two are kept in two numbers
	  Hearts.count(bits) -> 0..10                       whole hearts

	The save keeps a bit for each piece, by its PLACE in the list, and bit32 holds 32 of them: List is full. A 33rd would never stay sewn and be
	new every time. So nothing is ever moved, taken out or put between; what no longer counts keeps its row, and more needs a second number.
]]

export type Piece = { id: string, twelfths: number, by: string }

local List: { Piece } = {}
local function piece(id: string, count: number, twelfths: number, by: string)
	for n = 1, count do
		table.insert(List, { id = if count == 1 then id else id .. n, twelfths = twelfths, by = by })
	end
end
piece("baron", 1, 18, "story") -- what the Baron did here, put right to the end
piece("wrong", 3, 6, "tasks") -- the three small things of the wrong size (section 6 of the land's page)
piece("champion", 3, 12, "folk")
piece("family", 4, 3, "story") -- the first friend of each family at home here, in the order of Lands.homes
piece("hole", 6, 2, "tasks") -- six different mouse holes
piece("hill", 1, 12, "hills") -- helped one of its Hills
piece("game", 1, 12, "tasks") -- the game that only this land has
piece("shape", 1, 12, "tasks") -- a picture on which one sees what the whole land is
piece("rain", 8, 3, "friends") -- won here under a great weather, in a look that is new to her book
piece("dream", 4, 3, "dreams") -- the first dream of a real day, lain down for in this land

local Silver = {
	{ id = "kin12", by = "friends" }, -- so many families in the stuff of this land
	{ id = "kin24", by = "friends" },
	{ id = "kin36", by = "friends" },
	{ id = "turned1", by = "folk" }, -- its champions once more, under the turned rule of a week
	{ id = "turned2", by = "folk" },
	{ id = "turned3", by = "folk" },
	{ id = "wonder", by = "hills" }, -- its wonder of the week, seen
	{ id = "native", by = "nests" }, -- somebody hatched here in the weather of this land
	{ id = "ride", by = "hills" }, -- its own Hill, called and ridden
	{ id = "run", by = "tasks" }, -- all six holes in one go
}

local ENOUGH, HEART = 10, 12

local bit: { [string]: number } = {}
for _, list in { List, Silver } :: { { any } } do
	assert(#list <= 32, "Hearts: a save has 32 bits for a list, this one has " .. #list)
	for index, row in list do
		assert(not bit[row.id], "Hearts: twice " .. row.id)
		bit[row.id] = 2 ^ (index - 1)
	end
end

local Hearts = { List = List, Silver = Silver, ENOUGH = ENOUGH }

function Hearts.has(bits: number, id: string): boolean
	return bit32.btest(bits, bit[id])
end

function Hearts.sew(bits: number, id: string): (number, boolean)
	assert(bit[id], "Hearts: no such piece: " .. id)
	return bit32.bor(bits, bit[id]), not Hearts.has(bits, id)
end

function Hearts.count(bits: number): number
	local twelfths = 0
	for _, row in List do
		if Hearts.has(bits, row.id) then
			twelfths += row.twelfths
		end
	end
	return math.min(ENOUGH, twelfths // HEART)
end

return Hearts
