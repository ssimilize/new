--!native
--[[
	Early Bird: the comb of a rooster. Five fat feathers of hair stand in one row from her forehead to her nape, the third is the tallest; at
	both sides her hair lies flat. When something good happens the whole comb goes up and spreads, one feather after the other, and shakes.
	From behind a slim fin, from the side a comb: no other head is one.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp

local OWN = 0xD8452F -- the hair it was drawn in
-- { how far round from the forehead (0) over the crown (90) to the nape (180), how long, how wide, how far it leans back }
local FEATHERS = {
	{ 44, 0.96, 0.34, 20 },
	{ 72, 1.46, 0.42, 22 },
	{ 101, 1.7, 0.47, 24 },
	{ 131, 1.42, 0.43, 22 },
	{ 161, 1.12, 0.37, 16 },
}

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x4A0F1E, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x8E1F2E, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x6E1828, 0.6),
	}, { tipMuch = 0.7 })
end

return {
	id = "earlybird",
	slot = "hair",
	name = "Early Bird",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local Move, Pin = w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.1,
			knots = { { 0, 64 }, { 0, 88 }, { 180, 62 }, { 180, 34 }, { 180, 6 } },
			lit = Tone.glint(w, OWN),
			many = 26,
			both = true,
			from = { { 40, 40 }, { 66, 18 }, { 88, 2 }, { 108, -8 }, { 128, -26 }, { 152, -36 } },
		})
		local points, ways = {}, {}
		for i, one in FEATHERS do
			local a = rad(one[1])
			points[i] = head + V(0, sin(a) * 0.92, -cos(a) * 0.92)
			local b = rad(one[1] + one[4])
			ways[i] = V(0, sin(b), -cos(b))
		end
		points[#FEATHERS + 1] = points[#FEATHERS] + V(0, 0, 0.3)
		local chain = w:Chain({
			name = "comb",
			kind = "own",
			above = "neck",
			points = points,
			from = { 0, 0, 0, 0, 0 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				local glad = s.event == "cheer"
					or s.event == "star"
					or s.event == "gift"
					or s.event == "love"
					or s.event == "launch"
				local t = s.since - 0.07 * (i - 1)
				local up = if glad and t > 0 and t < 2 then 1 else 0
				-- Spread: the outer ones go away from the middle one; it all stands up from the lean it has at rest.
				local spread = (i - 3) * 9 - 12
				local wind = clamp(s.air.Z * 0.9, -6, 20) * (1 - 0.4 * s.flat)
				local jolt = clamp(s.jolt.Z * 0.06 - s.jolt.Y * 0.05, -16, 16)
				local lean = Move.spring(own, "lean" .. i, spread * up + wind + jolt, 11 - i * 0.6, 0.16, dt)
				local shake = up * 5 * sin(s.time * 34 + i)
				local side = Move.spring(
					own,
					"side" .. i,
					clamp(s.turn * 0.05 - s.jolt.X * 0.07, -16, 16),
					10 - i * 0.5,
					0.14,
					dt
				)
				-- (Turned round X by a positive angle it leans back, to +Z.)
				return CFrame.Angles(rad(lean + 1.5 * sin(s.time * 1.6 - i * 0.8)), 0, rad(side + shake))
			end,
		})
		for i, one in FEATHERS do
			local at, way = points[i] - head, ways[i]
			local back = V(0, way.Z, -way.Y) -- across it, towards the nape
			back = if back.Z < 0 and way.Y > 0 then -back else back
			local long, wide = one[2], one[3]
			Tail.put(w, hair, {
				path = {
					at - way * 0.12,
					at + way * long * 0.25,
					at + way * long * 0.55,
					at + way * long * 0.82 + back * long * 0.1,
					at + way * long * 0.98 + back * long * 0.3,
				},
				wide = { wide * 0.8, wide, wide * 0.94, wide * 0.6, 0.02 },
				chain = Pin(chain, i),
				up = V(1, 0, 0),
				flat = 0.78,
				sides = 12,
				rings = 16,
				strands = 8,
				seed = i,
				lit = Tone.glint(w, OWN),
				tipFrom = 0.35,
				tipMuch = 0.9,
			})
		end
	end,
	front = function(w, hair)
		start(w, hair)
		-- Short and combed up: a row of small points at the hair line, nothing over her eyes.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 70 },
			cuts = {
				{ -84, 0.1 },
				{ -52, 0.66 },
				{ -24, 0.78 },
				{ 0, 0.8 },
				{ 24, 0.78 },
				{ 52, 0.66 },
				{ 84, 0.1 },
			},
			tips = {
				{ -70, -0.1, 0, 0.8 },
				{ -37, 0.56, -4, 0.8 },
				{ -11, 0.62, -3, 0.8 },
				{ 11, 0.62, 3, 0.8 },
				{ 37, 0.56, 4, 0.8 },
				{ 70, -0.1, 0, 0.8 },
			},
			lift = 0.15,
			puff = 0.05,
			step = 0.03,
			hug = 0.42,
			close = 0.3,
			across = 6,
			rows = 7,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
