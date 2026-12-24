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
		ring = { act = "freeze", beats = 1 }, -- it keeps the size it has
		work = "dynamo",
	},
	{
		id = "updraft",
		name = "Updraft",
		world = { "Lifts a leaf", "Blows a path free", "Turns every mill around", "Carries the clouds away" },
		ring = { act = "throwUp", to = 0 }, -- it comes down as a kitten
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
		ring = { act = "copy" }, -- the last power used is yours now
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
		ring = { act = "comet", beats = 2 }, -- falls on whoever is biggest then
		work = "oven",
	},
	{
		id = "bubble",
		name = "Bubble",
		world = { "Carries a flower", "Makes a row of steps", "Floats a house", "Lifts the lake" },
		ring = { act = "shield", hits = 1 },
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
		ring = { act = "stay", beats = 1 }, -- you may stay as you are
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
		ring = { act = "gather" }, -- loose Big comes to you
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
		ring = { act = "cap", size = 1, beats = 1 }, -- next beat not bigger than a horse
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
		ring = { act = "drag" }, -- another monster of the foe comes in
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
		ring = { act = "longBeat", times = 2 },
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
		ring = { act = "heal", stars = 1 },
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
		ring = { act = "again" }, -- your last hit once more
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
