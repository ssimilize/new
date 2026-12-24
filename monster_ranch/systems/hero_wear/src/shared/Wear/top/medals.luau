--!native
--[[
	Dented with Pride: a breastplate of fired clay with the prints of three giant thumbs in it, each worth a medal. Below it a belly
	of white rolls laid on each other, sleeves of blue ones; the shoulders were balls until somebody pressed them.
	Page: design/hero/lands/clay.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Torso = require(Build.Torso)
local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

local INK = 0.034

return {
	id = "medals",
	slot = "top",
	name = "Dented with Pride",
	set = "byhand",
	tier = 4,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field = w.Field
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Clay.tone }

		-- ── The belly: rolls on each other, the lowest one is the longest ──
		local RINGS = 3
		w:Put(
			w.Loft.make(
				Clay.rings(1.96, 2.44, RINGS, { wide = 0.475, front = 0.4, back = 0.395, swell = 0.045 }),
				{
					sides = if far then 8 else 16,
					crisp = 180,
					colour = Clay.turns(RINGS, { c.metal, mix(c.metal, c.accent, 0.28), c.metal }),
					bottom = false,
					top = false,
				}
			),
			{ name = "belly", bind = Torso.bind(w), line = INK, tones = tones, far = true }
		)

		-- ── The breastplate ──
		local plate = Field.column({
			{ 2.34, 0.47, 0.4, 0.38 },
			{ 2.42, 0.55, 0.49, 0.44 },
			{ 2.62, 0.585, 0.54, 0.46 },
			{ 2.8, 0.56, 0.48, 0.44 },
			{ 2.95, 0.46, 0.38, 0.4 },
			{ 3.05, 0.34, 0.3, 0.33 },
		}, 0.09)
		local clay = Clay.new(w, {
			lumps = 0.022,
			prints = {
				{
					at = V(-0.21, 2.7, -0.48),
					out = V(-0.3, 0.18, -1),
					up = V(0.35, 1, 0),
					size = 0.235,
					deep = 0.08,
				},
				{
					at = V(0.27, 2.53, -0.47),
					out = V(0.4, -0.1, -1),
					up = V(-0.5, 1, 0),
					size = 0.17,
					deep = 0.06,
				},
				{
					at = V(0.03, 2.68, 0.45),
					out = V(0, 0.12, 1),
					up = V(0.2, 1, 0),
					size = 0.25,
					deep = 0.08,
				},
			},
		})
		local form = clay:Form(plate)
		local chest = w.Skin.over(
			form,
			{ -0.72, 2.26, -0.68, 0.72, 3.14, 0.62 },
			if far then 0.2 else 0.113,
			{ colour = c.main, rim = 1.3 }
		)
		clay:Paint(chest, c.main, {
			streak = c.accent,
			streaks = {
				{ 0.3, 2.82, -0.4, 0.17, 0.034, -28 },
				{ -0.3, 2.45, -0.4, 0.15, 0.026, 14 },
				{ -0.3, 2.56, 0.4, 0.2, 0.034, 30 },
				{ 0.32, 2.86, 0.4, 0.14, 0.026, -20 },
			},
		})
		w:Put(chest, { name = "plate", line = INK, tones = tones })
		w:Cover(function(x, y, z)
			return math.max(plate(x, y, z) - 0.03, y - 3.08, 2.3 - y)
		end)
		w:Cover(Field.column({ { 1.94, 0.5, 0.42, 0.42 }, { 2.45, 0.5, 0.42, 0.42 } }, 0.02))

		-- ── Rolls: along its lower edge, and around the neck, the ends curled up to snails ──
		local function around(degrees: number, y: number, wide: number, front: number, back: number): Vector3
			local s, k = sin(rad(degrees)), -cos(rad(degrees))
			return V(s * wide, y, k * (if k < 0 then front else back))
		end
		local low = {}
		local MANY = if far then 8 else 18
		for i = 1, MANY do
			local a = 360 * i / MANY
			low[i] = around(a, 2.39 + 0.018 * sin(rad(a * 3)), 0.53, 0.475, 0.425)
		end
		w:Put(
			Clay.roll(w, low, 0.056, { closed = true, colour = c.accent, seed = 2, sides = 5 }),
			{ name = "roll", bind = Torso.bind(w), line = 0.028, tones = tones, thin = false, far = true }
		)
		local neck = {}
		for i = 0, if far then 5 else 12 do
			neck[i + 1] = around(24 + 312 * i / (if far then 5 else 12), 3.05, 0.35, 0.33, 0.345)
		end
		if not far then
			local right = Clay.snail(V(0.17, 2.93, -0.475), V(0.25, 0.3, -1).Unit, V(0, 1, 0), {
				r = 0.115,
				turns = 1.35,
				from = 60,
				hand = 1,
				thick = 0.055,
			})
			local whole = {}
			for i = #right, 1, -1 do
				table.insert(whole, right[i])
			end
			for _, p in neck do
				table.insert(whole, p)
			end
			local left = Clay.snail(V(-0.15, 2.96, -0.455), V(-0.25, 0.3, -1).Unit, V(0, 1, 0), {
				r = 0.09,
				turns = 1.2,
				from = 120,
				hand = -1,
				thick = 0.05,
			})
			for _, p in left do
				table.insert(whole, p)
			end
			neck = whole
		end
		w:Put(
			Clay.roll(w, neck, 0.054, { colour = c.accent, seed = 5, sides = 5 }),
			{ name = "collar", line = 0.026, tones = tones, thin = false, far = true }
		)

		-- ── The arms: rolls of blue clay, a white one at the end; on each shoulder a pressed ball ──
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local arm = w.Figure.bind(word .. "shoulder")
			local limb = w.Bind.limb("arm", side, 0.5)
			local N = if far then 3 else 4
			w:Put(
				w.Loft.make(
					Clay.rings(-0.86, -0.12, N, {
						wide = 0.215,
						front = 0.225,
						back = 0.225,
						swell = 0.034,
						at = function(t: number): number
							return 0.02 * sin(t * 3)
						end,
					}),
					{
						sides = if far then 6 else 10,
						crisp = 180,
						colour = Clay.turns(
							N,
							if side > 0
								then { c.metal, c.second, c.second, mix(c.second, 0xFFFFFF, 0.3), c.second }
								else {
									c.metal,
									c.second,
									mix(c.second, 0xFFFFFF, 0.3),
									c.second,
									c.second,
								}
						),
						bottom = true,
						top = false,
					}
				),
				{
					name = "sleeve",
					on = word .. "shoulder",
					bind = limb,
					line = 0.03,
					tones = tones,
					thin = false,
					far = true,
				}
			)
			w:Cover(Field.put(Field.rod({ 0, -0.04, 0 }, { 0, -0.82, 0 }, 0.25, 0.225), arm))
			-- Her right one has been pressed from above, the left one from the side: nobody measured.
			local at = arm * V(0.05 * side, 0.0, -0.01)
			local out = if side > 0 then V(0.5, 1, -0.35).Unit else V(-1, 0.55, -0.45).Unit
			local ball = Field.egg(at.X, at.Y + 0.02, at.Z, 0.31, 0.27, 0.33)
			local own = Clay.new(w, {
				lumps = 0.03,
				seed = 3 + side,
				prints = {
					{
						at = at + out * 0.29,
						out = out,
						up = V(-0.3 * side, 0.3, 1),
						size = 0.2,
						deep = 0.075,
					},
				},
			})
			local pad = w.Skin.over(own:Form(ball), {
				at.X - 0.42,
				at.Y - 0.36,
				at.Z - 0.44,
				at.X + 0.42,
				at.Y + 0.42,
				at.Z + 0.44,
			}, if far then 0.2 else 0.115, { colour = c.main, rim = 1.3 })
			own:Paint(pad, c.main, {
				streak = c.metal,
				streaks = { { at.X + 0.06 * side, at.Y - 0.1, -0.3, 0.17, 0.03, 24 * side } },
			})
			w:Put(pad, { name = "shoulder", bind = limb, line = INK, tones = tones, far = true })
		end
	end,
}
