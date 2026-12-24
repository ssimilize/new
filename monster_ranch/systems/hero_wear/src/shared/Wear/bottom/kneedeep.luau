--!native
--[[
	Knee-Deep: short trousers folded out of paper, their legs turned up to the printed side. Below them she has stepped into the
	inkwell: her legs are wet ink from under the knee down, its edge where it splashed. Page: design/hero/lands/toon.md.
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
		local Field, mix = w.Field, w.Colour.mix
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
			local up = ring(1.24, 0.375, side, 6)
			for i, p in up do
				up[i] = p + V(0, (if i % 2 == 0 then 0.045 else -0.03) * (if side > 0 then 1 else -1), 0)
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

		-- ── The legs of ink: it lies on her skin a finger thick, thicker at its upper edge, where it has splashed ──
		local L = 0.3
		local leg = Field.column({
			{ 0.2, 0.205, 0.215, 0.22, L },
			{ 0.42, 0.212, 0.222, 0.23, L },
			{ 0.7, 0.238, 0.245, 0.27, L },
			{ 0.92, 0.262, 0.27, 0.285, L },
			{ 1.3, 0.262, 0.27, 0.28, L },
		}, 0.05)
		-- Its edge: tongues that ran up, round between them.
		local TONGUES =
			{ { -20, 0.15, 24 }, { 62, 0.06, 20 }, { 118, 0.19, 22 }, { 200, 0.09, 26 }, { 268, 0.05, 18 } }
		local function edge(x: number, z: number): number
			local a = math.deg(math.atan2(x - L, -z))
			local high = 0.86
			for _, one in TONGUES do
				local off = math.abs((a - one[1] + 180) % 360 - 180) / one[3]
				high += one[2] * math.exp(-off * off * 1.4)
			end
			return high
		end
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
			w.Cut.split(shape, bow(34, 0.6, 0.86, 0.022), light)
			w.Cut.split(shape, bow(36, 0.5, 0.555, 0.02), light)
			w.Cut.split(shape, bow(-68, 0.36, 0.76, 0.017), blue)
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
			return math.max(leg(x, y, z) - 0.01, y - edge(x, z) + 0.03)
		end))
		-- A drop that has not made up its mind, out on the left calf.
		if not far then
			w:Put(Wet.drop(w, V(-L - 0.262, 1.0, 0.02), 0.2, 0.05), {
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
