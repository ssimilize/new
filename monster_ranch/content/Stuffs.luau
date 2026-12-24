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
		move = { act = "bounce", held = 0.8, share = 0.5 }, -- of a fall comes back: with the jump held, and without
		ring = { act = "bounceOff", hits = 1 }, -- the first one
		text = "Bounces, and never falls hard.",
	},
	{
		id = "clay",
		name = "Clay",
		land = "clay",
		move = { act = "squeeze", studs = 1, speed = 1.3 }, -- as flat as this, and so much faster in the gap
		ring = { act = "winTies" },
		text = "Squeezes flat through any gap.",
	},
	{
		id = "plush",
		name = "Plush",
		land = "plush",
		move = { act = "climb", studs = 14 }, -- a second, up any wall one walks against
		ring = { act = "stick" }, -- the other cannot swap
		text = "Climbs up walls.",
	},
	{
		id = "foil",
		name = "Foil",
		land = "foil",
		-- a second, for each size: forward and downward. Size is the elevator: small dives and gets fast, big floats
		move = { act = "glide", studs = { 70, 52, 42, 40 }, fall = { 45, 30, 20, 14 } },
		ring = { act = "blownClear", by = 3 }, -- out of a hill's way
		text = "Glides through the air.",
	},
	{
		id = "paint",
		name = "Paint",
		land = "painted",
		move = { act = "slide", speed = 2.2, trail = 12 }, -- on its own trail, which stays so many seconds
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
