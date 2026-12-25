--!native
--[[
	Out of the Mold: a skirt that is a jelly turned out of its mold: raspberry above, lemon below, nine fat lobes that go through both, clear, over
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
	name = "Out of the Mold",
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
			bell:Shell(put, { colour = o.colour, deep = o.deep, rows = o.steps, each = if far then 2 else 5 })
			put.name = o.name .. "lip"
			bell:Lip(put, { colour = o.colour, r = 0.046, sides = 4, each = 5 })
			put.name = o.name .. "light"
			bell:Light(put, o.lights)
			put.name = o.name .. "bubble"
			Jelly.bubbles(w, put, o.bubbles or {})
		end
		-- Every lobe hangs in a round belly.
		local function belly(degrees: number): number
			return 0.05 - 0.1 * math.sqrt(math.max(0, math.sin((degrees / 40 % 1) * math.pi)))
		end
		-- (Both layers have the same lobes: one jelly out of one mold. Fourteen thin ones, each layer its own, were frills.)
		ring({
			name = "lemon",
			steps = 3,
			colour = c.accent,
			-- (Its own deep shade over the grape was the brown of a wafer.)
			deep = mix(c.accent, c.main, 0.3),
			loose = 0.75,
			form = {
				rows = {
					{ 1.62, 0.62, 0.62, 0.7 },
					{ 1.5, 0.73, 0.83, 0.91 },
					{ 1.36, 0.76, 0.92, 1.0 },
					{ 1.24, 0.74, 0.9, 0.98 },
				},
				flutes = { many = 9, deep = 0.24, from = 0 },
				lift = belly,
			},
			lights = {
				{ 12, 0.4, 0.74, 0.034, 1 },
				{ 92, 0.4, 0.7, 0.03, 1 },
				{ 172, 0.4, 0.74, 0.036, 1 },
				{ -68, 0.4, 0.7, 0.03, -1 },
			},
			bubbles = {
				{ -0.32, 1.36, -0.78, 0.04 },
				{ 0.62, 1.3, -0.52, 0.034 },
				{ 0.3, 1.32, 0.82, 0.04 },
			},
		})
		ring({
			name = "berry",
			steps = 5,
			colour = c.main,
			loose = 0.6,
			form = {
				rows = {
					{ 2.05, 0.47, 0.4, 0.41 },
					{ 1.97, 0.61, 0.57, 0.62 },
					{ 1.8, 0.7, 0.76, 0.84 },
					{ 1.6, 0.73, 0.84, 0.92 },
					{ 1.49, 0.71, 0.8, 0.88 },
				},
				flutes = { many = 9, deep = 0.24, from = 0.05 },
				lift = belly,
			},
			-- One hard light on the left of every lobe, a drop of it below.
			lights = {
				{ 11, 0.24, 0.6, 0.046, 1 },
				{ 12, 0.7, 0.8, 0.036, 0 },
				{ 51, 0.26, 0.6, 0.044, 1 },
				{ -29, 0.24, 0.6, 0.046, 1 },
				{ -28, 0.7, 0.8, 0.036, 0 },
				{ -69, 0.26, 0.56, 0.04, 1 },
				{ 171, 0.24, 0.6, 0.048, 1 },
				{ 172, 0.7, 0.8, 0.036, 0 },
				{ 131, 0.26, 0.6, 0.044, 1 },
				{ -149, 0.26, 0.6, 0.044, 1 },
			},
			bubbles = {
				{ 0.2, 1.74, -0.64, 0.036 },
				{ -0.52, 1.7, -0.46, 0.046 },
			},
		})
	end,
}
