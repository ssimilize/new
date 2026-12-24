--!native
--[[
	Third Coat: the coat of a painter, and the paint is the coat: sunflower was poured on the shoulders and runs down over coral, coral
	over blue. The sleeves are pushed up. A painter's bow at the neck, two strokes and two tails. Somebody has wiped a hand on her.
	Page: design/hero/lands/painted.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Paint = require(Build.Paint)
local Torso = require(Build.Torso)
local Wet = require(Build.Wet)
local V = Vector3.new
local rad, sin, cos, sqrt, atan2, max = math.rad, math.sin, math.cos, math.sqrt, math.atan2, math.max

local ROWS = {
	{ 1.9, 0.53, 0.47, 0.47 },
	{ 2.06, 0.565, 0.5, 0.49 },
	{ 2.4, 0.57, 0.5, 0.485 },
	{ 2.7, 0.55, 0.47, 0.465 },
	{ 2.86, 0.48, 0.41, 0.42 },
	{ 2.97, 0.385, 0.35, 0.36 },
	{ 3.06, 0.33, 0.31, 0.32 },
}
-- A place on it: 0 = in front, 90 = her right.
local function on(degrees: number, y: number): { number }
	local i = 2
	while i < #ROWS and ROWS[i][1] < y do
		i += 1
	end
	local p, q = ROWS[i - 1], ROWS[i]
	local t = math.clamp((y - p[1]) / (q[1] - p[1]), 0, 1)
	local k = if math.abs(degrees) < 90 then 3 else 4
	local wide, deep = p[2] + (q[2] - p[2]) * t, p[k] + (q[k] - p[k]) * t
	return { sin(rad(degrees)) * wide, y, -cos(rad(degrees)) * deep }
end

return {
	id = "thirdcoat",
	slot = "top",
	name = "Third Coat",
	set = "nearlydone",
	tier = 4,
	channels = { "second", "accent", "main", "glow" },
	make = function(w)
		local c, Loft, mix = w.colours, w.Loft, w.Colour.mix
		local far = w.far
		local coat = Paint.coat(w)
		local linen = c.glow

		-- ── The trunk ──
		local form = w.Field.column(ROWS, 0.02)
		local trunk = Loft.make(
			ROWS,
			{ sides = if far then 10 else 24, crisp = 180, colour = c.accent, bottom = false, top = false }
		)
		-- What runs: { degrees, from, to, wide above, wide below }.
		local function streams(list: { { number } }): (any, any)
			local rows = {}
			for i, one in list do
				rows[i] = {
					{
						on(one[1], one[2]),
						on(one[1] + 3, one[2] + (one[3] - one[2]) * 0.55),
						on(one[1] + 1, one[3]),
					},
					{ one[4], one[4] * 0.62, one[4] * 0.66, one[5] },
				}
			end
			return Wet.run(w, form, rows)
		end
		local gold, goldLight = streams({
			{ -36, 2.84, 2.32, 0.11, 0.075 },
			{ 14, 2.86, 2.44, 0.09, 0.062 },
			{ 48, 2.82, 2.12, 0.1, 0.08 },
			{ 104, 2.8, 2.36, 0.1, 0.066 },
			{ 146, 2.86, 2.2, 0.11, 0.08 },
			{ 186, 2.86, 2.42, 0.1, 0.064 },
			{ 222, 2.84, 2.05, 0.1, 0.08 },
			{ 268, 2.8, 2.34, 0.1, 0.066 },
		})
		local coral, coralLight = streams({
			{ -14, 2.36, 1.98, 0.1, 0.066 },
			{ 30, 2.34, 2.06, 0.08, 0.058 },
			{ 78, 2.36, 1.96, 0.1, 0.07 },
			{ 126, 2.34, 2.04, 0.09, 0.062 },
			{ 168, 2.36, 1.94, 0.1, 0.072 },
			{ 204, 2.34, 2.08, 0.08, 0.056 },
			{ 246, 2.36, 1.98, 0.1, 0.066 },
			{ 296, 2.36, 2.02, 0.09, 0.062 },
		})
		local over = Paint.cloth(w, {
			wide = 0.2,
			long = 0.52,
			seed = 2,
			uv = function(x: number, y: number, z: number): (number, number)
				return atan2(x, -z) * 0.52, y
			end,
			colour = coat,
		})
		local runs = Paint.wet(w, over, { { gold, goldLight, c.second }, { coral, coralLight, c.accent } })

		-- Somebody wiped a hand on her, low at her left side: four fingers and a thumb, drawn downwards.
		local HAND = {
			{ -0.35, 2.47, -0.38, 2.05, 0.045 },
			{ -0.245, 2.56, -0.275, 2.05, 0.048 },
			{ -0.14, 2.545, -0.17, 2.035, 0.048 },
			{ -0.035, 2.455, -0.065, 2.05, 0.042 },
			{ -0.245, 2.26, -0.185, 2.23, 0.128 },
			{ -0.05, 2.215, 0.07, 2.32, 0.048 },
		}
		local function hand(x: number, y: number, z: number): number
			if z > 0 then
				return -1
			end
			local best = -1
			for i, o in HAND do
				local dx, dy = o[3] - o[1], o[4] - o[2]
				local t = math.clamp(((x - o[1]) * dx + (y - o[2]) * dy) / (dx * dx + dy * dy), 0, 1)
				local d = o[5] - sqrt((x - o[1] - dx * t) ^ 2 + (y - o[2] - dy * t) ^ 2)
				-- The fingers go dry before they stop.
				if i <= 4 and t > 0.45 and math.noise(x * 60, y * 5, 3) > 0.42 - (t - 0.45) then
					d = -0.01
				end
				best = max(best, d)
			end
			return best
		end
		Paint.on(w, trunk, function(x, y, z, a, b, d, old)
			if not far and hand(x, y, z) > 0 then
				return linen
			end
			return runs(x, y, z, a, b, d, old)
		end)
		w:Put(trunk, {
			name = "coat",
			bind = Torso.bind(w),
			line = 0.034,
			thin = false,
			far = true,
			finish = "satin",
			tones = { tint = Paint.tone },
		})
		w:Cover(w.Field.column({
			{ 1.84, 0.56, 0.5, 0.5 },
			{ 2.6, 0.6, 0.53, 0.52 },
			{ 2.94, 0.6, 0.47, 0.47 },
			{ 3.1, 0.47, 0.41, 0.41 },
		}, 0.03))

		-- ── The sleeves, pushed up: wide, and gathered under a rolled cuff of linen ──
		local sleeve = Loft.make({
			{ -0.62, 0.21 },
			{ -0.6, 0.27 },
			{ -0.5, 0.335 },
			{ -0.34, 0.35 },
			{ -0.14, 0.33 },
			{ 0.02, 0.28 },
			{ 0.13, 0.17 },
			{ 0.18, 0.04 },
		}, { sides = if far then 8 else 16, crisp = 180, colour = c.second, bottom = true, top = false })
		Paint.on(
			w,
			sleeve,
			Paint.cloth(w, {
				wide = 0.17,
				long = 0.44,
				seed = 5,
				uv = function(x: number, y: number, z: number): (number, number)
					return atan2(x, -z) * 0.33, y
				end,
				colour = function(u: number, v: number): number
					local edge = -0.3 + 0.1 * math.noise(u * 3, 2, 7)
					return if v > edge + 0.06
						then c.second
						elseif v > edge - 0.07 then Paint.mix(w, c.second, c.accent, 0.5)
						else c.accent
				end,
			})
		)
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = 0.034,
			thin = false,
			far = true,
			finish = "satin",
			tones = { tint = Paint.tone },
		})
		local cuff = Loft.make({
			{ -0.72, 0.2 },
			{ -0.715, 0.245 },
			{ -0.66, 0.268 },
			{ -0.6, 0.25 },
			{ -0.585, 0.2 },
		}, { sides = if far then 7 else 14, crisp = 60, colour = linen, bottom = false, top = false })
		if not far then
			-- (Rolled up twice: a pencil line, and a blue thumb.)
			w.Cut.split(cuff, function(_, y)
				return 0.008 - math.abs(y + 0.66)
			end, mix(linen, w.ink, 0.5))
			w.Cut.split(cuff, function(x, y, z)
				return 0.05 - sqrt((x - 0.06) ^ 2 + (y + 0.655) ^ 2 + (z + 0.26) ^ 2 * 0.3)
			end, c.main)
		end
		w:Put(cuff, { name = "cuff", on = "arm", bind = "limb", line = 0.026, thin = false, far = true })
		local back = w.Figure.bind("rightshoulder"):Inverse()
		w:Cover(function(x, y, z)
			local p = back * V(math.abs(x), y, z)
			return max(sqrt(p.X * p.X + p.Z * p.Z) - 0.33, -0.66 - p.Y, p.Y - 0.15)
		end)

		-- ── The collar of linen, and the bow: two strokes and two tails ──
		local collar = Loft.make({
			{ 2.94, 0.4, 0.37, 0.37 },
			{ 2.955, 0.42, 0.395, 0.385 },
			{ 3.05, 0.375, 0.35, 0.35 },
			{ 3.11, 0.345, 0.33, 0.33 },
			{ 3.1, 0.31, 0.29, 0.3 },
		}, { sides = if far then 8 else 18, crisp = 60, colour = linen, bottom = false, top = false })
		w:Put(collar, { name = "collar", bind = Torso.bind(w), line = 0.028, thin = false, far = true })
		local home = w.Figure.bind("waist"):Inverse()
		local function put(shape: any, name: string)
			w:Put(shape, {
				name = name,
				on = "waist",
				at = home,
				bind = Torso.bind(w),
				line = 0.026,
				thin = false,
				far = true,
				finish = "satin",
				tones = { tint = Paint.tone },
			})
		end
		local KNOT = V(0, 2.9, -0.47)
		for side = 1, -1, -2 do
			put(
				Paint.stroke(w, {
					path = {
						KNOT + V(0.02 * side, 0, 0),
						KNOT + V(0.18 * side, 0.09, -0.05),
						KNOT + V(0.4 * side, 0.02, 0.05),
					},
					up = V(0, 0.1, -1),
					wide = { 0.12, 0.2, 0.23 },
					thick = 0.045,
					colours = { c.main },
					many = 4,
					rows = 5,
					ragged = 0.3,
					seed = 3 + side,
				}),
				"bow"
			)
			put(
				Paint.stroke(w, {
					path = {
						KNOT + V(0.02 * side, -0.02, 0.0),
						KNOT + V(0.1 * side, -0.2, -0.07),
						KNOT + V(
							(if side > 0 then 0.13 else 0.17) * side,
							if side > 0 then -0.5 else -0.4,
							-0.07
						),
					},
					up = V(0, 0.1, -1),
					wide = { 0.08, 0.13, 0.15 },
					thick = 0.035,
					colours = { c.main },
					many = 3,
					rows = 5,
					ragged = 0.25,
					seed = 11 + side,
				}),
				"tail"
			)
		end
		local knot = Loft.make({
			{ -0.075, 0.02 },
			{ -0.05, 0.07 },
			{ 0, 0.092 },
			{ 0.05, 0.07 },
			{ 0.075, 0.02 },
		}, { sides = if far then 5 else 9, crisp = 180, colour = c.main })
		Paint.shine(w, knot, c.main)
		w:Put(knot, {
			name = "knot",
			on = "waist",
			at = home * CFrame.new(KNOT + V(0, 0, -0.03)),
			bind = Torso.bind(w),
			line = 0.026,
			tones = false,
			far = true,
		})
	end,
}
