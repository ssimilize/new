--!native
--[[
	Knee-Deep: short trousers folded out of paper over leggings of blotting paper. She has stepped into the inkwell: from under the
	knee down they are wet ink, above its uneven edge the paper has drunk it, blue and paler and paler, with splashes higher up.
	Page: design/hero/lands/toon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fold = require(Build.Fold)
local Wet = require(Build.Wet)
local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

return {
	id = "kneedeep",
	slot = "bottom",
	name = "Knee-Deep",
	set = "stillwet",
	tier = 3,
	channels = { "main", "second", "metal", "glow" },
	make = function(w)
		local Field, mix, Cut = w.Field, w.Colour.mix, w.Cut
		local c = w.colours
		local far = w.far
		local ink = Wet.colours(w)
		local X = 0.325 -- the middle of a trouser leg

		-- ── The trousers: a box around the hips, a box around each leg ──
		local short = Fold.new(w, { paper = c.main, print = c.metal, dots = mix(c.metal, c.accent, 0.62) })
		local HIPS = { { 2.06, 0.41, 0.34, 0.33 }, { 1.74, 0.5, 0.41, 0.42 } }
		local AROUND = { 0, 38, 90, 142, 180 }
		local function hip(row: { number }, degrees: number, side: number): Vector3
			local s, k = sin(rad(degrees)), -cos(rad(degrees))
			return V(s * row[2] * side, row[1], k * (if k < 0 then row[3] else row[4]))
		end
		-- A ring around the leg; the first place lies in front and inside, then outwards around it, the last one inside.
		local TURN = { -38, 14, 62, 108, 154, 206, 270 }
		local function ring(y: number, r: number, side: number, sway: number?): { Vector3 }
			local out = {}
			for i, degrees in TURN do
				local a = rad(degrees + (sway or 0))
				-- Towards the other leg there is little room.
				local wide = if sin(a) < 0 then math.min(r, X - 0.03) else r
				out[i] = V((X + sin(a) * wide) * side, y, -cos(a) * r * 1.02)
			end
			return out
		end
		for side = 1, -1, -2 do
			local belt, seat = {}, {}
			for i, degrees in AROUND do
				belt[i], seat[i] = hip(HIPS[1], degrees, side), hip(HIPS[2], degrees, side)
			end
			short:Strip(belt, seat, { from = V(0, 0, 0) })
			-- From the hips into the leg: five places above and the crotch, seven below.
			local crotch = V(0, 1.5, 0)
			local top = { seat[1], seat[2], seat[3], seat[3], seat[4], seat[5], crotch }
			local knee, low = ring(1.42, 0.3, side, 0), ring(1.08, 0.345, side, 6)
			local axis = V(X * side, 0, 0)
			local own = { from = axis }
			short:Strip(top, knee, own, true)
			short:Strip(knee, low, { from = axis, cross = if side > 0 then 0 else 1 }, true)
			-- Turned up, unevenly: the back of the sheet with its dots.
			local up = ring(1.185, 0.368, side, 6)
			for i, p in up do
				up[i] = p + V(0, (if i % 2 == 0 then 0.026 else -0.018) * (if side > 0 then 1 else -1), 0)
			end
			short:Strip(low, up, { from = axis, back = true }, true)
		end
		short:Put({ name = "trousers", bind = "body", line = 0.034 })
		w:Cover(Field.column({
			{ 1.42, 0.62, 0.4, 0.42 },
			{ 1.74, 0.5, 0.41, 0.42 },
			{ 2.1, 0.44, 0.37, 0.36 },
		}, 0.02))
		w:Cover(
			Field.pair(Field.column({ { 1.12, 0.33, 0.33, 0.33, X }, { 1.5, 0.31, 0.31, 0.31, X } }, 0.02))
		)

		-- ── The leggings, and on them the ink: a finger thick, thicker at its upper edge, where it has splashed ──
		local L = 0.3
		local leg = Field.column({
			{ 0.2, 0.205, 0.215, 0.22, L },
			{ 0.42, 0.212, 0.222, 0.23, L },
			{ 0.7, 0.238, 0.245, 0.27, L },
			{ 0.92, 0.262, 0.27, 0.285, L },
			{ 1.3, 0.262, 0.27, 0.28, L },
		}, 0.05)
		-- Its edge: tongues that ran up, round between them.
		local TONGUES = {
			{ -24, 0.27, 17 },
			{ 40, 0.1, 13 },
			{ 104, 0.33, 19 },
			{ 168, 0.12, 14 },
			{ 214, 0.25, 18 },
			{ 282, 0.08, 14 },
		}
		local function edge(x: number, z: number): number
			local a = math.deg(math.atan2(x - L, -z))
			local high = 0.66
			for _, one in TONGUES do
				local off = math.abs((a - one[1] + 180) % 360 - 180) / one[3]
				high += one[2] * math.exp(-off * off * 1.4)
			end
			return high
		end
		-- Splashes that flew higher: { turn, height, half as wide }
		local SPOTS = {
			{ 8, 1.02, 0.036 },
			{ 66, 1.0, 0.05 },
			{ 138, 1.06, 0.034 },
			{ 190, 0.98, 0.03 },
			{ 246, 1.04, 0.044 },
			{ 318, 0.98, 0.03 },
		}
		local function splash(x: number, y: number, z: number, more: number): number
			local a, best = math.deg(math.atan2(x - L, -z)), -1
			for _, one in SPOTS do
				local u = ((a - one[1] + 180) % 360 - 180) * 0.0047
				-- (Drops that ran down a little: round below, thin above.)
				local v = y - one[2]
				best =
					math.max(best, one[3] + more - math.sqrt(u * u + (v * (if v > 0 then 0.55 else 1)) ^ 2))
			end
			return best
		end
		local cloth = w.Skin.over(
			Field.grow(leg, -0.012),
			{ L - 0.36, 0.5, -0.36, L + 0.36, 1.5, 0.36 },
			if far then 0.24 else 0.15,
			{ colour = c.main }
		)
		local shade, wet = Fold.tone(c.main, 2), mix(c.second, c.glow, 0.42)
		if not far then
			-- Creases of the paper at the knee and up the side.
			Cut.split(cloth, function(x, y, z)
				local a = math.atan2(x - L, -z)
				return 0.012 - math.abs(y - 1.04 - 0.05 * math.sin(a * 2 + 0.7))
			end, shade)
		end
		-- (Three steps of the same blue: farther from the ink the paper has drunk less.)
		for i, share in { 0.2, 0.46, 0.8 } do
			local wide = ({ 0.17, 0.105, 0.05 })[i]
			local more = ({ 0.042, 0.026, 0.012 })[i]
			Cut.split(cloth, function(x, y, z)
				local a = math.atan2(x - L, -z)
				return math.max(
					edge(x, z) + wide + 0.016 * math.sin(a * 7 + i) - y,
					if far then -1 else splash(x, y, z, more)
				)
			end, mix(c.main, wet, share))
		end
		if not far then
			Cut.split(cloth, function(x, y, z)
				return splash(x, y, z, 0)
			end, ink)
		end
		w:Put(cloth, {
			name = "leggings",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = 0.026,
			tones = false,
			far = true,
		})
		local rows = {}
		for _, y in if far then { 0.2, 0.6, 1 } else { 0.2, 0.42, 0.62, 0.8, 0.93, 1 } do
			table.insert(rows, y)
		end
		-- (A tube whose rows are shares of the way up to the edge: so the edge is cut clean with few triangles.)
		local shape = w.Shape.new()
		local owner = shape:Part("lathe")
		local sides = if far then 8 else 26
		local before
		for r, share in rows do
			local line = {}
			for i = 0, sides - 1 do
				local a = rad(i * 360 / sides)
				local s, k = sin(a), -cos(a)
				local top = edge(L + s, k)
				local y = 0.2 + (top - 0.2) * (share - 0.2) / 0.8
				-- How far her leg is there, along this ray.
				local low, high = 0.05, 0.6
				for _ = 1, 12 do
					local t = (low + high) / 2
					if leg(L + s * t, y, k * t) < 0 then
						low = t
					else
						high = t
					end
				end
				local lip = if r == #rows then -0.045 elseif r == #rows - 1 and not far then 0.022 else 0
				line[i + 1] = shape:Vertex(L + s * (low + lip), y, k * (low + lip))
			end
			if before then
				for i = 1, sides do
					local j = i % sides + 1
					shape:Triangle(before[i], line[i], line[j], ink, 1, owner)
					shape:Triangle(before[i], line[j], before[j], ink, 1, owner)
				end
			end
			before = line
		end
		if not far then
			local _, light, blue = Wet.colours(w)
			-- One long light down the shin, broken once; a blue one along the calf from below.
			local function bow(turn: number, from: number, to: number, wide: number): any
				return function(x: number, y: number, z: number): number
					local a = math.deg(math.atan2(x - L, -z)) - turn - (y - 0.6) * 14
					local t = math.clamp((y - from) / (to - from), 0, 1)
					return math.min(
						wide * math.sqrt(math.max(0, 1 - (2 * t - 1) ^ 2)) - math.abs(a) * 0.0044,
						y - from,
						to - y
					)
				end
			end
			w.Cut.split(shape, bow(34, 0.42, 0.66, 0.024), light)
			w.Cut.split(shape, bow(36, 0.33, 0.385, 0.02), light)
			w.Cut.split(shape, bow(-68, 0.3, 0.62, 0.02), blue)
		end
		w:Put(shape, {
			name = "ink",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = false,
			tones = false,
			thin = false,
			finish = "satin",
			far = true,
		})
		w:Cover(Field.pair(function(x: number, y: number, z: number): number
			return math.max(leg(x, y, z) - 0.01, y - 1.46)
		end))
		-- A drop that has not made up its mind, out on the left calf.
		if not far then
			w:Put(Wet.drop(w, V(-L - 0.262, 0.93, 0.02), 0.2, 0.05), {
				name = "drop",
				bind = w.Bind.limb("leg", -1),
				line = false,
				tones = false,
				thin = false,
				finish = "satin",
			})
		end
	end,
}
