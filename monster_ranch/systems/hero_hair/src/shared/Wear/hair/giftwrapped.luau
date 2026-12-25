--!native
--[[
	Gift Wrapped: no ribbon in her hair, her hair is the ribbon: a bow wider than her shoulders, two long loops with corners (round and upright they were the ears of
	a mouse everybody knows) and two ends with a cut like a swallow's
	tail. When she lands the loops flop, one after the other, and stand up again; from afar a parcel that runs through the meadow.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, clamp = math.rad, math.sin, math.clamp

local OWN = 0xE58BB4 -- the hair it was drawn in
local KNOT = V(0, 1.12, 0.42)

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x5A1840, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0xA83E7C, 0.46),
		deep = Tone.mix(w, OWN, c.hair, 0x8A2E68, 0.6),
	}, { tipMuch = 0.6 })
end

return {
	id = "giftwrapped",
	slot = "hair",
	name = "Gift Wrapped",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local Move, Pin = w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 180, 66 } },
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
		local at = head + KNOT
		local chain = w:Chain({
			name = "bow",
			kind = "own",
			above = "neck",
			points = {
				at + V(0.2, 0.1, 0),
				at + V(-0.2, 0.1, 0),
				at + V(0.12, -0.1, 0.12),
				at + V(-0.12, -0.1, 0.12),
				at + V(-0.3, -0.9, 0.4),
			},
			from = { 0, 0, 0, 0 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				local side = if i % 2 == 1 then 1 else -1
				if i <= 2 then
					-- A loop: it flops outwards after a landing, her left one a beat later, and flaps slowly in the air.
					local t = s.since - (if side < 0 then 0.12 else 0)
					local flop = if s.event == "land" and t > 0 and t < 0.35 then 44 else 0
					local glad = if (s.event == "star" or s.event == "gift") and s.since < 1.6
						then 16 * sin(s.since * 16)
						else 0
					local beat = 10 * s.flat * sin(s.phase)
					local down = Move.spring(
						own,
						"d" .. i,
						flop + glad + beat + clamp(s.jolt.Y * -0.06, -10, 16),
						12,
						0.13,
						dt
					)
					local back = Move.spring(
						own,
						"b" .. i,
						clamp(s.air.Z * 1.1 + s.jolt.Z * 0.05, -10, 26),
						9,
						0.16,
						dt
					)
					return CFrame.Angles(0, rad(-side * back), 0)
						* CFrame.Angles(0, 0, rad(-side * (down + 1.6 * sin(s.time * 1.7 + i))))
				end
				-- An end: it hangs, and streams behind her.
				local out = Move.spring(
					own,
					"o" .. i,
					clamp(s.air.Z * 2.2 + s.jolt.Z * 0.06, -6, 62) + 24 * s.flat,
					8 - i * 0.4,
					0.14,
					dt
				)
				local wide =
					Move.spring(own, "w" .. i, clamp(s.turn * 0.06 - s.jolt.X * 0.06, -16, 16), 7, 0.14, dt)
				return CFrame.Angles(rad(-out + 2 * sin(s.time * 1.9 + i * 1.4)), 0, rad(wide))
			end,
		})
		for side = -1, 1, 2 do
			local one, tail = Pin(chain, if side > 0 then 1 else 2), Pin(chain, if side > 0 then 3 else 4)
			local function p(x: number, y: number, z: number): Vector3
				return KNOT + V(x * side, y, z)
			end
			-- The loop: broad hair that goes out below and comes back above; one looks through it.
			Tail.put(w, hair, {
				path = {
					p(0.1, -0.04, 0.02),
					p(0.56, -0.14, 0.05),
					p(1.12, -0.28, 0.06),
					p(1.62, -0.3, 0.02),
					p(1.74, 0.12, -0.02),
					p(1.66, 0.56, -0.04),
					p(1.14, 0.5, -0.02),
					p(0.56, 0.3, 0.0),
					p(0.1, 0.12, 0.0),
				},
				wide = { 0.15, 0.2, 0.25, 0.24, 0.27, 0.24, 0.25, 0.2, 0.13 },
				chain = one,
				up = V(0, 0, 1),
				flat = 0.62,
				sides = 10,
				rings = 26,
				strands = 8,
				lit = Tone.glint(w, OWN),
				tipFrom = 0.3,
				tipMuch = 0.3,
			})
			-- The end, with a swallow's tail.
			for k = -1, 1, 2 do
				Tail.put(w, hair, {
					path = {
						p(0.08, -0.02, 0.1),
						p(0.24 + 0.03 * k, -0.34, 0.34),
						p(0.4 + 0.07 * k, -0.78, 0.52),
						p(0.52 + 0.15 * k, -1.2 - 0.06 * k, 0.6),
						p(0.56 + 0.26 * k, -1.56 - 0.08 * k, 0.62),
					},
					wide = { 0.12, 0.17, 0.19, 0.16, 0.015 },
					chain = tail,
					up = V(0, 0.2, 1),
					flat = 0.55,
					sides = 9,
					rings = 14,
					strands = 6,
					seed = k + 4,
					lit = Tone.glint(w, OWN),
					tipFrom = 0.4,
					tipMuch = 0.9,
				})
			end
		end
		-- The knot in the middle: a short fat roll of hair across it.
		Tail.put(w, hair, {
			path = {
				KNOT + V(0, -0.24, 0.1),
				KNOT + V(0, -0.1, 0.24),
				KNOT + V(0, 0.16, 0.24),
				KNOT + V(0, 0.36, 0.04),
			},
			wide = { 0.12, 0.25, 0.25, 0.12 },
			chain = "neck",
			up = V(1, 0, 0),
			flat = 0.9,
			sides = 10,
			rings = 10,
			strands = 7,
			lit = Tone.glint(w, OWN),
			tipMuch = 0,
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- Two curtains from the middle.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 80 },
			cuts = {
				{ -84, -0.02 },
				{ -44, 0.42 },
				{ -20, 0.56 },
				{ 0, 0.76 },
				{ 20, 0.56 },
				{ 44, 0.42 },
				{ 84, -0.02 },
			},
			tips = {
				{ -70, -0.42, 0, 1.0 },
				{ -36, 0.18, -8, 1.0 },
				{ -14, 0.4, -8, 1.0 },
				{ 14, 0.4, 8, 1.0 },
				{ 36, 0.18, 8, 1.0 },
				{ 70, -0.42, 0, 1.0 },
			},
			lift = 0.18,
			puff = 0.07,
			step = 0.03,
			hug = 0.42,
			close = 0.3,
			across = 7,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
