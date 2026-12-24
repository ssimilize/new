--!native
--[[
	Moon Mobile: a crescent as large as her head on each side, three stars on threads below it, like the mobile over a cradle.
	Standing the moons rock slowly and the stars swing after them. In the flight they row through the air like two oars, the
	stars stream behind; in a dive they lie close to her, their horns to the back.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)

local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

-- Read off the sheet (hero_wear/tools/cells.py moonwitch grid 6 0): where it hangs, its two circles, the threads.
local MIDDLE = V(1.6, 2.83, 1.12)
local ACROSS, OUT = V(0.9, 0, 0.436), V(-0.436, 0, 0.9)
local ROUND, BITE, BX, BY = 0.76, 0.75, -0.482, 0.205
-- top of the thread, middle of the star, its size
local STARS = {
	{ { 0.56, -0.45 }, { 0.56, -0.86 }, 0.165 },
	{ { 0.35, -0.61 }, { 0.35, -1.07 }, 0.16 },
	{ { 0.05, -0.7 }, { 0.05, -1.25 }, 0.215 },
}

local function to(x: number, y: number, out: number?): Vector3
	return MIDDLE + ACROSS * x + Vector3.yAxis * y + OUT * (out or 0)
end

return {
	id = "moonmobile",
	slot = "wings",
	name = "Moon Mobile",
	set = "moonwitch",
	tier = 4,
	channels = { "glow" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		local few = w.far
		-- Paler than her stars, whatever the owner picks.
		local pale = mix(c.glow, 0xFFFBD6, 0.52)
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { MIDDLE * flip }, { 0 }
			for n, star in STARS do
				points[n + 1] = to(star[1][1], star[1][2]) * flip
				from[n + 1] = 1
			end
			points[5] = to(STARS[3][2][1], STARS[3][2][2] - 0.2) * flip
			chains[side] = w:Chain({
				name = "moon",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					if i == 1 then
						local stroke = Move.beat(s.phase) * strong
						local rock = sin(t * 0.95 + (if k > 0 then 0 else 1.1))
						local tilt = Move.spring(own, "tilt", flat * (58 + 24 * dive), 8, 0.55, dt)
						local out =
							Move.spring(own, "out", flat * (0.42 - 0.62 * dive) + 0.1 * s.open, 8, 0.5, dt)
						local lift = Move.spring(
							own,
							"lift",
							flat * (4 - 34 * dive) + math.clamp(s.jolt.Y * 0.06, -12, 14) + s.turn * 0.05 * k,
							9,
							0.35,
							dt
						)
						return CFrame.new(k * out, 0.05 * rock * (1 - flat), 0.3 * stroke + 0.2 * flat)
							* Move.turn(tilt, 0, 0)
							* Move.turn(0, k * 10 * flat, k * (lift + 5 * rock * (1 - flat) + 21 * stroke))
					end
					-- A star on its thread: it comes late, and swings on.
					local push = Move.beat(s.phase - 0.9 - 0.25 * i) * strong
					local goal = 7 * sin(t * 1.5 - i * 0.8) * (1 - 0.5 * flat)
						+ 24 * push
						- math.clamp(s.turn * 0.12 * k, -20, 20)
					local swing = Move.spring(own, i, goal, 7 + i * 0.7, 0.16, dt)
					local lean = Move.spring(
						own,
						i + 5,
						math.clamp(s.speed * 1.4 * (1 - flat), 0, 28),
						6 + i * 0.6,
						0.2,
						dt
					)
					return Move.turn(lean, 0, k * swing)
				end,
			})
		end
		local function on(which: number): any
			return function(x, _, _, out)
				out[1], out[2] = chains[if x > 0 then 1 else -1].bones[which], 1
				return 1
			end
		end

		-- ── The moon: between two circles, thick in the middle, sharp at the horns ──
		local far = math.sqrt(BX * BX + BY * BY)
		local a = (ROUND * ROUND - BITE * BITE + far * far) / (2 * far)
		local h = math.sqrt(ROUND * ROUND - a * a)
		local ux, uy = BX / far, BY / far
		local hornA = { ux * a - uy * h, uy * a + ux * h } -- below
		local hornB = { ux * a + uy * h, uy * a - ux * h } -- above
		local from1, to1 = math.atan2(hornA[2], hornA[1]), math.atan2(hornB[2], hornB[1])
		if to1 < from1 then
			to1 += 2 * math.pi
		end
		local from2, to2 = math.atan2(hornA[2] - BY, hornA[1] - BX), math.atan2(hornB[2] - BY, hornB[1] - BX)
		if to2 < from2 then
			to2 += 2 * math.pi
		end
		local ax, az = ACROSS.X, ACROSS.Z
		local function flat(x: number, y: number, z: number): (number, number)
			return (math.abs(x) - MIDDLE.X) * ax + (z - MIDDLE.Z) * az, y - MIDDLE.Y
		end
		local moon = Leaf.make({
			at = function(u, v)
				local p, q = from1 + (to1 - from1) * u, from2 + (to2 - from2) * u
				local x, y = cos(p) * ROUND, sin(p) * ROUND
				local x2, y2 = BX + cos(q) * BITE, BY + sin(q) * BITE
				return to(x + (x2 - x) * v, y + (y2 - y) * v)
			end,
			cells = if few then { 6, 2 } else { 14, 4 },
			thick = function(u, v)
				local round = math.sqrt(math.max(0, 1 - (2 * v - 1) ^ 2))
				return 0.44 * sin(math.pi * math.clamp(u, 0, 1)) ^ 0.8 * (0.22 + 0.78 * round)
					+ (if few then 0.1 else 0.012)
			end,
			colour = pale,
			crisp = 70,
		})
		w:Put(moon, {
			name = "moon",
			pair = true,
			finish = "shine",
			bind = on(1),
			far = true,
			thin = if few then false else nil,
			line = if few then 0.014 else 0.034,
			-- Its own shade: a sickle along the outer rim, a deeper yellow and never brown.
			tones = {
				depth = 1,
				fine = false,
				drawn = function(x, y, z)
					local p, q = flat(x, y, z)
					return math.sqrt((p + 0.05) ^ 2 + (q - 0.07) ^ 2) - ROUND + 0.05
				end,
				tint = function(colour)
					return mix(colour, c.glow, 0.36)
				end,
			},
		})

		-- ── The stars ──
		local face = CFrame.fromMatrix(Vector3.zero, ACROSS, Vector3.yAxis, ACROSS:Cross(Vector3.yAxis))
		for n, star in STARS do
			local top, at, size = star[1], star[2], star[3]
			local line = {}
			for i = 0, 9 do
				local r = if i % 2 == 0 then size else size * 0.6
				local angle = rad(90 + i * 36)
				line[i + 1] = { cos(angle) * r, sin(angle) * r }
			end
			if not few then
				-- Round tips, as if they were baked.
				line = w.Shape.Outline.smooth(line, 2)
			end
			local shape = Puff.at(
				Puff.make({
					line = line,
					deep = size * 0.95,
					rim = 0.42,
					steps = { 0.62 },
					colour = c.glow,
					crisp = 50,
				}),
				face + to(at[1], at[2])
			)
			w:Put(shape, {
				name = "star",
				pair = true,
				finish = "gold",
				bind = on(n + 1),
				far = true,
				thin = if few then false else nil,
				line = 0.032,
				tones = {
					level = 0.02,
					depth = 1,
					shine = 0.9,
					tint = function(colour)
						return mix(colour, 0xFF9A24, 0.16)
					end,
				},
			})
			w:Put(
				Sweep.make({
					-- A flat cord, deeper than the rim of the moon: its round end lies over the rim on both sides.
					path = { to(top[1], top[2]), to(at[1], at[2] + size * 0.8) },
					wide = 0.03,
					deep = 0.09,
					out = OUT,
					sides = 6,
					rings = 4,
					ends = { 0.6, 0 },
					colour = mix(pale, c.glow, 0.5),
				}),
				{
					name = "thread",
					pair = true,
					finish = "matt",
					tones = false,
					bind = on(n + 1),
					line = 0.028,
					far = n == 3,
				}
			)
		end
	end,
}
