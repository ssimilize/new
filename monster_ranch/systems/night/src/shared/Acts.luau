--[[
	Acts: what a thing does to a Muchling besides making him laugh. Twelve families of the 22 verbs a thing has by day (system chain, page
	home/BUILDING.md 4): a thing has one row there. Its FIRST verb says what it does at night, unless the row names an act. No list of things here.

	  Acts.family(verb) -> act        Acts.of({ verb, ... }, act?) -> act, "plain" for a thing without verbs
	  Acts.ById[act] = { push = studs back, hold = seconds he stays, slow = seconds at half speed, reach, more = so many more at once }
	"plain" stops him for a second and nobody laughs.
]]

local Acts = {}

Acts.ById = {
	bounce = { push = 7, hold = 0, slow = 0, reach = 0, more = 0 },
	slide = { push = 10, hold = 0, slow = 0, reach = 0, more = -1 },
	wet = { push = 0, hold = 0, slow = 6, reach = 0, more = 0 },
	roll = { push = 4, hold = 0, slow = 0, reach = 4, more = 1 },
	ring = { push = 0, hold = 1.5, slow = 0, reach = 3, more = 1 },
	throw = { push = 14, hold = 0, slow = 0, reach = 0, more = -2 },
	light = { push = 0, hold = 1, slow = 0, reach = 6, more = 0 },
	room = { push = 0, hold = 6, slow = 0, reach = -2, more = -1 },
	music = { push = 0, hold = 2.5, slow = 0, reach = 0, more = 1 },
	spin = { push = 3, hold = 2, slow = 0, reach = 0, more = 0 },
	leaf = { push = 5, hold = 0, slow = 2, reach = 0, more = 1 },
	hug = { push = 0, hold = 4, slow = 0, reach = 0, more = -1 },
	plain = { push = 0, hold = 1, slow = 0, reach = 0, more = 0, dull = true },
} :: { [string]: any }

-- Chosen by the 121 finished things: the family most things with that first verb have in the page of the night. `ring` is what startles.
Acts.FAMILY = {
	bounce = "bounce",
	slide = "slide",
	paint = "slide",
	water = "wet",
	pour = "wet",
	roll = "roll",
	ride = "roll",
	fall = "roll",
	hide = "ring",
	call = "ring",
	wear = "ring",
	throw = "throw",
	light = "light",
	show = "light",
	room = "room",
	tunnel = "room",
	ring = "music",
	spin = "spin",
	wind = "leaf",
	feed = "hug",
	rest = "hug",
	bridge = "plain",
} :: { [string]: string }

function Acts.family(verb: string): string
	return Acts.FAMILY[verb] or "plain"
end

function Acts.of(verbs: { string }, act: string?): string
	if act and Acts.ById[act] then
		return act
	end
	return if verbs[1] then Acts.family(verbs[1]) else "plain"
end

return Acts
