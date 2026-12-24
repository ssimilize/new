--!native
--[[
	Lucky Dots: a cloth over the top of her head, tied at her right; its two ends are flags of their own. Whoever counts the dots gets
	another number every time. Under it sits `saltandwind`, and any other hair as well: it is pressed flat.
	Page: systems/hero_hair/notes/anime_heads.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Ribbon = require(Systems.HeroWear.Build.Ribbon)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Cap = require(Build.Cap)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, sqrt, abs, max, min =
	math.rad, math.sin, math.cos, math.sqrt, math.abs, math.max, math.min

local KNOT = V(1.36, 0.3, 0.42)

return {
	id = "knottedcloth",
	slot = "hat",
	name = "Lucky Dots",
	set = "grandvoyage",
	tier = 3,
	channels = { "accent", "second" },
	make = function(w)
		Painted(w)
		local c, far, HEAD, mix = w.colours, w.far, w.M.head, w.Colour.mix
		local coral, cream = c.accent, c.second
		local deep = w.Cut.shade(coral, 1)
		local act = Act.new(w, { { "hat", V(0, 0.4, 0.1), Act.loose({ much = 0.35 }) } })

		-- Tight over the brow, looser behind, where the wind has got under it.
		local form = w.Field.join(
			0.3,
			w.Field.egg(0, 0.18, 0.06, 1.31, 1.2, 1.34),
			w.Field.egg(0.05, 0.5, 0.42, 1.08, 0.86, 1.04)
		)
		local function line(turn: number): number
			local a = rad(turn)
			-- High on the brow, down over the ears, lowest behind; a little lower at the knot.
			return 0.29 + 0.3 * cos(a) - 0.05 * sin(a) + 0.05 * cos(2 * a)
		end
		Cap.press(w, form, line, 0.32, 0.07)
		-- Dots in rows that run round the head, every second row shifted.
		local function dots(a: number, b: number, z: number): number
			local r = sqrt(a * a + z * z)
			local high = math.atan2(b - 0.1, r)
			local row = high / 0.3
			local n = math.floor(row + 0.5)
			local at = n * 0.3
			local many = max(math.floor(2 * math.pi * cos(at) / 0.36 + 0.5), 1)
			local turn = math.atan2(a, -z) / (2 * math.pi) * many + (if n % 2 == 0 then 0.5 else 0)
			local u = (turn - math.floor(turn + 0.5)) / many * 2 * math.pi * cos(at)
			local v = high - at
			return 0.088 - sqrt(u * u + v * v) * 1.3
		end
		local crease = mix(coral, w.ink, 0.6)
		Cap.shell(w, {
			name = "cloth",
			form = form,
			line = line,
			colour = coral,
			step = if far then 24 else 11,
			rows = if far then 4 else 7,
			wall = 0.1,
			ink = 0.034,
			shapes = {
				{ field = dots, colour = cream },
				{
					-- Folds that run together at the knot.
					field = function(a: number, b: number, z: number): number
						local d = V(a, b, z) - KNOT
						local long = d.Magnitude
						if long > 1.35 or long < 0.1 then
							return -1
						end
						local way = math.atan2(d.Y, -d.Z)
						local best = -1
						for _, at in { { 0.35, 1.25 }, { 0.95, 1.0 }, { 1.7, 0.8 }, { 2.5, 1.1 } } do
							if long < at[2] then
								best = max(
									best,
									0.013 * (1 - long / at[2])
										+ 0.002
										- abs(way - at[1] - 0.12 * long) * min(long, 0.5)
								)
							end
						end
						return best
					end,
					colour = crease,
				},
			},
		})
		-- Its hem: a narrow roll, darker where it goes under.
		Cap.roll(w, {
			name = "hem",
			form = form,
			line = line,
			high = 0.075,
			lift = 0.06,
			colour = coral,
			shade = deep,
			step = if far then 36 else 16,
			sides = 5,
		})

		-- ── The knot and its ends ──
		local place = CFrame.new(KNOT) * CFrame.Angles(0, rad(-70), rad(12))
		local knot = Small.ball(w, 0.17, coral, { sides = 9, rows = 5, flat = 1.15, front = 0.8 })
		if not far then
			w.Cut.split(knot, function(x, y)
				return max(0.011 - abs(x - 0.05 + 0.25 * y * y), 0.01 - abs(x + 0.07 - 0.3 * y * y))
			end, crease)
		end
		local own = Small.at(w, place.Position, place.Rotation)
		own.name, own.bind, own.finish, own.line, own.far, own.thin, own.tones =
			"knot", act.hat, "matt", 0.032, true, false, false
		w:Put(knot, own)
		for i, path in
			{
				{
					KNOT + V(0.06, -0.02, 0.04),
					KNOT + V(0.4, -0.12, 0.3),
					KNOT + V(0.78, -0.02, 0.52),
					KNOT + V(1.18, -0.24, 0.66),
				},
				{
					KNOT + V(0.04, -0.08, 0.02),
					KNOT + V(0.26, -0.44, 0.24),
					KNOT + V(0.56, -0.68, 0.4),
					KNOT + V(0.82, -1.04, 0.44),
				},
			}
		do
			for k, p in path do
				path[k] = HEAD + p
			end
			local shape, curve = Ribbon.make(w, {
				path = path,
				wide = if i == 1 then 0.4 else 0.36,
				out = V(0.3, 0.1, -1),
				slant = if i == 1 then 0.16 else -0.14,
				fold = -0.45,
				rings = if far then 4 else 8,
				colour = coral,
				shade = deep,
				twist = 20,
			})
			if not far then
				local long = 0
				for k = 2, #curve do
					long += (curve[k] - curve[k - 1]).Magnitude
				end
				w.Cut.split(shape, function(_, _, _, _, _, _, p, q)
					local s = p * long / 0.27
					local u = (s - math.floor(s) - 0.5) * 0.27
					local v = (q - (if math.floor(s) % 2 == 0 then 0.35 else -0.3)) * 0.19
					return if p < 0.16 then -0.1 else 0.066 - sqrt(u * u + v * v)
				end, cream)
			end
			local chain = w:Chain({
				name = "cloth",
				kind = "cloth",
				above = "neck",
				points = w.Lock.along(curve, 3),
				stiff = 0.24,
				damp = 0.36,
				heavy = 0.5,
				wind = 1.4,
			})
			w:Put(shape, {
				name = "flag",
				bind = chain,
				home = "neck",
				finish = "matt",
				line = 0.03,
				tones = false,
				far = true,
				thin = false,
			})
		end
	end,
}
