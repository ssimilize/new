--!native
--[[
	Scout Jacket: a short jacket of teal canvas for cold mornings in front of large animals, a collar and cuffs of thick fleece, a
	mustard jumper that somebody knitted. One strap over the shoulder holds what she draws when it gets serious: a scrubbing brush.
	Places come from the shape sketch of the set (design/hero/anime/pawcorps.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Paw = require(Build.Paw)
local Skirt = require(Build.Skirt)
local Sleeve = require(Build.Sleeve)
local Strap = require(Build.Strap)
local Stud = require(Build.Stud)
local Torso = require(Build.Torso)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt, sin, cos = math.abs, math.max, math.min, math.sqrt, math.sin, math.cos
local WRIST = -1.22
local SLEEVE = {
	{ WRIST + 0.08, 0.15, 0.155, 0.155 },
	{ WRIST + 0.14, 0.205, 0.212, 0.212 },
	{ WRIST + 0.3, 0.222, 0.232, 0.232 },
	{ -0.68, 0.224, 0.238, 0.238 },
	{ -0.52, 0.236, 0.25, 0.246 },
	{ -0.3, 0.244, 0.262, 0.262 },
	{ -0.08, 0.23, 0.252, 0.252 },
	{ 0.06, 0.18, 0.2, 0.2 },
	{ 0.15, 0.08, 0.09, 0.09 },
}
local PLAIN = { SLEEVE[2], SLEEVE[4], SLEEVE[6], SLEEVE[8], SLEEVE[9] }
-- The jacket from above to below, and what is under it from below to above.
local JACKET = {
	{ 3.03, 0.34, 0.305, 0.325 },
	{ 2.94, 0.42, 0.37, 0.365 },
	{ 2.8, 0.49, 0.44, 0.41 },
	{ 2.58, 0.535, 0.49, 0.44 },
	{ 2.36, 0.555, 0.52, 0.46 },
	{ 2.24, 0.555, 0.52, 0.465 },
	{ 2.18, 0.545, 0.51, 0.455 },
}
local JUMPER = {
	{ 1.83, 0.46, 0.375, 0.385 },
	{ 1.95, 0.47, 0.385, 0.39 },
	{ 1.98, 0.505, 0.425, 0.42 },
	{ 2.06, 0.512, 0.434, 0.425 },
	{ 2.12, 0.485, 0.41, 0.395 },
	{ 2.2, 0.495, 0.425, 0.4 },
	{ 2.42, 0.48, 0.43, 0.38 },
	{ 2.64, 0.47, 0.41, 0.36 },
	{ 2.8, 0.42, 0.37, 0.335 },
	{ 2.93, 0.33, 0.305, 0.305 },
	{ 3.06, 0.285, 0.275, 0.285 },
	{ 3.12, 0.275, 0.27, 0.275 },
}

return {
	id = "scoutjacket",
	slot = "top",
	name = "Scout Jacket",
	set = "pawcorps",
	tier = 3,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Cut, Loft, mix, far = w.Field, w.Cut, w.Loft, w.Colour.mix, w.far
		local c = w.colours
		local teal, done = Lay.night(w, c.main)
		local fleece, brass = c.second, c.metal
		local mustard = Tint.seen(mix(c.metal, 0xFFFFFF, 0.12), teal, 0.12)
		local leather = mix(mix(c.metal, 0x5A3218, 0.72), w.ink, 0.12)
		local seam = mix(teal, w.ink, 0.5)
		local red = Tint.seen(c.accent, fleece, 0.25)
		local trunk = Torso.bind(w)

		-- ── The jumper ──
		local jumper = Loft.make(
			if far
				then { JUMPER[1], JUMPER[3], JUMPER[4], JUMPER[7], JUMPER[9], JUMPER[10], JUMPER[12] }
				else JUMPER,
			{
				sides = if far then 12 else 18,
				bottom = false,
				top = false,
				crisp = 80,
				colour = mustard,
			}
		)
		local knit = Lay.tone(Lay.tone(mustard))
		if not far then
			Cut.split(jumper, function(x, y, z)
				-- Ribs at the hem and at the neck.
				local a = math.atan2(x, -z) * 0.46 / 0.06
				local rib = 0.009 - abs(a - math.floor(a) - 0.5) * 0.06
				local low = min(2.1 - y, y - 1.9)
				return min(rib, max(low, y - 2.86))
			end, knit)
			Cut.split(jumper, function(x, y, z)
				if z > 0 then
					return -0.3
				end
				-- Small v stitches in two rows across the chest.
				local s = x / 0.075
				local u = (s - math.floor(s) - 0.5) * 0.075
				local best = -0.3
				for _, at in { 2.64, 2.5 } do
					local v = y - at + 0.012
					best = max(best, min(0.009 - abs(v - abs(u) * 1.35) * 0.6, 0.03 - abs(u)))
				end
				return best
			end, fleece)
			Cut.split(jumper, function(_, y)
				return 0.011 - abs(y - 2.115)
			end, w.ink)
		end
		w:Put(jumper, {
			name = "jumper",
			bind = trunk,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					-- What collar and jacket throw.
					return max(y - 2.83, -x - 0.085, if y < 2.2 then min(y - 2.13, 2.2 - y) else -1)
				end,
			},
		})
		local column = {}
		for i, row in JACKET do
			column[#JACKET - i + 1] = row
		end
		w:Cover(function(x, y, z)
			return max(Field.column(column, 0.02)(x, y, z) - 0.06, y - 3.07)
		end)
		w:Cover(Field.column({ { 1.86, 0.55, 0.45, 0.47 }, { 2.2, 0.55, 0.47, 0.47 } }, 0.02))

		-- ── The jacket ──
		local function edge(y: number): number
			return 0.15 + 0.035 * math.clamp((2.95 - y) / 0.7, 0, 1)
		end
		local jacket, form = Skirt.make(w, {
			rows = if far then { JACKET[1], JACKET[3], JACKET[5], JACKET[7] } else JACKET,
			sides = if far then 14 else 28,
			inner = if far then { 1, 4 } else { 1, 4, 6, 7 },
			from = 22,
			to = 338,
			front = edge,
			colour = teal,
			inside = Lay.tone(fleece),
			thick = 0.035,
		})
		Sleeve.line(w, jacket, SLEEVE)
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
			end
		end
		local PATCH = { -0.33, 2.46, 0.118 }
		if not far then
			-- Double seams: along the hem, down the front, a yoke behind with a pleat below its middle.
			Cut.split(
				jacket,
				outer(function(x, y, z)
					local best = max(0.007 - abs(y - 2.255), 0.007 - abs(y - 2.29))
					if z < 0 then
						local off = abs(x) - edge(y)
						best = max(best, 0.0065 - abs(off - 0.05))
					else
						local yoke = y - 2.71 - 0.1 * abs(x)
						best = max(best, 0.007 - abs(yoke), 0.007 - abs(yoke - 0.034))
					end
					return best
				end),
				seam
			)
			local creases = Cut.strokes({
				{ { V(-0.3, 2.45, 1), V(-0.33, 2.36, 1), V(-0.4, 2.31, 1) }, { 0.002, 0.012, 0.002 }, true },
				{ { V(0.34, 2.5, 1), V(0.35, 2.4, 1), V(0.42, 2.33, 1) }, { 0.002, 0.012, 0.002 }, true },
				{
					{ V(-0.3, 2.44, -1), V(-0.32, 2.37, -1), V(-0.38, 2.32, -1) },
					{ 0.002, 0.012, 0.002 },
					true,
				},
			})
			Cut.split(
				jacket,
				outer(function(x, y, z)
					return creases(x, y, if z > 0 then 1 else -1)
				end),
				w.ink
			)
			-- A pocket with a flap at her right.
			local flap = Cut.poly({
				{ -0.115, -0.07 },
				{ 0, -0.115 },
				{ 0.115, -0.07 },
				{ 0.115, 0.05 },
				{ -0.115, 0.05 },
			})
			Lay.on(
				w,
				jacket,
				outer(function(x, y, z)
					return if z > 0 then -0.3 else flap(x - 0.375, y - 2.5)
				end),
				mix(teal, 0xFFFFFF, 0.1),
				0.024
			)
			Cut.split(
				jacket,
				outer(function(x, y, z)
					return if z > 0 then -0.3 else 0.03 - sqrt((x - 0.375) ^ 2 + (y - 2.455) ^ 2)
				end),
				w.ink
			)
			Cut.split(
				jacket,
				outer(function(x, y, z)
					return if z > 0 then -0.3 else 0.019 - sqrt((x - 0.375) ^ 2 + (y - 2.455) ^ 2)
				end),
				brass
			)
		end
		-- The patch of the corps at her left.
		Lay.on(
			w,
			jacket,
			outer(function(x, y, z)
				return if z > 0 then -0.3 else PATCH[3] - sqrt((x - PATCH[1]) ^ 2 + (y - PATCH[2]) ^ 2)
			end),
			fleece,
			0.026
		)
		if not far then
			local paw = Paw.print(0.165)
			Cut.split(
				jacket,
				outer(function(x, y, z)
					return if z > 0 then -0.3 else paw(x - PATCH[1], y - PATCH[2])
				end),
				red
			)
		end

		-- ── The strap ──
		local path = {
			V(0.33, 3.0, -0.12),
			V(0.27, 2.86, -0.37),
			V(0.1, 2.62, -0.48),
			V(-0.14, 2.42, -0.5),
			V(-0.38, 2.29, -0.4),
			V(-0.55, 2.25, -0.03),
			V(-0.4, 2.31, 0.34),
			V(-0.15, 2.48, 0.45),
			V(0.1, 2.68, 0.43),
			V(0.28, 2.88, 0.35),
			V(0.34, 3.0, 0.1),
		}
		local strap, way = Strap.make(
			w,
			function(x, y, z)
				-- Where the jacket is open it lies on the jumper.
				return form(x, y, z)
					+ (if z < 0 then 0.055 * w.Bind.soft(0.03, 0.15, edge(y) - abs(x)) else 0)
			end,
			path,
			{
				half = if far then 0.065 else 0.056,
				thick = 0.03,
				lift = 0.012,
				rings = if far then 10 else 18,
				colour = leather,
			}
		)
		local wide = {}
		for i = 1, #way do
			wide[i] = 0.056
		end
		local under = Cut.strokes({ { way, wide, true } })
		if not far then
			Cut.split(
				jacket,
				outer(function(x, y, z)
					return under(x, y, z) + 0.027
				end),
				w.ink
			)
			local thread = mix(leather, fleece, 0.5)
			Cut.split(strap, function(x, y, z)
				local d = under(x, y, z)
				return 0.005 - abs(d - 0.018)
			end, thread)
		end
		w:Put(jacket, {
			name = "jacket",
			bind = trunk,
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					return max(
						2.225 - y,
						if z < 0 then -x - 0.44 else -x - 0.4,
						if z < 0 then y - 2.8 else y - 2.86,
						under(x + 0.02, y + 0.03, z) + 0.01
					)
				end,
			},
		})
		w:Put(strap, {
			name = "strap",
			bind = trunk,
			far = true,
			line = if far then 0.018 else 0.03,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return -0.03 - under(x + 0.03, y + 0.05, z) * -1 - 0.028
				end,
			},
		})

		-- A hem of canvas down both front edges, and two brass buttons on each side.
		if not far then
			local hem = {}
			for i, y in { 2.9, 2.72, 2.54, 2.36, 2.2 } do
				local k = 2
				while JACKET[k][1] > y do
					k += 1
				end
				local p, q = JACKET[k - 1], JACKET[k]
				local t = (p[1] - y) / (p[1] - q[1])
				local broad, deep, x = p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, edge(y) + 0.008
				hem[i] = V(x, y, -deep * sqrt(1 - (x / broad) ^ 2) - 0.008)
			end
			w:Put(
				Sweep.make({
					path = hem,
					wide = 0.03,
					deep = 0.022,
					out = V(0.45, 0, -1).Unit,
					sides = 4,
					rings = 5,
					ends = { 1, 1 },
					colour = mix(teal, 0xFFFFFF, 0.07),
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
			local list = {}
			for _, one in { { 0.27, 2.66 }, { 0.285, 2.4 }, { -0.235, 2.66 }, { -0.25, 2.29 } } do
				local x, y = one[1], one[2]
				local p = V(x, y, -0.5)
				for _ = 1, 6 do
					p += V(0, 0, form(p.X, p.Y, p.Z))
				end
				table.insert(list, { at = p, out = V(x * 1.1, 0.05, -1), r = 0.042, high = 0.03 })
			end
			w:Put(Stud.make(w, list, { colour = brass, light = mix(brass, 0xFFFFFF, 0.45), sides = 6 }), {
				name = "button",
				bind = trunk,
				line = 0.024,
				thin = false,
				tones = false,
			})
		end

		-- ── The sleeves ──
		local sleeve = Loft.make(if far then PLAIN else SLEEVE, {
			sides = if far then 8 else 15,
			bottom = false,
			crisp = 70,
			colour = teal,
		})
		if not far then
			Cut.split(sleeve, function(x, y, z)
				-- Two folds in the bend of the arm, a double seam round it above the cuff.
				local front = math.atan2(x, -z)
				local one = 0.013 * cos(front * 0.9 + 0.3) - abs(y + 0.63 - 0.05 * sin(front + 0.4))
				local two = 0.011 * cos(front * 1.1 - 0.5) - abs(y + 0.545 - 0.045 * sin(front - 0.2))
				return if abs(front) > 1.5 then -0.1 else max(one, two)
			end, w.ink)
			Cut.split(sleeve, function(x, y, z)
				local back = abs(math.atan2(z, x) - 0.9)
				return max(0.007 - abs(y - WRIST - 0.2), 0.007 - abs(y - WRIST - 0.235), 0.007 - back * 0.23)
			end, seam)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(-x - 0.12, WRIST + 0.165 + 0.012 * sin(math.atan2(z, x) * 5) - y)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.both(
						0,
						Field.rod({ 0, 0.02, 0 }, { 0, WRIST, 0 }, 0.31, 0.24),
						Field.plane(0, -1, 0, -WRIST - 0.06)
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── Fleece: the cuffs and the collar ──
		local bumps = 8
		local cuff = Loft.make(
			if far
				then {
					{ WRIST + 0.03, 0.16, 0.165, 0.165 },
					{ WRIST + 0.045, 0.25, 0.258, 0.258 },
					{ WRIST + 0.15, 0.245, 0.253, 0.253 },
				}
				else {
					{ WRIST + 0.05, 0.14, 0.145, 0.145 },
					{ WRIST + 0.02, 0.2, 0.208, 0.208 },
					{ WRIST + 0.055, 0.25, 0.258, 0.258 },
					{ WRIST + 0.12, 0.252, 0.26, 0.26 },
					{ WRIST + 0.16, 0.205, 0.212, 0.212 },
				},
			{
				sides = if far then 8 else bumps * 2,
				bottom = false,
				top = far,
				crisp = 100,
				colour = if far then fleece else { w.ink, fleece },
				wave = if far then nil else Paw.fleece(bumps, 0.13),
			}
		)
		local curl = Lay.tone(Lay.tone(fleece))
		if not far then
			local list = {}
			for i = 0, bumps - 1 do
				list[i + 1] = { (i + 0.5) * 0.2 - 0.8, if i % 2 == 0 then 0.1 else 0.075, 40 * (i % 3), 0.03 }
			end
			local curls = Paw.curls(w, list, 0.0085)
			Cut.split(cuff, function(x, y, z)
				return curls(math.atan2(z, x) * 0.255, y - WRIST)
			end, curl)
		end
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(WRIST + 0.045 - y, -x - 0.16)
				end),
			},
		})
		local ring = {
			V(0.17, 2.77, -0.47),
			V(0.24, 2.88, -0.42),
			V(0.37, 2.98, -0.27),
			V(0.445, 3.03, -0.02),
			V(0.37, 3.04, 0.25),
			V(0.19, 3.04, 0.39),
			V(0, 3.04, 0.425),
		}
		for i = #ring - 1, 1, -1 do
			table.insert(ring, V(-ring[i].X, ring[i].Y, ring[i].Z))
		end
		local MANY = 13
		local collar, middle = Sweep.make({
			path = ring,
			wide = { 0.075, 0.1, 0.108, 0.108, 0.11, 0.108, 0.108, 0.1, 0.075 },
			out = V(0.6, 0.3, -0.7).Unit,
			sides = if far then 5 else 7,
			rings = if far then 11 else 30,
			ends = { 0.8, 0.8 },
			crisp = 100,
			colour = fleece,
			place = true,
			wave = if far
				then nil
				else function(t)
					return 1.03 + 0.17 * (abs(sin(t * MANY * math.pi)) ^ 0.7 - 0.6)
				end,
		})
		if not far then
			-- Curls on it, two to a bump.
			local long = 0
			for i = 2, #middle do
				long += (middle[i] - middle[i - 1]).Magnitude
			end
			local list = {}
			for i = 0, MANY * 2 - 1 do
				list[i + 1] = {
					(i + 0.5) / (MANY * 2) * long,
					0.105 * ((i * 0.618) % 1 * 5.6),
					70 * (i % 5),
					0.032 + 0.006 * (i % 2),
				}
			end
			local curls = Paw.curls(w, list, 0.0095)
			Cut.split(collar, function(_, _, _, _, _, _, p, q, h)
				if p < 0.02 or p > 0.98 then
					return -0.1
				end
				return curls(p * long, (math.atan2(h, q) % (2 * math.pi)) * 0.105)
			end, curl)
		end
		w:Put(collar, {
			name = "collar",
			bind = trunk,
			far = true,
			line = if far then 0.02 else INK,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local low = if z < -0.3 then 2.86 else 2.955
					return max(low - 0.035 + 0.02 * sin(x * 21 + z * 13) - y, -x - 0.46)
				end,
			},
		})

		-- ── The scrubbing brush on her back ──
		local TOP, LOW = V(0.5, 3.16, 0.5), V(0.1, 2.36, 0.53)
		local along = (TOP - LOW).Unit
		local across = along:Cross(V(0, 0.03, 1)).Unit
		local out = across:Cross(along)
		if out.Z < 0 then
			out = -out
		end
		local wood = mix(c.metal, 0xF2C894, 0.55)
		local function at(t: number, side: number?, n: number?): Vector3
			return LOW + along * t + across * (side or 0) + out * (n or 0)
		end
		local HEAD = 0.42
		local brush = Sweep.make({
			path = { at(0), at(HEAD), at(HEAD + 0.12), at(0.9) },
			wide = { 0.09, 0.1, 0.1, 0.1, 0.045, 0.036, 0.038, 0.044 },
			deep = { 0.038, 0.04, 0.04, 0.04, 0.036, 0.034, 0.034, 0.038 },
			out = out,
			sides = if far then 5 else 8,
			rings = if far then 5 else 8,
			ends = { 0.5, 0.8 },
			colour = wood,
			place = true,
		})
		if not far then
			Cut.split(brush, function(_, _, _, _, _, _, p)
				return 0.03 - abs(p - 0.6)
			end, w.ink)
			Cut.split(brush, function(_, _, _, _, _, _, p)
				return 0.018 - abs(p - 0.6)
			end, brass)
		end
		w:Put(brush, {
			name = "brush",
			bind = "waist",
			far = true,
			line = if far then 0.018 else 0.03,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return (V(x, y, z) - LOW):Dot(across) * (if across.X > 0 then -1 else 1) - 0.03
				end,
			},
		})
		local bristles = Loft.make({
			{ 0.02, 0.078, 0.185, 0.185, 0, 0, 4 },
			{ 0.075, 0.088, 0.196, 0.196, 0, 0, 4 },
			{ 0.105, 0.094, 0.204, 0.204, 0, 0, 4 },
		}, { sides = if far then 6 else 14, bottom = false, crisp = 60, colour = fleece })
		local place = CFrame.fromMatrix(at(HEAD * 0.5), across, out, across:Cross(out))
		local whole = w.Shape.new():Add(bristles, place)
		if not far then
			-- Tufts in rows; seen from the side they are hairs.
			local back = place:Inverse()
			Cut.split(whole, function(x, y, z)
				local p = back * V(x, y, z)
				if p.Y > 0.1 then
					local u, v = p.X / 0.058, p.Z / 0.062
					u, v = (u - math.floor(u + 0.5)) * 0.058, (v - math.floor(v) - 0.5) * 0.062
					return 0.014 - sqrt(u * u + v * v)
				end
				local s = (p.X + p.Z) / 0.036
				return min(0.006 - abs(s - math.floor(s) - 0.5) * 0.036, p.Y - 0.045)
			end, curl)
		end
		w:Put(whole, {
			name = "bristles",
			bind = "waist",
			far = true,
			line = if far then false else 0.028,
			thin = false,
			tones = { tint = Lay.tone, drawn = false },
		})
		done()
	end,
}
