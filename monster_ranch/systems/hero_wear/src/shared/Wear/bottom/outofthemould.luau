--!native
--[[
	Out of the Mould: a skirt that is a jelly turned out on a plate: a raspberry ring on a lemon one, both fluted, both clear, over
	leggings of solid grape in stripes: one looks up there when she flies, so what is under it is clothes from hip to boot. When she lands it sags, and springs up again a beat later.
	Page: design/hero/lands/jelly.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Jelly = require(Build.Jelly)
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local V = Vector3.new

local INK = 0.034

return {
	id = "outofthemould",
	slot = "bottom",
	name = "Out of the Mould",
	set = "wobble",
	tier = 3,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c, mix = w.colours, w.Colour.mix
		local far = w.far

		-- ── Solid: shorts, and stockings to above the knee with a band of light ──
		local X = 0.315
		local hips = Field.column({
			{ 1.42, 0.36, 0.33, 0.33 },
			{ 1.6, 0.46, 0.375, 0.4 },
			{ 1.8, 0.52, 0.385, 0.42 },
			{ 2.0, 0.47, 0.37, 0.38 },
			{ 2.08, 0.43, 0.345, 0.35 },
		}, 0.08)
		local thigh = Field.column({
			{ 1.36, 0.285, 0.3, 0.3, X },
			{ 1.6, 0.28, 0.3, 0.3, X },
			{ 1.8, 0.2, 0.26, 0.26, X },
		}, 0.04)
		local half = Field.both(0.02, Field.join(0.08, hips, thigh), Field.plane(-1, 0, 0, 0.002))
		local shorts = w.Skin.over(half, { -0.05, 1.3, -0.5, 0.8, 2.12, 0.5 }, 0.19, { colour = c.second })
		local stripe = mix(c.second, c.main, 0.5)
		local function stripes(_: number, y: number, _: number): number
			return 0.052 - math.abs((y - 0.06) % 0.235 - 0.12)
		end
		Cut.split(shorts, stripes, stripe)
		w:Put(shorts, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return math.max(y - 1.62, 0.12 - x)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(thigh)), 0.09))
		w:Cover(
			Field.pair(Field.column({ { 0.98, 0.42, 0.42, 0.42, X }, { 1.5, 0.42, 0.42, 0.42, X } }, 0.02))
		)
		local L = 0.3
		local leg = Field.column({
			{ 0.16, 0.2, 0.21, 0.215, L },
			{ 0.42, 0.212, 0.222, 0.23, L },
			{ 0.7, 0.238, 0.245, 0.27, L },
			{ 0.95, 0.256, 0.264, 0.282, L },
			{ 1.12, 0.268, 0.276, 0.284, L },
			{ 1.4, 0.272, 0.286, 0.29, L },
		}, 0.03)
		local stocking = w.Skin.over(
			leg,
			{ L - 0.4, 0.1, -0.4, L + 0.4, 1.48, 0.4 },
			0.16,
			{ colour = c.second }
		)
		Cut.split(stocking, stripes, stripe)
		-- A garter of light just above the boot.
		Cut.split(stocking, function(_, y)
			return 0.062 - math.abs(y - 1.055)
		end, w.ink)
		Cut.split(stocking, function(_, y)
			return 0.04 - math.abs(y - 1.055)
		end, mix(c.glow, c.main, 0.12))
		if not far then
			-- Two bubbles have wandered into the band.
			Cut.split(stocking, function(x, y, z)
				local a = math.atan2(x - L, -z) * 0.27
				local best = -0.1
				for i = -3, 3 do
					best = math.max(
						best,
						0.022 - math.sqrt((a - i * 0.23) ^ 2 + (y - 1.052 - 0.012 * (i % 2)) ^ 2)
					)
				end
				return best
			end, 0xFFFFFF)
		end
		w:Put(stocking, {
			name = "stocking",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return if y > 0.99 and y < 1.12 then -1 else 0.16 - x
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(leg, 0.03)))

		-- ── The two rings ──
		local hang = Skirt.hang(w, nil, 0.31)
		local late = Jelly.late(w, {
			name = "skirt",
			above = "root",
			at = V(0, 1.7, 0),
			much = 1.15,
			quick = 8,
			calm = 0.11,
			spots = {
				V(0.85, 1.45, 0),
				V(0.45, 1.45, 0.72),
				V(-0.45, 1.45, 0.72),
				V(-0.85, 1.45, 0),
				V(-0.4, 1.45, -0.7),
				V(0.4, 1.45, -0.7),
			},
		})
		local function ring(o: any)
			local bell = Jelly.bell(w, o.form)
			local top, low = o.form.rows[1][1], o.form.rows[#o.form.rows][1]
			local put = {
				name = o.name,
				far = true,
				bind = late(hang, function(_: number, y: number, _: number): number
					return math.clamp((top - y) / (top - low), 0, 1) ^ 1.2 * o.loose
				end),
			}
			bell:Shell(put, { colour = o.colour, rows = 5, each = if far then 2 else 3 })
			put.name = o.name .. "lip"
			bell:Lip(put, { colour = o.colour, r = 0.04, sides = 4, each = 3 })
			put.name = o.name .. "light"
			bell:Light(put, o.lights)
			put.name = o.name .. "bubble"
			Jelly.bubbles(w, put, o.bubbles or {})
		end
		ring({
			name = "lemon",
			colour = c.accent,
			loose = 0.75,
			form = {
				rows = {
					{ 1.72, 0.6, 0.56, 0.62 },
					{ 1.58, 0.72, 0.75, 0.83 },
					{ 1.42, 0.77, 0.86, 0.95 },
					{ 1.29, 0.75, 0.83, 0.92 },
				},
				flutes = { many = 14, deep = 0.12, from = 0, turn = 12.9 },
			},
			lights = {
				{ 32, 0.35, 0.72, 0.028, 1 },
				{ 84, 0.35, 0.65, 0.026, 1 },
				{ 188, 0.35, 0.72, 0.03, 1 },
				{ -70, 0.4, 0.68, 0.022, -1 },
			},
			bubbles = {
				{ -0.32, 1.42, -0.72, 0.036 },
				{ 0.62, 1.38, -0.5, 0.03 },
				{ 0.3, 1.4, 0.76, 0.036 },
			},
		})
		ring({
			name = "berry",
			colour = c.main,
			loose = 0.6,
			form = {
				rows = {
					{ 2.05, 0.47, 0.4, 0.41 },
					{ 1.99, 0.59, 0.53, 0.57 },
					{ 1.82, 0.68, 0.69, 0.76 },
					{ 1.66, 0.7, 0.73, 0.81 },
					{ 1.56, 0.67, 0.68, 0.76 },
				},
				flutes = { many = 14, deep = 0.12, from = 0.1 },
			},
			lights = {
				{ 13, 0.28, 0.66, 0.036, 2 },
				{ 38, 0.4, 0.62, 0.024, 1 },
				{ 66, 0.28, 0.66, 0.036, 2 },
				{ -38, 0.32, 0.6, 0.026, -2 },
				{ 168, 0.28, 0.66, 0.038, 2 },
				{ 194, 0.36, 0.6, 0.026, 2 },
				{ -115, 0.3, 0.6, 0.028, -2 },
			},
			bubbles = {
				{ 0.2, 1.78, -0.6, 0.034 },
				{ -0.52, 1.72, -0.42, 0.044 },
				{ -0.3, 1.86, 0.52, 0.036 },
			},
		})
	end,
}
