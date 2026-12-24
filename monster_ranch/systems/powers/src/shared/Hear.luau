--!strict
--[[
	Hear: what each of the twelve wonders (Meetings) says over the sound of its power: a sentence of sounds the Stage has already.

		Hear.of(meet, size) -> { { name, delay, pitch } } | nil      seconds after the cast; the larger the body, the lower and slower
]]

export type Word = { name: string, delay: number, pitch: number }

-- name, seconds, pitch
local SAYS: { [string]: { { any } } } = {
	storm = { { "wind", 0, 0.8 }, { "thunder", 0.45, 0.9 }, { "thunder", 1.1, 0.7 } }, -- it comes nearer
	sun = { { "bubble", 0, 0.7 }, { "sizzle", 0.3, 1 }, { "ding", 0.6, 1.5 } },
	tornado = { { "wind", 0, 1.2 }, { "spin", 0.25, 1 }, { "rustle", 0.6, 1.3 }, { "rustle", 0.9, 1.6 } },
	cheese = { { "click", 0.35, 1 }, { "flick", 0.45, 1.3 }, { "giggle", 0.8, 1 } }, -- the shutter, and then one laughs
	burp = { { "gulp", 0, 0.7 }, { "burp", 0.7, 0.6 } },
	boing = { { "wobble", 0, 0.7 }, { "bounce", 0.4, 0.8 }, { "bounce", 0.8, 1.1 }, { "bounce", 1.1, 1.4 } },
	catch = { { "whoosh", 0, 0.9 }, { "creak", 0.35, 0.8 }, { "lock", 0.75, 1 } },
	bath = { { "pour", 0, 1 }, { "splash", 0.4, 1 }, { "squeak", 0.85, 1.2 } }, -- the duck
	popcorn = {
		{ "sizzle", 0, 1.2 },
		{ "pop", 0.35, 1 },
		{ "pop", 0.5, 1.3 },
		{ "pop", 0.62, 0.9 },
		{ "pop", 0.7, 1.5 },
		{ "pop", 0.95, 1.1 },
	},
	floss = { { "spin", 0, 1.4 }, { "poof", 0.4, 1.2 }, { "ding", 0.8, 1.8 } },
	strike = {
		{ "roll", 0, 0.9 },
		{ "wood", 0.6, 1 },
		{ "wood", 0.68, 1.3 },
		{ "clank", 0.78, 1.2 },
		{ "cheer", 1, 1 },
	},
	disco = { { "tick", 0, 1 }, { "bell", 0.25, 1.2 }, { "bell", 0.5, 1.5 }, { "bell", 0.75, 1.8 } },
}
local PITCH = { 1.25, 1, 0.82, 0.62 }
local SLOW = { 0.85, 1, 1.15, 1.35 }

local Hear = {}

function Hear.of(meet: string, size: number): { Word }?
	local says = SAYS[meet]
	if not says then
		return nil
	end
	local words: { Word } = {}
	for n, row in says do
		words[n] = { name = row[1], delay = row[2] * SLOW[size + 1], pitch = row[3] * PITCH[size + 1] }
	end
	return words
end

return Hear
