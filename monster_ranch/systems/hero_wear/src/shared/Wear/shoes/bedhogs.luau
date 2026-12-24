--!native
--[[
	Bed Hogs: slippers. Two pigs, fast asleep, and nothing wakes them: not stairs, not puddles. Their ears flap when she runs.
	Page: design/hero/lands/plush.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Foot = require(Build.Foot)
local Plush = require(Build.Plush)
local V = Vector3.new
local abs, sin, cos, min, max, sqrt, rad =
	math.abs, math.sin, math.cos, math.min, math.max, math.sqrt, math.rad

local X = 0.36

return {
	id = "bedhogs",
	slot = "shoes",
	name = "Bed Hogs",
	set = "readyornot",
	tier = 3,
	channels = { "tip", "hair", "second", "accent" },
	make = function(w)
		local Field, Cut, Move = w.Field, w.Cut, w.Move
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local pink = mix(c.tip, 0xFFFFFF, 0.18)
		local follow = Foot.bind(w, { ankle = 0.5, soft = 0.12, toe = 0.2 })
		local at = w.Figure.bind("righthip"):Inverse()
		local tones = { tint = Plush.tone }

		local form = Field.column({
			{ 0.03, 0.265, 0.52, 0.32, X, 0, 2.2 },
			{ 0.13, 0.325, 0.61, 0.375, X, 0, 2.2 },
			{ 0.32, 0.328, 0.58, 0.37, X, 0, 2.1 },
			{ 0.48, 0.28, 0.4, 0.325, X },
			{ 0.58, 0.225, 0.26, 0.26, X },
		}, 0.08)
		local pig = Plush.new(w, {
			thread = c.accent,
			seams = {
				-- Over the back of the head, and where the sole is sewn on.
				{
					across = function(x)
						return x - X
					end,
					along = function(_, y, z)
						return z - y * 0.4
					end,
					on = function(_, y, z)
						return min(z + 0.34, y - 0.12)
					end,
					deep = 0.035,
				},
				{
					across = function(_, y)
						return y - 0.105
					end,
					-- (Only around it: under the sole there is no seam.)
					on = function(_, y)
						return y - 0.06
					end,
					along = function(x, _, z)
						return math.atan2(x - X, -z) * 0.42
					end,
					deep = 0.03,
				},
			},
		})
		local shoe = w.Skin.over(
			pig:Form(form),
			{ X - 0.4, -0.02, -0.74, X + 0.42, 0.66, 0.46 },
			if far then 0.22 else 0.122,
			{ colour = pink, rim = 1.35 }
		)
		pig:Paint(shoe, pink, {
			nap = function(x, y, z)
				if z < -0.3 or y < 0.12 then
					return nil :: any, 0
				end
				return math.atan2(x - X, -z) * 0.34, y
			end,
			size = 0.22,
		})
		if not far then
			local ink = mix(w.ink, c.hair, 0.12)
			-- Asleep: two bows, lashes, a cheek each.
			Cut.split(shoe, function(x, y, z)
				if z > -0.25 then
					return -0.1
				end
				local u, v = abs(x - X) - 0.165, y - 0.35
				local bow = 0.0135 - abs(sqrt(u * u + (v * 1.15) ^ 2) - 0.058)
				local best = if v < 0.012 then bow else -0.05
				for i = -1, 1 do
					local a = i * 0.62 - 1.57
					local du, dv = u - 0.058 * cos(a), v - 0.05 * sin(a)
					local t = du * cos(a) + dv * sin(a)
					local s = abs(dv * cos(a) - du * sin(a))
					if t > -0.01 and t < 0.034 then
						best = max(best, 0.009 - s)
					end
				end
				return best
			end, ink)
			Cut.split(shoe, function(x, y, z)
				return if z > -0.2
					then -0.1
					else 0.045 - sqrt((abs(x - X) - 0.255) ^ 2 + ((y - 0.235) * 1.4) ^ 2)
			end, mix(pink, c.hair, 0.55))
			-- Under the sole its belly: one sees it whenever she flies. Four trotters, folded, and a heart sewn on.
			local belly, trotter = mix(c.second, c.tip, 0.35), mix(c.hair, w.ink, 0.35)
			local function under(field: (number, number) -> number): any
				return function(x: number, y: number, z: number, _: number, ny: number): number
					if y > 0.12 or ny > -0.55 then
						return -0.1
					end
					return field(x - X, z + 0.09)
				end
			end
			Cut.split(
				shoe,
				under(function()
					return 1
				end),
				mix(pink, c.second, 0.15)
			)
			Cut.split(
				shoe,
				under(function(u, v)
					return 0.05 - 0.05 * sqrt((u / 0.2) ^ 2 + (v / 0.36) ^ 2) ^ 2
				end),
				belly
			)
			for _, one in { { 0.15, -0.27 }, { 0.165, 0.2 } } do
				local function foot(grow: number): any
					return under(function(u, v)
						local a, b = abs(u) - one[1], v - one[2]
						return 0.062 + grow - sqrt(a * a + (b * 0.72) ^ 2)
					end)
				end
				Cut.split(shoe, foot(0.013), w.ink)
				Cut.split(shoe, foot(0), pink)
				Cut.split(
					shoe,
					under(function(u, v)
						local a, b = abs(u) - one[1], v - one[2]
						-- (The hoof: its lower half, parted in the middle.)
						return min(
							0.062 - sqrt(a * a + (b * 0.72) ^ 2),
							b * (if one[2] > 0 then 1 else -1) - 0.01,
							abs(a) - 0.008
						)
					end),
					trotter
				)
			end
			local function heart(grow: number): any
				return under(function(u, v)
					u, v = abs(u), 0.02 - v
					return max(
						0.066 + grow - sqrt((u - 0.047) ^ 2 + (v - 0.045) ^ 2),
						min(0.107 + grow * 1.4 - u - max(-v, 0), 0.045 - v)
					)
				end)
			end
			Cut.split(shoe, heart(0.013), w.ink)
			Cut.split(shoe, heart(0), c.hair)
		end
		w:Put(
			Foot.apart(shoe, 0.034),
			{ name = "shoe", on = "leg", at = at, bind = follow, line = 0.034, tones = tones, far = true }
		)
		w:Cover(Field.pair(Field.grow(form, 0.03)))

		-- ── The snout ──
		local snout = w.Loft.make({
			{ -0.1, 0.125, 0.092, 0.092 },
			{ -0.07, 0.15, 0.114, 0.114 },
			{ 0, 0.142, 0.108, 0.108 },
			{ 0.05, 0.1, 0.078, 0.078 },
		}, {
			sides = if far then 6 else 12,
			crisp = 180,
			colour = mix(pink, c.hair, 0.4),
			bottom = true,
			top = false,
		})
		if not far then
			Cut.split(snout, function(x, y, z)
				return if y > -0.085 then -0.05 else 0.03 - sqrt((abs(x) - 0.052) ^ 2 + (z * 0.62) ^ 2)
			end, mix(c.hair, w.ink, 0.55))
		end
		w:Put(snout, {
			name = "snout",
			on = "leg",
			-- (Turned around Y: its lower end looks ahead.)
			at = at * CFrame.new(X, 0.25, -0.62) * CFrame.Angles(rad(84), 0, 0),
			bind = follow,
			line = 0.026,
			tones = tones,
			thin = false,
			far = true,
		})

		-- ── The roll one steps in by ──
		local ring = {}
		local MANY = if far then 6 else 11
		for i = 1, MANY do
			local a = 2 * math.pi * i / MANY
			ring[i] = V(X + 0.01 + sin(a) * 0.255, 0.53, -cos(a) * 0.29)
		end
		w:Put(
			Clay.roll(w, ring, 0.09, { closed = true, colour = c.second, uneven = 0.22, seed = 6, sides = 5 }),
			{
				name = "cuff",
				on = "leg",
				at = at,
				bind = follow,
				line = 0.026,
				tones = tones,
				thin = false,
				far = true,
			}
		)

		-- ── A curl at the other end ──
		if not far then
			local curl = {}
			for i = 0, 8 do
				local a = i * 1.05
				curl[i + 1] = V(X + sin(a) * 0.06, 0.34 + cos(a) * 0.06, 0.34 + 0.024 * i)
			end
			w:Put(
				Clay.roll(
					w,
					curl,
					0.026,
					{ colour = mix(pink, c.hair, 0.4), uneven = 0, sides = 4, ink = 3, ends = 0.8 }
				),
				{
					name = "curl",
					on = "leg",
					at = at,
					bind = follow,
					line = 0.02,
					tones = tones,
					thin = false,
				}
			)
		end

		-- ── Ears that hang over its eyes, and flap ──
		for side = 1, -1, -2 do
			local roots = { V((X + 0.17) * side, 0.5, -0.36), V((X - 0.17) * side, 0.5, -0.36) }
			local flap = w:Chain({
				name = "ears" .. side,
				kind = "own",
				above = (if side > 0 then "right" else "left") .. "ankle",
				points = { roots[1], roots[2], roots[2] + V(0, 0, -0.3) },
				from = { 0, 0 },
				move = function(i, s)
					local own, dt = s.own, s.dt
					local up = math.clamp(s.air.Y * 1.4 - s.jolt.Y * 0.09 + s.air.Z * 1.1, -12, 70)
					local tip = Move.spring(own, "tip" .. i, up, 15 + i, 0.16, dt)
					return CFrame.Angles(rad(tip + 2 * sin(s.time * 1.6 + i + side)), 0, 0)
				end,
			})
			for i, root in roots do
				local away = if i == 1 then side else -side
				local ear = w.Loft.make({
					{ -0.235, 0.02, 0.016, 0.016 },
					{ -0.17, 0.082, 0.026, 0.026 },
					{ -0.07, 0.108, 0.034, 0.034 },
					{ 0.02, 0.07, 0.034, 0.034 },
					{ 0.05, 0.03, 0.02, 0.02 },
				}, { sides = if far then 4 else 7, crisp = 180, colour = mix(pink, c.hair, 0.22) })
				w:Put(ear, {
					name = "ear",
					on = "waist",
					at = w.Figure.bind("waist"):Inverse()
						* CFrame.new(root)
						* CFrame.Angles(rad(52), 0, 0)
						* CFrame.Angles(0, 0, rad(24 * away)),
					bind = w.Hair.pin(flap, i),
					line = 0.026,
					tones = tones,
					thin = false,
					far = true,
				})
			end
		end
	end,
}
