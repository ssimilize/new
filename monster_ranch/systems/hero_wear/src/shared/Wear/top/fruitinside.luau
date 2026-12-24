--!native
--[[
	Fruit Inside: a short jacket of raspberry jelly, fluted like the mould it came out of, over a bodice of grape. One sees through
	it to the bodice, to a slice of lemon, two cherries and bubbles that have been in there since it set. It comes to rest a beat after her.
	Page: design/hero/lands/jelly.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Jelly = require(Build.Jelly)
local Lay = require(Build.Lay)
local V = Vector3.new
local rad = math.rad

local INK = 0.034

return {
	id = "fruitinside",
	slot = "top",
	name = "Fruit Inside",
	set = "wobble",
	tier = 4,
	channels = { "main", "second", "accent", "glow", "tip" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c, mix = w.colours, w.Colour.mix
		local far = w.far

		-- ── What is solid: the bodice. Up to a line like a heart it is grape, above it and up to the neck it is lighter ──
		local trunk = Field.column({
			{ 1.98, 0.47, 0.39, 0.39 },
			{ 2.16, 0.45, 0.365, 0.365 },
			{ 2.45, 0.49, 0.395, 0.365 },
			{ 2.68, 0.505, 0.385, 0.365 },
			{ 2.84, 0.46, 0.345, 0.345 },
			{ 2.96, 0.37, 0.305, 0.325 },
			{ 3.05, 0.305, 0.272, 0.313 },
		}, 0.05)
		local function heart(x: number, y: number, z: number): number
			local bow = if z < 0 then 0.05 * math.cos(math.min(math.abs(x) * 14, 5)) else 0
			return y - 2.72 + bow
		end
		local bodice = w.Skin.over(trunk, { -0.6, 1.95, -0.5, 0.6, 3.1, 0.5 }, 0.14, { colour = c.second })
		local yoke = w.Colour.mix(c.second, w.Colour.mix(c.glow, 0xFFFFFF, 0.25), 0.8)
		Lay.on(w, bodice, heart, yoke, 0.022)
		if not far then
			-- The seams of the bones in it.
			for _, x in { -0.2, 0.2 } do
				Cut.line(bodice, function(p, y, z)
					return if heart(p, y, z) > -0.02 then 1 else (p - x * (1 + 0.35 * (y - 2.2))) * 0.95
				end, 0.013, w.Colour.mix(c.second, w.ink, 0.6))
			end
		end
		w:Put(bodice, {
			name = "bodice",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return math.max(-x - 0.24 - 0.2 * (2.6 - y), 2.1 - y)
				end,
			},
		})
		-- (Her shoulders lie in the jelly; they are cloth as well.)
		w:Cover(function(x, y, z)
			return math.max(
				trunk(x, y, z)
					- 0.05
					- 0.2
						* math.clamp((math.abs(x) - 0.26) / 0.1, 0, 1)
						* math.clamp((y - 2.6) / 0.15, 0, 1),
				y - 3.1,
				1.9 - y
			)
		end)

		-- Short sleeves of the same cloth, one sees them through the balloons.
		local SLEEVE = 0.41
		w:Put(
			w.Loft.make({
				{ -SLEEVE, 0.262 },
				{ -SLEEVE + 0.045, 0.272 },
				{ -0.05, 0.262 },
				{ 0.06, 0.12 },
			}, {
				sides = if far then 5 else 9,
				crisp = 180,
				bottom = false,
				colour = function(row)
					return if row == 1 then yoke else c.second
				end,
			}),
			{
				name = "undersleeve",
				on = "arm",
				bind = "limb",
				line = 0.026,
				tones = { tint = Lay.tone },
				far = true,
			}
		)
		local rod = w.Figure.bind("rightshoulder"):Inverse()
		w:Cover(function(x, y, z)
			local p = rod * V(math.abs(x), y, z)
			return math.max(math.sqrt(p.X * p.X + p.Z * p.Z) - 0.3, -SLEEVE + 0.05 - p.Y, p.Y - 0.12)
		end)

		-- ── The jacket ──
		local late = Jelly.late(w, {
			name = "jacket",
			above = "waist",
			at = V(0, 2.5, 0),
			much = 0.85,
			quick = 10,
			calm = 0.13,
			spots = {
				V(0.62, 2.35, 0),
				V(0, 2.35, 0.55),
				V(-0.62, 2.35, 0),
				V(-0.3, 2.35, -0.5),
				V(0.3, 2.35, -0.5),
			},
		})
		local function loose(x: number, y: number, z: number): number
			local r = math.sqrt(x * x + z * z * 1.3)
			return math.clamp((r - 0.4) / 0.24, 0, 1) * math.clamp((2.98 - y) / 0.4, 0, 1) * 0.85
		end
		local jacket = Jelly.bell(w, {
			rows = {
				{ 3.0, 0.33, 0.32, 0.33 },
				{ 2.9, 0.5, 0.43, 0.44 },
				{ 2.62, 0.68, 0.565, 0.56 },
				{ 2.3, 0.7, 0.59, 0.575 },
				{ 2.09, 0.6, 0.5, 0.49 },
			},
			flutes = { many = 11, deep = 0.085, from = 0.1, turn = 180 },
			from = 17,
			to = 343,
		})
		local own = { name = "jacket", bind = late("body", loose), far = true }
		jacket:Shell(own, { rows = 5, each = 4 })
		own.name = "lip"
		jacket:Lip(own, {
			path = { { 17, 0 }, { 17, 1 }, { 343, 1 }, { 343, 0 } },
			r = 0.04,
			sides = 4,
			step = 0.13,
		})
		own.name = "light"
		jacket:Light(own, {
			{ 49, 0.22, 0.62, 0.034, 5 },
			{ 55, 0.7, 0.78, 0.03, 0 },
			{ -47, 0.3, 0.5, 0.02, -4 },
			{ 147, 0.2, 0.62, 0.034, 6 },
			{ 153, 0.7, 0.78, 0.028, 0 },
			{ -146, 0.28, 0.52, 0.022, -5 },
		})
		own.name = "bubble"
		Jelly.bubbles(w, own, {
			{ 0.43, 2.36, -0.36, 0.035 },
			{ -0.5, 2.3, -0.24, 0.042 },
			{ 0.36, 2.55, 0.42, 0.036 },
		})
		-- Two slices that float up out of it (deeper in, the cloth would take their colour), and the third holds it shut in front.
		local function slice(name: string, r: number, at: CFrame, bind: any, line: number?)
			local shape, base = Jelly.slice(w, r, { many = 7, thick = 0.05 })
			w:Put(shape, {
				base = base,
				name = name,
				on = "waist",
				at = w.Figure.bind("waist"):Inverse() * at,
				bind = bind,
				line = line or 0.022,
				tones = false,
				thin = false,
				far = r > 0.15,
			})
		end
		slice(
			"clasp",
			0.17,
			CFrame.new(0.0, 2.66, -0.6) * CFrame.Angles(rad(8), 0, rad(14)),
			late("body", function()
				return 0.8
			end),
			0.03
		)
		if not far then
			-- (Very different in size, and one of them no slice: three of one size were buttons.)
			slice("slice", 0.27, CFrame.new(-0.4, 2.36, -0.5) * CFrame.Angles(0, rad(38), rad(30)), own.bind)
			-- Two cherries on one stem.
			local red, dusk = mix(c.tip, c.main, 0.25), mix(mix(c.tip, c.main, 0.25), w.ink, 0.35)
			for k, one in { V(0.33, 2.3, -0.56), V(0.5, 2.38, -0.44) } do
				local r = if k == 1 then 0.115 else 0.1
				local berry = w.Loft.make({
					{ -r, r * 0.2 },
					{ -r * 0.7, r * 0.72 },
					{ 0, r },
					{ r * 0.62, r * 0.8 },
					{ r * 0.86, r * 0.3 },
				}, { sides = 9, crisp = 180, colour = red })
				Cut.split(berry, function(x, y, _)
					return math.sqrt((x + r * 0.35) ^ 2 + (y - r * 0.4) ^ 2) - r * 1.05
				end, dusk)
				Cut.split(berry, function(x, y, z)
					return if z > 0
						then -0.1
						else r * 0.24 - math.sqrt((x + r * 0.36) ^ 2 + ((y - r * 0.4) * 0.8) ^ 2)
				end, 0xFFFFFF)
				w:Put(berry, {
					name = "cherry",
					on = "waist",
					at = w.Figure.bind("waist"):Inverse() * CFrame.new(one),
					bind = own.bind,
					line = 0.024,
					tones = false,
					thin = false,
				})
			end
			w:Put(
				Jelly.bead(
					w,
					{ V(0.33, 2.39, -0.56), V(0.35, 2.52, -0.53), V(0.43, 2.6, -0.47), V(0.49, 2.46, -0.45) },
					false,
					0.018,
					4,
					mix(c.glow, w.ink, 0.45)
				),
				{ name = "stem", bind = own.bind, line = 0.016, tones = false, thin = false }
			)
		end

		-- ── Two balloons for sleeves ──
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local arm = w.Figure.bind(word .. "shoulder")
			local back = arm:Inverse()
			local swing = Jelly.late(w, {
				name = "sleeve",
				above = word .. "shoulder",
				at = arm * V(0.06 * side, -0.36, 0),
				much = 0.7,
				quick = 9,
				calm = 0.12,
			})
			local sleeve = Jelly.bell(w, {
				rows = {
					{ 0.12, 0.13, 0.15, 0.15, 0, -0.02 },
					{ 0.03, 0.27, 0.31, 0.31, 0, 0.03 },
					{ -0.24, 0.4, 0.44, 0.44, 0, 0.09 },
					{ -0.55, 0.37, 0.41, 0.41, 0, 0.07 },
					{ -0.74, 0.225, 0.235, 0.235, 0, 0 },
				},
				flutes = { many = 9, deep = 0.06, from = 0.12 },
				place = arm,
				side = side,
			})
			local limb = w.Bind.limb("arm", side, 0.5)
			local put = {
				name = "sleeve",
				bind = swing(limb, function(x: number, y: number, z: number): number
					local p = back * V(x, y, z)
					local r = math.sqrt(p.X * p.X + p.Z * p.Z)
					return math.clamp((r - 0.22) / 0.2, 0, 1) * 0.8
				end),
				far = true,
			}
			sleeve:Shell(put, { rows = 6, each = 3 })
			put.name = "lip"
			sleeve:Lip(put, { r = 0.036, sides = 4 })
			put.name = "light"
			sleeve:Light(put, {
				{ 28, 0.24, 0.56, 0.034, 8 },
				{ 38, 0.66, 0.75, 0.028, 0 },
				{ 150, 0.26, 0.56, 0.03, -8 },
			})
			if not far then
				local at = arm
					* CFrame.new(0.415 * side, -0.3, -0.13)
					* CFrame.Angles(0, rad(-72 * side), rad(20))
				if side > 0 then
					slice("slice", 0.2, at, put.bind)
				end
				put.name = "bubble"
				local list = {}
				for i, b in
					{
						{ 0.2, -0.12, -0.24, 0.03 },
						{ 0.32, -0.55, -0.05, 0.036 },
						{ 0.1, -0.5, 0.29, 0.034 },
					}
				do
					local p = arm * V(b[1] * side, b[2], b[3])
					list[i] = { p.X, p.Y, p.Z, b[4] }
				end
				Jelly.bubbles(w, put, list)
			end
		end
	end,
}
