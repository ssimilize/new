--!native
--[[
	Tenth Year: the jacket of a training suit after ten years of it: crossed over the chest, her right side on top, both sleeves torn
	off, mended with whatever was there. Low on her left side somebody has sewn a square of cloth on, with a kettle weight on it: the sign of her school, one pupil.
	Measures: design/hero/anime/limitbreaker.md and Build/Dojo (the trousers and the rope share it).
]]
local Build = script.Parent.Parent.Parent.Build
local Dojo = require(Build.Dojo)
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Sleeve = require(Build.Sleeve)
local Stitch = require(Build.Stitch)
local Torso = require(Build.Torso)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt, sin, rad = math.abs, math.max, math.min, math.sqrt, math.sin, math.rad

return {
	id = "tornjacket",
	slot = "top",
	name = "Tenth Year",
	set = "limitbreaker",
	tier = 3,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c, far = w.colours, w.far
		local cloth, done = Lay.night(w, c.main)
		local function dim(colour: number): number
			return mix(colour, Cut.shade(colour, 1), 0.5)
		end
		local band = mix(cloth, w.ink, 0.3)
		local thread = mix(cloth, w.ink, 0.5)
		local cream = c.second
		local form = Dojo.form(w)
		local rows = Dojo.ROWS

		-- ── The jacket down to its flaps ──
		local coat = Skirt.make(w, {
			rows = rows,
			inner = { 8, 10 },
			sides = if far then 16 else 32,
			colour = cloth,
			inside = Lay.tone(Lay.tone(cloth)),
			thick = 0.03,
			lift = function(degrees, i)
				-- Slit at both sides; below that two flaps with a little life in them.
				if i < 8 then
					return 0
				end
				local a = abs((degrees + 180) % 360 - 180)
				local slit = max(0, 1 - abs(a - 90) / (if far then 23 else 11))
				return ({ 0.03, 0.14, 0.17 })[i - 7] * slit + (i - 8) * 0.012 * sin(rad(degrees * 3 + 40))
			end,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if y < 1.9 and inside(x, z, a, k) then -0.3 else rule(x, y, z)
			end
		end
		-- Her right side lies on top: its edge runs from the neck to the rope at her left hip.
		local function right(y: number): number
			return 0.2 - 0.6 * (3.0 - y)
		end
		-- The shirt: a V between the two edges.
		local function shirt(x: number, y: number, z: number): number
			if z > 0 or y < 2.6 then
				return -0.3
			end
			return min(right(y) - x, x + 0.2 - 0.6 * (3.0 - y)) * 0.857
		end
		Cut.split(coat, outer(shirt), cream)
		local folds = Cut.strokes({
			-- Few and large: they come together at the rope.
			{ { V(0.33, 2.02, -1), V(0.3, 2.2, -1), V(0.34, 2.42, -1) }, { 0.014, 0.012, 0.002 }, true },
			{ { V(0.13, 2.02, -1), V(0.12, 2.14, -1), V(0.07, 2.3, -1) }, { 0.013, 0.011, 0.002 }, true },
			{ { V(-0.38, 2.02, -1), V(-0.37, 2.16, -1), V(-0.41, 2.34, -1) }, { 0.012, 0.01, 0.002 }, true },
			{ { V(0.27, 1.86, -1), V(0.3, 1.72, -1) }, { 0.013, 0.002 }, true },
			{ { V(-0.29, 1.86, -1), V(-0.33, 1.73, -1) }, { 0.013, 0.002 }, true },
			{ { V(0.33, 2.02, 1), V(0.3, 2.2, 1), V(0.35, 2.4, 1) }, { 0.014, 0.012, 0.002 }, true },
			{ { V(0.05, 2.02, 1), V(0.04, 2.16, 1), V(-0.02, 2.36, 1) }, { 0.014, 0.012, 0.002 }, true },
			{ { V(-0.27, 2.02, 1), V(-0.26, 2.16, 1), V(-0.33, 2.36, 1) }, { 0.014, 0.012, 0.002 }, true },
			{ { V(0.2, 1.86, 1), V(0.23, 1.7, 1) }, { 0.014, 0.002 }, true },
			{ { V(-0.18, 1.86, 1), V(-0.2, 1.71, 1) }, { 0.014, 0.002 }, true },
		})
		local function fold(x: number, y: number, z: number): number
			return folds(x, y, if z < 0 then -1 else 1)
		end
		-- Places on her back: x is to the right there too.
		local PATCH, TURN = V(0.24, 2.4, 0), rad(9)
		local function square(x: number, y: number, z: number): number
			if z < 0 then
				return -0.3
			end
			local u, v = x - PATCH.X, y - PATCH.Y
			u, v = u * math.cos(TURN) + v * sin(TURN), v * math.cos(TURN) - u * sin(TURN)
			return 0.105 - max(abs(u), abs(v))
		end
		local BADGE, ASKEW = V(-0.285, 2.5, 0), rad(-8)
		local function badge(x: number, y: number, z: number): number
			if z > 0 then
				return -0.3
			end
			local u, v = (BADGE.X - x) * 1.05, y - BADGE.Y
			u, v = u * math.cos(ASKEW) + v * sin(ASKEW), v * math.cos(ASKEW) - u * sin(ASKEW)
			return 0.135 - max(abs(u), abs(v))
		end
		if not far then
			Cut.split(coat, outer(fold), w.ink)
			-- A double seam inside of the hem.
			Cut.split(
				coat,
				outer(function(x, y, z)
					if y > 1.8 then
						return -0.3
					end
					local a = math.deg(math.atan2(x, -z))
					local low = 1.62 + 0.17 * max(0, 1 - abs(abs(a) - 90) / 11) + 0.024 * sin(rad(a * 3 + 40))
					return 0.008 - abs(y - low - 0.062)
				end),
				thread
			)
			-- The hem itself: the trousers under it have the same colour.
			Cut.split(
				coat,
				outer(function(x, y, z)
					local a = math.deg(math.atan2(x, -z))
					local low = 1.62 + 0.17 * max(0, 1 - abs(abs(a) - 90) / 11) + 0.024 * sin(rad(a * 3 + 40))
					return low + 0.02 - y
				end),
				w.ink
			)
			-- The slit in her back, closed by three stitches.
			local slit = Cut.strokes({
				{ { V(-0.31, 2.77, 1), V(-0.2, 2.7, 1), V(-0.1, 2.61, 1) }, { 0.003, 0.016, 0.003 }, true },
			})
			Cut.split(
				coat,
				outer(function(x, y, z)
					return if z < 0 then -0.3 else slit(x, y, 1)
				end),
				w.ink
			)
		end
		Lay.on(w, coat, outer(badge), mix(cream, c.metal, 0.16), 0.024)
		Lay.on(w, coat, outer(square), cream, 0.024)
		-- The weight: broad below, a handle on it.
		local stone = mix(c.metal, w.ink, 0.25)
		local iron = Cut.poly({ { -0.088, -0.088 }, { 0.088, -0.088 }, { 0.062, 0.028 }, { -0.062, 0.028 } })
		Cut.split(
			coat,
			outer(function(x, y, z)
				if z > 0 then
					return -0.3
				end
				local u, v = BADGE.X - x, y - BADGE.Y
				u, v = u * math.cos(ASKEW) + v * sin(ASKEW), v * math.cos(ASKEW) - u * sin(ASKEW)
				local handle = if v < 0.02 then -1 else 0.015 - abs(sqrt(u * u + (v - 0.036) ^ 2) - 0.042)
				return max(iron(u, v), handle)
			end),
			stone
		)
		if not far then
			local function back(_: number, _: number, z: number): any
				return z > 0
			end
			local function place(x: number, y: number, z: number): (number?, number?)
				if not back(x, y, z) or y < 1.95 then
					return nil, nil
				end
				return x, y
			end
			local bars = Stitch.field({
				{ PATCH.X, PATCH.Y + 0.105, 99, 0.042, 0.0105 },
				{ PATCH.X, PATCH.Y - 0.105, 99, 0.042, 0.0105 },
				{ PATCH.X + 0.105, PATCH.Y, 9, 0.042, 0.0105 },
				{ PATCH.X - 0.105, PATCH.Y, 9, 0.042, 0.0105 },
			}, place)
			Cut.split(coat, outer(bars), w.ink)
			local mend = Stitch.field({
				{ -0.265, 2.745, 55, 0.05, 0.0125 },
				{ -0.2, 2.7, 50, 0.055, 0.0125 },
				{ -0.137, 2.645, 45, 0.05, 0.0125 },
			}, place)
			Cut.split(coat, outer(mend), cream)
		end

		-- ── The arms: bare from the shoulder on ──
		local CAP = {
			{ -0.05, 0.228, 0.248, 0.248, 0.02 },
			{ -0.09, 0.262, 0.286, 0.286, 0.025 },
			{ -0.02, 0.247, 0.268, 0.268, 0.015 },
			{ 0.07, 0.2, 0.218, 0.218 },
			{ 0.14, 0.13, 0.14, 0.14 },
			{ 0.175, 0.05, 0.06, 0.06 },
		}
		Sleeve.line(w, coat, {
			{ -0.3, 0.215, 0.215, 0.215 },
			{ -0.14, 0.262, 0.286, 0.286, 0.025 },
			{ -0.03, 0.247, 0.268, 0.268, 0.015 },
			{ 0.07, 0.2, 0.218, 0.218 },
			{ 0.14, 0.13, 0.14, 0.14 },
			{ 0.175, 0.05, 0.06, 0.06 },
		}, 0.016)
		w:Put(coat, {
			name = "jacket",
			bind = Dojo.hang(w),
			line = INK,
			thin = if far then false else nil,
			tones = {
				tint = function(colour)
					return if colour == cream then Lay.tone(colour) else dim(colour)
				end,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if y < 1.9 and inside(x, z, a, k) then
						return -1
					end
					if shirt(x, y, z) > 0 then
						return max(y - 2.92, 0.04 - right(y) + x)
					end
					if badge(x, y, z) > -0.01 then
						return badge(x, y, z) - 0.13 + 0.03 -- (never: the picture stays clean)
					end
					return max(
						fold(x + 0.022, y, z) + 0.022,
						-- Under the edge that lies on top, under the rope, under her hair and her arms.
						if z < 0 and y > 1.95
							then min(right(y) - x + 0.05, x - right(y) + 0.1) - 0.045
							else -1,
						min(1.87 - y, y - 1.79 - 0.012 * sin(x * 14)),
						if z > 0 then y - 2.82 + 0.1 * abs(x) else y - 2.95,
						-x - (if y > 2.05 then 0.43 else 0.5),
						if z > 0 then abs(x) - 0.43 else -1
					)
				end,
			},
		})
		w:Cover(function(x, y, z)
			return max(form(x, y, z) - 0.045, y - 3.06, 1.75 - y)
		end)

		-- ── The band along both edges, one long strip: from under the cross round her neck and down to the rope ──
		local path = {}
		local lie = Dojo.form(w, 0.004)
		for _, y in { 2.62, 2.72, 2.85, 2.97 } do
			table.insert(path, Dojo.on(lie, -0.235 + 0.6 * (3.0 - y), y, -1))
		end
		for _, one in
			{
				{ -0.32, 3.06, -0.06 },
				{ -0.24, 3.085, 0.2 },
				{ 0, 3.095, 0.3 },
				{ 0.24, 3.085, 0.2 },
				{ 0.32, 3.06, -0.06 },
			}
		do
			table.insert(path, V(one[1], one[2], one[3]))
		end
		for _, y in { 2.97, 2.82, 2.65, 2.48, 2.3, 2.14, 1.98 } do
			table.insert(path, Dojo.on(lie, right(y) + 0.035, y, -1))
		end
		local strip = w.Lock.make({
			path = path,
			wide = { 0.09, 0.094, 0.094, 0.094, 0.094, 0.094, 0.094, 0.09 },
			thick = 0.5,
			out = V(0, 0.25, -1).Unit,
			rings = if far then 14 else 30,
			flat = true,
			across = { -1, 0, 1 },
			colour = band,
		})
		if not far then
			Cut.split(strip, function(_, _, _, _, _, _, _, q)
				return 0.09 - abs(abs(q) - 0.42)
			end, thread)
		end
		w:Put(strip, {
			name = "band",
			bind = Torso.bind(w),
			line = 0.03,
			far = true,
			thin = if far then false else nil,
			tones = { tint = dim },
		})

		-- Her own arm: the kit's shirt has sleeves, so what it covered is drawn anew.
		-- (From afar the body has few corners: there more of it goes, or blue corners stand out.)
		local low = if far then -0.72 else -0.53
		local arm = Loft.make({
			{ low - 0.07, 0.15 },
			{ low, 0.197 },
			{ -0.4, 0.207 },
			{ -0.2, 0.212 },
			{ 0.0, 0.2 },
			{ 0.1, 0.13 },
		}, { sides = if far then 8 else 14, bottom = false, crisp = 100, colour = c.skin })
		w:Put(arm, {
			name = "arm",
			on = "arm",
			bind = "limb",
			finish = "skin",
			far = true,
			line = INK,
			tones = {
				tint = Lay.bare(w),
				drawn = Lay.own(w, "arm", function(x, y)
					return max(-x - 0.12, y + 0.24 - 0.5 * abs(x))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, if far then -0.48 else -0.28, 0 }, 0.31, 0.26),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── What is left of the sleeves: five uneven points round each arm ──
		local LONG = { 0.13, 0.2, 0.1, 0.18, 0.15 }
		local function torn(degrees: number): number
			local s = (degrees % 360) / 72
			local n = math.floor(s)
			local t = s - n
			-- Steep on one side, slanting on the other: torn, not cut.
			local up = if t < 0.36 then t / 0.36 else 1 - (t - 0.36) / 0.64
			return -LONG[n + 1] * up
		end
		local cap = Loft.make(CAP, {
			sides = if far then 10 else 25,
			bottom = false,
			crisp = 60,
			colour = { Lay.tone(Lay.tone(cloth)), cloth },
			lift = function(degrees, i)
				return if i <= 2 then torn(degrees) else 0
			end,
		})
		if not far then
			-- Loose threads: a short line up from every notch.
			Cut.split(cap, function(x, y, z)
				local s = (math.deg(math.atan2(x, -z)) % 360) / 72
				local off = abs(s - math.floor(s + 0.5)) * rad(72) * 0.27
				local t = (y + 0.08) / 0.12
				return if t < 0 or t > 1 then -0.1 else 0.012 * (1 - t) - off
			end, w.ink)
		end
		w:Put(cap, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = dim,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(-x - 0.13, -0.1 - y - 0.5 * x)
				end),
			},
		})
		done()
	end,
}
