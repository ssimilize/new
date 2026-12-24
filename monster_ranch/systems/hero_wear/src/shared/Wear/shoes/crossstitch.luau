--!native
-- Cross-Stitch Shoes: round plush shoes, one rose and one mint, laced with thread that holds for once.
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Stitch = require(script.Parent.Parent.Parent.Build.Stitch)

local INK = 0.036
local X = 0.42

return {
	id = "crossstitch",
	slot = "shoes",
	name = "Cross-Stitch Shoes",
	set = "stitches",
	tier = 2,
	channels = { "main", "second", "glow" },
	make = function(w)
		local Field, Loft = w.Field, w.Loft
		local c = w.colours
		local thread = w.Colour.mix(c.glow, 0xFFFFFF, 0.78)
		local ROWS = {
			{ 0.015, 0.32, 0.74, 0.5, X, 0, 2.5 },
			{ 0.05, 0.35, 0.8, 0.555, X, 0, 2.5 },
			{ 0.17, 0.366, 0.84, 0.575, X, 0, 2.45 },
			{ 0.32, 0.37, 0.845, 0.575, X, 0, 2.4 },
			{ 0.46, 0.355, 0.8, 0.55, X, 0, 2.3 },
			{ 0.58, 0.31, 0.7, 0.49, X, 0, 2.2 },
			{ 0.67, 0.235, 0.55, 0.38, X, 0, 2.1 },
			{ 0.71, 0.13, 0.36, 0.22, X, 0, 2 },
		}
		local follow = Foot.bind(w)
		-- (0 where the sole ends; it climbs a little to the heel.)
		local function sole(y: number, z: number): number
			return 0.185 + 0.03 * math.clamp(z / 0.5, -1, 1) - y
		end
		for side = 1, -1, -2 do
			local own = if side > 0 then c.main else c.second
			-- (Each is cut where it stands, not mirrored: they differ.)
			local rows = {}
			for n, row in ROWS do
				rows[n] = table.clone(row)
				rows[n][5] = row[5] * side
			end
			local shoe = Loft.make(rows, {
				sides = if w.far then 12 else 22,
				crisp = 70,
				colour = own,
			})
			-- The toe is a piece of its own; its seam runs over the instep.
			local function toe(x: number, y: number, z: number): number
				return -z - 0.3 - 0.6 * math.max(y - 0.35, 0) + 0.3 * ((x - X * side) / 0.37) ^ 2 * 0.3
			end
			Stitch.seam(w, shoe, function(x, y, z)
				return if y > 0.2 then toe(x, y, z) else 0.3
			end)
			Lay.on(w, shoe, function(_, y, z)
				return sole(y, z)
			end, thread, 0.028)
			-- Laid out over the instep: u round it, v along the foot.
			Stitch.paint(
				w,
				shoe,
				{
					{ 0.02, 0.63, 40, 0.13, 0.038 },
					{ -0.02, 0.63, -40, 0.13, 0.038 },
					{ 0.27, 0.5, -32, 0.105, 0.036 },
					{ -0.27, 0.5, 32, 0.105, 0.036 },
				},
				thread,
				function(x, y, z)
					if z > -0.1 or y < 0.3 then
						return nil, nil
					end
					return math.atan2(x - X * side, y - 0.2) * 0.4, -z
				end,
				0.02
			)
			w:Put(shoe, {
				name = "shoe",
				bind = follow,
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local s = sole(y, z)
						if s > 0 then
							return 0.07 - y
						end
						return math.max(0.05 + s, 0.1 - math.abs(x), y - 0.63 + 0.25 * math.max(-z - 0.1, 0))
					end,
				},
			})
		end
		w:Cover(
			Field.pair(
				Field.column(
					{ { 0, 0.4, 0.8, 0.6, X }, { 0.4, 0.38, 0.8, 0.56, X }, { 0.72, 0.26, 0.4, 0.4, 0.36 } },
					0.02
				)
			)
		)
	end,
}
