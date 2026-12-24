--!native
--[[
	Tonight's Moon: the open coat of somebody who guards the moon, over a jacket that is laid over itself in front, its band teal. On its back stands the moon as it is
	tonight (hero_wings Build/Moon), along its hem and the ends of its wide sleeves grows silver grass with a few white rabbits.
	Night outside, moonlight inside. Measures: build/tailor/moonpatrol/SKETCH.md and hero_wings Build/Haori (the sash and the sheath lie on it).
]]
local Wings = game:GetService("ReplicatedStorage").Systems.HeroWings
local Haori = require(Wings.Build.Haori)
local Moon = require(Wings.Build.Moon)
local Sweep = require(Wings.Build.Sweep)
local Tint = require(Wings.Build.Tint)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.034
-- The middle of the moon on her back and its radius: above the sash, below her hair.
local MOONY, MOONR = 2.3, 0.42
local BAND = 0.11

return {
	id = "nighthaori",
	slot = "top",
	name = "Tonight's Moon",
	set = "moonpatrol",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow", "tip" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt, atan2 = math.abs, math.min, math.max, math.sqrt, math.atan2
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local slate = c.second
		local silver = c.metal
		local band = Tint.seen(mix(cloth, c.metal, 0.2), cloth, 0.07)
		local lining = Tint.seen(mix(c.accent, cloth, 0.14), cloth, 0.2)
		local function dim(colour: number): number
			return mix(colour, Cut.shade(colour, 1), 0.5)
		end
		local trunk = Torso.bind(w)

		-- ── The jacket: only what the open coat shows. Her left front lies over her right one, one band runs along both of
		-- them and round the neck (no buttons and no standing collar: those are the uniform of a known show) ──
		local JACKET = {
			{ 1.9, 0.43, 0.395, 0.38 },
			{ 2.1, 0.425, 0.4, 0.37 },
			{ 2.4, 0.43, 0.415, 0.37 },
			{ 2.65, 0.425, 0.4, 0.36 },
			{ 2.82, 0.375, 0.355, 0.335 },
			{ 2.93, 0.315, 0.305, 0.3 },
			{ 3.0, 0.29, 0.285, 0.28 },
			{ 3.06, 0.284, 0.28, 0.275 }, -- (as high as her neck is left out: or one looks through it at the collar behind)
		}
		local teal = Tint.seen(c.tip or c.main, slate, 0.16)
		local shirt = mix(c.accent, 0xFFFFFF, 0.7)
		-- Studs behind the edge of the front that begins at her left (side = 1) or right (-1) of the neck.
		local function lap(x: number, y: number, side: number): number
			return -0.853 * (x * side + 0.2) - 0.521 * (y - 3.02)
		end
		local jacket = Loft.make(JACKET, {
			sides = if w.far then 6 else 14,
			from = -84,
			to = 84,
			bottom = false,
			top = false,
			crisp = 100,
			colour = slate,
		})
		local WIDTH = 0.09
		Cut.split(jacket, function(x, y)
			return min(-lap(x, y, 1), -lap(x, y, -1))
		end, shirt)
		for side = -1, 1, 2 do
			local function on(rule: any): any
				return function(x: number, y: number): number
					local d = rule(lap(x, y, side))
					return if side < 0 then min(d, -lap(x, y, 1)) else d
				end
			end
			Cut.split(
				jacket,
				on(function(d)
					return min(d, WIDTH - d)
				end),
				teal
			)
			if not w.far then
				Cut.split(
					jacket,
					on(function(d)
						return 0.0105 - min(abs(d), abs(d - WIDTH))
					end),
					w.ink
				)
			end
		end
		w:Put(jacket, {
			name = "jacket",
			bind = trunk,
			line = false,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number): number
					-- What the coat and the collar throw.
					return max(abs(x + 0.02) - 0.17 - 0.06 * (2.95 - y), y - 2.87)
				end,
			},
		})
		local collar = Loft.make({
			{ 2.9, 0.322, 0.317, 0.32 },
			{ 2.96, 0.316, 0.314, 0.32 },
			{ 3.04, 0.308, 0.308, 0.322 },
			{ 3.11, 0.306, 0.31, 0.33 },
			{ 3.12, 0.288, 0.292, 0.31 },
			{ 3.0, 0.272, 0.272, 0.282 },
		}, {
			sides = if w.far then 10 else 20,
			from = 40,
			to = 320,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { teal, teal, teal, teal, Lay.tone(teal) },
			lift = function(degrees)
				-- It comes down to where the bands on the jacket begin.
				local near = math.clamp((105 - min(degrees, 360 - degrees)) / 65, 0, 1)
				return -0.085 * near * near
			end,
		})
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number): number
					return max(-x - 0.2, 2.955 - y)
				end,
			},
		})

		-- ── The coat ──
		local FROM = 25
		local half = Haori.half
		local coat, body = Skirt.make(w, {
			rows = Haori.ROWS,
			inner = { 4, 6, 8 },
			sides = if w.far then 18 else 34,
			from = FROM,
			to = 360 - FROM,
			colour = cloth,
			inside = lining,
			thick = 0.032,
			front = half,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, b, k)
				return if inside(x, z, a, k) then -0.3 else rule(x, y, z, a, b, k)
			end
		end
		-- Studs from its front edge and from the neck, on the cloth.
		local rim = {}
		for i, r in Haori.ROWS do
			-- (Skirt lays them by their angle, so where she is flat they lie a little farther out.)
			local s = min(half(r[1]) / r[3], 0.95)
			rim[i] = s / sqrt((s / r[2]) ^ 2 + (1 - s * s) / r[3] ^ 2)
		end
		local function out(y: number): number
			local i = 2
			while i < #rim and Haori.ROWS[i][1] > y do
				i += 1
			end
			local p, q = Haori.ROWS[i - 1][1], Haori.ROWS[i][1]
			return rim[i - 1] + (rim[i] - rim[i - 1]) * (p - y) / (p - q)
		end
		local function edge(x: number, y: number, z: number): number
			local neck = (3.045 - y) * 1.25
			return if z < 0 then min(abs(x) - out(y), neck) else neck
		end
		-- The meadow: studs along the hem from the middle of her back, to her right; studs above it.
		Haori.meadow(w, coat, function(x, y, z, a, _, k)
			if inside(x, z, a, k) then
				return nil, nil
			end
			return Haori.along(x, z), y - Haori.HEM
		end, {
			ground = cloth,
			tall = 1,
			grass = {
				-1.75,
				-1.5,
				-1.28,
				-1.02,
				-0.78,
				-0.56,
				-0.36,
				0.09,
				0.28,
				0.68,
				0.86,
				1.06,
				1.3,
				1.5,
				1.74,
			},
			rabbits = { { -0.07, "up", 1 }, { 0.5, "sit", -1 }, { 1.62, "hop", 1 } },
		})
		-- The moon.
		local function back(x: number, y: number, z: number): (number?, number?)
			if z < 0.1 then
				return nil, nil
			end
			return x, y - MOONY
		end
		Moon.paint(w, coat, function(x, y, z, a, _, k)
			if inside(x, z, a, k) then
				return nil, nil
			end
			return back(x, y, z)
		end, { r = MOONR, ground = cloth })
		if not w.far then
			-- Four small stars round it.
			local glint = Tint.seen(c.glow, cloth, 0.3)
			for _, one in
				{ { -0.36, 2.75, 0.05 }, { 0.38, 2.71, 0.042 }, { 0.46, 1.94, 0.052 }, { -0.49, 1.98, 0.04 } }
			do
				local star = Cut.poly(Cut.star(one[3], 0.34, 4))
				Cut.split(
					coat,
					outer(function(x, y, z)
						return if z < 0.05 then -0.3 else star(x - one[1], y - one[2])
					end),
					glint
				)
			end
		end
		-- The flat band along both edges and round the neck.
		Lay.on(
			w,
			coat,
			outer(function(x, y, z)
				return BAND - edge(x, y, z)
			end),
			band,
			INK * 0.8
		)
		if not w.far then
			-- Its outermost edge is inked: there one sees no hull from the front.
			Cut.split(
				coat,
				outer(function(x, y, z)
					return if z < 0 then 0.017 - (abs(x) - out(y)) else -0.3
				end),
				w.ink
			)
			-- A slit at each side: the sash that holds the sheath goes into it (hero_wings cape/sashend) and passes under both fronts.
			Cut.split(
				coat,
				outer(function(_, y, z)
					return min(0.022 * math.clamp((1.76 - y) / 0.1, 0, 1) + 0.002 - abs(z - 0.03), 1.76 - y)
				end),
				w.ink
			)
		end
		-- Moonlight inside only near the edges; deeper it is night again.
		Cut.split(coat, function(x, y, z, a, _, k)
			if not inside(x, z, a, k) then
				return -0.3
			end
			return min(y - Haori.HEM - 0.2, if z < 0 then abs(x) - out(y) - 0.2 else 0.3)
		end, Lay.tone(cloth))

		-- The sleeves, first as numbers: how far the cloth is from the arm, so many studs down from the shoulder.
		local SLEEVE = {
			{ -0.2, 0.05, 0.05, 0.05, 0.05 },
			{ -0.17, 0.12, 0.12, 0.12, 0.12 },
			{ -0.08, 0.2, 0.19, 0.2, 0.2 },
			{ 0.05, 0.228, 0.205, 0.222, 0.225 },
			{ 0.25, 0.245, 0.2, 0.235, 0.25 },
			{ 0.5, 0.295, 0.195, 0.26, 0.31 },
			{ 0.8, 0.375, 0.19, 0.295, 0.42 },
			{ 1.1, 0.445, 0.18, 0.325, 0.5 },
			{ 1.4, 0.485, 0.17, 0.345, 0.55 },
			{ 2.1, 0.5, 0.17, 0.35, 0.58 },
		}
		local column = {}
		for i = #SLEEVE - 1, 1, -1 do
			local o = SLEEVE[i]
			table.insert(column, { -o[1], (o[2] + o[3]) / 2, o[4], o[5], (o[2] - o[3]) / 2 })
		end
		Sleeve.line(w, coat, column, 0.028)
		local hanging = Sleeve.hanging(w, column)
		w:Put(coat, {
			name = "coat",
			bind = Haori.hang(w),
			line = function(_, y)
				return if y > 3.0 then 0.02 else INK
			end,
			thin = if w.far then false else nil,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return y - 1.9
					end
					-- Beside the sleeves, under her hair; never on the moon.
					local side = 0.07 - hanging(x + 0.01, y + 0.03, z)
					local low = if z > 0 then min(1.55 - y, y - 1.44 - 0.02 * math.sin(x * 9)) else -1
					local open = if z < 0 and x < 0 then 0.045 - abs(edge(x, y, z) - BAND - 0.03) else -1
					local shade = max(side, low, open, y - 2.93)
					local u, v = back(x, y, z)
					return if u then min(shade, sqrt(u * u + v * v) - MOONR - 0.02) else shade
				end,
			},
		})
		w:Cover(function(x, y, z)
			-- (Not up to her chin.)
			return max(body(x, y, z) - 0.05, y - 3.08, 1.3 - y)
		end)

		-- ── The sleeves: pieces of their own; the bag behind the wrist swings a little later than the arm ──
		local HEM = { 1.33, 0.24, 0.55 }
		local sleeve, know = Sleeve.make(w, {
			rows = SLEEVE,
			hem = HEM,
			head = if w.far then { -0.19, -0.08, 0.05 } else { -0.2, -0.17, -0.08, 0.05 },
			from = 0.17,
			inner = { 0.5, 0.8 },
			steps = if w.far then 3 else 5,
			sides = if w.far then 11 else 24,
			colour = cloth,
			inside = lining,
		})
		local size = sqrt(1 + HEM[2] ^ 2 + HEM[3] ^ 2)
		Haori.meadow(w, sleeve, function(x, y, z, a, _, k)
			if know.inside(x, z, a, k) then
				return nil, nil
			end
			return atan2(z, x - 0.12) * 0.42, know.far(x, y, z) * size * 0.9
		end, {
			ground = cloth,
			grass = { -1.05, -0.82, -0.6, -0.38, -0.15, 0.08, 0.68, 0.9, 1.12 },
			rabbits = { { 0.37, "sit", 1, 0.95 } },
		})
		-- Deep in the sleeve it is night.
		Cut.split(sleeve, function(x, y, z, a, _, k)
			return if know.inside(x, z, a, k) then know.far(x, y, z) - 0.2 else -0.3
		end, Lay.tone(cloth))
		local elbow = {}
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local arm = w.Figure.bind(word .. "shoulder")
			elbow[side] = w:Chain({
				name = "sleeve",
				kind = "cloth",
				side = side,
				above = word .. "elbow",
				points = { arm * V(0.08 * side, -0.72, 0.16), arm * V(0.14 * side, -1.6, 0.34) },
				stiff = 0.45,
				damp = 0.55,
				heavy = 0.55,
				wind = 0.6,
				most = 42,
			})
		end
		local along = w.Figure.bind("rightshoulder"):Inverse()
		local limb = { [1] = w.Bind.limb("arm", 1, 0.5), [-1] = w.Bind.limb("arm", -1, 0.5) }
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = function(x: number, y: number, z: number, out: { number }): number
				local side = if x > 0 then 1 else -1
				local count = limb[side](x, y, z, out)
				local p = along * V(abs(x), y, z)
				local share = w.Bind.soft(0.62, 1.35, -p.Y) * w.Bind.soft(-0.36, 0.3, p.Z) * 0.85
				for i = 1, count do
					out[i * 2] *= 1 - share
				end
				out[count * 2 + 1], out[count * 2 + 2] = elbow[side].bones[1], share
				return count + 1
			end,
			line = INK,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				tint = dim,
				drawn = Lay.own(w, "arm", function(x: number, y: number, z: number): number
					return max(
						-x - 0.13 + 0.05 * (y + 1),
						0.05 - abs(x + 0.1 - 0.2 * z + 0.25 * (y + 0.9)) - 0.12 * abs(y + 0.75)
					)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -0.85, 0 }, 0.31, 0.25),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The cord: two bows of silver thread, a knot and a tassel ──
		local Y = 2.455
		local reach = half(Y) + 0.03
		local z0, z1 = -0.485, -0.52
		for side = 1, -1, -2 do
			w:Put(
				Sweep.make({
					path = {
						V(reach * side, Y + 0.02, z0),
						V(reach * 0.55 * side, Y - 0.055, z1),
						V(0, Y - 0.06, z1),
					},
					wide = 0.0165,
					sides = if w.far then 3 else 6,
					rings = if w.far then 3 else 6,
					ends = { 0.5, 0 },
					colour = silver,
				}),
				{ name = "cord", bind = trunk, line = 0.022, far = false, thin = false }
			)
		end
		if not w.far then
			local tassel = Loft.make({
				{ Y - 0.29, 0.03 },
				{ Y - 0.28, 0.05 },
				{ Y - 0.17, 0.032 },
				{ Y - 0.135, 0.028 },
				{ Y - 0.115, 0.04 },
				{ Y - 0.07, 0.052 },
				{ Y - 0.035, 0.036 },
			}, { sides = 8, crisp = 100, colour = silver })
			Cut.split(tassel, function(x, y)
				return max(0.006 - abs(y - Y + 0.15), min(0.0055 - abs(abs(x) - 0.014), Y - 0.17 - y))
			end, w.ink)
			-- (The threads are the same in front and behind, so what is painted stays right.)
			for i = 1, #tassel.z do
				tassel.z[i] += z1 + 0.005
			end
			tassel:Touch()
			w:Put(tassel, {
				name = "tassel",
				bind = trunk,
				line = 0.026,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number): number
						return -x - 0.012
					end,
				},
			})
		end
		done()
	end,
}
