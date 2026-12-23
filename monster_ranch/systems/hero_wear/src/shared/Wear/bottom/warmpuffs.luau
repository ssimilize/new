--!native
-- Warm Puffs: two round pillows of cloth, gathered over the boots. The seat has the colour of the tunic: in the sky one looks
-- at her from behind and below, and pale cloth there would look like skin.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Pattern = require(script.Parent.Parent.Parent.Build.Pattern)
local surge = require(script.Parent.Parent.Parent.Patterns.surge)

return {
	id = "warmpuffs",
	slot = "bottom",
	name = "Warm Puffs",
	set = "surge",
	tier = 2,
	channels = { "second", "main" },
	seat = "own", -- its pockets sit higher than those the kit draws: under the hem of a tunic they do not peep out
	make = function(w)
		local Field = w.Field
		local c = w.colours
		local X = 0.368
		local hips = Field.column({
			{ 1.45, 0.5, 0.42, 0.42 },
			{ 1.8, 0.52, 0.415, 0.43 },
			{ 1.98, 0.47, 0.375, 0.385 },
			{ 2.08, 0.44, 0.355, 0.365 },
		}, 0.1)
		-- The pillow of the sheet, round below, and flat where it touches the other one.
		local pillow = Field.column({
			{ 0.685, 0.2, 0.24, 0.23, X },
			{ 0.76, 0.29, 0.36, 0.355, X },
			{ 0.86, 0.345, 0.44, 0.45, X },
			{ 0.97, 0.368, 0.48, 0.493, X },
			{ 1.12, 0.36, 0.49, 0.487, X },
			{ 1.3, 0.325, 0.45, 0.45, X },
			{ 1.55, 0.3, 0.4, 0.41, X },
		}, 0.09)
		-- (Its underside is steep: said a little smaller, or the net would skip it.)
		local function puff(x: number, y: number, z: number): number
			return pillow(x, y, z) * 0.7
		end
		local half = Field.both(0.03, Field.join(0.07, hips, puff), Field.plane(-1, 0, 0, 0.002))
		local cloth = w.Skin.over(half, { -0.06, 0.6, -0.6, 0.85, 2.2, 0.6 }, 0.105, { colour = c.second })
		w.Cut.split(cloth, function(_, y)
			return y - 1.42
		end, c.main)
		local function pocket(x: number, y: number, z: number): number
			if z < 0.1 then
				return -1
			end
			local off = math.abs(x - 0.25)
			return math.min(0.15 - off, 1.74 - y, y - 1.44 - 0.3 * off)
		end
		w.Cut.split(cloth, pocket, w.Cut.shade(c.main, 0.8))
		w.Cut.line(cloth, pocket, if w.far then 0.04 else 0.028, w.ink)
		-- Behind, where one sees her fly, each pillow is gathered over the boot: three soft folds in its shade. Bare legs have none.
		for i, fold in { { 128, 1.0 }, { 172, 1.08 }, { 216, 0.98 } } do
			local s, k = math.sin(math.rad(fold[1])), -math.cos(math.rad(fold[1]))
			w.Cut.split(cloth, function(x: number, y: number, z: number): number
				local u, v = x - X, z
				if u * s + v * k < 0 then
					return -1
				end
				-- Broad at the gather, a point at its end, a little bent.
				local bent = 0.05 * (y - 0.75) * (if i % 2 == 0 then 1 else -1)
				return 0.05 * math.clamp((fold[2] - y) / 0.3, -1, 1) - math.abs(u * k - v * s + bent)
			end, Lay.tone(Lay.tone(c.second)))
		end
		local edge = Pattern.edge(surge, "skirt")
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = 0.036,
			tones = {
				tint = Lay.tone,
				-- One soft band under the hem, wave by wave, and a crescent where the two touch; the rest is light.
				drawn = function(x: number, y: number, z: number): number
					local hem = y - edge(math.deg(math.atan2(x, -z))) + 0.115
					local lit = 0.375 - math.sqrt((x - X - 0.075) ^ 2 + ((y - 1.09) * 0.96) ^ 2)
					return math.max(hem, if x < X + 0.075 then -lit else 0.72 - y)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(pillow)), 0.05))
		-- Where the pillow turns in over the boot no leg looks out.
		w:Cover(
			Field.pair(
				Field.column({ { 0.7, 0.34, 0.34, 0.34, 0.31 }, { 0.98, 0.34, 0.34, 0.34, 0.31 } }, 0.01)
			)
		)
	end,
}
