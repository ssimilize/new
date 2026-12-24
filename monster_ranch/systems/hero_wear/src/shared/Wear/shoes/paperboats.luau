--!native
--[[
	Paper Boats: a folded boat for each foot, bow and stern up, its sail parted by her leg. It has taken in ink. Under the keel lies a
	blot that is a paw by accident. Page: design/hero/lands/toon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fold = require(Build.Fold)
local Foot = require(Build.Foot)
local Wet = require(Build.Wet)
local V = Vector3.new

return {
	id = "paperboats",
	slot = "shoes",
	name = "Paper Boats",
	set = "stillwet",
	tier = 3,
	channels = { "main", "metal", "second", "glow" },
	make = function(w)
		local Field, mix = w.Field, w.Colour.mix
		local c = w.colours
		local far = w.far
		local ink, light, blue = Wet.colours(w)
		local X = 0.378
		local bind = Foot.bind(w, { ankle = 1.2, soft = 0.02, toe = 0 })
		local function at(x: number, y: number, z: number): Vector3
			return V(X + x, y, z)
		end

		-- What slopped over: at the bow, at the outer side, behind.
		local slop, shine = Wet.run(w, nil, {
			{
				{
					{ X + 0.2, 0.36, -0.5 },
					{ X + 0.2, 0.22, -0.42 },
					{ X + 0.21, 0.13, -0.38 },
				},
				{ 0.08, 0.04, 0.05 },
			},
			{ { { X + 0.28, 0.4, -0.2 }, { X + 0.25, 0.22, -0.18 } }, { 0.09, 0.034 } },
			{ { { X + 0.15, 0.42, 0.42 }, { X + 0.16, 0.2, 0.34 } }, { 0.09, 0.04 } },
			{ { { X - 0.18, 0.36, -0.5 }, { X - 0.19, 0.17, -0.4 } }, { 0.07, 0.036 } },
		})
		local wave = mix(c.glow, c.second, 0.3)
		local PAW = {
			{ 0, 0.02, 0.105, 0.09 },
			{ -0.105, -0.1, 0.042, 0.055 },
			{ -0.035, -0.155, 0.044, 0.06 },
			{ 0.045, -0.15, 0.044, 0.058 },
			{ 0.115, -0.085, 0.04, 0.052 },
		}
		local boat = Fold.new(w, {
			paper = c.main,
			print = c.metal,
			dots = mix(c.metal, c.accent, 0.62),
			step = 0.055,
			over = Wet.on(w, slop, shine),
			draw = function(colour, x, y, z, front, panel)
				if far or not front then
					return colour
				end
				if panel.name == "sole" then
					local u, v = x - X, z + 0.02
					local best = -1
					for i, one in PAW do
						local a, b = (u - one[1]) / one[3], (v - one[2]) / one[4]
						-- The pad is broad behind and has a dent there.
						if i == 1 and b > 0 then
							b += 0.35 * (1 - math.abs(a)) - 0.12
						end
						best = math.max(best, (1 - math.sqrt(a * a + b * b)) * math.min(one[3], one[4]))
					end
					-- It is a blot first: arms and a few splashes around it.
					local turn = math.atan2(u, v)
					local far1 = math.sqrt(u * u + v * v)
					best = math.max(
						best,
						0.012
							- math.abs(far1 - 0.2 - 0.03 * math.sin(turn * 3))
							- 0.02 * math.abs(math.sin(turn * 4.5))
					)
					return if best > 0 then ink else nil
				elseif panel.name == "hull" then
					-- The water line, drawn with a blue pencil: a child's waves.
					local s = (z * 5.2) % 1
					local line = 0.115 + 0.05 * math.abs(math.sin(math.pi * s))
					return if math.abs(y - line) < 0.0095 then wave else nil
				end
				return nil
			end,
		})
		local down = V(0, 9, 0)
		local axis = at(0, 0, -0.08)
		-- Along the keel from bow to stern: { x, y, z } of the sole, of the edge above it.
		local BOW, STERN = at(0, 0.52, -0.86), at(0, 0.47, 0.6)
		local K1, K2 = at(0, 0.035, -0.55), at(0, 0.03, 0.38)
		local soles, walls = {}, {}
		for side = 1, -1, -2 do
			local s1, s2 = at(0.185 * side, 0.012, -0.27), at(0.175 * side, 0.012, 0.14)
			local g1, g2, g3 =
				at(0.265 * side, 0.3, -0.36), at(0.28 * side, 0.265, -0.08), at(0.26 * side, 0.28, 0.2)
			local own = { from = axis, name = "hull" }
			boat:Panel({ K1, BOW, g1 }, own)
			boat:Panel({ K1, g1, s1 }, own)
			boat:Panel({ s1, g1, g2 }, own)
			boat:Panel({ s1, g2, s2 }, own)
			boat:Panel({ s2, g2, g3 }, own)
			boat:Panel({ s2, g3, K2 }, own)
			boat:Panel({ K2, g3, STERN }, own)
			soles[side], walls[side] = { s1, s2 }, { g1, g2, g3 }
			-- The sail: its two halves stand on either side of her leg and lean away from it, broad enough to be seen from before.
			local peak = if side > 0 then at(0.4, 0.62, -0.07) else at(-0.3, 0.42, -0.07)
			local a, b = at(0.268 * side, 0.255, -0.31), at(0.268 * side, 0.255, 0.16)
			local m = at((if side > 0 then 0.33 else 0.262) * side, 0.25, -0.075)
			boat:Panel({ a, m, peak }, { from = axis })
			boat:Panel({ m, b, peak }, { from = axis })
		end
		boat:Panel({ K1, soles[1][1], soles[1][2], K2, soles[-1][2], soles[-1][1] }, {
			from = down,
			along = V(1, 0, 0),
			name = "sole",
			level = 1,
		})
		boat:Put({
			name = "shoe",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = bind,
			line = 0.032,
		})

		-- ── It has taken in ink: her leg stands in it ──
		local pool = w.Shape.new()
		local owner = pool:Part("box")
		local rim = {
			at(0, 0.27, -0.6),
			at(0.235, 0.215, -0.34),
			at(0.255, 0.2, -0.08),
			at(0.235, 0.21, 0.19),
			at(0, 0.26, 0.42),
			at(-0.235, 0.21, 0.19),
			at(-0.255, 0.2, -0.08),
			at(-0.235, 0.215, -0.34),
		}
		local middle = pool:Vertex(X, 0.235, -0.06)
		local ids = {}
		for i, p in rim do
			ids[i] = pool:Vertex(p.X, p.Y, p.Z)
		end
		for i = 1, #ids do
			pool:Triangle(middle, ids[i], ids[i % #ids + 1], ink, 1, owner)
		end
		if not far then
			w.Cut.split(pool, function(x, _, z)
				local u, v = x - X, z + 0.06
				local r = math.sqrt(u * u + (v * 0.72) ^ 2)
				return math.min(0.012 - math.abs(r - 0.226), v * -1 - 0.05, u + 0.02)
			end, light)
			w.Cut.split(pool, function(x, _, z)
				local u, v = x - X, z + 0.06
				local r = math.sqrt(u * u + (v * 0.72) ^ 2)
				return math.min(0.009 - math.abs(r - 0.222), v - 0.06, -u + 0.05)
			end, blue)
		end
		w:Put(pool, {
			name = "pool",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = bind,
			line = false,
			tones = false,
			thin = false,
			finish = "satin",
		})
		w:Cover(Field.pair(function(x: number, y: number, z: number): number
			return math.max(math.abs(x - X) - 0.3, math.abs(z + 0.1) - 0.6, y - 0.25)
		end))
	end,
}
