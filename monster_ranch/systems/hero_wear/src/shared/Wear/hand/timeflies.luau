--!native
--[[
	Time Flies: an hourglass between two biscuits, as long as her arm; she holds it by its waist, where the time goes through. The sand runs up. When she turns it round, it goes on running
	up: it never was the glass that decided. (It stood on a staff once: from behind that was a sword.) Page: design/hero/lands/moon.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Build = script.Parent.Parent.Parent.Build
local Lunar = require(Build.Lunar)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, clamp, min = math.rad, math.sin, math.cos, math.clamp, math.min

local MID, HALF, R = 0, 0.64, 0.33 -- the glass: its waist, half as high, how wide
local STEP = 0.12 -- from grain to grain
local FLIP = 1.1 -- seconds she needs to turn it round
local ASK = { use = true, star = true, cheer = true, gift = true }

return {
	id = "timeflies",
	slot = "hand",
	name = "Time Flies",
	set = "fallsup",
	tier = 4,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local c, far, Move = w.colours, w.far, w.Move
		local k = Lunar.colours(w)
		local held
		held = Held.new(w, {
			lean = 8,
			-- 2 the glass that is turned, 3 the sand that is not, 4 the grains on their way
			bones = {
				{ at = V(0, MID, 0) },
				{ at = V(0, MID + 0.02, 0), from = 1 },
				{ at = V(0, MID + 0.04, 0), from = 3 },
			},
			move = function(i, s)
				local own, dt, t = s.own, s.dt, s.time
				if i == 1 then
					local turn = 0
					if ASK[s.event] and s.since < FLIP then
						local a = s.since / FLIP
						turn = 180 * a * a * (3 - 2 * a)
					end
					local wag = Move.spring(own, "w", clamp(s.jolt.X * 0.05, -7, 7), 9, 0.2, dt)
					return Move.turn(turn, 0, wag)
				elseif i == 2 then
					return Move.turn(0, 18 * sin(t * 0.6), 0)
				end
				-- Up by one grain, and again from the beginning: nobody sees where.
				own.up = ((own.up or 0) + (0.16 + min(s.speed, 24) * 0.012 + 0.5 * s.lift) * min(dt, 0.1))
					% STEP
				return CFrame.new(0, own.up, 0)
			end,
		})
		local function own(name: string, more: any?): any
			local put =
				{ name = name, line = 0.03, thin = false, far = true, finish = "matt", tones = false } :: any
			for key, v in more or {} do
				put[key] = v
			end
			return put
		end

		-- ── What her hand holds: a sleeve around the waist of the glass ──
		held:Put(
			w.Loft.make({
				{ -0.2, 0.07 },
				{ -0.19, 0.115 },
				{ -0.14, 0.115 },
				{ -0.13, 0.085 },
				{ 0.13, 0.085 },
				{ 0.14, 0.115 },
				{ 0.19, 0.115 },
				{ 0.2, 0.07 },
			}, {
				sides = if far then 5 else 11,
				crisp = 60,
				bottom = false,
				top = false,
				colour = function(row)
					return if row <= 3 or row >= 5 then k.gold else k.night
				end,
			}),
			own("sleeve")
		)

		-- ── Two biscuits: a day one and a night one, each with its craters ──
		for _, d in { 1, -1 } do
			local y = MID + d * HALF
			local low = if d > 0 then y - 0.02 else y - 0.1
			local plate = w.Loft.make({
				{ low, 0.1 },
				{ low + 0.012, R + 0.075 },
				{ low + 0.06, R + 0.105 },
				{ low + 0.108, R + 0.075 },
				{ low + 0.12, 0.02 },
			}, {
				sides = if far then 8 else 20,
				crisp = 50,
				colour = k.crust,
				bottom = true,
				top = false,
				wave = function(degrees, row)
					return if row == 3 then 1 + 0.035 * Lunar.rough(degrees, 8 + d) else 1
				end,
			})
			if not far then
				Lunar.on(w, plate, {
					side = d,
					size = 0.26,
					seed = 64 + d,
					first = function(x, yy, z, _, ny)
						return if ny * d < 0.5 then Lunar.crust(w, x, yy, z) else nil
					end,
				})
			end
			held:Put(plate, own("biscuit"), 2)
		end
		-- Three rods hold them apart.
		-- (Where her arm comes from there is none.)
		for _, degrees in { 20, 118, 258 } do
			local a = rad(degrees)
			held:Put(
				Small.move(
					w,
					w.Loft.make({
						{ -HALF + 0.02, 0.026 },
						{ -0.05, 0.026 },
						{ 0, 0.045 },
						{ 0.05, 0.026 },
						{ HALF - 0.02, 0.026 },
					}, {
						sides = if far then 3 else 6,
						crisp = 60,
						colour = k.gold,
						bottom = false,
						top = false,
					}),
					CFrame.new(sin(a) * (R + 0.05), MID, -cos(a) * (R + 0.05))
				),
				own("rod", { line = 0.018, finish = "gold" }),
				2
			)
		end

		-- ── The sand: above it hangs from the ceiling and grows downwards, below a last rest of it is drawn up into a peak ──
		local sand = c.glow
		local function heap(rows: any, name: string)
			local shape = w.Loft.make(rows, { sides = if far then 6 else 14, crisp = 60, colour = sand })
			if not far then
				w.Cut.split(shape, function(x, y, z)
					return 0.5 * x - 0.4 * z + 0.02 + 0.03 * sin(y * 30)
				end, w.Colour.mix(sand, 0xFFFFFF, 0.7))
				w.Cut.split(shape, function(x, y, z)
					return math.noise(x * 26, y * 26, z * 26) - 0.42
				end, k.crust)
			end
			held:Put(shape, own(name, { line = 0.02 }), 3)
		end
		heap({
			{ MID + 0.2, 0.02 },
			{ MID + 0.26, 0.08 },
			{ MID + 0.33, 0.2 },
			{ MID + 0.42, 0.27 },
			{ MID + HALF - 0.03, 0.25 },
			{ MID + HALF - 0.02, 0.1 },
		}, "sand")
		heap({
			{ MID - HALF + 0.03, 0.1 },
			{ MID - HALF + 0.035, 0.23 },
			{ MID - HALF + 0.1, 0.19 },
			{ MID - HALF + 0.19, 0.08 },
			{ MID - HALF + 0.31, 0.03 },
			{ MID - HALF + 0.4, 0.01 },
		}, "rest")
		if not far then
			for i = 0, 3 do
				local grain = w.Loft.make(
					{ { -0.024, 0.004 }, { 0, 0.024 }, { 0.024, 0.004 } },
					{ sides = 5, crisp = 60, colour = sand }
				)
				held:Put(
					Small.move(
						w,
						grain,
						CFrame.new(0.006 * sin(i * 3), (if i < 2 then -0.42 else 0.1) + i * STEP, 0)
					),
					own("grain", { finish = "glow", line = false }),
					4
				)
			end
		end

		-- ── The glass ──
		held:Put(
			w.Loft.make({
				{ MID - HALF + 0.02, R * 0.76 },
				{ MID - HALF + 0.1, R * 0.95 },
				{ MID - 0.37, R },
				{ MID - 0.24, R * 0.74 },
				{ MID - 0.1, 0.075 },
				{ MID + 0.1, 0.075 },
				{ MID + 0.24, R * 0.74 },
				{ MID + 0.37, R },
				{ MID + HALF - 0.1, R * 0.95 },
				{ MID + HALF - 0.02, R * 0.76 },
			}, {
				sides = if far then 6 else 14,
				crisp = 180,
				colour = w.Colour.mix(c.glow, 0xFFFFFF, 0.6),
				bottom = false,
				top = false,
			}),
			own("glass", { finish = "clear", line = false }),
			2
		)
	end,
}
