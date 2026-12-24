--!native
--[[
	Fair Weather Shirt: a loose cream shirt that nobody ever buttoned up, its sleeves turned up to the elbow; below it a vest with
	broad stripes like the awning of a harbour cafe, two buttons of shell, and one shell on a cord that was found on the first day.
	Places come from the shape sketch of the set (build/tailor/grandvoyage/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Sleeve = require(Build.Sleeve)
local Stud = require(Build.Stud)
local Torso = require(Build.Torso)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
-- The sleeve in the space of the arm, from below to above: a thick roll at the elbow, full cloth over it, a round top.
local LOW = -0.7
local SLEEVE = {
	{ LOW + 0.12, 0.17, 0.18, 0.18, 0.02 },
	{ LOW - 0.026, 0.21, 0.22, 0.22, 0.025 },
	{ LOW - 0.026, 0.248, 0.262, 0.262, 0.025 },
	{ LOW, 0.258, 0.272, 0.272, 0.025 },
	{ LOW + 0.05, 0.282, 0.296, 0.296, 0.025 },
	{ LOW + 0.115, 0.28, 0.294, 0.294, 0.025 },
	{ LOW + 0.155, 0.252, 0.266, 0.266, 0.025 },
	{ LOW + 0.183, 0.248, 0.262, 0.262, 0.025 },
	{ LOW + 0.24, 0.272, 0.292, 0.292, 0.02 },
	{ -0.32, 0.274, 0.3, 0.3, 0.015 },
	{ -0.15, 0.246, 0.27, 0.27 },
	{ 0.0, 0.215, 0.235, 0.235 },
	{ 0.1, 0.16, 0.18, 0.18 },
	{ 0.165, 0.06, 0.07, 0.07 },
}
local PLAIN = {
	{ LOW + 0.12, 0.18, 0.19, 0.19, 0.02 },
	{ LOW - 0.01, 0.255, 0.27, 0.27, 0.025 },
	{ LOW + 0.08, 0.284, 0.298, 0.298, 0.025 },
	{ LOW + 0.18, 0.25, 0.265, 0.265, 0.025 },
	{ -0.32, 0.274, 0.3, 0.3, 0.015 },
	{ -0.08, 0.235, 0.26, 0.26 },
	{ 0.1, 0.16, 0.18, 0.18 },
	{ 0.165, 0.06, 0.07, 0.07 },
}
-- The shirt from above to below: a bag over the sash.
local SHIRT = {
	{ 3.03, 0.345, 0.305, 0.325 },
	{ 2.94, 0.42, 0.37, 0.36 },
	{ 2.8, 0.49, 0.44, 0.4 },
	{ 2.58, 0.53, 0.495, 0.43 },
	{ 2.35, 0.56, 0.525, 0.455 },
	{ 2.18, 0.575, 0.54, 0.475 },
	{ 2.07, 0.56, 0.525, 0.465 },
	{ 2.0, 0.515, 0.485, 0.435 },
}
local VEST = {
	{ 1.86, 0.505, 0.42, 0.42 },
	{ 1.98, 0.475, 0.405, 0.39 },
	{ 2.16, 0.45, 0.4, 0.37 },
	{ 2.4, 0.47, 0.425, 0.37 },
	{ 2.62, 0.475, 0.415, 0.36 },
	{ 2.8, 0.42, 0.37, 0.335 },
	{ 2.93, 0.33, 0.305, 0.305 },
	{ 3.05, 0.285, 0.275, 0.285 },
	{ 3.14, 0.275, 0.27, 0.275 },
}

return {
	id = "openshirt",
	slot = "top",
	name = "Fair Weather Shirt",
	set = "grandvoyage",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "tip" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local cream = c.second
		-- (Clothes know no `hair` colour: the sea green of the vest is the tip a shade deeper.)
		local sea = c.tip or c.accent
		sea = w.Colour.rich(mix(sea, 0x1F7A6A, 0.55), 0.75)
		local shell, pearl = mix(cream, 0xFFFFFF, 0.5), mix(cream, c.accent, 0.3)
		local leather = mix(mix(c.metal, 0x5A3218, 0.75), w.ink, 0.15)
		local trunk = Torso.bind(w)
		local bare = Lay.bare(w)

		-- ── The vest ──
		local vest = Loft.make(VEST, {
			sides = if w.far then 12 else 24,
			bottom = false,
			top = false,
			crisp = 80,
			colour = sea,
			lift = function(degrees, i)
				-- Two small points below.
				local a = abs((degrees + 180) % 360 - 180)
				return if i == 1 then -0.06 * max(0, 1 - abs(a - 18) / 18) else 0
			end,
		})
		local WIDE = 0.09
		Cut.split(vest, function(x, y, z)
			-- They run down side by side; from her side on they go by the angle, or they would grow broad there.
			local a = math.atan2(x, -z) * 0.44
			local u = abs(a) / (2 * WIDE)
			return WIDE / 2 - abs(u - math.floor(u + 0.5)) * 2 * WIDE
		end, cream)
		-- Her neck and the opening: a V with a border.
		local function neck(x: number, y: number, z: number): number
			if z > 0 then
				return y - 3.0
			end
			return min((y - 2.7) * 0.62 - abs(x) * 0.78, 0.2)
		end
		Lay.on(w, vest, neck, c.skin, INK)
		if not w.far then
			Cut.split(vest, function(x, y, z)
				return if z > 0 then -0.3 else min(0.013 - abs(x - 0.055), 2.68 - y)
			end, w.ink)
			-- The cord round her neck.
			local cord = Cut.strokes({
				{ { V(-0.21, 3.0, 0), V(-0.14, 2.8, 0), V(0, 2.62, 0) }, { 0.026, 0.026, 0.026 }, true },
				{ { V(0.21, 3.0, 0), V(0.14, 2.8, 0), V(0, 2.62, 0) }, { 0.026, 0.026, 0.026 }, true },
			})
			Cut.split(vest, function(x, y, z)
				return if z > 0 then -0.3 else cord(x, y, 0)
			end, w.ink)
			Cut.split(vest, function(x, y, z)
				return if z > 0 then -0.3 else cord(x, y, 0) - 0.012
			end, leather)
			-- The line round every button and round the shell.
			Cut.split(vest, function(x, y, z)
				if z > 0 then
					return -0.3
				end
				local best = 0.105 - sqrt(x * x + (y - 2.555) ^ 2)
				for i = 0, 1 do
					best = max(best, 0.082 - sqrt(x * x + (y - 2.365 + i * 0.16) ^ 2))
				end
				return best
			end, w.ink)
		end
		w:Put(vest, {
			name = "vest",
			bind = trunk,
			line = INK,
			tones = {
				tint = bare,
				drawn = function(x: number, y: number, z: number): number
					local open = abs(x) - (0.2 + 0.17 * math.clamp((3 - y) / 0.95, 0, 1))
					return max(
						if neck(x, y, z) > 0 then y - 2.93 else -0.3,
						open + 0.055 - (if x > 0 then 0.03 else 0)
					)
				end,
			},
		})
		local column = {}
		for i, row in SHIRT do
			column[#SHIRT - i + 1] = row
		end
		w:Cover(function(x, y, z)
			return max(Field.column(column, 0.02)(x, y, z) - 0.05, y - 3.07)
		end)
		w:Cover(Field.column({ { 1.88, 0.53, 0.45, 0.45 }, { 2.1, 0.53, 0.45, 0.45 } }, 0.02))

		if not w.far then
			-- Buttons of shell, and the shell itself, a small fan with four grooves.
			local list = {}
			for i = 0, 1 do
				local y = 2.365 - i * 0.16
				list[i + 1] = { at = V(0, y, -0.425 + 0.02 * i), out = V(0, 0, -1), r = 0.056, high = 0.035 }
			end
			local buttons = Stud.make(w, list, { colour = shell, light = shell, sides = 10 })
			Cut.split(buttons, function(x, y)
				local best = -0.1
				for i = 0, 1 do
					local v = y - 2.365 + i * 0.16
					best = max(best, 0.01 - sqrt((abs(x) - 0.017) ^ 2 + v * v))
				end
				return best
			end, mix(leather, w.ink, 0.4))
			w:Put(buttons, {
				name = "button",
				bind = trunk,
				line = false,
				thin = false,
				tones = {
					tint = function(colour)
						return if colour == shell then pearl else colour
					end,
					drawn = function(x: number, y: number): number
						local far = 1
						for i = 0, 1 do
							far = min(far, sqrt((x - 0.012) ^ 2 + (y - 2.365 + i * 0.16 - 0.014) ^ 2))
						end
						return far - 0.038
					end,
				},
			})
			local fan = Loft.make({
				{ -0.075, 0.03, 0.03, 0.02 },
				{ -0.045, 0.062, 0.05, 0.02 },
				{ 0.0, 0.082, 0.056, 0.02 },
				{ 0.045, 0.066, 0.042, 0.02 },
				{ 0.075, 0.03, 0.02, 0.02 },
			}, { sides = 12, crisp = 100, colour = shell })
			local set = w.Shape.new():Add(
				fan,
				CFrame.new(0, 2.555, -0.425) * CFrame.Angles(math.pi, 0, 0) * CFrame.Angles(0, math.pi, 0)
			)
			Cut.split(set, function(x, y)
				local v = 2.64 - y
				local a = math.atan2(x, v)
				local k = math.floor(a / 0.42 + 0.5)
				return if abs(k) > 1 then -0.1 else 0.0075 - abs(a - k * 0.42) * v
			end, mix(pearl, w.ink, 0.3))
			w:Put(set, {
				name = "shell",
				bind = trunk,
				line = 0.026,
				thin = false,
				tones = {
					tint = function(colour)
						return if colour == shell then pearl else colour
					end,
					drawn = function(x: number, y: number): number
						return max(2.505 - y, -x - 0.03)
					end,
				},
			})
		end

		-- ── The shirt, open all the way ──
		local function edge(y: number): number
			return 0.19 + 0.17 * math.clamp((3.0 - y) / 0.95, 0, 1) ^ 0.8
		end
		local lining = Lay.tone(cream)
		local shirt = Skirt.make(w, {
			rows = SHIRT,
			sides = if w.far then 14 else 30,
			inner = if w.far then { 1, 5, 8 } else { 1, 3, 4, 5, 6, 8 },
			from = 30,
			to = 330,
			front = edge,
			colour = cream,
			inside = lining,
			thick = 0.03,
			lift = function(degrees, i)
				return if i >= 6 then 0.018 * math.cos(math.rad(degrees * 5)) else 0
			end,
		})
		Sleeve.line(w, shirt, SLEEVE)
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
			end
		end
		local creases = Cut.strokes({
			-- Behind: three folds from the middle of the neck.
			{ { V(0, 2.86, 1), V(0.01, 2.6, 1), V(-0.02, 2.3, 1) }, { 0.002, 0.011, 0.003 }, true },
			{ { V(0.08, 2.86, 1), V(0.17, 2.62, 1), V(0.24, 2.38, 1) }, { 0.002, 0.011, 0.003 }, true },
			{ { V(-0.08, 2.86, 1), V(-0.17, 2.62, 1), V(-0.24, 2.38, 1) }, { 0.002, 0.011, 0.003 }, true },
		})
		local function fold(x: number, y: number, z: number): number
			return if z < 0.12 then -0.3 else creases(x, y, 1)
		end
		if not w.far then
			Cut.split(shirt, outer(fold), w.ink)
		end
		w:Put(shirt, {
			name = "shirt",
			bind = trunk,
			line = INK,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					local wave = 0.02 * math.sin(math.atan2(x, -z) * 7)
					return max(
						2.1 + wave - y,
						fold(x + 0.026, y + 0.012, z) + 0.02,
						if z < 0 then -x - 0.44 else -x - 0.4,
						if z > 0 then y - 2.8 + 0.2 * abs(x) else -1
					)
				end,
			},
		})

		-- A hem down both front edges: a real one, or from beside these edges would be hairs.
		if not w.far then
			local hem = {}
			for i, y in { 2.9, 2.68, 2.46, 2.24, 2.08 } do
				local k = 2
				while SHIRT[k][1] > y do
					k += 1
				end
				local p, q = SHIRT[k - 1], SHIRT[k]
				local t = (p[1] - y) / (p[1] - q[1])
				local wide, deep, x = p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, edge(y) + 0.01
				hem[i] = V(x, y, -deep * sqrt(1 - (x / wide) ^ 2) - 0.012)
			end
			w:Put(
				Sweep.make({
					path = hem,
					wide = 0.034,
					deep = 0.022,
					out = V(0.55, 0, -1).Unit,
					sides = 4,
					rings = 6,
					ends = { 1, 1 },
					colour = cream,
				}),
				{
					name = "hem",
					pair = true,
					bind = trunk,
					line = 0.028,
					thin = false,
					tones = { tint = Lay.tone },
				}
			)
		end

		-- ── The sleeves ──
		local sleeve = Loft.make(if w.far then PLAIN else SLEEVE, {
			sides = if w.far then 9 else 18,
			bottom = false,
			crisp = 60,
			colour = if w.far
				then { cream, cream, w.ink, cream }
				else { w.ink, w.ink, w.ink, cream, cream, cream, w.ink, cream },
		})
		if not w.far then
			-- Gathers above the roll, two lines on the roll itself.
			Cut.split(sleeve, function(x, y, z)
				local a = math.atan2(z, x) / (2 * math.pi) * 9
				local off = abs(a - math.floor(a) - 0.5) / 9 * 2 * math.pi * 0.28
				local n = math.floor(a) % 3
				local high = LOW + 0.3 + 0.05 * n
				local t = (high - y) / (high - LOW - 0.18)
				return if t < 0 or t > 1 then -0.1 else 0.011 * t - off
			end, w.ink)
			Cut.split(sleeve, function(x, y, z)
				local a = math.atan2(z, x)
				return min(
					0.008 - abs(y - LOW - 0.07 - 0.012 * math.sin(a * 2)),
					math.sin(a * 1.5 + 0.6) * 0.1
				)
			end, w.ink)
			-- What lies inside the shirt is only shade: from the side one looks in there.
			Cut.split(sleeve, function(x)
				return -x - 0.2
			end, lining)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					local roll = y < LOW + 0.17
					return max(
						-x - 0.13 - 0.1 * (y - LOW),
						if roll
							then LOW + 0.035 - y
							else LOW + 0.225 + 0.02 * math.sin(math.atan2(z, x) * 5) - y
					)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.both(
						0,
						Field.rod({ 0, 0.02, 0 }, { 0, LOW, 0 }, 0.31, 0.27),
						Field.plane(0, -1, 0, -LOW - 0.03)
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The collar, wide and soft, laid flat outwards ──
		local base = {
			V(0.2, 2.74, -0.485),
			V(0.185, 2.93, -0.365),
			V(0.21, 3.06, -0.25),
			V(0.32, 3.09, 0.06),
			V(0.2, 3.11, 0.27),
			V(0, 3.12, 0.325),
		}
		local rim = {
			V(0.44, 2.58, -0.545),
			V(0.51, 2.82, -0.45),
			V(0.5, 3.01, -0.23),
			V(0.5, 3.05, 0.07),
			V(0.33, 2.98, 0.37),
			V(0, 2.93, 0.44),
		}
		local function both(list: { Vector3 }): { Vector3 }
			local out = table.clone(list)
			for i = #list - 1, 1, -1 do
				table.insert(out, V(-list[i].X, list[i].Y, list[i].Z))
			end
			return out
		end
		local one, two = Leaf.edge(both(base)), Leaf.edge(both(rim))
		local collar = Leaf.make({
			at = Leaf.between(one, two, function(_, v)
				return V(0, 0.07 * math.sin(v * math.pi), 0)
			end),
			cells = if w.far then { 8, 1 } else { 20, 2 },
			thick = 0.02,
			colour = cream,
			crisp = 60,
		})
		w:Put(collar, {
			name = "collar",
			bind = trunk,
			far = true,
			thin = false,
			line = if w.far then 0.02 else INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, _, b): number
					if b and b < 0 then
						return 0.2
					end
					return max(-x - 0.36, y - 3.02)
				end,
			},
		})
	end,
}
