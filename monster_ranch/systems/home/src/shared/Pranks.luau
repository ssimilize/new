--!strict
--[[
	Pranks: what the friends who stayed at home have been up to over night (the second evening, minute 0:00). Pure. Each morning two of them,
	seen from the gate: one with something to collect and one who needs her. The same pair comes back after sixteen mornings at the earliest.

		Pranks.List, Pranks.ById       { id, kind = "got" | "needs", cast = how many take part at most, icon }
		Pranks.pick(day, user, names, got?) -> { { id, who = { name } } }      names = friends at home that are smaller than a house, sorted;
		                                                                 nobody is in two of them; with one friend only one happens. got = id
		                                                                 of the one with something to collect: it is this one, and the first
		Pranks.gift(row, day, user) -> kind, id, n      small on purpose: treats of a land one can go to, or a handful of its stuff
		Pranks.SPOTS                   where, in the frame of the ranch: left and right of the way in from the gate
]]

local replicated = game:GetService("ReplicatedStorage")
local Foods = require(replicated.Content.Foods)
local Lands = require(replicated.Content.Lands)

export type Row = { id: string, kind: string, cast: number, icon: string }

local List: { Row } = {
	{ id = "dug", kind = "got", cast = 1, icon = "gift" }, -- head down in a hole, digging: there is something down there
	{ id = "tower", kind = "got", cast = 2, icon = "gift" }, -- all cushions on one pile, somebody asleep on top
	{ id = "pies", kind = "got", cast = 1, icon = "bowl" }, -- pies in a row, and very proud
	{ id = "doll", kind = "got", cast = 2, icon = "heart" }, -- they have built her, out of a broom and a pot, and dance round it
	{ id = "pot", kind = "needs", cast = 1, icon = "hand" }, -- stuck in a pot, running in circles
	{ id = "wool", kind = "needs", cast = 1, icon = "hand" }, -- wound up in a ball of wool
	{ id = "high", kind = "needs", cast = 1, icon = "hand" }, -- up on a pile and does not dare to come down
	{ id = "paint", kind = "needs", cast = 1, icon = "drop" }, -- the bucket fell over: prints all over the lawn
}

local Pranks = {
	List = List,
	ById = {} :: { [string]: Row },
	SPOTS = { { x = -13, z = 19 }, { x = 14, z = 21 } },
	STUFF = 6,
}

local kinds: { [string]: { Row } } = { got = {}, needs = {} }
for _, row in List do
	Pranks.ById[row.id] = row
	table.insert(kinds[row.kind], row)
end

function Pranks.pick(
	day: number,
	user: number,
	names: { string },
	wanted: string?
): { { id: string, who: { string } } }
	local turn = day + user % 97
	local got, needs = kinds.got, kinds.needs
	local two = {
		needs[turn % #needs + 1],
		got[(turn + turn // #got) % #got + 1],
	}
	if wanted then
		two = { Pranks.ById[wanted], two[1] }
	end
	local list, next = {}, if #names > 0 then turn % #names else 0
	local left = #names
	for index, row in two do
		local later = #two - index -- one each for those after it
		local who = {}
		for _ = 1, math.min(row.cast, left - later, 9) do
			table.insert(who, names[next % #names + 1])
			next += 1
			left -= 1
		end
		if #who == 0 and left > 0 then
			table.insert(who, names[next % #names + 1])
			next += 1
			left -= 1
		end
		if #who > 0 then
			table.insert(list, { id = row.id, who = who })
		end
	end
	return list
end

function Pranks.gift(row: Row, day: number, user: number): (string, string, number)
	local lands = {}
	for _, land in Lands.List do
		if Lands.open(land.id) then
			table.insert(lands, land)
		end
	end
	local land = lands[(day + user) % #lands + 1]
	if row.id == "dug" then
		return "stuff", land.stuff, Pranks.STUFF
	end
	local foods = {}
	for _, food in Foods.List do
		if food.world == land.id then
			table.insert(foods, food.id)
		end
	end
	return "treat", foods[(day * 5 + user) % #foods + 1], if row.kind == "got" then 2 else 1
end

return Pranks
