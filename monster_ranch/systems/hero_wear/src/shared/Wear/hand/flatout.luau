--!native
--[[
	Flat Out: a rolling pin of clay as tall as she is. On its roller stand paws and stars, so whatever it has rolled over looks as if
	somebody had walked there. When she uses it the roller spins, and stops a little too late.
	Page: design/hero/lands/clay.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Clay = require(script.Parent.Parent.Parent.Build.Clay)
local V = Vector3.new
local sin, cos, max, sqrt = math.sin, math.cos, math.max, math.sqrt

local LOW, TOP, R = 0.42, 2.12, 0.27 -- of the roller

return {
	id = "flatout",
	slot = "hand",
	name = "Flat Out",
	set = "byhand",
	tier = 3,
	sound = "thud",
	channels = { "metal", "accent", "second", "main" },
	make = function(w)
		local c, mix, Cut, Move = w.colours, w.Colour.mix, w.Cut, w.Move
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 17,
			bones = { { at = V(0, LOW, 0) } },
			move = function(_, s)
				-- It turns on its axle by itself when she turns, and has to be stopped.
				local turn = Move.spring(s.own, "turn", math.clamp(s.turn * 0.5, -90, 90), 4, 0.16, s.dt)
				return CFrame.Angles(0, math.rad(turn + Held.round(s, 1.3, 3)), 0)
			end,
		})
		local tones = { tint = Clay.tone }
		local function own(name: string, more: any?): any
			local put = { name = name, tones = table.clone(tones), line = 0.028, thin = false, far = true }
			for k, v in more or {} do
				put[k] = v
			end
			return put
		end

		-- ── The handles: rolls with a fat end, the lower one is the one she holds ──
		held:Put(
			Clay.roll(
				w,
				{
					V(0, -0.95, 0),
					V(0, -0.86, 0),
					V(0, -0.7, 0),
					V(0, -0.2, 0),
					V(0.01, 0.2, 0),
					V(0, 0.46, 0),
				},
				function(t)
					return if t < 0.45 then 0.135 - 0.05 * max(0, t * 2.6 - 0.35) else 0.09
				end,
				{ colour = c.accent, sides = 7, seed = 41, uneven = 0.08, ends = 0.75 }
			),
			own("handle")
		)
		held:Put(
			Clay.roll(
				w,
				{ V(0, 2.08, 0), V(0, 2.3, 0), V(0.01, 2.46, 0), V(0, 2.62, 0), V(0, 2.7, 0) },
				function(t)
					return 0.09 + 0.05 * math.clamp(t * 2 - 0.6, 0, 1)
				end,
				{ colour = c.accent, sides = 7, seed = 42, uneven = 0.08, ends = 0.7 }
			),
			own("handle")
		)

		-- ── The roller ──
		local rows = {
			{ LOW, 0.12 },
			{ LOW + 0.02, R * 0.86 },
			{ LOW + 0.1, R * 1.02 },
			{ LOW + 0.5, R * 1.03 },
			{ LOW + 0.95, R * 0.98 },
			{ LOW + 1.35, R * 1.02 },
			{ TOP - 0.1, R * 1.03 },
			{ TOP - 0.02, R * 0.88 },
			{ TOP, 0.12 },
		}
		local roller = w.Loft.make(rows, {
			sides = if far then 7 else 15,
			crisp = 70,
			colour = c.metal,
			wave = function(degrees: number): number
				return 1 + 0.03 * sin(math.rad(degrees * 2 + 30))
			end,
		})
		if not far then
			-- What stands on it, laid on from the box: a paw, a star, a paw, turned as they came.
			local function on(high: number, turn: number, lean: number, form: (number, number) -> number): any
				local ca, sa = cos(math.rad(lean)), sin(math.rad(lean))
				return function(x: number, y: number, z: number): number
					local r = sqrt(x * x + z * z)
					if r < R * 0.8 then
						return -0.1
					end
					local a = (math.deg(math.atan2(x, -z)) - turn + 180) % 360 - 180
					local u, v = math.rad(a) * R, y - high
					return form(u * ca + v * sa, v * ca - u * sa)
				end
			end
			local function paw(u: number, v: number): number
				local best = 0.092 - sqrt((u * 0.88) ^ 2 + (v + 0.05) ^ 2)
				for _, one in { { -0.115, 0.04 }, { -0.042, 0.108 }, { 0.042, 0.108 }, { 0.115, 0.04 } } do
					best = max(best, 0.042 - sqrt((u - one[1]) ^ 2 + (v - one[2]) ^ 2))
				end
				return best
			end
			local function star(u: number, v: number): number
				local k = (math.atan2(u, v) / (2 * math.pi) * 5 + 0.5) % 1 - 0.5
				return (0.17 - 0.17 * math.abs(k)) - sqrt(u * u + v * v)
			end
			for i, one in
				{
					{ 0.72, 10, 14, paw, c.main },
					{ 1.18, -28, -12, paw, c.main },
					{ 1.62, 18, 10, paw, c.main },
					{ 0.95, 128, 0, star, c.second },
					{ 1.55, 140, 20, star, c.second },
					{ 0.8, 232, -16, paw, c.main },
					{ 1.3, 222, 12, paw, c.main },
				}
			do
				local shape = on(LOW + one[1] - 0.42, one[2], one[3], one[4])
				local edge = mix(Clay.tone(c.metal), w.ink, 0.35)
				Cut.split(roller, function(x, y, z)
					return shape(x, y, z) + 0.018
				end, edge)
				Cut.split(roller, shape, one[5])
				Cut.split(roller, function(x, y, z)
					return math.min(shape(x, y, z), 0.016 - shape(x, y - 0.0, z)) - 0.004 * (i % 2)
				end, mix(one[5], 0xFFFFFF, 0.3))
			end
		end
		held:Put(roller, own("roller", { line = 0.034 }), 2)
	end,
}
