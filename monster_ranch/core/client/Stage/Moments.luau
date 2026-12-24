--# selene: allow(mixed_table)
--[[
	Moments: what belongs together when something big happens: a sound, an effect, the lens, the held picture, the buzz.
	Stage.Moment(name, where, { colour, size, pitch, volume, normal, ground }) plays one as a show. Rows: seconds, then

	  sound, volume, pitch       fx, size                 shake 0..1, kick { fov, roll, push }
	  freeze seconds             slow { factor, seconds }        buzz light, medium, heavy
	  flash { seconds, strength }, edge { strength }, light { push, seconds in, seconds, seconds out }
	  hush { roll, chord } or true, bang, drop, resume: the band          duck { volume, seconds }
	  lines strength             confetti true

	What the game calls for its big moments (where is the middle of the thing, feet for a bang; colour is hers):

	  Stage.Moment("bang", plank, { kg = 4000 })               20 kg is a sock that drops, 100 t moves the picture
	  Stage.Moment("fullbeat", plank)                          all four taps on the beat
	  Stage.Moment("floor", flyer)                             through a floor; the craft of the world, or craft = "jelly"
	  Stage.Moment("record", feet)   ("bullseye", feet)
	  Stage.Moment("evolve", pet, { craft = her world, size = 0.7 baby, 1.5, 4 giant, colour = her glow })
	  Stage.Moment("hatch", egg, { rarity = "common" | "uncommon" | "rare" | "legendary", colour })
	  Stage.Moment("together", middle of the square, { size })                                  24 launch at once
	  Stage.Moment("birth", giant, { size = 3 to 9 })          she goes to the stars
	  Stage.Moment("first", pet, { craft = her world })        the first pet of a world
	  Stage.Moment("page", book or pet)                        a page of the book is full

	The open world: bodies of 0 kitten, 1 horse, 2 house, 3 hill. `body`, `was`, `other`, `stuff`, `line` ... go on to the sound
	(Sizes.luau says which); `size` is still how large the effect is, and follows from the body when it is left out.

	  Stage.Moment("size", feet, { body = 3, was = 1, stuff = "jelly", line = "staticat", colour = gold })
	  Stage.Moment("clash", middle, { body = 0, other = 2, stuff, soft, line, loser })          the winner first
	  Stage.Moment("drop", feet, { body = 2, stuff, force = 0.8 })       Stage.Moment("lights", hand, { count = 3, was = 1 })
	  Stage.Moment("ring.star", head, { count = 2 })   ("ring.win", middle)   ("ring.lose", middle)   ("ring.sit", feet, { body })

	`fx = "floor.*"` is the one of the craft. A moment may also be a function(options, craft) that returns its rows.

	Order inside a landing: everything hits in the same frame, then the picture stands still, then the lens swings.
]]

-- What a craft sounds like when it gives way.
local RIPS = {
	toon = "shatter",
	jelly = "splat",
	clay = "crack",
	plush = "rip",
	foil = "rustle",
	painted = "rip",
	film = "tick",
	fluff = "sneeze",
	moon = "thud",
}

-- Heaviest first: from this many kilograms on.
local WEIGHTS = {
	{
		50000,
		"mountain",
		{
			freeze = 0.085,
			flash = { 0.5, 0.8 },
			kick = { fov = 40, push = -3 },
			shake = 1,
			duck = { 0.5, 0.4 },
		},
		"thunder",
	},
	{
		8000,
		"whale",
		{ freeze = 0.07, flash = { 0.3, 0.55 }, kick = { fov = 32, push = -2 }, shake = 0.85 },
		"step.giant",
	},
	{
		800,
		"horse",
		{ freeze = 0.034, flash = { 0.18, 0.35 }, kick = { fov = 26, push = -1.5 }, shake = 0.6 },
		"thud",
	},
	{ 80, "dog", { kick = { fov = 18, push = -1 }, shake = 0.3 }, "whoosh" },
	{ 0, "mouse", { kick = { fov = 9 }, shake = 0.08 }, "squeak" },
}

-- What a body of the four sizes does to the picture. The hill moves the ground, the kitten moves nothing.
local BODIES = {
	{ size = 0.35, shake = 0, buzz = "light", kick = 3 },
	{ size = 0.9, shake = 0.12, buzz = "light", kick = 6 },
	{ size = 2, shake = 0.4, buzz = "medium", kick = 11, freeze = 0.034, jolt = 0.4 },
	{ size = 4.5, shake = 0.8, buzz = "heavy", kick = 18, freeze = 0.067, jolt = 1 },
}
local function body(value: number?): any
	return BODIES[math.clamp(value or 1, 0, 3) + 1]
end

local moments: { [string]: any } = {
	size = function(options: any): any
		local now, was = body(options.body), body(options.was)
		if (options.body or 1) < (options.was or 0) then -- smaller: the picture comes closer
			return {
				{
					0,
					sound = "size",
					fx = "bubbles",
					size = was.size * 0.6,
					kick = { fov = -now.kick * 0.6 },
					buzz = "light",
				},
				{ 0.12, fx = "stars", size = now.size },
			}
		end
		return {
			{ 0, sound = "size", kick = { fov = now.kick }, buzz = now.buzz },
			{ -- when the body stands (Sizes.luau: the slide)
				0.07 + 0.035 * (options.body or 1),
				fx = "impact",
				size = now.size,
				shake = now.shake,
				freeze = now.freeze,
				jolt = now.jolt,
			},
		}
	end,
	drop = function(options: any): any
		local now, force = body(options.body), options.force or 0.6
		return {
			{
				0,
				sound = "drop",
				fx = if options.body == 0 then "land" else "impact",
				size = now.size * (0.5 + 0.5 * force),
				shake = now.shake * force,
				kick = { fov = now.kick * 0.5 * force },
				jolt = now.jolt and now.jolt * force,
				buzz = now.buzz,
			},
		}
	end,
	clash = function(options: any): any
		local mine, other = options.body or 1, options.other or 1
		local big = body(math.max(mine, other))
		-- Tickled: the house falls 0.42 s later, the hill 0.62 s.
		local small = math.min(mine, other) == 0 and math.max(mine, other) >= 2
		local fall = if not small then 0 elseif math.max(mine, other) == 3 then 0.62 else 0.42
		local hit = {
			fall,
			sound = if fall == 0 then "clash" else nil,
			fx = "impact",
			size = big.size,
			shake = big.shake,
			freeze = big.freeze or 0.034,
			kick = { fov = big.kick },
			jolt = big.jolt,
			buzz = big.buzz,
		}
		return if fall == 0
			then { hit }
			else { { 0, sound = "clash", fx = "stars", size = 0.5, buzz = "light" }, hit }
	end,
	lights = { { 0, sound = "lights", fx = "stars", buzz = "light" } },
	["ring.star"] = function(options: any): any
		return {
			{ 0, sound = "ring.star", fx = "stars", buzz = if options.count == 3 then "medium" else "light" },
		}
	end,
	["ring.sit"] = { { 0, sound = "ring.sit" }, { 0.6, fx = "land", buzz = "light" } },
	["ring.win"] = {
		{ 0, sound = "ring.win", buzz = "medium" },
		{ 0.375, confetti = true, kick = { fov = 6 }, flash = { 0.25, 0.25 } },
	},
	["ring.lose"] = { { 0, sound = "ring.lose" }, { 0.68, shake = 0.1, buzz = "light" } },

	-- Landings by weight (Critters tells how heavy she is).
	["land.light"] = { { 0, sound = "land", fx = "land", buzz = "light" } },
	["land.heavy"] = {
		{
			0,
			sound = "thud",
			fx = "impact",
			size = 0.7,
			shake = 0.35,
			freeze = 0.05,
			kick = { fov = 4, push = -0.4 },
			buzz = "medium",
		},
	},
	["land.giant"] = {
		{
			0,
			sound = "thud",
			pitch = 0.8,
			fx = "impact",
			size = 1.6,
			freeze = 0.085,
			buzz = "heavy",
			duck = { 0.4, 0.5 },
		},
		{ 0.01, shake = 0.75, kick = { fov = 9, roll = 1.5, push = -1 }, jolt = 0.8 },
		{ 0.09, sound = "step.giant", volume = 0.7 },
	},
	hazard = {
		{
			0,
			sound = "bump",
			fx = "shatter",
			size = 0.9,
			freeze = 0.034,
			shake = 0.45,
			kick = { fov = -6, roll = 5 },
			buzz = "medium",
		},
	},

	-- The plank snaps up. The band starts its bar with it: call this one with nothing before it.
	-- options.kg: how heavy those who jumped are together; without it the bang is as it always was.
	bang = function(options: any): any
		local row, more =
			{
				0,
				bang = true,
				sound = "bang",
				fx = "impact",
				size = 1.2,
				flash = { 0.18, 0.35 },
				kick = { fov = 26, push = -1.5 },
				shake = 0.6,
				lines = 1,
				buzz = "heavy",
			}, nil
		if options.kg then
			for _, class in WEIGHTS do
				if options.kg >= class[1] then
					row.freeze, row.flash, row.duck = nil, nil, nil
					for key, value in class[3] do
						row[key] = value
					end
					row.fx, row.size = "bang." .. class[2], 1
					row.pitch = if class[1] >= 8000 then 0.85 elseif class[1] == 0 then 1.35 else 1
					row.volume = if class[1] == 0 then 0.6 else 1
					row.lines = if class[1] == 0 then 0.35 else 1
					row.jolt = if class[1] >= 50000 then 1 elseif class[1] >= 8000 then 0.6 else nil
					row.buzz = if class[1] >= 800 then "heavy" elseif class[1] > 0 then "medium" else "light"
					more = { 0.02, sound = class[4], volume = 0.8 }
					break
				end
			end
		end
		return { row, { 0.05, sound = "launch" }, { 1.1, lines = 0 }, more }
	end,
	fever = {
		{ 0, sound = "fever", fx = "fever.*", kick = { fov = 10 }, flash = { 0.25, 0.3 }, buzz = "medium" },
		{ 0, edge = 0.5 },
		{ 0.7, edge = 0 },
	},
	floor = function(_, craft: string): any
		return {
			{
				0,
				sound = "floor",
				fx = "floor.*",
				size = 2,
				freeze = 0.034,
				flash = { 0.3, 0.45 },
				kick = { fov = 14, push = -1 },
				shake = 0.4,
				buzz = "medium",
			},
			{ 0.01, sound = RIPS[craft] },
		}
	end,
	bullseye = {
		{
			0,
			sound = "bullseye",
			fx = "bullseye",
			freeze = 0.05,
			flash = { 0.2, 0.3 },
			kick = { fov = -7, push = 1 },
			buzz = "heavy",
		},
	},

	-- Eggs.
	crack = { { 0, sound = "crack", fx = "crack", shake = 0.12, kick = { fov = -3 }, buzz = "light" } },
	hatch = function(options: any): any
		local rung = table.find({ "common", "uncommon", "rare", "legendary" }, options.rarity)
		if not rung then
			return {
				{
					0,
					sound = "hatch",
					fx = "hatch",
					freeze = 0.034,
					kick = { fov = 6 },
					shake = 0.2,
					buzz = "medium",
				},
			}
		end
		return {
			{
				0,
				sound = "hatch",
				fx = "hatch." .. options.rarity,
				freeze = 0.017 + 0.017 * rung,
				kick = { fov = 2 + 4 * rung },
				shake = 0.1 + 0.15 * rung,
				flash = if rung > 1 then { 0.1 + 0.1 * rung, 0.2 * rung - 0.1 } else nil,
				edge = if rung == 4 then 0.5 else nil,
				confetti = rung == 4,
				buzz = if rung > 2 then "heavy" else "medium",
			},
			{
				0.03,
				sound = ({ nil, "good", "rare", "legendary" } :: any)[rung],
				edge = if rung == 4 then 0.4 else nil,
			},
			{ 1.4, edge = 0 },
		}
	end,
	-- The picture goes dark around it, the light is drawn in; then it breaks out.
	rare = {
		{
			0,
			sound = "breath",
			fx = "rare",
			light = { "dark", 0.35, 1.5, 0.8 },
			duck = { 0.2, 1.6 },
			buzz = "light",
		},
		{
			0.5,
			sound = "rare",
			flash = { 0.3, 0.45 },
			kick = { fov = 9 },
			shake = 0.3,
			freeze = 0.05,
			buzz = "medium",
		},
	},
	-- One second in which the whole screen holds its breath: no music, no colour, the light runs to one point.
	legendary = {
		{
			0,
			sound = "breath",
			fx = "legendary",
			light = { "dark", 0.7, 1.9, 1.4 },
			hush = true,
			kick = { fov = -8, push = 1 },
		},
		{ 0.45, buzz = "light" },
		{ 0.75, buzz = "light" },
		{
			1,
			sound = "legendary",
			flash = { 0.5, 0.85 },
			freeze = 0.085,
			shake = 0.8,
			kick = { fov = 22, push = -2 },
			edge = 0.5,
			buzz = "heavy",
		},
		{ 1.12, confetti = true },
		{ 1.6, resume = true },
		{ 2, edge = 0 },
	},
	evolve = {
		{
			0,
			sound = "charge",
			fx = "evolve.*",
			hush = true,
			light = { "dark", 0.4, 0.57, 0.12 },
			kick = { fov = -5 },
		},
		{
			0.6,
			sound = "evolve",
			flash = { 0.35, 0.6 },
			freeze = 0.085,
			shake = 0.65,
			kick = { fov = 14, push = -1.5 },
			buzz = "heavy",
			bang = true,
		},
	},
	birth = {
		{ 0, sound = "birth", fx = "birth", light = { "birth", 0.7, 2.6, 1.6 }, hush = { chord = true } },
		{ 0.9, flash = { 0.6, 0.5 }, shake = 0.35, kick = { fov = 10 }, buzz = "heavy" },
		{ 1.4, confetti = true },
		{ 2.4, resume = true },
	},
	record = {
		{
			0,
			sound = "record",
			fx = "record",
			confetti = true,
			kick = { fov = 5 },
			flash = { 0.25, 0.3 },
			buzz = "medium",
		},
	},
	fullbeat = {
		{ 0, sound = "fullbeat", fx = "fullbeat", flash = { 0.4, 0.5 }, edge = 0.7, buzz = "heavy" },
		{ 0.9, edge = 0 },
	},
	together = {
		{
			0,
			bang = true,
			sound = "bang",
			fx = "together",
			size = 1.6,
			freeze = 0.085,
			flash = { 0.5, 0.75 },
			kick = { fov = 34, push = -2.5 },
			shake = 1,
			lines = 1,
			confetti = true,
			buzz = "heavy",
		},
		{ 0.04, sound = "thunder", volume = 0.8 },
		{ 0.1, sound = "cheer" },
		{ 0.16, sound = "launch" },
		{ 1.3, lines = 0 },
	},
	first = {
		{ 0, sound = "unlock", fx = "first", kick = { fov = 7 }, flash = { 0.3, 0.35 }, buzz = "medium" },
		{ 0.25, sound = "perfect", volume = 0.7 },
	},
	page = {
		{ 0, fx = "page", sound = "page" },
		{ 0.12, sound = "sticker", kick = { fov = -4 }, shake = 0.15, freeze = 0.034, buzz = "medium" },
		{ 0.3, sound = "record", volume = 0.7 },
	},
}

return moments
