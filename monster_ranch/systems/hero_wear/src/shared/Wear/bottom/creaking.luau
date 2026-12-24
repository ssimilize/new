--!native
--[[
	Stuffed Till It Creaks: legs as a teddy has them, sewn together at knee and side, seams outside. On one knee a patch; on the other
	leg the seam has burst, stuffing comes out, and a pin holds it. Page: design/hero/lands/plush.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Plush = require(Build.Plush)
local Stitch = require(Build.Stitch)
local Torso = require(Build.Torso)
local V = Vector3.new
local abs, min, max, atan2 = math.abs, math.min, math.max, math.atan2

local INK = 0.034
local X, KNEE = 0.335, 0.9
local LEG = {
	{ 0.33, 0.2, 0.2, 0.21 },
	{ 0.4, 0.268, 0.275, 0.28 },
	{ 0.56, 0.3, 0.315, 0.32 },
	{ 0.74, 0.292, 0.31, 0.31 },
	{ KNEE, 0.244, 0.262, 0.262 },
	{ 1.03, 0.284, 0.315, 0.315 },
	{ 1.24, 0.31, 0.35, 0.36 },
	{ 1.46, 0.305, 0.35, 0.37 },
	{ 1.64, 0.24, 0.3, 0.31 },
}

return {
	id = "creaking",
	slot = "bottom",
	name = "Stuffed Till It Creaks",
	set = "readyornot",
	tier = 3,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Loft = w.Field, w.Loft
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Plush.tone }
		local function upright(_: number, y: number, _: number): number
			return y
		end

		-- ── The seat: two halves and the seam between them ──
		local seat = Plush.new(w, {
			thread = c.accent,
			seams = {
				{
					across = function(x)
						return x
					end,
					along = function(_, y, z)
						return y + 0.35 * z
					end,
				},
			},
		})
		local hips = Loft.make({
			{ 1.2, 0.3, 0.26, 0.3 },
			{ 1.28, 0.53, 0.39, 0.45 },
			{ 1.48, 0.615, 0.455, 0.525 },
			{ 1.76, 0.59, 0.46, 0.51 },
			{ 1.98, 0.49, 0.42, 0.43 },
			{ 2.04, 0.44, 0.38, 0.39 },
		}, { sides = if far then 9 else 20, top = false, crisp = 180, colour = c.main })
		seat:Paint(hips, c.main, { nap = Plush.wrap(0, 0, 0.55) })
		w:Put(hips, { name = "trousers", bind = Torso.bind(w), line = INK, tones = tones })
		w:Cover(
			Field.column(
				{ { 1.1, 0.62, 0.48, 0.54 }, { 1.48, 0.7, 0.54, 0.62 }, { 2.04, 0.6, 0.52, 0.55 } },
				0.02
			)
		)

		-- ── The legs ──
		for side = 1, -1, -2 do
			local function out(x: number): number -- as if it were her right one
				return x * side
			end
			local leg = Plush.new(w, {
				thread = c.accent,
				seams = {
					{
						across = function(_, y)
							return y - KNEE
						end,
						along = function(x, _, z)
							return atan2(out(x) - X, -z) * 0.27
						end,
						step = 0.17,
					},
					{
						across = function(_, _, z)
							return z - 0.02
						end,
						along = upright,
						on = function(x, y, _)
							-- (On her left thigh it has burst.)
							local burst = if side < 0 then max(1.12 - y, y - 1.42) else 1
							return min(out(x) - X - 0.05, abs(y - KNEE) - 0.07, burst)
						end,
					},
				},
			})
			local rows = {}
			for n, row in LEG do
				rows[n] = { row[1], row[2], row[3], row[4], X * side }
			end
			local tube = Loft.make(rows, {
				sides = if far then 8 else 16,
				bottom = false,
				top = false,
				crisp = 180,
				colour = c.main,
			})
			leg:Paint(tube, c.main, { nap = Plush.wrap(X * side, 0, 0.29) })
			-- And one behind, high on the thigh, with an edge of ink: it says from every side and in every colour that this is cloth.
			local hx, hy = (X + 0.02) * side, 1.33 - 0.05 * side
			local function behind(x: number, y: number, z: number): number
				if z < 0.05 then
					return -0.3
				end
				local u, v = x - hx - (y - hy) * 0.12 * side, y - hy + (x - hx) * 0.12 * side
				return min(0.15 - abs(u), 0.12 - abs(v))
			end
			w.Cut.split(tube, function(x, y, z)
				return behind(x, y, z) + 0.024
			end, mix(Plush.tone(c.main), w.ink, 0.85))
			w.Cut.split(
				tube,
				behind,
				if side > 0 then mix(c.second, c.accent, 0.12) else mix(c.accent, c.second, 0.5)
			)
			if not far and side > 0 then
				-- The patch: out of the lining, askew, four stitches too many.
				local px, py = X + 0.015, KNEE + 0.03
				local function square(x: number, y: number, z: number): number
					if z > 0 then
						return -0.3
					end
					local u, v = x - px + (y - py) * 0.14, y - py - (x - px) * 0.14
					return min(0.15 - abs(u), 0.145 - abs(v))
				end
				w.Cut.split(tube, function(x, y, z)
					return square(x, y, z) + 0.014
				end, mix(Plush.tone(c.main), w.ink, 0.7))
				w.Cut.split(tube, square, mix(c.accent, c.second, 0.25))
				local bars = {}
				for i = -1, 1 do
					table.insert(bars, { px + i * 0.1, py + 0.15 + i * 0.012, 90, 0.045, 0.017 })
					table.insert(bars, { px + i * 0.1, py - 0.15 + i * 0.012, 90, 0.045, 0.017 })
					table.insert(bars, { px + 0.155, py + i * 0.09, 6, 0.045, 0.017 })
					table.insert(bars, { px - 0.155, py + i * 0.09, 6, 0.045, 0.017 })
				end
				Stitch.paint(w, tube, bars, c.hair, nil, 0.009)
			end
			local limb = w.Bind.limb("leg", side, 0.5)
			w:Put(tube, { name = "leg", bind = limb, line = INK, tones = tones, far = true })
			w:Cover(
				Field.column(
					{ { 0.36, 0.25, 0.27, 0.27, X * side }, { 1.6, 0.31, 0.35, 0.36, X * side } },
					0.02
				)
			)
			if side < 0 and not far then
				local at = V(-X - 0.295, 1.27, 0.02)
				w:Put(
					Plush.stuffing(
						w,
						{ at + V(0.005, 0.1, 0.01), at + V(-0.03, 0.0, -0.015), at + V(0.01, -0.09, 0.015) },
						0.075,
						c.second
					),
					{ name = "stuffing", bind = limb, line = 0.022, tones = tones, thin = false }
				)
				local pin = {
					at + V(-0.045, 0.045, -0.13),
					at + V(-0.085, 0.05, 0),
					at + V(-0.05, 0.05, 0.14),
					at + V(-0.055, 0.0, 0.165),
					at + V(-0.055, -0.04, 0.13),
					at + V(-0.095, -0.03, 0),
					at + V(-0.05, -0.02, -0.13),
				}
				w:Put(
					Clay.roll(
						w,
						pin,
						0.017,
						{ closed = true, colour = c.metal, uneven = 0, sides = 4, ink = 3 }
					),
					{
						name = "pin",
						bind = limb,
						line = 0.018,
						finish = "gold",
						thin = false,
					}
				)
			end
		end
	end,
}
