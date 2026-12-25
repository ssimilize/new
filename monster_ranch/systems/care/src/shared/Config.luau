--[[
	Care: numbers and places. Seconds and studs. What a kind needs stands in its own module (Breakfast, Bath, Thorn).

	PLACE   where the pan or the tub stands: { x, z } in the frame of the Hill (front +z), flat and free ground beside its face, found with
	        labs/care/place, written down in design/wild/lands/TAKEN.md
]]
return {
	KINDS = { "breakfast", "bath", "thorn" },
	PLACE = {
		g_toon_1 = { 30, 220 },
		g_toon_2 = { 110, 120 },
		g_toon_3 = { -110, 90 },
		g_plush_1 = { 20, 210 },
		g_plush_2 = { 100, 170 },
		g_plush_3 = { -70, 110 },
		g_jelly_1 = { 40, 220 },
		g_jelly_2 = { 130, 110 },
		g_jelly_3 = { 40, 250 },
	} :: { [string]: { number } },
	-- The middle of its mouth, in the frame of its head: { up, forward } (labs/care/mouths)
	MOUTH = {
		bolster = { 18, 53 },
		posy = { 16.4, 53 },
		blot = { 15, 44 },
		mizzle = { 19, 48.2 },
		dowager = { 18.4, 52.2 },
		floe = { 17, 44.6 },
		burble = { 21, 43.6 },
		pancake = { 15, 33.6 },
		lamplight = { 16, 40.2 },
	} :: { [string]: { number } },

	OUT = 30, -- so much further than the ring of its kind and she is out
	LIGHTS = 4, -- a house and a friend as a horse; a hill only with somebody else's
	HANDS = 25, -- who has done something so shortly ago counts as a pair of hands
	REST = 150, -- nobody there for so long: what was begun is put away
	TOLD = 0.2,

	STARS = 130, -- a minute of play (NUMBERS.md 22 H) ..
	LEAST = 130,
	MOST = 520, -- .. up to four minutes
	AGAIN = 0.1, -- the second time on the same day with the same giant
	TREATS = 6, -- for the whole meal, shared
	PALS = 14, -- studs from its work at which a friend who was set down lends a paw

	SIGN = 1100, -- studs: the thought over its head is there
	NEAR = 500, -- everything else
	FAR = 700, -- and after LEFT seconds further away than this it is put away
	LEFT = 60,
}
