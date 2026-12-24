--!strict
--[[
	Stuffs: the nine things a monster can be made of (DESIGN.md 3 and 4). The land in which it hatched decides.

	  land    where it comes from (content/Lands)
	  move    the law of nature you ride on, done by system mount: `act`, with its numbers
	  ring    its trait in a fight, done by system ring: `act`, with its numbers
	  text    what it does in the world, for the book
]]

export type Rule = { act: string, [string]: any }
export type Stuff = { id: string, name: string, land: string, move: Rule, ring: Rule, text: string }

local List: { Stuff } = {
	{
		id = "ink",
		name = "Ink",
		land = "toon",
		move = { act = "runOn", seconds = 2 }, -- over an edge, before it looks down
		ring = { act = "lastBeat", beats = 1 }, -- fights on after it is out
		text = "Runs on over an edge for two seconds.",
	},
	{
		id = "jelly",
		name = "Jelly",
		land = "jelly",
		move = { act = "bounce", share = 0.7, softFall = true },
		ring = { act = "bounceOff", hits = 1 }, -- the first one
		text = "Bounces, and never falls hard.",
	},
	{
		id = "clay",
		name = "Clay",
		land = "clay",
		move = { act = "squeeze", gap = 0.15 }, -- share of its height that a gap must have
		ring = { act = "winTies" },
		text = "Squeezes flat through any gap.",
	},
	{
		id = "plush",
		name = "Plush",
		land = "plush",
		move = { act = "climb", speed = 0.6 }, -- share of its speed on the ground
		ring = { act = "stick" }, -- the other cannot swap
		text = "Climbs up walls.",
	},
	{
		id = "foil",
		name = "Foil",
		land = "foil",
		move = { act = "glide", fall = 14 }, -- studs a second downward
		ring = { act = "blownClear", by = 3 }, -- out of a hill's way
		text = "Glides through the air.",
	},
	{
		id = "paint",
		name = "Paint",
		land = "painted",
		move = { act = "slide", speed = 1.5, trail = 12 }, -- on its own trail, which stays so many seconds
		ring = { act = "slip" }, -- the other one shows its body early
		text = "Slides on its own trail.",
	},
	{
		id = "film",
		name = "Film",
		land = "film",
		move = { act = "rewind", seconds = 5, rest = 10 },
		ring = { act = "takeBack", beats = 1 }, -- once a fight
		text = "Jumps back to where it was five seconds ago.",
	},
	{
		id = "fluff",
		name = "Fluff",
		land = "fluff",
		move = { act = "unseen", reach = 0.25 }, -- share of the distance at which others notice it
		ring = { act = "late" }, -- hides its new body until late
		text = "Is not noticed.",
	},
	{
		id = "moon",
		name = "Moon",
		land = "moon",
		move = { act = "jump", times = 3 },
		ring = { act = "secondThought", times = 1 }, -- falls slowly and may change its mind
		text = "Jumps three times as high.",
	},
}

local ById: { [string]: Stuff } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById, BATH = 120 } -- seconds a bath lasts
