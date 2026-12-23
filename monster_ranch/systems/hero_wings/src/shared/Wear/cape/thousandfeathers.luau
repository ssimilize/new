--!native
--[[
	Thousand Feathers: a cape of feathers in rows, every row lighter than the one above, the last ones hang over the edge. When
	she beats the air they open from the neck to the hem.
]]
local Cape = require(script.Parent.Parent.Parent.Build.Cape)

local ROWS, ACROSS = 7, 9

return {
	id = "thousandfeathers",
	slot = "cape",
	name = "Thousand Feathers",
	tier = 4,
	channels = { "main", "tip", "second" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local function row(v: number): number
			return mix(c.main, c.second, math.clamp(v, 0, 1) ^ 1.4)
		end
		-- One feather of a row: its lower end is round; y runs down it, 0 at the edge of the row above.
		local paint = {}
		for n = 1, ROWS - 1 do
			local shift = if n % 2 == 0 then 0 else 0.5
			local colour = row(n / (ROWS - 1))
			local function below(u: number, v: number): (number, number)
				local x = ((u + 1) / 2 * ACROSS + shift) % 1 - 0.5
				local edge = n / ROWS - 0.055 + 0.075 * math.sqrt(math.max(0, 1 - 4 * x * x))
				return v - edge, x
			end
			-- Everything below the round ends of row n belongs to the next one; under each end lies a shadow.
			table.insert(paint, {
				function(u, v)
					return (below(u, v))
				end,
				colour,
			})
			table.insert(paint, {
				function(u, v)
					local d = below(u, v)
					return math.min(d, 0.016 - d)
				end,
				w.Cut.shade(mix(colour, c.main, 0.45), 1),
			})
		end
		-- The quills.
		table.insert(paint, {
			function(u, v)
				local n = math.floor(v * ROWS + 0.12)
				local x = ((u + 1) / 2 * ACROSS + (if n % 2 == 0 then 0.5 else 0)) % 1 - 0.5
				local at = v * ROWS + 0.12 - n
				return math.min(0.035 - math.abs(x), at - 0.3, 0.86 - at) * 0.2
			end,
			mix(c.second, c.tip, 0.5),
			"outer",
		})
		Cape.put(w, {
			long = 2.35,
			wide = 1.2,
			deep = 0.95,
			folds = 4,
			fold = 0.055,
			cells = { 36, 5 },
			hem = function(u)
				local x = ((u + 1) / 2 * ACROSS + (if ROWS % 2 == 0 then 0 else 0.5)) % 1 - 0.5
				return 0.17 * math.sqrt(math.max(0, 1 - 4 * x * x)) - 0.05
			end,
			-- From afar there are no single feathers: there the colour runs down.
			outer = if w.far
				then function(_, v)
					return row(v)
				end
				else row(0),
			inner = if w.far
				then function(_, v)
					return row(v)
				end
				else row(0),
			shade = false,
			paint = paint,
			fly = { lift = 15, curl = 13, spread = 24, ripple = 14 },
			collar = { colour = c.second, wide = 0.13, clasp = c.tip },
		})
	end,
}
