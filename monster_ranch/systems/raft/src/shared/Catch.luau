--!strict
--[[
	Catch: what hangs on a tail. The size is the bait: a kitten's catches small things, a horse's one with somebody in it, a house's furniture or
	the whale, a hill's the moon out of the water. Pure.

	  Catch.of(size, roll, whale) -> id          roll 0..1; whale = one may come now (a house only)
	  Catch.ById[id] = { name, recipe, tall, up }     name: English, key of the texts; tall: studs; up: how high it flies
	  Catch.pulls(line, now, late?) -> "early" | "now" | "gone"      line = { bites }
]]

local Config = require(script.Parent.Config)

export type Row = { id: string, name: string, recipe: string, tall: number, size: number }

local Catch = {}

Catch.List = {
	{ id = "button", name = "A button!", recipe = "jelly/raft_button", tall = 2.1, size = 0 },
	{ id = "letter", name = "A letter!", recipe = "jelly/raft_letter", tall = 3.6, size = 0 },
	{ id = "fish", name = "A small fish!", recipe = "jelly/raft_fish", tall = 1.8, size = 0 },
	{
		id = "boot",
		name = "A boot, and somebody lives in it!",
		recipe = "jelly/raft_boot",
		tall = 6,
		size = 1,
	},
	{ id = "teapot", name = "A teapot, still hot!", recipe = "jelly/raft_teapot", tall = 4.4, size = 1 },
	{ id = "chair", name = "An armchair. It is taken!", recipe = "jelly/raft_chair", tall = 9.6, size = 2 },
	{ id = "whale", name = "A whale! It is still asleep!", recipe = "jelly/raft_whale", tall = 20, size = 2 },
	{ id = "moon", name = "The moon, out of the water!", recipe = "jelly/raft_moon", tall = 20, size = 3 },
} :: { Row }
Catch.ById = {} :: { [string]: Row }
for _, row in Catch.List do
	Catch.ById[row.id] = row
end

function Catch.of(size: number, roll: number, whale: boolean): string
	if size == 2 and whale then
		return "whale"
	end
	local fits = {}
	for _, row in Catch.List do
		if row.size == size and row.id ~= "whale" then
			table.insert(fits, row.id)
		end
	end
	return fits[math.clamp(math.floor(roll * #fits) + 1, 1, #fits)]
end

function Catch.pulls(line: any, now: number, late: number?): string
	if now < line.bites - 0.15 then
		return "early"
	elseif now > line.bites + Config.PULLS + (late or 0) then
		return "gone"
	end
	return "now"
end

return Catch
