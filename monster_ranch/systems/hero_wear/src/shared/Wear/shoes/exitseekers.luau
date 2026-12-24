--!native
-- Exit Seekers: high boots of brown leather on thick yellow soles, laced crosswise twice. They have been round every corner.
-- All places are read off the sheet (tools/cells.py yellowrooms grid 3.4 0).
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Wallpaper = require(script.Parent.Parent.Parent.Build.Wallpaper)

local INK = 0.035

return {
	id = "exitseekers",
	slot = "shoes",
	name = "Exit Seekers",
	set = "yellowrooms",
	tier = 2,
	channels = { "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local t = Wallpaper.tints(w)
		local leather, sole = t.leather, t.gold
		local X = 0.335
		local TOP = 0.302 -- the shafts stand closer together than the feet
		local ROWS = {
			{ 0.03, 0.225, 0.52, 0.34, X, 0, 2.5 },
			{ 0.055, 0.27, 0.585, 0.395, X, 0, 2.5 },
			{ 0.15, 0.284, 0.605, 0.41, X, 0, 2.5 },
			{ 0.262, 0.282, 0.6, 0.405, X, 0, 2.5 },
			{ 0.278, 0.262, 0.575, 0.385, X, 0, 2.4 },
			{ 0.36, 0.267, 0.6, 0.386, X, 0, 2.3 },
			{ 0.44, 0.266, 0.59, 0.377, 0.333, 0, 2.2 },
			{ 0.505, 0.261, 0.552, 0.368, 0.327, 0, 2.15 },
			{ 0.545, 0.256, 0.48, 0.36, 0.321, 0, 2.1 },
			{ 0.568, 0.251, 0.39, 0.354, 0.315, 0, 2.05 },
			{ 0.605, 0.246, 0.302, 0.348, 0.308, 0, 2 },
			{ 0.76, 0.246, 0.285, 0.342, TOP, 0, 2 },
			{ 0.9, 0.25, 0.29, 0.347, TOP, 0, 2 },
			{ 0.98, 0.24, 0.28, 0.337, TOP, 0, 2 },
		}
		local rows = ROWS
		if w.far then
			rows = { ROWS[1], ROWS[3], ROWS[4], ROWS[7], ROWS[10], ROWS[11], ROWS[14] }
		end
		local boot = Loft.make(rows, {
			sides = if w.far then 9 else 24,
			crisp = 60,
			top = false,
			colour = if w.far
				then { sole, sole, leather, leather, leather, leather }
				else {
					sole,
					sole,
					sole,
					w.ink,
					leather,
					leather,
					leather,
					leather,
					leather,
					leather,
					leather,
					leather,
					leather,
				},
			-- The bite before the heel.
			lift = function(degrees, row)
				return if row <= 2 and math.abs(math.abs(degrees - 180) - 82.5) < 9 then 0.08 else 0
			end,
		})
		if not w.far then
			Cut.split(boot, function(x, y, z)
				return if y > 0.14 or math.abs(x - X) < 0.18
					then -0.3
					else 0.058 - math.sqrt((z - 0.02) ^ 2 + (y - 0.075) ^ 2)
			end, w.ink)
			-- Two thin seams hold the tongue, two crosses of yellow lace over it.
			local function front(rule: any): any
				return function(x, y, z)
					return if z > -0.1 or y < 0.4
						then -0.3
						else rule(x - X + 0.12 * math.clamp((y - 0.45) / 0.3, 0, 0.28), y, z)
				end
			end
			Cut.split(
				boot,
				front(function(u, y)
					return math.min(0.008 - math.abs(math.abs(u) - 0.095), y - 0.6)
				end),
				w.ink
			)
			-- v runs up the instep and the shaft: the height, less where the foot is flat.
			local function cross(u: number, v: number, mid: number, wide: number, high: number): number
				local slope = high / wide
				local a = math.abs(v - mid - slope * u) / math.sqrt(1 + slope * slope)
				local b = math.abs(v - mid + slope * u) / math.sqrt(1 + slope * slope)
				return math.min(0.018 - math.min(a, b), (wide + 0.012 - math.abs(u)) * 0.9)
			end
			local function laces(u: number, y: number, z: number): number
				local v = y - 0.5 * math.max(-z - 0.29, 0)
				return math.max(cross(u, v, 0.7, 0.12, 0.066), cross(u, v, 0.535, 0.12, 0.056))
			end
			Cut.split(
				boot,
				front(function(u, y, z)
					return laces(u, y, z) + 0.013
				end),
				w.ink
			)
			Cut.split(boot, front(laces), w.Colour.mix(t.gold, w.colours.main, 0.45))
		end
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = INK,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local u = math.abs(x) - X
					if y < 0.27 then
						return math.max(0.1 - y, -u - 0.24)
					end
					return math.max(0.32 - y, -u - 0.17 + 0.03 * z, y - 0.83)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(Field.column(ROWS, 0.05), 0.03)))
	end,
}
