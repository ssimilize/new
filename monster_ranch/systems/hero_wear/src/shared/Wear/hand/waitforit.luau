--!native
--[[
	Wait for It: a cream pie on a spring on a stick. It looks ahead, with the cherry for a nose: standing on end in its tin it was a
	lampshade. It knows its job, and it has all the time in the world: it only follows people with its eyes. When she asks it to, it jumps ahead, is back at once, and has never moved. Page: design/hero/lands/film.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Film = require(Build.Film)
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
local V = Vector3.new
local sin, cos, abs, min, max, sqrt, clamp, atan2, floor =
	math.sin, math.cos, math.abs, math.min, math.max, math.sqrt, math.clamp, math.atan2, math.floor

local SPRING, PIE = 0.62, 1.02 -- where the spring begins and the tin sits on it
local THROWS = { use = 0.9, star = 0.9, cheer = 1, gift = 0.9 }

return {
	id = "waitforit",
	slot = "hand",
	name = "Wait for It",
	set = "taketwo",
	tier = 4,
	sound = "splat",
	channels = { "metal", "second", "accent", "main" },
	make = function(w)
		local c, mix, Move, Cut = w.colours, w.Colour.mix, w.Move, w.Cut
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 14,
			bones = { { at = V(0, SPRING, 0) }, { at = V(0, (SPRING + PIE) / 2, 0), from = 2 } },
			move = function(i, s)
				local own, dt, t = s.own, s.dt, s.time
				local go = THROWS[s.event]
				-- Ahead in one picture, there for a moment, back again as if nothing had been.
				local throw = 0
				if go and s.since < go then
					local a = s.since / go
					throw = if a < 0.22 then -0.35 * sin(a / 0.22 * math.pi / 2) elseif a < 0.6 then 1 else 0
				end
				if i == 1 then
					local x = clamp(s.jolt.Z * 0.1 - s.jolt.Y * 0.05, -26, 26) - 46 * throw
					x = Move.spring(own, "x", x, if throw ~= 0 then 34 else 13, 0.1, dt)
					local z =
						Move.spring(own, "z", clamp(s.jolt.X * 0.1 - s.turn * 0.12, -30, 30), 12, 0.1, dt)
					return Move.turn(x + 2 * sin(t * 2.3), 0, z + 2.5 * sin(t * 1.7))
				end
				local x = Move.spring(own, "pie", clamp(s.jolt.Z * 0.08, -16, 16) - 30 * throw, 17, 0.12, dt)
				local up = Move.spring(
					own,
					"up",
					clamp(-s.jolt.Y * 0.004, -0.08, 0.1) + 0.32 * max(throw, 0),
					19,
					0.14,
					dt
				)
				-- It looks about: left, ahead, right, and stays there a while.
				local look = Move.spring(own, "look", 34 * floor(sin(t * 0.5) * 1.49 + 0.5), 7, 0.5, dt)
				return CFrame.new(0, up, 0) * Move.turn(x + 3 * sin(t * 2.3 + 1), look, 0)
			end,
		})
		local function own(name: string, more: any?): any
			-- (Shade without a colour: the kit's own is lilac.)
			local put = {
				name = name,
				line = 0.03,
				thin = false,
				far = true,
				finish = "satin",
				tones = { tint = Film.tone },
			} :: any
			for k, v in more or {} do
				put[k] = v
			end
			return put
		end

		-- ── The stick, striped like a crossing ──
		local stick = Clay.roll(
			w,
			{ V(0, -1.18, 0), V(0, -0.4, 0), V(0, 0.2, 0), V(0, SPRING, 0) },
			0.066,
			{ colour = c.main, uneven = 0, sides = 9, ink = 3, ends = 1 }
		)
		Film.on(w, stick, function(x, y, z)
			local k = (y + atan2(x, z) * 0.045) / 0.28
			return if k - floor(k) < 0.5 then c.main else c.second
		end)
		held:Put(stick, own("stick", { tones = false }))
		for _, y in { -1.2, SPRING - 0.02 } do
			held:Put(
				w.Loft.make(
					{ { y - 0.05, 0.075 }, { y - 0.035, 0.105 }, { y + 0.035, 0.105 }, { y + 0.05, 0.075 } },
					{
						sides = if far then 5 else 11,
						crisp = 60,
						colour = c.metal,
					}
				),
				own("knob", { line = 0.026 })
			)
		end

		-- ── The spring ──
		local bones, soft = held.chain.bones, w.Bind.soft
		local function bend(_: number, y: number, _: number, out: { number }): number
			local share = soft(SPRING + 0.08, PIE - 0.06, y)
			out[1], out[2], out[3], out[4] = bones[2], 1 - share, bones[3], share
			return 2
		end
		if far then
			held:Put(
				Clay.roll(
					w,
					{ V(0, SPRING, 0), V(0, 0.8, 0), V(0, PIE, 0) },
					0.07,
					{ colour = c.metal, uneven = 0, sides = 5, ink = 2, ends = 1 }
				),
				own("spring", { bind = bend })
			)
		else
			local path = {}
			local ROUNDS, STEPS = 3, 27
			for i = 0, STEPS do
				local t = i / STEPS
				local a = t * ROUNDS * 2 * math.pi
				path[i + 1] = V(sin(a) * 0.125, SPRING + 0.02 + (PIE - SPRING - 0.02) * t, cos(a) * 0.125)
			end
			-- Thick wire without a line of its own: what looks down is the line.
			local wire =
				Clay.roll(w, path, 0.036, { colour = c.metal, uneven = 0, sides = 6, ink = 2, ends = 1 })
			Cut.split(wire, function(_, _, _, _, ny)
				return (-0.25 - ny) * 0.05
			end, w.ink)
			held:Put(wire, own("spring", { bind = bend, line = false, tones = false }))
		end

		-- ── The pie: tin, crust, cream. +Y of it is where it looks, +Z of it is up on its face ──
		local top = w.Hair.pin(held.chain, 3)
		local FACE = CFrame.new(0, PIE, 0) * CFrame.Angles(math.rad(-64), 0, 0)
		local MANY = 10
		local tin = w.Loft.make({
			{ -0.03, 0.2 },
			{ -0.02, 0.3 },
			{ 0.13, 0.43 },
			{ 0.14, 0.52 },
			{ 0.17, 0.52 },
			{ 0.18, 0.4 },
		}, { sides = if far then 9 else 20, crisp = 50, colour = c.metal, top = false })
		if not far then
			-- Folds up its side, and a ring pressed into the bottom: that is what one sees from behind.
			Cut.split(tin, function(x, y, z)
				local a = atan2(x, z) / (2 * math.pi) * 20
				return if y > 0.12 or y < -0.015 then -0.1 else 0.012 - abs(a - floor(a) - 0.5) * 0.1
			end, Film.tone(c.metal))
			Cut.split(tin, function(x, y, z)
				return if y > -0.01 then -0.1 else 0.012 - abs(sqrt(x * x + z * z) - 0.2)
			end, mix(c.metal, w.ink, 0.6))
		end
		held:Put(tin, own("tin", { bind = top, at = FACE }))
		-- The crust: pressed with a thumb all around.
		local crust = w.Loft.make({
			{ 0.14, 0.42 },
			{ 0.17, 0.53 },
			{ 0.225, 0.545 },
			{ 0.27, 0.49 },
			{ 0.26, 0.38 },
		}, { sides = if far then 9 else 30, crisp = 90, colour = c.accent, bottom = false, top = false })
		if not far then
			for i = 1, #crust.x do
				local x, z = crust.x[i], crust.z[i]
				local k = 1 + 0.05 * cos(atan2(x, z) * MANY)
				crust.x[i], crust.z[i] = x * k, z * k
			end
			crust:Touch()
			Cut.split(crust, function(x, _, z)
				local a = atan2(x, z) / (2 * math.pi) * MANY
				return 0.011 - abs(abs(a - floor(a + 0.5)) - 0.5) * 0.27
			end, mix(c.accent, w.ink, 0.62))
		end
		held:Put(crust, own("crust", { bind = top, at = FACE, line = 0.026 }))
		local shade = Film.tone(c.second)
		local cream = w.Loft.make({
			{ 0.2, 0.44 },
			{ 0.27, 0.435 },
			{ 0.34, 0.37 },
			{ 0.385, 0.27 },
			{ 0.405, 0.14 },
			{ 0.41, 0.03 },
		}, { sides = if far then 9 else 24, crisp = 180, colour = c.second, bottom = false })
		-- Its eyes, half shut: nobody is as patient as this pie.
		local EZ, EX = 0.085, 0.125
		local function eye(size: number, dx: number, dz: number, high: number): any
			return function(x: number, _: number, z: number): number
				return size - sqrt((abs(x) - EX - dx) ^ 2 + ((z - EZ - dz) / high) ^ 2)
			end
		end
		if far then
			Cut.split(cream, eye(0.075, 0, 0, 1.2), w.ink)
		else
			Cut.split(cream, eye(0.108, 0, 0, 1.2), w.ink)
			Cut.split(cream, eye(0.09, 0, 0, 1.24), 0xFFFFFF)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.09, 0, 0, 1.24)(x, y, z), z - EZ - 0.034)
			end, c.accent)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.095, 0, 0, 1.22)(x, y, z), 0.01 - abs(z - EZ - 0.034))
			end, w.ink)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.05, 0, -0.026, 1.15)(x, y, z), EZ + 0.026 - z)
			end, w.ink)
			Cut.split(cream, eye(0.016, 0.015, -0.006, 1), 0xFFFFFF)
			-- A long, small smile, higher on one side.
			Cut.split(cream, function(x, _, z)
				return if abs(x) > 0.13 then -0.1 else 0.011 - abs(z + 0.185 - x * x * 5 - x * 0.12)
			end, w.ink)
		end
		held:Put(cream, own("cream", { bind = top, at = FACE, finish = "matt" }))
		-- Dollops all around, each with a point that has fallen over; and two places where there was too much of it.
		if not far then
			for i = 1, 7 do
				local a = 2 * math.pi * (i - 0.5) / 7
				local dollop = w.Loft.make({
					{ -0.04, 0.085 },
					{ 0.03, 0.118 },
					{ 0.1, 0.075 },
					{ 0.165, 0.012, 0.012, 0.012, 0.03, 0 },
				}, { sides = 7, crisp = 180, colour = c.second, bottom = false })
				Cut.split(dollop, function(x, y, z)
					local t = (atan2(x, z) * 3 + y * 34) / (2 * math.pi)
					return 0.03 - abs(t - floor(t) - 0.5) * 0.12
				end, shade)
				held:Put(
					dollop,
					own("dollop", {
						bind = top,
						at = FACE
							* CFrame.new(sin(a) * 0.4, 0.29, cos(a) * 0.4)
							* CFrame.Angles(0, i * 1.3, 0),
						line = 0.022,
						finish = "matt",
					})
				)
			end
			for _, drip in { { 0.2, 0.3, 0.085 }, { -0.1, 0.16, 0.065 } } do
				local x, long, thick = drip[1], drip[2], drip[3]
				held:Put(
					Clay.roll(w, {
						V(x, 0.3, -0.36),
						V(x, 0.31, -0.48),
						V(x, 0.25, -0.57),
						V(x, 0.2 - long * 0.2, -0.57 - long * 0.5),
						V(x, 0.18 - long * 0.44, -0.57 - long * 0.9),
					}, function(t: number): number
						return thick * (0.8 + 0.5 * t * t)
					end, { colour = c.second, uneven = 0, sides = 7, ink = 5, ends = 0.7, soft = true }),
					own("drip", { bind = top, at = FACE, line = 0.026, finish = "matt" })
				)
			end
		end
		-- The cherry, black as all cherries are here: its nose.
		local cherry = Small.ball(w, 0.092, c.main, { sides = 9, rows = 6 })
		if not far then
			Cut.split(cherry, function(x, y, z)
				return 0.03 - sqrt((x - 0.034) ^ 2 + (y - 0.075) ^ 2 * 0.5 + (z - 0.036) ^ 2)
			end, 0xFFFFFF)
		end
		held:Put(
			cherry,
			own("cherry", {
				bind = top,
				at = FACE * CFrame.new(0, 0.46, -0.055),
				line = 0.024,
				tones = false,
			})
		)
	end,
}
