--!native
--[[
	Any Questions?: a bun is the dot, and out of it grows the rest: a question mark as tall as her head. It leans to one side and thinks. When
	something good comes along it has understood: it shoots up straight, stands as an exclamation mark, quivers, and curls up again, because the
	next question is there already. Drawn to be read from behind, where one mostly sees her.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, atan2, clamp = math.rad, math.sin, math.atan2, math.clamp

local OWN = 0x6A4BD8 -- the hair it was drawn in
local BONES = 9
local PATH = {
	V(0, 1.3, 0.16),
	V(0, 1.62, 0.17),
	V(0.06, 1.88, 0.17),
	V(0.34, 2.12, 0.16),
	V(0.52, 2.42, 0.15),
	V(0.42, 2.78, 0.14),
	V(0.08, 2.96, 0.14),
	V(-0.3, 2.86, 0.14),
	V(-0.5, 2.56, 0.15),
}

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x1A0F4A, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x35218E, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x2A1A78, 0.6),
	}, { tipMuch = 0.6 })
end

return {
	id = "anyquestions",
	slot = "hair",
	name = "Any Questions?",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local Move = w.Move
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 180, 80 } },
			lit = Tone.glint(w, OWN),
			many = 30,
			both = true,
			from = {
				{ 24, 56 },
				{ 60, 24 },
				{ 80, 4 },
				{ 104, -4 },
				{ 124, -24 },
				{ 150, -36 },
				{ 180, -40 },
			},
		})
		-- How far each piece of it leans from upright, counted on over the top.
		local places = w.Lock.along(w.Lock.soft(PATH, 6), BONES + 1)
		local leans, last = {}, 0
		for i = 1, BONES do
			local way = places[i + 1] - places[i]
			local a = math.deg(atan2(way.X, way.Y))
			last += (a - last + 180) % 360 - 180
			leans[i] = last
		end
		Tail.put(w, hair, {
			path = PATH,
			wide = { 0.1, 0.17, 0.23, 0.27, 0.29, 0.3, 0.29, 0.26, 0.11 },
			bones = BONES,
			up = V(0, 0, 1),
			flat = 0.86,
			sides = 12,
			rings = 32,
			strands = 9,
			lit = Tone.glint(w, OWN),
			tipFrom = 0.5,
			tipMuch = 0.9,
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i == 1 then
					local know = (
						s.event == "star"
						or s.event == "gift"
						or s.event == "cheer"
						or s.event == "love"
						or s.event == "launch"
					) and s.since < 2.4
					-- "knows" is the spring, "know" is where it stands: under one name the second picture had a number for a spring.
					own.know =
						Move.spring(own, "knows", if know then 1 else 0, if know then 13 else 4.5, 0.2, dt)
				end
				local know = own.know or 0
				-- Straight: each bone takes back what the way bends there.
				local bend = (leans[i] - (leans[i - 1] or 0)) * know
				-- Thinking: the hook closes and opens a little, the whole thing tips over and back.
				local think = (1 - clamp(know, 0, 1))
					* (1.6 * sin(s.time * 1.5 - i * 0.5) + (if i == 1 then 7 * sin(s.time * 0.7) else 0))
				local quiver = clamp(know, 0, 1) * 1.6 * sin(s.time * 31 + i)
				local wind = clamp(s.air.Z * 0.5, -4, 7) * (1 - 0.6 * clamp(know, 0, 1))
				local z =
					Move.spring(own, "z" .. i, wind + clamp(s.jolt.Z * 0.02, -5, 5), 11 - i * 0.6, 0.14, dt)
				local x = Move.spring(
					own,
					"x" .. i,
					clamp(s.turn * 0.012 - s.jolt.X * 0.02, -5, 5),
					11 - i * 0.6,
					0.14,
					dt
				)
				return CFrame.Angles(rad(z), 0, rad(bend + think + quiver + x))
			end,
		})
		-- ── The dot ──
		local dot = Small.ball(w, 0.31, hair.base, { sides = 13, rows = 8, flat = 0.9 })
		if not w.far then
			w.Cut.split(dot, function(x, y, z)
				-- Wound up: strands that go round it.
				local a = math.atan2(x, z) / (2 * math.pi) * 5 + y * 3.4
				return 0.012 - math.abs((a % 1) - 0.5) * 0.12
			end, hair.line)
			w.Cut.split(dot, function(x, y)
				return 0.03 - math.abs(y - 0.13 - 0.25 * x) - math.max(0, math.abs(x) - 0.12)
			end, Tone.glint(w, OWN))
		end
		local put = Small.on(w, CFrame.new(head + V(0, 1.07, 0.16)), "neck")
		put.name, put.line, put.finish, put.far, put.thin = "dot", 0.03, hair.finish, true, false
		w:Put(dot, put)
	end,
	front = function(w, hair)
		start(w, hair)
		-- One curl on the brow that is not sure either.
		Fan.put(w, hair, {
			name = "fringe",
			part = { -22, 76 },
			cuts = { { -82, 0.04 }, { -34, 0.62 }, { -10, 0.56 }, { 16, 0.48 }, { 46, 0.42 }, { 84, 0.0 } },
			tips = {
				{ -68, -0.24, 0, 0.9 },
				{ -20, 0.38, 8, 1.1 },
				{ 4, 0.24, 12, 1.1 },
				{ 32, 0.16, 10, 1.1 },
				{ 68, -0.34, 0, 0.9 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			sweep = 8,
			close = 0.3,
			across = 8,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
