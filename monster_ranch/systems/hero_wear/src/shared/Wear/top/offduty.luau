--!native
--[[
	Off Duty: the short white tunic of a statue that took the day off. A crack across the chest was mended with gold. Over it a
	shawl of sky blue lies around her neck: a golden button holds it on her left shoulder, one end falls before that arm and
	shows its deep lining, the other hangs down her back.
	All places are read off the sheet (tools/cells.py laurel grid 3.4 0).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Marble = require(Build.Marble)
local Sleeve = require(Build.Sleeve)
local Torso = require(Build.Torso)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local V = Vector3.new

local INK = 0.034
local LOW = -0.42 -- how far down the arm the sleeve ends
local SLEEVE = {
	{ LOW + 0.1, 0.17, 0.19, 0.19 },
	{ LOW - 0.026, 0.2, 0.215, 0.215 }, -- (a lip of ink: from the side the hull shows none below an edge)
	{ LOW - 0.026, 0.232, 0.247, 0.247 },
	{ LOW, 0.234, 0.249, 0.249 },
	{ LOW, 0.238, 0.253, 0.253 },
	{ LOW + 0.02, 0.246, 0.262, 0.262 },
	{ LOW + 0.13, 0.246, 0.262, 0.262 },
	{ LOW + 0.145, 0.232, 0.248, 0.248 },
	{ LOW + 0.17, 0.228, 0.244, 0.244 },
	{ -0.08, 0.225, 0.245, 0.245 },
	{ 0.06, 0.195, 0.215, 0.215 },
	{ 0.14, 0.135, 0.155, 0.155 },
	{ 0.18, 0.05, 0.06, 0.06 },
}
local PLAIN = { SLEEVE[1], SLEEVE[2], SLEEVE[3], { LOW, 0.23, 0.246, 0.246 }, table.unpack(SLEEVE, 10) }
-- The shawl round her neck: how far it lies from her middle at each height, and by degrees around (0 = front, 90 = her right)
-- how high it begins and how low it hangs.
local SHAWL = {
	{ 2.2, 0.56, 0.64, 0.5 },
	{ 2.5, 0.55, 0.6, 0.47 },
	{ 2.72, 0.535, 0.535, 0.455 },
	{ 2.86, 0.53, 0.48, 0.43 },
	{ 2.96, 0.51, 0.42, 0.395 },
	{ 3.05, 0.45, 0.35, 0.35 },
	{ 3.12, 0.38, 0.3, 0.32 },
	{ 3.18, 0.32, 0.27, 0.3 },
}
local TOP = {
	{ -60, 3.04 },
	{ -30, 2.99 },
	{ 0, 2.965 },
	{ 35, 3.0 },
	{ 70, 3.09 },
	{ 105, 3.13 },
	{ 145, 3.08 },
	{ 180, 3.02 },
	{ 215, 3.08 },
	{ 255, 3.13 },
	{ 300, 3.04 },
	{ 330, 2.99 },
	{ 360, 2.965 },
	{ 395, 3.0 },
}
local HEM = {
	{ -60, 2.84 },
	{ -30, 2.76 },
	{ 0, 2.72 },
	{ 30, 2.765 },
	{ 60, 2.87 },
	{ 90, 2.94 },
	{ 120, 2.86 },
	{ 142, 2.68 },
	{ 165, 2.45 },
	{ 188, 2.34 },
	{ 205, 2.46 },
	{ 228, 2.72 },
	{ 262, 2.9 },
	{ 300, 2.84 },
	{ 330, 2.76 },
	{ 360, 2.72 },
	{ 390, 2.765 },
}
local BUTTON = V(-0.355, 2.915, -0.47)

local function curve(Field: any, list: { { number } }): (number) -> number
	local a, b = {}, {}
	for i, one in list do
		a[i], b[i] = one[1], one[2]
	end
	return Field.curve(a, b)
end

return {
	id = "offduty",
	slot = "top",
	name = "Off Duty",
	set = "laurel",
	tier = 3,
	channels = { "main", "second", "metal", "glow", "tip" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local stone, done = Lay.night(w, c.main)
		local tint, vein = Marble.tone(w, stone)
		local blue = c.second
		local deep = Lay.tone(mix(blue, w.ink, 0.2))
		local fold = mix(deep, w.ink, 0.3)
		local gold = c.metal
		local light, dark = mix(gold, c.glow, 0.75), mix(gold, 0xB05A00, 0.42)
		local trunk = Torso.bind(w)

		-- ── The tunic: a bag over the belt, which runs a little up to her left ──
		local share = { 1, 1, 1, 0.9, 0.6, 0.2 }
		local rows = {
			{ 2.2, 0.4, 0.36, 0.33 },
			{ 2.165, 0.41, 0.42, 0.37 },
			{ 2.165, 0.42, 0.53, 0.42 },
			{ 2.2, 0.42, 0.6, 0.445 },
			{ 2.3, 0.42, 0.625, 0.455 },
			{ 2.45, 0.425, 0.585, 0.44 },
			{ 2.64, 0.44, 0.5, 0.41 },
			{ 2.82, 0.45, 0.415, 0.37 },
			{ 2.94, 0.39, 0.34, 0.33 },
			{ 3.04, 0.31, 0.29, 0.3 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 14 else 28,
			bottom = false,
			top = false,
			crisp = 80,
			colour = { w.ink, tint(stone), stone },
			lift = function(degrees, i)
				return -0.075 * math.sin(math.rad(degrees)) * (share[i] or 0)
			end,
		})
		Cut.split(body, function(_, y, z)
			return y - 2.99 - 0.1 * z
		end, c.skin)
		Sleeve.line(w, body, SLEEVE)
		if not w.far then
			Marble.crease(w, body, vein, {
				{ -1, { { -0.4, 2.27 }, { -0.2, 2.3 }, { 0, 2.39 }, { 0.23, 2.54 } } },
				{ -1, { { 0.0, 2.21 }, { 0.2, 2.27 }, { 0.38, 2.4 } } },
				{ -1, { { -0.285, 2.68 }, { -0.31, 2.56 }, { -0.33, 2.45 } } },
				{ 1, { { 0.06, 2.42 }, { 0.2, 2.33 }, { 0.42, 2.3 } } },
				{ 1, { { 0.1, 2.3 }, { 0.26, 2.23 }, { 0.42, 2.22 } } },
			})
			Marble.crack(w, body, gold, {
				{
					-1,
					{
						{ 0.21, 2.8 },
						{ 0.12, 2.66 },
						{ 0.0, 2.58 },
						{ 0.01, 2.49 },
						{ -0.06, 2.41 },
						{ -0.2, 2.34 },
						{ -0.29, 2.27 },
						{ -0.42, 2.2 },
					},
				},
			})
		end
		local soft = Marble.shade({
			{ -1, { { -0.45, 2.25 }, { -0.2, 2.255 }, { 0.05, 2.36 }, { 0.26, 2.52 } }, 0.032 },
			{ -1, { { -0.1, 2.16 }, { 0.2, 2.23 }, { 0.44, 2.4 } }, 0.034 },
			{ -1, { { -0.3, 2.74 }, { -0.35, 2.56 }, { -0.37, 2.42 } }, 0.04 },
			{ 1, { { 0.04, 2.39 }, { 0.2, 2.29 }, { 0.45, 2.26 } }, 0.034 },
		})
		w:Put(body, {
			name = "tunic",
			bind = trunk,
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					-- Under the shawl, along her left side, in the folds.
					local a = math.deg(math.atan2(x, -z))
					local shawl = if z < 0 then y - 2.68 - 0.0018 * math.abs(a) else -1
					return math.max(shawl, soft(x, y, z), -x - 0.4 - 0.1 * (2.6 - y))
				end,
			},
		})
		local under = {}
		for n = 3, #rows do
			under[n - 2] = rows[n]
		end
		w:Cover(function(x, y, z)
			return math.max(Field.column(under, 0.02)(x, y, z) - 0.06, y - 3.06)
		end)

		-- ── Short sleeves; only the right one has the golden band, the other lies under the shawl ──
		for side = 1, -1, -2 do
			local band = side > 0
			local sleeve = Loft.make(if band then SLEEVE else PLAIN, {
				sides = if w.far then 10 else 16,
				bottom = false,
				crisp = 60,
				colour = if band
					then { w.ink, w.ink, w.ink, w.ink, gold, gold, light, w.ink, stone }
					else { w.ink, w.ink, w.ink, stone },
			})
			if band and not w.far then
				Cut.split(sleeve, function(x, y, z)
					return if y > LOW + 0.14 then -0.1 else -0.1 - x + 0.3 * z
				end, dark)
			end
			w:Put(sleeve, {
				name = "sleeve",
				on = "arm",
				side = side,
				bind = "limb",
				line = INK,
				tones = {
					tint = function(colour)
						return if colour == stone then tint(colour) else colour
					end,
					drawn = Lay.own(w, "arm", function(x, y, _)
						return math.max(-x - 0.12 - 0.1 * (y - LOW), LOW + 0.2 - y)
					end),
				},
			})
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.both(
						0,
						Field.rod({ 0, 0.02, 0 }, { 0, LOW, 0 }, 0.31, 0.26),
						Field.plane(0, -1, 0, -LOW - 0.02)
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The shawl round her neck ──
		local top, hem = curve(Field, TOP), curve(Field, HEM)
		local function size(y: number): (number, number, number)
			local i = 2
			while i < #SHAWL and SHAWL[i][1] < y do
				i += 1
			end
			local p, q = SHAWL[i - 1], SHAWL[i]
			local t = math.clamp((y - p[1]) / (q[1] - p[1]), 0, 1)
			return p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, p[4] + (q[4] - p[4]) * t
		end
		-- { share of the way from the hem to its top, studs more, how far it stands out }
		local WAY = if w.far
			then {
				{ 0.2, 0, -0.03 },
				{ 0, 0, 0 },
				{ 0.3, 0, 0.055 },
				{ 0.8, 0, 0.055 },
				{ 1, 0.02, 0 },
				{ 0.8, 0, -0.08 },
			}
			else {
				{ 0.3, 0, -0.035 },
				{ 0, 0, -0.01 },
				{ 0, 0.015, 0.03 },
				{ 0.3, 0, 0.058 },
				{ 0.56, 0, 0.066 },
				{ 0.8, 0, 0.062 },
				{ 1, 0.02, 0.005 },
				{ 0.95, 0, -0.055 },
				{ 0.7, 0, -0.09 },
			}
		local net = {}
		for i = 1, #WAY do
			net[i] = { i, 1 }
		end
		local sides = if w.far then 16 else 28
		local shawl =
			Loft.make(net, { sides = sides, bottom = false, top = false, crisp = 100, colour = blue })
		for i, one in WAY do
			for k = 0, sides - 1 do
				local degrees = k * 360 / sides
				local a = math.rad(degrees)
				local low, high = hem(degrees), top(degrees)
				local y = low + (high - low) * one[1] + one[2]
				local wide, front, back = size(y)
				local s, q = math.sin(a), math.cos(a)
				local r = 1 / math.sqrt((s / wide) ^ 2 + (q / (if q > 0 then front else back)) ^ 2)
				local n = (i - 1) * sides + k + 1
				shawl.x[n], shawl.y[n], shawl.z[n] = s * (r + one[3]), y, -q * (r + one[3])
			end
		end
		shawl:Touch()
		-- Folds that hang from shoulder to shoulder like garlands, before and behind.
		local function garland(x: number, y: number, z: number): (number, number)
			local degrees = math.deg(math.atan2(x, -z)) % 360
			local low, high = hem(degrees), top(degrees)
			return (y - low) / (high - low), high - low
		end
		local FRONT, BACK = { 0.32, 0.68 }, { 0.3, 0.56, 0.8 }
		local function folds(x: number, y: number, z: number, wide: number): number
			local t, long = garland(x, y, z)
			local best = -0.3
			for i, at in if z < 0.05 then FRONT else BACK do
				local ends = if z < 0
					then math.clamp((0.46 + 0.05 * i - math.abs(x + 0.04 * i)) / 0.3, 0, 1)
					else math.clamp((0.4 - math.abs(x)) / 0.3, 0, 1)
				local own = if z < 0 then wide else wide * 1.5
				best = math.max(best, own * ends ^ 0.7 - math.abs(t - at) * long - 0.02 * (1 - ends))
			end
			return best
		end
		-- The ring of ink below the button.
		if not w.far then
			Cut.split(shawl, function(x, y, z)
				return if z > -0.2 then -0.3 else 0.185 - (V(x, y, z * 0.6) - BUTTON * V(1, 1, 0.6)).Magnitude
			end, w.ink)
		end
		local function loose(x: number, y: number, z: number, out: { number }): number
			local own = 0.4 * w.Bind.soft(0.3, 0.56, math.abs(x)) * w.Bind.soft(2.7, 2.95, y)
			local count = trunk(x, y, z, out)
			for i = 1, count do
				out[i * 2] *= 1 - own
			end
			out[count * 2 + 1], out[count * 2 + 2] =
				w.Figure.INDEX[(if x > 0 then "right" else "left") .. "shoulder"], own
			return count + 1
		end
		w:Put(shawl, {
			name = "shawl",
			bind = loose,
			line = INK,
			tones = {
				tint = function(colour)
					return if colour == blue then deep else colour
				end,
				drawn = function(x: number, y: number, z: number): number
					local t, long = garland(x, y, z)
					return math.max(folds(x, y, z, if z < 0 then 0.017 else 0.034), (0.08 - t) * long)
				end,
			},
		})

		-- ── Its two ends ──
		-- Each is a sheet of columns from above to below: { v, above, middle, below }.
		local function sheet(columns: any, cells: any, far: any): any
			local across = { {}, {}, {} }
			for i, one in columns do
				for r = 1, 3 do
					across[r][i] = one[r + 1]
				end
			end
			local many = #columns
			local paths = {}
			for r = 1, 3 do
				paths[r] = w.Lock.soft(across[r], 6)
			end
			local function at(u: number, v: number): Vector3
				-- v runs evenly over the columns.
				local s = math.clamp(v, 0, 1) * (many - 1) * 6 + 1
				local i = math.clamp(math.floor(s), 1, (many - 1) * 6)
				local p = {}
				for r = 1, 3 do
					p[r] = paths[r][i]:Lerp(paths[r][i + 1], s - i)
				end
				-- A bow through the middle place.
				return p[1] * ((1 - u) * (1 - 2 * u)) + p[2] * (4 * u * (1 - u)) + p[3] * (u * (2 * u - 1))
			end
			return Leaf.make({
				at = at,
				cells = if w.far then far else cells,
				thick = if w.far then 0.05 else 0.03,
				colour = blue,
				crisp = 60,
			})
		end
		local function mouth(shape: any, stroke: any)
			local field = Marble.strokes({ stroke })
			local function near(x: number, y: number, z: number): number
				return if math.abs(z) > 0.3 then field(x, y, z) else -0.3
			end
			Cut.split(shape, function(x, y, z)
				return near(x, y, z) + 0.024
			end, w.ink)
			Cut.split(shape, near, fold)
		end
		local function hang(name: string, points: { Vector3 }): any
			return w:Chain({
				name = name,
				kind = "cloth",
				above = "waist",
				points = points,
				stiff = 0.45,
				most = 36, -- (in a fall it flew up through her hair)
				damp = 0.55,
				heavy = 0.8,
				wind = 0.8,
			})
		end

		-- Down her back: a wide end, folded twice, its corner by the hip.
		local tail = sheet({
			{ 0, V(-0.45, 2.93, 0.3), V(-0.57, 2.4, 0.5), V(-0.73, 1.78, 0.6) },
			{ 0, V(-0.44, 2.94, 0.33), V(-0.5, 2.4, 0.6), V(-0.6, 1.7, 0.74) },
			{ 0, V(-0.42, 2.94, 0.34), V(-0.4, 2.4, 0.57), V(-0.42, 1.67, 0.66) },
			{ 0, V(-0.4, 2.94, 0.36), V(-0.31, 2.4, 0.64), V(-0.31, 1.5, 0.79) },
			{ 0, V(-0.38, 2.94, 0.36), V(-0.2, 2.38, 0.67), V(-0.08, 1.52, 0.82) },
			{ 0, V(-0.36, 2.94, 0.34), V(-0.06, 2.34, 0.58), V(0.17, 1.63, 0.68) },
		}, { 6, 10 }, { 2, 4 })
		local function behind(strokes: any): any
			local field = Cut.strokes(strokes)
			return function(x, y, z)
				return if z > 0 then field(x, y, 0) else -0.3
			end
		end
		if not w.far then
			mouth(
				tail,
				{ 1, { { -0.2, 1.575 }, { -0.03, 1.61 }, { 0.11, 1.665 } }, { 0.028, 0.045, 0.028 }, true }
			)
		end
		local thrown = behind({
			{ { V(-0.42, 2.9, 0), V(-0.435, 2.4, 0), V(-0.44, 1.6, 0) }, { 0.024, 0.05, 0.075 }, true },
			{ { V(-0.32, 2.72, 0), V(-0.15, 2.2, 0), V(0.02, 1.56, 0) }, { 0.01, 0.045, 0.06 }, true },
			{ { V(-0.5, 2.8, 0), V(-0.6, 2.3, 0), V(-0.68, 1.85, 0) }, { 0, 0.022, 0.0 }, true },
		})
		w:Put(tail, {
			name = "shawlend",
			far = true,
			thin = false,
			home = "waist",
			line = if w.far then 0.02 else INK,
			bind = hang(
				"shawl",
				{ V(-0.4, 3.0, 0.4), V(-0.33, 2.55, 0.58), V(-0.3, 2.1, 0.68), V(-0.28, 1.55, 0.74) }
			),
			tones = {
				tint = function(colour)
					return if colour == blue then deep else colour
				end,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					-- Towards her back it is its lining.
					if k and a and k * 0.9 - a * 0.2 < 0 then
						return 0.2
					end
					return math.max(thrown(x, y, z), y - 2.62 - 0.6 * math.abs(x + 0.42))
				end,
			},
		})

		-- Before her left arm: stiff as a drainpipe, half around the arm; behind her hand one sees into it.
		local front = sheet({
			{ 0, V(-0.31, 2.86, -0.44), V(-0.41, 2.4, -0.52), V(-0.6, 1.8, -0.5) },
			{ 0, V(-0.35, 2.86, -0.47), V(-0.52, 2.4, -0.57), V(-0.73, 1.75, -0.59) },
			{ 0, V(-0.38, 2.86, -0.47), V(-0.61, 2.4, -0.55), V(-0.86, 1.77, -0.57) },
			{ 0, V(-0.41, 2.86, -0.45), V(-0.71, 2.41, -0.5), V(-1.0, 1.84, -0.48) },
			{ 0, V(-0.45, 2.87, -0.4), V(-0.79, 2.43, -0.36), V(-1.1, 1.86, -0.24) },
			{ 0, V(-0.47, 2.89, -0.33), V(-0.81, 2.45, -0.18), V(-1.13, 1.6, 0.02) },
			{ 0, V(-0.48, 2.91, -0.24), V(-0.8, 2.47, -0.02), V(-0.99, 1.4, 0.24) },
		}, { 6, 12 }, { 2, 5 })
		local lain = Marble.strokes({
			{ -1, { { 0.385, 2.76 }, { 0.575, 2.35 }, { 0.77, 1.86 } }, { 0.018, 0.045, 0.06 } },
			{ -1, { { 0.35, 2.66 }, { 0.46, 2.3 }, { 0.6, 1.92 } }, { 0.0, 0.02, 0.03 } },
		})
		if not w.far then
			-- It is rolled: before its mouth one looks into the pipe.
			mouth(
				front,
				{ -1, { { 0.68, 1.845 }, { 0.82, 1.86 }, { 0.95, 1.92 } }, { 0.03, 0.055, 0.03 }, true }
			)
		end
		w:Put(front, {
			name = "shawlend",
			far = true,
			thin = false,
			home = "waist",
			line = if w.far then 0.02 else INK,
			bind = hang(
				"shawlfront",
				{ V(-0.36, 2.9, -0.45), V(-0.52, 2.55, -0.46), V(-0.68, 2.2, -0.4), V(-0.85, 1.75, -0.28) }
			),
			tones = {
				tint = function(colour)
					return if colour == blue then deep else colour
				end,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					-- Inside: what looks towards her arm.
					if k and a and (x + 0.72) * a + (z + 0.05) * k < 0 then
						return 0.2
					end
					return math.max(if z < -0.25 then lain(x, y, z) else -0.3, y - 2.76)
				end,
			},
		})

		-- ── The button ──
		local out = V(-0.42, 0.1, -0.9).Unit
		local across = V(0, 1, 0):Cross(out).Unit
		local R = 0.142
		local button = w.Shape.new():Add(
			Loft.make({
				{ -0.04, R * 0.96 },
				{ 0.012, R },
				{ 0.045, R * 0.93 },
				{ 0.062, R * 0.74 },
				{ 0.05, R * 0.66 },
				{ 0.07, R * 0.52 },
				{ 0.082, R * 0.26 },
			}, {
				sides = if w.far then 8 else 16,
				bottom = false,
				crisp = 100,
				colour = { gold, gold, light, dark, gold, light },
			}),
			CFrame.fromMatrix(BUTTON, across, out, across:Cross(out))
		)
		w:Put(button, {
			name = "button",
			far = true,
			bind = trunk,
			thin = false,
			line = if w.far then 0.02 else INK,
			tones = false,
		})
		w:Cover(Field.column({ { 2.8, 0.46, 0.42, 0.38 }, { 3.02, 0.4, 0.33, 0.34 } }, 0.02))
		done()
	end,
}
