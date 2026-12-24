--!native
--[[
	Wait for It: a cream pie on a spring on a stick. It knows its job, and it has all the time in the world: it only follows people with
	its eyes. When she asks it to, it jumps ahead, is back at once, and has never moved. Page: design/hero/lands/film.md.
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
			local put = { name = name, line = 0.03, thin = false, far = true, finish = "satin" } :: any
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

		-- ── The pie: tin, crust, cream ──
		local top = w.Hair.pin(held.chain, 3)
		local MANY = 11
		local tin = w.Loft.make({
			{ PIE - 0.01, 0.2 },
			{ PIE, 0.24 },
			{ PIE + 0.14, 0.36 },
			{ PIE + 0.15, 0.405 },
			{ PIE + 0.18, 0.4 },
			{ PIE + 0.19, 0.34 },
		}, { sides = if far then 9 else 22, crisp = 55, colour = c.metal, top = false })
		if not far then
			Cut.split(tin, function(x, y, z)
				local a = atan2(x, z) / (2 * math.pi) * 22
				return if y > PIE + 0.14 then -0.1 else 0.012 - abs(a - floor(a) - 0.5) * 0.09
			end, Film.tone(c.metal))
		end
		held:Put(tin, own("tin", { bind = top }))
		-- The crust: pressed with a thumb all around.
		local crust = w.Loft.make({
			{ PIE + 0.15, 0.36 },
			{ PIE + 0.17, 0.425 },
			{ PIE + 0.225, 0.44 },
			{ PIE + 0.265, 0.395 },
			{ PIE + 0.26, 0.31 },
		}, { sides = if far then 8 else 33, crisp = 90, colour = c.accent, bottom = false, top = false })
		if not far then
			for i = 1, #crust.x do
				local x, z = crust.x[i], crust.z[i]
				local k = 1 + 0.055 * cos(atan2(x, z) * MANY)
				crust.x[i], crust.z[i] = x * k, z * k
			end
			crust:Touch()
			Cut.split(crust, function(x, _, z)
				local a = atan2(x, z) / (2 * math.pi) * MANY
				return 0.011 - abs(abs(a - floor(a + 0.5)) - 0.5) * 0.23
			end, mix(c.accent, w.ink, 0.62))
		end
		held:Put(crust, own("crust", { bind = top, line = 0.026 }))
		local cream = w.Loft.make({
			{ PIE + 0.2, 0.33 },
			{ PIE + 0.27, 0.345 },
			{ PIE + 0.36, 0.325 },
			{ PIE + 0.39, 0.265 },
			{ PIE + 0.47, 0.262 },
			{ PIE + 0.55, 0.235 },
			{ PIE + 0.575, 0.17 },
			{ PIE + 0.65, 0.15 },
			{ PIE + 0.72, 0.09 },
			{ PIE + 0.77, 0.02 },
		}, {
			sides = if far then 8 else 20,
			crisp = 180,
			colour = c.second,
			bottom = false,
		})
		if not far then
			-- Piped: every ring lies in folds that run aslant.
			for i = 1, #cream.x do
				local x, y, z = cream.x[i], cream.y[i], cream.z[i]
				local k = 1 + 0.045 * cos(atan2(x, z) * 10 + y * 16)
				cream.x[i], cream.z[i] = x * k, z * k
			end
			cream:Touch()
			local shade = Film.tone(c.second)
			Cut.split(cream, function(x, y, z)
				local a = (atan2(x, z) * 10 + y * 16) / (2 * math.pi)
				local d = abs(a - floor(a) - 0.5) -- 0 in the bottom of a fold
				return 0.05 - d * 0.32 - (if x < 0 then 0 else 0.028)
			end, shade)
			Cut.split(cream, function(_, y)
				return 0.011 - min(abs(y - PIE - 0.378), abs(y - PIE - 0.562))
			end, mix(shade, w.ink, 0.55))
			-- Its eyes, half shut: nobody is as patient as this pie. They look to the front of the thing (-Z).
			local EY, EX = PIE + 0.41, 0.098
			local function eye(r: number, dx: number, dy: number, high: number): any
				return function(x: number, y: number, z: number): number
					return if z > 0
						then -0.1
						else r - sqrt((abs(x) - EX - dx) ^ 2 + ((y - EY - dy) / high) ^ 2)
				end
			end
			Cut.split(cream, eye(0.082, 0, 0, 1.3), w.ink)
			Cut.split(cream, eye(0.068, 0, 0, 1.34), 0xFFFFFF)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.068, 0, 0, 1.34)(x, y, z), y - EY - 0.028)
			end, c.accent)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.072, 0, 0, 1.32)(x, y, z), 0.008 - abs(y - EY - 0.028))
			end, w.ink)
			Cut.split(cream, function(x, y, z)
				return min(eye(0.04, 0, -0.022, 1.15)(x, y, z), EY + 0.022 - y)
			end, w.ink)
			Cut.split(cream, eye(0.012, 0.012, -0.004, 1), 0xFFFFFF)
			-- A very small smile.
			Cut.split(cream, function(x, y, z)
				return if z > 0 or abs(x) > 0.05 then -0.1 else 0.008 - abs(y - EY + 0.108 - x * x * 9)
			end, w.ink)
		end
		held:Put(cream, own("cream", { bind = top, finish = "matt" }))
		-- The cherry, black as all cherries are here.
		local cherry = Small.ball(w, 0.088, c.main, { sides = 9, rows = 6 })
		if not far then
			Cut.split(cherry, function(x, y, z)
				return 0.028 - sqrt((x - 0.036) ^ 2 + (y - 0.036) ^ 2 + (z + 0.07) ^ 2 * 0.5)
			end, 0xFFFFFF)
		end
		held:Put(
			cherry,
			own("cherry", { bind = top, at = CFrame.new(0.02, PIE + 0.82, 0), line = 0.024, tones = false })
		)
	end,
}
