--!strict
--[[
	Powers: the twelve tricks (DESIGN.md 3, 4 and 6). A power belongs to three families: `trick` in content/Lines is its id
	(content/Tricks keeps what the same trick did on a flight of the old game).

	  world   what it does out in the lands, by size: kitten, horse, house, hill. Who is hit: Powers.SHAPES
	  ring    what it does in a fight, once it is charged: `act`, with its numbers (system ring)
	  work    the workplace it is made for (system work)
]]

export type Rule = { act: string, [string]: any }
export type Power = { id: string, name: string, world: { string }, ring: Rule, work: string }

local List: { Power } = {
	{
		id = "bolt",
		name = "Bolt",
		world = {
			"Lights a lamp",
			"Lights a row of lamps",
			"Wakes every machine around",
			"Starts the fair",
		},
		ring = { act = "stay", beats = 1 }, -- next beat the other one must stay as it is, and cannot hop out
		work = "dynamo",
	},
	{
		id = "updraft",
		name = "Updraft",
		world = { "Lifts a leaf", "Blows a path free", "Turns every mill around", "Carries the clouds away" },
		ring = { act = "small", size = 1, beats = 2 }, -- for two beats the other one is a kitten or a horse
		work = "mill",
	},
	{
		id = "copy",
		name = "Copycat",
		world = {
			"Makes one thing twice",
			"Makes a row of the same",
			"Doubles the harvest around",
			"Repeats the last wonder of the land",
		},
		ring = { act = "copy" }, -- its last body stands there too: lost becomes a tie, a tie becomes won
		work = "copier",
	},
	{
		id = "comet",
		name = "Comet",
		world = {
			"Lights a candle",
			"Melts a way through ice",
			"Warms everything around",
			"Turns night to day",
		},
		ring = { act = "comet", stars = 2 }, -- a hit counts two stars; what is too much falls on the next one that comes in
		work = "oven",
	},
	{
		id = "bubble",
		name = "Bubble",
		world = { "Carries a flower", "Makes a row of steps", "Floats a house", "Lifts the lake" },
		ring = { act = "shield", beats = 1 }, -- nothing hits it in this beat
		work = "dye",
	},
	{
		id = "float",
		name = "Float",
		world = {
			"Lets one thing hover",
			"Makes a bridge of air",
			"Lifts everybody around",
			"The whole land is light",
		},
		ring = { act = "late", step = 1 }, -- it sees the other one first, then lands one size up or down and wins ties
		work = "post",
	},
	{
		id = "blackhole",
		name = "Black hole",
		world = {
			"Pulls in a crumb",
			"Pulls in a row of finds",
			"Gathers everything loose around",
			"Gathers the land's lost things",
		},
		ring = { act = "cap", beats = 1 }, -- next beat the other one cannot grow
		work = "collector",
	},
	{
		id = "slam",
		name = "Slam",
		world = {
			"Rings a bell",
			"Knocks a gate open",
			"Presses every plate around",
			"Wakes what sleeps under the grass",
		},
		ring = { act = "slam" }, -- in this beat the bigger one wins, whatever tickles
		work = "press",
	},
	{
		id = "lasso",
		name = "Lasso",
		world = {
			"Fetches a hat",
			"Pulls a cart",
			"Leads a herd",
			"Pulls an island to the shore",
		},
		ring = { act = "drag" }, -- not smaller than the other one: next beat another one of its team stands there, as a kitten
		work = "fetch",
	},
	{
		id = "cloud",
		name = "Slow cloud",
		world = {
			"Slows a beetle",
			"Slows what crosses the way",
			"Rain on everything around",
			"Weather for the whole land",
		},
		ring = { act = "look" }, -- it hears whether a kitten is in the cloud before it chooses
		work = "rain",
	},
	{
		id = "bloom",
		name = "Bloom",
		world = {
			"Opens a flower",
			"Grows a climbing vine",
			"Fills the garden",
			"Spring in the whole land",
		},
		ring = { act = "heal", stars = 1 }, -- as a kitten or a horse: a star falls off
		work = "garden",
	},
	{
		id = "echo",
		name = "Echo",
		world = {
			"Answers a cricket",
			"Finds what is hidden ahead",
			"Calls everybody around",
			"Every Hill of the land hums",
		},
		ring = { act = "echo" }, -- its body stays in the ring and hits the first one that comes as large, or that it beats
		work = "tower",
	},
}

-- By size: how the hit ones are found, and how far, in studs.
local SHAPES = {
	{ shape = "one", reach = 20 },
	{ shape = "line", reach = 90, width = 16 },
	{ shape = "ring", reach = 120 },
	{ shape = "land", reach = 650 },
}

local ById: { [string]: Power } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List,
	ById = ById,
	SHAPES = SHAPES,
	REST = 8, -- seconds between two in the world
	CHARGE = 3, -- beats in the ring until it is ready
}
