--!native
-- First Light Robe: a short white robe in three soft layers, sleeves and two skirts, each with a golden hem that hangs in
-- bows. A ribbon of sky is crossed over the chest and tied in a bow behind.
-- All places are read off the sheet (tools/cells.py sixwings grid 3.4 0).
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Torso = require(Build.Torso)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)
local V = Vector3.new

local INK = 0.034
local CUSPS = { 30, 60, 120, 150 } -- where two bows of a hem meet, in degrees on both sides
local BORDER = 0.15

-- A hem in bows, broad ones before, behind and at her sides, narrow ones between them.
local function bows(front: number, side: number, back: number, deep: number): (number) -> number
	return function(degrees)
		local a = math.abs((degrees + 180) % 360 - 180)
		local middle, half = 0, 30
		for i, one in { 0, 45, 90, 135, 180 } do
			local reach = if i % 2 == 0 then 15 else 30
			if math.abs(a - one) <= reach then
				middle, half = one, reach
				break
			end
		end
		local c = math.cos(math.rad(a))
		local low = side + ((if c > 0 then front else back) - side) * c * c
		return low + deep * (math.abs(a - middle) / half) ^ 2.4 * (if half == 15 then 0.7 else 1)
	end
end

return {
	id = "firstlight",
	slot = "top",
	name = "First Light Robe",
	set = "sixwings",
	tier = 3,
	channels = { "main", "metal", "glow", "second", "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c, mix = w.colours, w.Colour.mix
		local white, done = Lay.night(w, c.main)
		local gold = c.metal
		local bright = mix(gold, c.glow, 0.4)
		local sky = mix(c.second, c.accent, 0.5)
		local deep = if w.Colour.bright(c.accent) < w.Colour.bright(sky) then c.accent else Lay.tone(sky)
		local function tint(colour: number): number
			return if colour == bright
				then gold
				elseif colour == sky then deep
				elseif colour == c.skin then Cut.skin(colour)
				else Lay.tone(colour)
		end
		local function outer(rule: any): any
			return function(x, y, z, a, b, k)
				return if Skirt.inside(x, z, a, k) then -0.4 else rule(x, y, z, a, b, k)
			end
		end
		-- A golden border, its upper edge a little deeper; no ink there.
		local function border(shape: any, far: any)
			Cut.split(shape, function(x, y, z)
				return BORDER - far(x, y, z)
			end, bright)
			if not w.far then
				Cut.line(
					shape,
					outer(function(x, y, z)
						return far(x, y, z) - BORDER + 0.012
					end),
					0.03,
					gold
				)
			end
		end
		-- Folds that rise from where two bows meet.
		local function folds(x: number, y: number, z: number, wide: number, top: number, low: number): number
			local a = math.abs(math.deg(math.atan2(x, -z)))
			local best = 180
			for _, one in CUSPS do
				best = math.min(best, math.abs(a - one))
			end
			local up = math.clamp((top - y) / (top - low), 0, 1)
			return wide * up - math.rad(best) * math.sqrt(x * x + z * z) - (if y > top then 0.1 else 0)
		end

		-- ── The lower skirt ──
		local LOW = bows(0.95, 1.0, 0.89, 0.075)
		local LOWROWS = {
			{ 1.92, 0.51, 0.545, 0.44 },
			{ 1.78, 0.59, 0.63, 0.55 },
			{ 1.6, 0.675, 0.715, 0.65 },
			{ 1.35, 0.79, 0.815, 0.77 },
			{ 1.12, 0.885, 0.89, 0.86 },
			{ 0.99, 0.94, 0.935, 0.91 },
			{ 0.95, 0.94, 0.935, 0.91 },
		}
		local SHARE = { 0, 0, 0, 0.3, 0.8, 1, 1 }
		local HIGH = bows(1.525, 1.57, 1.48, 0.075)
		local under = Skirt.make(w, {
			rows = LOWROWS,
			sides = if w.far then 24 else 48,
			inner = { 4, 7 },
			colour = white,
			inside = Lay.tone(white),
			thick = 0.03,
			lift = function(degrees, i)
				return (LOW(degrees) - 0.95) * SHARE[i]
			end,
		})
		border(under, function(x, y, z)
			return y - LOW(math.deg(math.atan2(x, -z)))
		end)
		w:Put(under, {
			name = "skirt",
			thin = 1.6,
			line = INK,
			bind = Skirt.bind(w, 1.98, 0.98),
			tones = {
				tint = tint,
				drawn = outer(function(x, y, z)
					-- What the layer above throws on it, and its folds.
					return math.max(
						y - HIGH(math.deg(math.atan2(x, -z))) + 0.08,
						folds(x, y, z, 0.06, 1.75, 1.2)
					)
				end),
			},
		})

		-- From below one looks into it: a lid from its lining up to the bloomers, or there would be nothing but ink.
		w:Put(
			Loft.make({ { 1.66, 0.4, 0.33, 0.35 }, { 1.36, 0.75, 0.775, 0.73 } }, {
				sides = if w.far then 12 else 24,
				bottom = false,
				top = false,
				colour = Lay.tone(white),
			}),
			{ name = "lining", line = false, tones = false, bind = Skirt.bind(w, 1.98, 0.98) }
		)

		-- ── Bodice and upper skirt are one cloth ──
		local ROWS = {
			{ 3.1, 0.24, 0.23, 0.25 },
			{ 3.04, 0.33, 0.29, 0.31 },
			{ 2.97, 0.42, 0.345, 0.34 },
			{ 2.86, 0.47, 0.42, 0.37 },
			{ 2.7, 0.475, 0.485, 0.395 },
			{ 2.5, 0.46, 0.53, 0.41 },
			{ 2.32, 0.465, 0.535, 0.41 },
			{ 2.18, 0.51, 0.56, 0.45 },
			{ 1.98, 0.6, 0.645, 0.55 },
			{ 1.76, 0.7, 0.735, 0.66 },
			{ 1.565, 0.795, 0.81, 0.755 },
			{ 1.525, 0.795, 0.81, 0.755 },
		}
		local lifts = { [10] = 0.5, [11] = 1, [12] = 1 }
		local robe, form = Skirt.make(w, {
			rows = ROWS,
			sides = if w.far then 24 else 48,
			inner = { 10, 12 },
			colour = white,
			inside = Lay.tone(white),
			thick = 0.03,
			lift = function(degrees, i)
				return (HIGH(degrees) - 1.525) * (lifts[i] or 0)
			end,
		})
		-- Her skin in the neck, then the two ribbons; the one from her right shoulder lies on top.
		Cut.split(robe, function(x, y, z)
			local neck = y - 3.06
			return if z < 0 then math.max(neck, ((y - 2.66) * 0.85 - math.abs(x)) * 0.76) else neck
		end, c.skin)
		local half = 0.132
		local front = Cut.strokes({
			{
				w.Lock.soft({
					V(0.37, 3.24, 0),
					V(0.335, 3.0, 0),
					V(0.2, 2.795, 0),
					V(0, 2.605, 0),
					V(-0.22, 2.45, 0),
					V(-0.47, 2.32, 0),
					V(-0.8, 2.22, 0),
				}, 3),
				table.create(19, half),
				true,
			},
		})
		local behind = Cut.strokes({
			{ { V(0.335, 3.2, 0), V(0.3, 2.9, 0), V(0.0, 2.25, 0) }, { half, half, half }, true },
		})
		local function band(side: number): any
			return outer(function(x, y, z)
				if y < 1.9 then
					return -0.4
				elseif z < 0 then
					return front(x * side, y, 0)
				end
				return math.max(behind(x * side, y, 0), half - math.abs(y - 2.31 + 0.12 * z))
			end)
		end
		local function seam(x: number, y: number): number
			return 0.392 + 0.08 * (2.9 - y) - math.abs(x)
		end
		local over, below = band(1), band(-1)
		Lay.on(w, robe, below, sky, INK)
		Lay.on(w, robe, over, sky, INK)
		-- Where the sleeve hangs before the robe there is a line, up to the shoulder.
		if not w.far then
			Cut.split(
				robe,
				outer(function(x, y, z)
					local wide = INK
						/ 2
						* math.clamp((2.88 - y) / 0.25, 0, 1)
						* math.clamp((y - 2.2) / 0.05, 0, 1)
					return if z < 0.2 then wide - 0.004 - math.abs(seam(x, y)) else -0.3
				end),
				w.ink
			)
		end
		border(robe, function(x, y, z)
			return y - HIGH(math.deg(math.atan2(x, -z)))
		end)
		local thrown = Lay.shade(over)
		w:Put(robe, {
			name = "robe",
			thin = 1.6,
			line = INK,
			bind = Skirt.bind(w, 1.9, 1.35, 0.8),
			tones = {
				tint = tint,
				drawn = outer(function(x, y, z)
					local ribbon = math.max(over(x, y, z), below(x, y, z))
					if y > 2.15 and ribbon > 0 then
						-- The upper ribbon throws its shade on the other one; both are deeper at their lower ends.
						return math.max(thrown(x, y, z), 2.33 - 0.25 * math.abs(x) - y, 0.045 - ribbon)
					end
					local pit = 0.05 - math.abs(seam(x, y) - 0.02) - 0.12 * math.max(0, 2.3 - y)
					return math.max(
						folds(x, y, z, 0.055, 2.2, 1.65),
						below(x, y + 0.045, z),
						over(x, y + 0.045, z),
						pit,
						if y > 2.6 and math.abs(x) < 0.36 and z < 0 then y - 2.93 else -1
					)
				end),
			},
		})
		w:Cover(function(x, y, z)
			return math.max(form(x, y, z) - 0.07, y - 3.1, 1.5 - y)
		end)

		-- ── The sleeves: bells to the elbow, higher on the outer side ──
		local HEM, TILT, BACK = -0.68, 0.186, 0.05
		local SLEEVE = {
			{ -0.3, 0.2, 0.25, 0.28, 0.04, 0, 0 },
			{ HEM + 0.012, 0.25, 0.315, 0.38, 0.115, 0, 1 },
			{ HEM, 0.285, 0.35, 0.415, 0.115, 0, 1 },
			{ HEM + 0.15, 0.264, 0.325, 0.38, 0.09, 0, 0.8 },
			{ -0.3, 0.235, 0.285, 0.315, 0.04, 0, 0.2 },
			{ -0.1, 0.215, 0.245, 0.255, -0.005, 0, 0 },
			{ 0.06, 0.175, 0.2, 0.205, -0.04, 0, 0 },
			{ 0.12, 0.125, 0.15, 0.15, -0.07, 0, 0 },
			{ 0.15, 0.05, 0.06, 0.06, -0.095, 0, 0 },
		}
		local plain = {}
		for i, row in SLEEVE do
			plain[i] = { row[1], row[2], row[3], row[4], row[5], row[6] }
		end
		local sleeve = Loft.make(plain, {
			sides = if w.far then 12 else 22,
			bottom = false,
			crisp = 60,
			lift = function(degrees, i)
				local row = SLEEVE[i]
				local s, k = math.sin(math.rad(degrees)), math.cos(math.rad(degrees))
				return row[7]
					* (TILT * (row[5] + row[2] * s) + BACK * (if k < 0 then -k * row[4] else -k * row[3]))
			end,
			colour = function(row)
				return if row < 2 then Lay.tone(white) else white
			end,
		})
		local function lining(x: number, z: number, a: number?, k: number?): boolean
			return a ~= nil and k ~= nil and a * (x - 0.08) + k * z < 0
		end
		local function hem(x: number, y: number, z: number, a: number?, _: number?, k: number?): number
			local far = y - HEM - TILT * x - BACK * z
			return (if lining(x, z, a, k) then 0.03 else BORDER) - far
		end
		Cut.split(sleeve, hem, bright)
		if not w.far then
			Cut.line(sleeve, function(x, y, z, a, b, k)
				return hem(x, y, z, a, b, k) - 0.012
			end, 0.03, gold)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x: number, y: number, z: number): number
					local fold = 0.03 * math.clamp((-0.15 - y) / 0.3, 0, 1)
						- math.abs(x - 0.12 - 0.2 * (-0.3 - y))
					return math.max(-x - 0.1 - 0.12 * (-0.2 - y), if z < 0 then -1 else fold)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(Field.rod({ 0, 0, 0 }, { 0, -0.42, 0 }, 0.31, 0.27), w.Figure.bind("rightshoulder"))
			)
		)

		-- ── The bow behind ──
		local K = V(0, 2.17, 0.6)
		local waist = Torso.bind(w)
		local loop = Puff.at(
			Puff.make({
				line = w.Shape.Outline.smooth({
					{ 0.04, 0.09 },
					{ 0.04, -0.09 },
					{ 0.2, -0.17 },
					{ 0.4, -0.29 },
					{ 0.53, -0.26 },
					{ 0.585, 0.0 },
					{ 0.61, 0.15 },
					{ 0.52, 0.225 },
					{ 0.28, 0.19 },
				}, if w.far then 1 else 2),
				deep = 0.24,
				rim = 0.5,
				steps = {},
				middle = { 0.36, -0.02 },
				colour = sky,
			}),
			CFrame.fromMatrix(K - V(0, 0, 0.02), V(1, 0, -0.1).Unit, V(0, 1, 0))
		)
		local crease = Cut.strokes({
			{
				{ V(0.1, K.Y, 0), V(0.2, K.Y + 0.012, 0), V(0.35, K.Y + 0.03, 0) },
				{ 0.012, 0.024, 0.004 },
				true,
			},
		})
		if not w.far then
			Cut.split(loop, function(x, y, z)
				return if z > K.Z then crease(math.abs(x), y, 0) else -0.3
			end, mix(w.ink, sky, 0.2))
		end
		w:Put(loop, {
			name = "bow",
			pair = true,
			far = true,
			bind = waist,
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number): number
					local a = math.abs(x)
					return math.max(
						K.Y - 0.11 - 0.16 * (a - 0.2) - y,
						0.15 - a,
						0.05 - math.abs(y - K.Y - 0.02) - 0.1 * a
					)
				end,
			},
		})
		local knot = w.Skin.over(
			Field.block(K.X, K.Y, K.Z + 0.03, 0.105, 0.135, 0.12, 4, 2.6),
			{ -0.2, K.Y - 0.2, K.Z - 0.16, 0.2, K.Y + 0.2, K.Z + 0.22 },
			0.1,
			{ colour = sky }
		)
		w:Put(knot, {
			name = "bow",
			bind = waist,
			far = true,
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x, y)
					return math.max(K.Y - 0.07 - y, 0.018 - math.abs(x + 0.035) - 0.3 * math.max(0, K.Y - y))
				end,
			},
		})
		-- Two ends, cut like the tail of a swallow, the inner corner lower. They hang on bones of their own.
		local way =
			Leaf.edge({ V(0.05, 2.1, 0.57), V(0.15, 1.78, 0.73), V(0.27, 1.42, 0.87), V(0.385, 1.06, 1.0) })
		local chains = {}
		for side = 1, -1, -2 do
			local points = {}
			for i = 0, 3 do
				points[i + 1] = way(i / 3) * V(side, 1, 1)
			end
			chains[side] = w:Chain({
				name = "bow",
				kind = "cloth",
				above = "root",
				points = points,
				stiff = 0.3,
				damp = 0.5,
				heavy = 0.7,
				wind = 0.9,
			})
		end
		local ends = Leaf.make({
			at = function(u, v)
				local across = v * 2 - 1
				local long = 1 - 0.14 * (1 - math.abs(across)) - (if v > 0.5 then 0.09 * across else 0)
				local half = 0.075 + 0.125 * math.min(1, 1.4 * u)
				return way(u * long) + V(across * half, across * half * 0.3, 0)
			end,
			cells = { if w.far then 2 else 5, 2 },
			thick = if w.far then 0.07 else 0.035,
			colour = sky,
		})
		w:Put(ends, {
			name = "bowend",
			pair = true,
			far = true,
			home = "waist",
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number): number
					-- One long fold down the inner side, and what the bow throws on it.
					local a = math.abs(x)
					local middle = 0.05 + 0.32 * (2.1 - y)
					return math.max(0.03 - math.abs(a - middle + 0.05) - 0.03 * (1.9 - y), y - 1.93)
				end,
			},
			bind = function(x: number, y: number, _: number, to: { number }): number
				local bones = chains[if x > 0 then 1 else -1].bones
				local t = math.clamp((2.1 - y) / 1.04 * 3, 0, 2.999)
				local n = math.floor(t) + 1
				local share = w.Bind.soft(0.5, 1, t - n + 1)
				if n == 3 then
					to[1], to[2] = bones[3], 1
					return 1
				end
				to[1], to[2], to[3], to[4] = bones[n], 1 - share, bones[n + 1], share
				return 2
			end,
		})
		done()
	end,
}
