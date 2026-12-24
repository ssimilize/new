--!native
-- Deck Breeches: slim dark blue breeches, soft creases at the hips, tucked into high boots.
-- All places are read off the sheet (tools/cells.py crosswind grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.034

return {
	id = "deckbreeches",
	slot = "bottom",
	name = "Deck Breeches",
	set = "crosswind",
	tier = 2,
	channels = { "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local blue, done = Lay.night(w, w.Colour.mix(w.colours.accent, 0x283A6C, 0.62))
		local X = 0.295
		local hips = Field.column({
			{ 1.38, 0.2, 0.2, 0.2 },
			{ 1.5, 0.42, 0.36, 0.33 },
			{ 1.66, 0.465, 0.415, 0.385 },
			{ 1.85, 0.465, 0.42, 0.39 },
			{ 2.0, 0.44, 0.4, 0.37 },
			{ 2.1, 0.42, 0.38, 0.35 },
		}, 0.08)
		local leg = Field.column({
			{ 0.76, 0.15, 0.28, 0.2, X },
			{ 0.86, 0.19, 0.35, 0.24, X },
			{ 1.0, 0.212, 0.385, 0.265, X },
			{ 1.2, 0.215, 0.385, 0.275, X },
			{ 1.45, 0.212, 0.38, 0.3, X - 0.02 },
			{ 1.65, 0.2, 0.36, 0.31, X - 0.04 },
			{ 1.8, 0.17, 0.32, 0.29, X - 0.05 },
		}, 0.04)
		local half = Field.both(0.02, Field.join(0.06, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local cloth = w.Skin.over(half, { -0.06, 0.7, -0.55, 0.7, 2.14, 0.5 }, 0.15, { colour = blue })
		local creases = Cut.strokes({
			{ { V(0.4, 1.63, 0), V(0.26, 1.53, 0), V(0.01, 1.475, 0) }, { 0.003, 0.011, 0.009 } },
			{ { V(0.05, 1.44, 0), V(0.1, 1.41, 0), V(0.17, 1.4, 0) }, { 0.012, 0.009, 0 } },
		})
		if not w.far then
			Cut.split(cloth, function(x, y, z)
				return if z > 0 then -0.4 else creases(x, y, 0)
			end, w.ink)
		end
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			thin = 1.6,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Under the belt and the compass, over the boots, the inner side of each leg.
					local above = y - 1.64 - 0.07 * math.clamp(1 - (x / 0.24) ^ 2, 0, 1)
					local inner = if y < 1.46 then 0.15 - x + 0.03 * math.sin(y * 7) else -1
					local side = x - 0.43 + 0.02 * math.sin(y * 6)
					return math.max(if z < 0 then above else y - 1.5, inner, side, 1.02 - y)
				end,
			},
		})
		-- Closes the gap between both halves.
		w:Put(
			Loft.make(
				{ { 1.42, 0.02, 0.27, 0.24 }, { 1.6, 0.02, 0.36, 0.34 }, { 2.08, 0.02, 0.34, 0.31 } },
				{ sides = 6, top = false, colour = w.ink }
			),
			{ name = "gusset", bind = Torso.bind(w), line = false, tones = false, thin = false }
		)
		w:Cover(Field.grow(Field.join(0.06, hips, Field.pair(leg)), 0.1))
		-- (The shorts of the kit are wide and end at 1.21; below that only her own legs.)
		w:Cover(
			Field.both(
				0,
				Field.grow(Field.join(0.06, hips, Field.pair(leg)), 0.15),
				Field.plane(0, -1, 0, -1.17)
			)
		)
		done()
	end,
}
