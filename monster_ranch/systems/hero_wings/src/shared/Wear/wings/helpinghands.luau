--!native
--[[
	Helping Hands: two hands of white clay, each as long as she is up to the neck. The Big Hands of the canyon left them to her. On the
	ground they hang down beside her back, every finger to be seen, and drum in the air when it takes too long. Now and then the right
	one goes up and waves at whoever is behind her, and later the left one says "good": thumb up. In the air they spread every finger and flap. All they do they do on twos. Page: design/hero/lands/clay.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Clay = require(HeroWear.Build.Clay)

local V = Vector3.new
local rad, sin, cos, max, clamp = math.rad, math.sin, math.cos, math.max, math.clamp

-- Her right one, spread: the fingers point away from her, the thumb up, the palm looks to the front.
local LEAN = rad(16) -- so far the whole hand points upwards
local WRIST = V(0.52, 1.92, 0.86)
local HAND = CFrame.new(WRIST) * CFrame.Angles(0, 0, LEAN) -- +X to the tips, +Y to the thumb, -Z out of the palm
-- The fingers, first the one next to the thumb: { root x, y, angle (degrees), long, thick }
local FINGERS = {
	{ 1.0, 0.36, 17, 0.92, 0.185 },
	{ 1.1, 0.1, 4, 1.04, 0.195 },
	{ 1.04, -0.17, -9, 0.94, 0.185 },
	{ 0.9, -0.41, -23, 0.72, 0.165 },
}
local THUMB = { 0.42, 0.42, 66, 0.72, 0.21 }
local ALL = { THUMB, FINGERS[1], FINGERS[2], FINGERS[3], FINGERS[4] }

-- How much a hand is saying something just now, 0 to 1: the right one early in every 17 seconds, the left one late.
local function told(t: number, side: number): number
	local k = (t + (if side > 0 then 9 else 0)) % 17
	return clamp(k - 12, 0, 1) * clamp(15.4 - k, 0, 1)
end

return {
	id = "helpinghands",
	slot = "wings",
	name = "Helping Hands",
	set = "byhand",
	tier = 4,
	channels = { "metal", "main", "accent" },
	make = function(w)
		local Field, Move = w.Field, w.Move
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Clay.tone }
		local chains = {}
		for side = 1, -1, -2 do
			local mirror = V(side, 1, 1)
			local function out(p: Vector3): Vector3
				return HAND * p * mirror
			end
			-- ── Bones: the hand, the thumb, four fingers that bend at the root ──
			local points, from = { WRIST * mirror, out(V(THUMB[1], THUMB[2], 0)) }, { 0, 1 }
			for i, one in FINGERS do
				points[i + 2], from[i + 2] = out(V(one[1], one[2], 0)), 1
			end
			table.insert(points, out(V(2, 0, 0)))
			local across = {}
			for i, one in ALL do
				-- Round this axis a finger closes towards the palm.
				local a = LEAN + rad(one[3])
				across[i] = V(-sin(a) * side, cos(a), 0)
			end
			local chain = w:Chain({
				name = "hand",
				kind = "own",
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					local own, dt, flat = s.own, s.dt, s.flat
					local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
					local much = s.beat / 24 * flat * (1 - dive)
					local t = Clay.twos(s)
					if i == 1 then
						local stroke = Move.beat(s.phase) * much
						-- Standing: the wrist at her shoulder, the fingers down and away from her; it swings as an arm does.
						local up = -68
							+ 3 * sin(t * 1.4 + side)
							+ 40 * s.lift
							+ clamp(s.jolt.Y * 0.06, -8, 26)
						local lean = 3 + clamp(s.jolt.Z * 0.05 + s.air.Z * 0.3, -6, 18)
						-- What a hand does when nobody asks it: only when she stands about.
						local say = told(t, side) * (1 - flat) * clamp(1.4 - s.speed / 6, 0, 1)
						up += say * (if side > 0 then 112 + 17 * sin(t * 9) else 56 + 6 * sin(t * 5))
						local z = up + (6 + 34 * stroke - 58 * dive - up) * flat
						-- (In the air a little steeper than she lies: from behind one sees hands, not two boards.)
						local x = lean + (17 - lean) * flat
						local y = 24 * stroke * 0.4 + 10 * dive
						z = Move.spring(own, "z", z, 12, 0.4, dt)
						x = Move.spring(own, "x", x, 11, 0.3, dt)
						local down = Move.spring(
							own,
							"down",
							(1 - flat) * (0.72 + clamp(-s.jolt.Y * 0.0012, -0.14, 0.14)) + flat * 0.3,
							12,
							0.32,
							dt
						)
						return CFrame.new(-0.06 * side * (1 - flat), down, 0.1 * flat)
							* Move.turn(x, y * side * flat, z * side)
							* Clay.nudge(s, i + side, 1)
					end
					-- Fingers: loose at rest, now and then they drum; straight and wide in the air, the outer ones a moment later.
					local late = Move.beat(s.phase - 0.35 - 0.12 * i) * much
					local drum = 0
					local k = (t + (if side > 0 then 0 else 3.1)) % 6.2
					if k > 3.4 and k < 5.8 and i > 2 then
						drum = max(0, sin((k - 3.4) * 11 - i * 1.4)) * 34
					end
					local rest = if i == 2 then 6 else 9 + 2.5 * i + drum + 26 * s.lift * sin(s.time * 6 + i)
					local bend = rest + (-5 + 24 * late + 26 * dive - rest) * flat
					local say = told(t, side) * (1 - flat) * clamp(1.4 - s.speed / 6, 0, 1)
					bend += (if side > 0 then -4 elseif i == 2 then -10 else 82) * say - bend * say
					bend = Move.spring(own, "bend" .. i, bend, 15, 0.34, dt)
					return CFrame.fromAxisAngle(across[i - 1], rad(bend) * side)
				end,
			})
			chains[side] = chain.bones
		end
		local undo = HAND:Inverse()
		local function bind(x: number, y: number, z: number, into: { number }): number
			local bones = chains[if x < 0 then -1 else 1]
			local p = undo * V(math.abs(x), y, z)
			-- Which finger, and how far beyond its root.
			local best, near, along = 0, 9, 0
			for i, one in ALL do
				local a = rad(one[3])
				local dx, dy = p.X - one[1], p.Y - one[2]
				local u, v = dx * cos(a) + dy * sin(a), dy * cos(a) - dx * sin(a)
				local d = math.abs(v) / one[5]
				if u > -0.24 and d < near then
					best, near, along = i, d, u
				end
			end
			local share = if best > 0 and near < 1.75 then clamp((along + 0.12) / 0.3, 0, 1) else 0
			into[1], into[2] = bones[1], 1 - share
			if share == 0 then
				return 1
			end
			into[3], into[4] = bones[best + 1], share
			return 2
		end

		-- ── The form ──
		local palm = Field.join(
			0.16,
			Field.egg(0.34, 0.0, 0.02, 0.5, 0.47, 0.235),
			Field.egg(0.76, -0.02, 0.0, 0.46, 0.55, 0.22),
			Field.egg(0.4, 0.27, -0.05, 0.36, 0.3, 0.22)
		)
		local parts = { palm }
		for i, one in ALL do
			local a = rad(one[3])
			local dx, dy = cos(a), sin(a)
			local long, r = one[4], one[5]
			-- Fat at the end, a little thinner in the middle, as a rolled finger is.
			parts[i + 1] = Field.join(
				0.06,
				Field.rod(
					{ one[1] - dx * 0.16, one[2] - dy * 0.16, 0 },
					{ one[1] + dx * long * 0.55, one[2] + dy * long * 0.55, 0 },
					r * 1.02,
					r * 0.9
				),
				Field.rod(
					{ one[1] + dx * long * 0.55, one[2] + dy * long * 0.55, 0 },
					{ one[1] + dx * (long - r), one[2] + dy * (long - r), -0.02 },
					r * 0.9,
					r * 1.06
				)
			)
		end
		local clay = Clay.new(w, {
			seed = 21,
			lumps = 0.045,
			prints = {
				-- On its back somebody's thumb, on the palm another. (Not behind each other: there was no clay left between them.)
				{ at = V(0.66, -0.04, 0.22), out = V(0, 0, 1), up = V(-0.4, 1, 0), size = 0.33, deep = 0.08 },
				{ at = V(0.2, 0.06, -0.24), out = V(0, 0, -1), up = V(0.5, 1, 0), size = 0.24, deep = 0.05 },
			},
		})
		local hand = w.Skin.over(clay:Form(Field.join(0.05, table.unpack(parts))), {
			-0.3,
			-0.95,
			-0.42,
			2.3,
			1.35,
			0.42,
		}, if far then 0.27 else 0.165, { colour = c.metal, rim = 1.25 })
		clay:Paint(hand, c.metal, {
			streak = c.main,
			streaks = {
				{ 0.35, 0.26, 0.2, 0.3, 0.05, 30 },
				{ 1.45, 0.08, 0.2, 0.26, 0.04, 6 },
				{ 0.4, -0.25, -0.2, 0.26, 0.045, -20 },
			},
		})
		if not far then
			-- The nails: pressed in with a stick, on the back of every finger.
			local nail, rim = mix(c.metal, 0xFFFFFF, 0.6), mix(Clay.tone(c.metal), w.ink, 0.3)
			local function nails(grow: number): any
				return function(x: number, y: number, z: number): number
					if z < 0.02 then
						return -0.1
					end
					local best = -0.1
					for _, one in ALL do
						local a = rad(one[3])
						local dx, dy = x - one[1], y - one[2]
						local u = dx * cos(a) + dy * sin(a) - one[4] + 0.2
						local v = dy * cos(a) - dx * sin(a)
						best = max(best, 0.098 + grow - math.sqrt(u * u * 0.7 + v * v))
					end
					return best
				end
			end
			w.Cut.split(hand, nails(0.022), rim)
			w.Cut.split(hand, nails(0), nail)
		end
		local put = {
			name = "hand",
			bind = bind,
			line = 0.036,
			tones = tones,
			far = true,
			on = "waist",
			at = w.Figure.bind("waist"):Inverse() * HAND,
			pair = true,
		}
		w:Put(hand, put)

		-- ── The cuff: a yellow roll, where the hand was broken off ──
		local ring = {}
		local MANY = if far then 6 else 11
		for i = 1, MANY do
			local a = 2 * math.pi * i / MANY
			ring[i] = V(0.02 + 0.02 * sin(a * 2), sin(a) * 0.36, cos(a) * 0.2)
		end
		w:Put(Clay.roll(w, ring, 0.12, { closed = true, colour = c.accent, seed = 31, sides = 5 }), {
			name = "cuff",
			bind = bind,
			on = "waist",
			at = put.at,
			pair = true,
			line = 0.03,
			tones = tones,
			thin = false,
			far = true,
		})
	end,
}
