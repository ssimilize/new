--!native
--[[
	On the Minute: the cap of Conductor Baa. Its badge is a station clock, and it goes: once around a minute, and at every full minute the whole
	cap gives a hop and lets off a small white puff, because the train leaves now. Behind the band sticks a ticket with a hole like a heart.
	Won from Conductor Baa, the second champion of Toon Meadows (systems/folk Cast: baa), who wears the same one.
]]
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.atan2

local SET = CFrame.new(-0.05, 0.66, 0.06) * CFrame.Angles(rad(7), 0, 0) * CFrame.Angles(0, 0, rad(7))
local FACE = CFrame.new(0, 0.47, -1.17) * CFrame.Angles(rad(-9), 0, 0) -- the clock, before the front of the crown
local VENT = V(0.42, 0.86, 0.32)

local function since(s: any): number
	return s.time % 60
end

local loose = Act.loose({ much = 0.7 })
local ACTS = {
	{
		"hat",
		SET.Position,
		function(s, own)
			-- A hop on the full minute; and when she is glad, for then the train leaves early.
			local t = min(since(s), Act.felt(s, "star", "cheer", "use", "ring") or 9)
			local hop = if t < 0.5 then 0.2 * sin(t / 0.5 * math.pi) else 0
			local land = if t >= 0.5 and t < 0.9 then -0.035 * sin((t - 0.5) / 0.4 * math.pi) else 0
			return CFrame.new(0, hop + land, 0) * loose(s, own)
		end,
	},
	{
		"hand",
		(SET * FACE).Position,
		function(s)
			-- A station clock: it runs in jumps, a second at a time, and trembles a little after each.
			local t = since(s)
			local whole = t // 1
			local k = min((t - whole) * 5, 1)
			local shiver = if k < 1 then 5 * sin(k * 9) * (1 - k) else 0
			local turn = (SET * FACE).Rotation
			return turn * CFrame.Angles(0, 0, rad((whole + k - 1) * 6 + shiver)) * turn:Inverse()
		end,
		"hat",
	},
	{
		"puff",
		SET * VENT,
		function(s)
			local t = min(since(s), Act.felt(s, "star", "cheer", "use", "ring") or 9)
			-- In the cap, until it is let out.
			return if t < 1.4
				then CFrame.new(0.14 * sin(t * 4), 1.05 * (1 - (1 - t / 1.4) ^ 2), 0.5 * t)
				else CFrame.new(0, -0.42, 0)
		end,
		"hat",
	},
	{
		"ticket",
		SET * V(-0.55, 0.3, 0.96),
		function(s, own)
			local z = Act.spring(own, "z", math.clamp(s.air.Z * 0.9 + s.jolt.Z * 0.05, -8, 30), 11, 0.2, s.dt)
			return CFrame.Angles(rad(z + 3 * sin(s.time * 2.3)), 0, rad(3 * sin(s.time * 1.7)))
		end,
		"hat",
	},
}

return {
	id = "ontheminute",
	slot = "hat",
	name = "On the Minute",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local blue, deep, lit = 0x2F5FC4, 0x20428F, 0x6E9BF0
		local red, night, gold = 0xE8493F, 0x2A2350, 0xFFC94A
		local paper, white = 0xFFF3D0, 0xFFFFFF
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.22 then -1 else 3 * p.Y - (1.05 - min(r, 1.05)) * 2
			end
			return max(r - 1.06, p.Y - 0.72)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0), SET)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The cap: a stiff band, and above it a crown that is wider and sinks a little to the back ──
		local cap = w.Loft.make({
			{ -0.04, 1.12 },
			{ -0.02, 1.17 },
			{ 0.3, 1.15 },
			{ 0.33, 1.13 },
			{ 0.5, 1.27, 1.25, 1.27 },
			{ 0.66, 1.38, 1.3, 1.36 },
			{ 0.76, 1.36, 1.27, 1.33 },
			{ 0.83, 1.18, 1.1, 1.14 },
			{ 0.85, 0.7, 0.66, 0.7 },
			{ 0.84, 0.02 },
		}, {
			sides = if far then 12 else 28,
			crisp = 60,
			bottom = false,
			top = false,
			colour = function(row)
				return if row <= 2 then red else blue
			end,
			lift = function(degrees, row)
				-- High in front, where the clock is.
				return if row < 5 then 0 else 0.14 * cos(rad(degrees)) * (if row >= 9 then 0.4 else 1)
			end,
		})
		if not far then
			-- Two cords of gold round the band; the seam of the crown and its eight pieces.
			Cut.split(cap, function(_, y)
				return max(0.02 - abs(y - 0.035), 0.02 - abs(y - 0.262))
			end, gold)
			Cut.split(cap, function(x, y, z)
				if y < 0.36 then
					return -1
				end
				local r = sqrt(x * x + z * z)
				local k = (atan2(x, -z) / rad(45) + 0.5) % 1 - 0.5
				return 0.009 - abs(k) * rad(45) * r
			end, deep)
			Cut.split(cap, function(x, y, z)
				-- A long light on its shoulder, at her left.
				local a = atan2(x, -z)
				if y < 0.5 or a > -0.5 or a < -2.2 then
					return -1
				end
				local r = sqrt(x * x + z * z)
				return 0.035 * (1 - ((a + 1.35) / 0.85) ^ 2) - abs(r - 1.2) * 0.6 - max(0, 0.72 - y)
			end, lit)
		end
		put(cap, "cap", act.hat, {
			tones = {
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x - w.M.head.X, y - w.M.head.Y, z - w.M.head.Z)
					-- Under the overhang, and all down her right.
					local under = min(p.Y - 0.3, 0.52 + 0.08 * sin(p.X * 3) - p.Y)
					return max(under, p.X * 0.6 - 0.52 + 0.2 * p.Z - max(0, p.Y - 0.7) * 2)
				end,
			},
		})

		-- ── The peak: it shines ──
		local peak = w.Loft.make({
			{ -0.03, 1.1, 1.1, 1.1 },
			{ -0.05, 1.18, 1.5, 1.1 },
			{ -0.02, 1.2, 1.56, 1.1 },
			{ 0.02, 1.17, 1.5, 1.1 },
			{ 0.05, 1.1, 1.1, 1.1 },
		}, {
			sides = if far then 6 else 16,
			from = -66,
			to = 66,
			crisp = 60,
			bottom = false,
			top = false,
			colour = night,
			lift = function(degrees, row)
				local out = if row == 1 or row == 5 then 0 else 1
				return -0.17 * out * cos(rad(degrees * 1.3)) + 0.0 * row
			end,
		})
		if not far then
			Cut.split(peak, function(x, y, z)
				local r = sqrt(x * x + z * z)
				local a = atan2(x, -z)
				return if y < -0.16 then -1 else 0.032 * (1 - ((a + 0.42) / 0.42) ^ 2) - abs(r - 1.34)
			end, 0x8C86D8)
		end
		put(peak, "peak", act.hat, { finish = "satin", tones = false })
		-- The strap above it, with a gold button at each end.
		local strap = {}
		for i = 0, 8 do
			local a = rad(-70 + 140 * i / 8)
			strap[i + 1] = V(sin(a) * 1.195, 0.06 - 0.05 * cos(a), -cos(a) * 1.195)
		end
		if not far then
			for i, one in { strap[1], strap[9] } do
				local a = rad(if i == 1 then -72 else 72)
				put(
					w.Shape.new():Add(
						Small.disc(
							w,
							{ { 0.03, 0.09 }, { -0.03, 0.09 }, { -0.055, 0.055 }, { -0.06, 0 } },
							gold,
							10
						),
						CFrame.new(one) * CFrame.Angles(0, -a, 0)
					),
					"button",
					act.hat,
					{ line = 0.024, finish = "gold" }
				)
			end
		end

		-- ── The clock ──
		local clock = Small.disc(w, {
			{ 0.16, 0.36 },
			{ -0.02, 0.37 },
			{ -0.06, 0.345 },
			{ -0.06, 0.305 },
			{ -0.035, 0.285 },
			{ -0.04, 0.0 },
		}, function(piece)
			return if piece >= 5 then white else gold
		end, if far then 9 else 22)
		if not far then
			Cut.split(clock, function(x, y, z)
				local r = sqrt(x * x + y * y)
				if z > 0 or r > 0.28 then
					return -1
				end
				-- Twelve strokes, four of them broad.
				local k = atan2(x, y) / rad(30)
				local n = (k + 0.5) // 1
				local off = abs(k - n) * rad(30) * r
				local long = if n % 3 == 0 then 0.185 else 0.22
				return min((if n % 3 == 0 then 0.017 else 0.009) - off, r - long, 0.262 - r)
			end, night)
			Cut.split(clock, function(x, y, z)
				-- The short hand stands for good: it is always nearly time.
				if z > 0 or x * x + y * y > 0.07 then
					return -1
				end
				local u, v = x * cos(0.9) - y * sin(0.9), x * sin(0.9) + y * cos(0.9)
				return min(0.022 - abs(u), v + 0.03, 0.135 - v)
			end, night)
		end
		put(Small.move(w, clock, FACE), "clock", act.hat, { line = 0.03, tones = false })
		local hand = w.Loft.make(
			{ { -0.075, 0.018, 0.01, 0.01 }, { 0.16, 0.012, 0.01, 0.01 }, { 0.23, 0.003, 0.006, 0.006 } },
			{ sides = 4, colour = red }
		)
		put(
			w.Shape
				.new()
				:Add(hand, FACE * CFrame.new(0, 0, -0.062))
				:Add(Small.bead(w, 0.034, red, { sides = 6, rows = 3 }), FACE * CFrame.new(0, 0, -0.062)),
			"hand",
			act.hand,
			{ line = false, tones = false, far = false }
		)

		-- ── The ticket, stuck behind the band where everyone who follows her can read it ──
		local at = V(-0.55, 0.3, 0.96)
		local turn = CFrame.Angles(0, atan2(at.X, at.Z), 0) * CFrame.Angles(rad(-6), math.pi, rad(13))
		local line = {}
		local w2, h2 = 0.24, 0.62
		for _, p in
			{
				{ -w2, -0.22 },
				{ w2, -0.22 },
				{ w2, 0.14 },
				{ w2 - 0.05, 0.19 },
				{ w2, 0.24 },
				{ w2, h2 },
				{ -w2, h2 },
				{ -w2, 0.24 },
				{ -w2 + 0.05, 0.19 },
				{ -w2, 0.14 },
			}
		do
			table.insert(line, { p[1], p[2] - 0.18 })
		end
		local ticket = Small.slab(
			w,
			line,
			{ thick = 0.035, rim = 0.16, side = mix(paper, gold, 0.5), border = paper, face = paper }
		)
		if not far then
			local ink = mix(red, night, 0.15)
			Cut.split(ticket, function(x, y, z)
				if abs(z) < 0.012 then
					return -1
				end
				local v = y + 0.18
				-- A heart clipped into it, a frame, two lines of small print, a dotted line where one tears.
				local hx, hy = abs(x), v - 0.44
				local heart = 0.052 - sqrt((hx - 0.036) ^ 2 + (hy - 0.02) ^ 2)
				heart = max(heart, min(0.086 - hx - abs(hy + 0.005) * 0.9, 0.03 - hy))
				local frame = 0.009 - abs(max(abs(x) - 0.19, abs(v - 0.415) - 0.155))
				local tear = if abs(v - 0.19) < 0.05
					then min(0.008 - abs(v - 0.19), 0.017 - abs((x / 0.07 + 0.5) % 1 - 0.5) * 0.07)
					else -1
				return max(heart, frame, tear)
			end, ink)
		end
		put(Small.move(w, ticket, CFrame.new(at) * turn * CFrame.new(0, 0.18, 0)), "ticket", act.ticket, {
			line = 0.028,
			tones = false,
		})

		-- ── What comes out on the minute ──
		if not far then
			local puff = w.Shape.new()
			for _, one in
				{
					{ 0, 0, 0, 0.17 },
					{ 0.15, -0.04, 0.03, 0.12 },
					{ -0.14, -0.03, -0.03, 0.13 },
					{ 0.02, 0.12, 0.02, 0.12 },
				}
			do
				puff:Add(
					Small.bead(w, one[4], white, { sides = 8, rows = 5 }),
					CFrame.new(one[1], one[2], one[3])
				)
			end
			put(w.Shape.new():Add(puff, CFrame.new(VENT)), "puff", act.puff, { line = 0.026, tones = false })
		end
	end,
}
