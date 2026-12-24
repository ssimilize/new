--[[
	Story: the steps of the first evening in the order in which they are wished for. Nobody has to keep to it: whatever a
	player does first counts first, and `step` is always the first one of the list that has not happened yet.

	  film     only a film or a play of the story itself, the client says when it was seen (action Seen)
	  minute   when it is meant to happen (BUILD.md 1): for the bot and for help, never a gate
	  help     seconds without progress until the world pulls harder (client)
	  covers   earlier steps that make no sense any more once this one has happened
]]

export type Step = { id: string, minute: number, film: boolean?, help: number, covers: { string }? }

local STEPS: { Step } = {
	{ id = "mama", minute = 0, film = true, help = 0 }, -- ride her as a hill; she is sucked small; she sneezes
	{ id = "horse", minute = 1, help = 4 }, -- the one light: a tap, and she is a horse
	{ id = "bridge", minute = 1, help = 8 }, -- the big one on the bridge: the written fight
	{ id = "friend", minute = 3, help = 10, covers = { "horse", "bridge" } }, -- held, its Big given back, it comes along: 3 lights
	{ id = "touch", minute = 6, help = 20 }, -- a finger on a thing, up or down
	{ id = "gap", minute = 7, help = 40 }, -- the first thing in the wrong size put right
	{ id = "hole", minute = 8, help = 60 }, -- through a mouse hole
	{ id = "pocket", minute = 10, help = 60 }, -- a house in the pocket
	{ id = "place", minute = 11, help = 40 }, -- and it stands at home
	{ id = "work", minute = 13, help = 40 }, -- one of them has shown its work
	{ id = "team", minute = 18, help = 120 }, -- three friends
	{ id = "hill", minute = 25, help = 300 }, -- helped when a Hill woke
	{ id = "giant", minute = 32, help = 120 }, -- a hill oneself
	{ id = "eye", minute = 42, film = true, help = 60 }, -- the hill under the ranch opens an eye
}

local ById: { [string]: Step } = {}
for _, row in STEPS do
	ById[row.id] = row
end

return {
	STEPS = STEPS,
	ById = ById,

	-- The one on the bridge. Its bodies are written: brain "first" of the ring plays house, kitten, house, kitten.
	FIRST = { line = "budling", stuff = "ink", size = 2, brain = "first", way = "giveBack" },
	-- The way of the first two minutes (lands/toon.md 8): in from the north on her head, past the mill, over the dog, through
	-- the lake, out between his nose and his tail. There stands a small man on a large vacuum.
	START = { x = 0, z = -620 },
	WAY = { { x = 0, z = -290 }, { x = 0, z = -10 }, { x = 170, z = 390 } },
	SNEEZE = { x = 170, z = 390 }, -- Baron Most, the three pops, the sneeze
	BRIDGE = { x = -10, z = 352 },
	NEAR = 34, -- studs from the bridge at which the big one gets up
	AGAIN = 4, -- seconds until it wants to play once more after a fight that was not won
	WAIT = 15, -- seconds after the fight until it comes along by itself, if nobody offered it to her hands
	TRIES = 3, -- the ring said no so many times: the big one laughs, and comes along without a fight

	-- The eye opens when all of these have happened, at home, and not before that many minutes.
	EYE = { needs = { "friend", "place", "hill" }, minutes = 20 },

	-- Hearts of a land, in twelfths (NUMBERS.md 1). What others count they bring themselves (AddHeart).
	HEART = 12,
	MOST = 120,
	FIGHT = 1,
	FAMILY = 4, -- the first friend of a family that lives in this land
	PRINT = 8, -- from so many hearts on the footprint of the land can be found
	PRINT_LEAST = 2, -- studs: the smallest place for the middle of a body, also in a pinhead

	-- What is no thing in the wrong size (kinds of systems/tasks): everything else counts for the step `gap`.
	NO_GAP = { race = true, herd = true, hide = true, sumo = true, raft = true },
}
