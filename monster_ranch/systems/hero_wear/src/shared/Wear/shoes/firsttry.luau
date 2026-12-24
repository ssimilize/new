--!native
--[[
	First Try: two lumps of clay. Five fingers have pulled out toes in front, a roll closes them above, and each was pressed onto the
	table with one whole thumb: that is the sole. Page: design/hero/lands/clay.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Foot = require(Build.Foot)
local V = Vector3.new
local sin, cos = math.sin, math.cos

return {
	id = "firsttry",
	slot = "shoes",
	name = "First Try",
	set = "byhand",
	tier = 3,
	channels = { "main", "accent", "metal" },
	make = function(w)
		local Field = w.Field
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local X = 0.35
		local bind = Foot.bind(w, { ankle = 0.5, soft = 0.12, toe = 0.2 })
		local at = w.Figure.bind("righthip"):Inverse()
		local tones = {
			tint = Clay.tone,
			drawn = function(x: number, y: number, z: number): number
				return math.max(0.09 - y, X - 0.17 - x - 0.25 * z)
			end,
		}

		local lump = Field.column({
			{ 0.03, 0.27, 0.5, 0.29, X, 0, 2.2 },
			{ 0.14, 0.325, 0.58, 0.335, X, 0, 2.2 },
			{ 0.32, 0.315, 0.52, 0.33, X, 0, 2.1 },
			{ 0.46, 0.27, 0.34, 0.29, X },
			{ 0.6, 0.255, 0.27, 0.27, X },
		}, 0.07)
		local clay = Clay.new(w, {
			lumps = 0.034,
			seed = 11,
			prints = {
				{ at = V(X, 0.02, -0.12), out = V(0, -1, 0), up = V(0.12, 0, -1), size = 0.3, deep = 0.05 },
				{
					at = V(X + 0.27, 0.27, 0.02),
					out = V(1, 0.35, 0.1),
					up = V(0, 0.5, -1),
					size = 0.155,
					deep = 0.05,
				},
			},
		})
		local shoe = w.Skin.over(clay:Form(lump), {
			X - 0.4,
			-0.03,
			-0.82,
			X + 0.42,
			0.66,
			0.42,
		}, if far then 0.22 else 0.122, { colour = c.main, rim = 1.35 })
		clay:Paint(shoe, c.main, {
			streak = c.accent,
			streaks = { { X + 0.02, 0.38, -0.44, 0.16, 0.03, 12 } },
		})
		w:Put(
			Foot.apart(shoe, 0.034),
			{ name = "shoe", on = "leg", at = at, bind = bind, line = 0.034, tones = tones, far = true }
		)
		w:Cover(Field.pair(Field.grow(lump, 0.03)))
		-- Toes: each a ball of its own that stands out, the large one on the inner side.
		if not far then
			for i, one in
				{ { -0.215, 0.145 }, { -0.055, 0.118 }, { 0.075, 0.108 }, { 0.19, 0.1 }, { 0.285, 0.086 } }
			do
				local r = one[2]
				local z = -0.545 + 0.03 * (i - 1.5) ^ 2 * 0.75 - 0.03 * (i % 2)
				local toe = w.Loft.make({
					{ 0.02, r * 0.8, r * 0.95, r, X + one[1], z },
					{ r * 0.8, r * 1.02, r * 1.3, r, X + one[1], z },
					{ r * 1.6, r * 0.82, r * 1.0, r * 0.9, X + one[1], z },
					{ r * 2.05, r * 0.25, r * 0.3, r * 0.4, X + one[1], z + 0.02 },
				}, { sides = 6, crisp = 180, colour = if i == 1 then c.accent else c.main, bottom = false })
				w:Put(Foot.apart(toe, 0.034), {
					name = "toe",
					on = "leg",
					at = at,
					bind = bind,
					line = 0.028,
					tones = { tint = Clay.tone },
					thin = false,
				})
			end
		end

		local ring = {}
		local MANY = if far then 6 else 12
		for i = 1, MANY do
			local a = 2 * math.pi * i / MANY
			ring[i] = V(X + sin(a) * 0.275, 0.6 + 0.012 * sin(a * 2), -cos(a) * 0.29)
		end
		w:Put(
			Foot.apart(
				Clay.roll(w, ring, 0.07, { closed = true, colour = c.accent, seed = 12, sides = 5 }),
				0.03
			),
			{
				name = "roll",
				on = "leg",
				at = at,
				bind = bind,
				line = 0.028,
				tones = { tint = Clay.tone },
				thin = false,
				far = true,
			}
		)
		-- A button on the outer side, pressed on askew.
		if not far then
			local button = w.Loft.make({
				{ -0.02, 0.05 },
				{ -0.005, 0.088 },
				{ 0.03, 0.092 },
				{ 0.045, 0.06 },
			}, { sides = 9, crisp = 180, colour = mix(c.metal, c.accent, 0.1), bottom = false })
			w:Put(button, {
				name = "button",
				on = "leg",
				at = at * CFrame.new(X + 0.1, 0.43, -0.4) * CFrame.Angles(math.rad(-52), 0, math.rad(-14)),
				bind = bind,
				line = 0.024,
				tones = { tint = Clay.tone },
				thin = false,
				far = true,
			})
		end
	end,
}
