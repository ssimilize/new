--!native
--[[
	Slow Runner: a cape of caramel sauce. Custard has carried it over his forehead all his life, and it runs: slowly, down her back, in long drops
	that grow, and are too comfortable to fall. On her shoulders lies the cream it was poured over, and a cherry holds it together.
	Won from Custard, the second champion of Jelly Lagoon (systems/folk Cast: custard).
]]
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

-- The runs of sauce: where on the cape (u), how far down they have got, how wide.
local RUNS = {
	{ -0.84, 0.66, 0.13 },
	{ -0.56, 0.92, 0.15 },
	{ -0.27, 0.74, 0.13 },
	{ 0.02, 1.04, 0.17 },
	{ 0.31, 0.8, 0.14 },
	{ 0.59, 0.97, 0.15 },
	{ 0.86, 0.7, 0.13 },
}
local BAY = 0.52 -- so far down it is one sheet

return {
	id = "slowrunner",
	slot = "cape",
	name = "Slow Runner",
	tier = 4,
	channels = {},
	make = function(w)
		local far, F, mix, Cut = w.far, w.Field, w.Colour.mix, w.Cut
		local sauce, deep, light = 0xD0712F, 0x9A4522, 0xF2A24E
		local gleam, cream, shade, cherry = 0xFFE3B0, 0xFFF9EC, 0xF1D9BC, 0xF0364F

		-- A column of the sheet ends in every bay, at both sides of every run and in its tip: round ends with few triangles.
		local edge = { { -1, BAY } }
		for i, run in RUNS do
			local u, down, wide = run[1], run[2], run[3]
			if far then
				table.insert(edge, { u, down })
			else
				table.insert(edge, { u - 0.72 * wide, BAY + (down - BAY) * 0.86 })
				table.insert(edge, { u, down })
				table.insert(edge, { u + 0.72 * wide, BAY + (down - BAY) * 0.86 })
			end
			local after = RUNS[i + 1]
			table.insert(edge, { if after then (u + wide + after[1] - after[3]) / 2 else 1, BAY - 0.03 })
		end
		local many = #edge - 1
		local _, place, bind = Cape.put(w, {
			long = 2.25,
			top = 2.94,
			wide = 1.04,
			deep = 0.9,
			round = 86,
			folds = 3,
			fold = 0.035,
			strands = 5,
			bones = 4,
			cells = { many, if far then 2 else 4 },
			edge = edge,
			steps = 1,
			outer = function(_, v)
				return if v < 0.12 then light else sauce
			end,
			inner = deep,
			finish = "satin",
			line = 0.034,
			thick = 0.05,
			shade = false,
			fly = { lift = 14, curl = 11, spread = 15, ripple = 7 },
			paint = {
				{
					-- Beside every run lies the shade of the next one.
					function(u, v)
						local best = -1
						for _, run in RUNS do
							local d = (u - run[1]) / run[3]
							if d > 0 and d < 1.5 and v < run[2] then
								best = max(best, 0.1 - abs(d - 0.92) * 0.32 - 0.16 * max(0, 0.2 - v) * 5)
							end
						end
						return best
					end,
					deep,
					"outer",
				},
				{
					-- And on it a long light, and a round one where it ends.
					function(u, v)
						local best = -1
						for _, run in RUNS do
							local d = (u - run[1]) / run[3]
							if abs(d) < 1.4 then
								local line = 0.045 * min(1, (run[2] - 0.24 - v) * 6, (v - 0.1) * 6)
									- abs(d + 0.36) * 0.12
								local dot = 0.05
									- sqrt(((d + 0.3) * 0.12) ^ 2 + ((v - run[2] + 0.13) * 1.6) ^ 2)
								best = max(best, line, dot)
							end
						end
						return best
					end,
					gleam,
					"outer",
				},
			},
		})

		-- ── The cream: four dabs from one collar bone to the other, each with its twist ──
		local eggs = {}
		for i, one in
			{
				{ 0, 0.26, 0.03 },
				{ 43, 0.22, 0.0 },
				{ -45, 0.23, 0.01 },
				{ 84, 0.2, -0.04 },
				{ -86, 0.19, -0.04 },
				{ 122, 0.16, -0.09 },
				{ -122, 0.16, -0.09 },
			}
		do
			local a, r = rad(one[1]), one[2]
			eggs[i] = F.egg(sin(a) * 0.61, 2.92 + one[3], 0.04 + cos(a) * 0.5, r * 1.12, r * 0.8, r)
		end
		local dabs = w.Skin.over(
			F.join(0.035, table.unpack(eggs)),
			{ -0.98, 2.6, -0.62, 0.98, 3.24, 0.92 },
			if far then 0.33 else 0.225,
			{ colour = cream }
		)
		if not far then
			Cut.split(dabs, function(x, y, z)
				return 2.86 + 0.03 * sin(x * 12) + 0.02 * sin(z * 15) - y
			end, shade)
			-- Piped: every dab has the lines of the nozzle, all turned the same way.
			Cut.split(dabs, function(x, y, z)
				local a = math.atan2(x, z - 0.04)
				local k = (a / rad(14.4) + (y - 2.9) * 3.2) % 1 - 0.5
				return if y < 2.88 then -1 else 0.009 - abs(k) * rad(14.4) * 0.62
			end, mix(shade, w.ink, 0.12))
		end
		w:Put(dabs, {
			name = "cream",
			bind = "body",
			home = "waist",
			far = true,
			line = 0.034,
			thin = false,
			tones = false,
		})

		-- ── The cherry: behind her neck, where one sees it from behind; it nods ──
		local at = V(0, 3.12, 0.62)
		local chain = w:Chain({
			name = "cherry",
			kind = "own",
			above = "waist",
			points = { at, at + V(0, 0.2, 0) },
			from = { 0, 0 },
			move = function(i, s)
				if i > 1 then
					return CFrame.identity
				end
				-- He balances it, that is why he is so careful: it rolls a little, and never off.
				local own = s.own
				local x = w.Move.spring(
					own,
					"x",
					math.clamp(s.jolt.X * 0.12 - s.turn * 0.1, -26, 26),
					8,
					0.12,
					s.dt
				)
				local z = w.Move.spring(
					own,
					"z",
					math.clamp(s.jolt.Z * 0.1 + s.air.Z * 0.4, -20, 20),
					8,
					0.12,
					s.dt
				)
				local hop = w.Move.spring(own, "y", math.clamp(-s.jolt.Y * 0.004, -0.05, 0.2), 11, 0.18, s.dt)
				return CFrame.new(-x * 0.0025, max(hop, -0.03), z * 0.0025)
					* CFrame.Angles(rad(z), 0, rad(x + 4 * sin(s.time * 1.2)))
			end,
		})
		local pin = w.Hair.pin(chain, 1)
		local R = 0.19
		local round = {}
		local steps = if far then 4 else 6
		for i = 0, steps do
			local a = math.pi * i / steps
			-- A dent on top, as cherries have it.
			local y = -cos(a) * R * 0.94 - (if i == steps then 0.05 elseif i == steps - 1 then 0.004 else 0)
			round[i + 1] = { y, max(sin(a) * R, 0.004) }
		end
		local ball = w.Loft.make(
			round,
			{ sides = if far then 6 else 10, crisp = 180, colour = cherry, bottom = false, top = false }
		)
		if not far then
			Cut.split(ball, function(x, y, z)
				return -0.055 - y + 0.3 * x - 0.15 * z
			end, mix(cherry, w.ink, 0.34))
			Cut.split(ball, function(x, y, z)
				return 0.042 - sqrt((x + 0.07) ^ 2 + (y - 0.07) ^ 2 + (z - 0.15) ^ 2)
			end, 0xFFFFFF)
		end
		local function top(shape: any, name: string, more: any?)
			local own = {
				name = name,
				bind = pin,
				home = "waist",
				far = true,
				line = 0.03,
				thin = false,
				tones = false,
				finish = "satin",
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(Small.move(w, shape, CFrame.new(at + V(0, 0.08, 0))), name and own)
		end
		top(ball, "cherry")
		if not far then
			local stem = {}
			for i = 0, 5 do
				local t = i / 5
				stem[i + 1] =
					{ 0.12 + 0.34 * t, if i == 5 then 0.034 else 0.02, nil, nil, 0.16 * t * t, 0.06 * t }
				stem[i + 1][3], stem[i + 1][4] = stem[i + 1][2], stem[i + 1][2]
			end
			top(
				w.Loft.make(stem, { sides = 5, crisp = 80, colour = 0x5FA83A }),
				"stem",
				{ line = 0.022, finish = "matt" }
			)
		end
		if far then
			return
		end

		-- ── Drops that are under way: each on a run, it grows, slides as far as its end, and is taken back into the sauce ──
		local homes, points = {}, {}
		for i, k in { 2, 6 } do
			local run = RUNS[k]
			homes[i] = { place(run[1], run[2] - 0.12, 0.05), bind }
			points[i] = homes[i][1]
		end
		points[3] = points[2] + V(0, 0.1, 0)
		local slow = w:Chain({
			name = "drops",
			kind = "own",
			above = "waist",
			points = points,
			from = { 0, 0, 0 },
			move = function(i, s)
				if i > 2 then
					return CFrame.identity
				end
				local t = (s.time * 0.11 + i * 0.37) % 1
				-- It hangs lower and lower below the hem, shivers, and is drawn up again.
				local down = if t < 0.86 then 0.3 * (t / 0.86) ^ 2.2 else 0.3 * (1 - (t - 0.86) / 0.14) ^ 2
				local back = w.Move.spring(s.own, "b" .. i, math.clamp(s.air.Z * 0.03, 0, 0.7), 5, 0.4, s.dt)
				return CFrame.new(0.012 * sin(s.time * 5 + i), -down + back * 0.4, 0.03 + back)
			end,
		})
		for i, home in homes do
			local r = 0.085 + 0.012 * (i % 2)
			local drop = w.Loft.make({
				{ -r * 1.0, 0.012 },
				{ -r * 0.8, r * 0.62 },
				{ -r * 0.2, r },
				{ r * 0.6, r * 0.82 },
				{ r * 1.7, r * 0.34 },
				{ r * 2.7, 0.01 },
			}, { sides = 7, crisp = 180, colour = sauce, bottom = false, top = false })
			Cut.split(drop, function(x, y, z)
				return 0.026 - sqrt((x + r * 0.4) ^ 2 + (y - r * 0.2) ^ 2 + (z - r * 0.8) ^ 2)
			end, gleam)
			w:Put(Small.move(w, drop, CFrame.new(home[1] + V(0, -0.16, 0.0))), {
				name = "drop",
				bind = w.Hair.pin(slow, i),
				home = "waist",
				finish = "satin",
				line = 0.026,
				tones = false,
				thin = false,
			})
		end
	end,
}
