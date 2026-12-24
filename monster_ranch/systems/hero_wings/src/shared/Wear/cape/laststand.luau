--!native
--# selene: allow(mixed_table)
--[[
	Last Stand: a long cape that has seen everything. The hem is torn to rags, three patches are sewn on with large stitches,
	and it is still proud: in the flight its rags stream like small flags.
]]
local Cape = require(script.Parent.Parent.Parent.Build.Cape)

-- The torn edge: points of u and how much is missing there.
local TORN = {
	{ -1, 0.5 },
	{ -0.88, 0.12 },
	{ -0.8, 0.46 },
	{ -0.66, 0.02 },
	{ -0.55, 0.34 },
	{ -0.47, 0.2 },
	{ -0.34, 0.72 },
	{ -0.22, 0.05 },
	{ -0.08, 0.3 },
	{ 0.04, -0.06 },
	{ 0.17, 0.42 },
	{ 0.26, 0.24 },
	{ 0.38, 0.6 },
	{ 0.5, 0.0 },
	{ 0.64, 0.36 },
	{ 0.74, 0.08 },
	{ 0.86, 0.66 },
	{ 1, 0.2 },
}
-- Patches: middle (across, down), half their size, turned, which colour
local PATCHES =
	{ { -0.5, 1.25, 0.27, 0.22, 12 }, { 0.62, 0.92, 0.2, 0.24, -14 }, { 0.24, 1.75, 0.25, 0.17, 7 } }

return {
	id = "laststand",
	slot = "cape",
	name = "Last Stand",
	tier = 2,
	channels = { "main", "accent", "second" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local worn = mix(c.main, w.Cut.shade(c.main, 1), 0.6)
		local paint = {}
		for n, one in PATCHES do
			local turn = math.rad(one[5])
			local s, k = math.sin(turn), math.cos(turn)
			local function box(across: number, down: number, more: number): number
				local x, y = across - one[1], down - one[2]
				local p, q = math.abs(x * k + y * s), math.abs(y * k - x * s)
				return math.min(one[3] + more - p, one[4] + more - q)
			end
			table.insert(paint, {
				function(_, _, across, down)
					return box(across, down, 0)
				end,
				if n == 2 then c.second else c.accent,
				"outer",
				far = true,
			})
			-- Its stitches: short strokes over the edge.
			table.insert(paint, {
				function(_, _, across, down)
					local edge = 0.045 - math.abs(box(across, down, 0))
					local x, y = across - one[1], down - one[2]
					local p, q = x * k + y * s, y * k - x * s
					local along = if one[3] - math.abs(p) < one[4] - math.abs(q) then q else p
					local far = math.abs((along / 0.115) % 1 - 0.5) * 0.115
					return math.min(edge, 0.014 - far)
				end,
				w.Shape.Colour.mix(worn, 0x1A1230, 0.5),
				"outer",
			})
		end
		Cape.put(w, {
			long = 2.6,
			wide = 1.2,
			deep = 0.98,
			folds = 4,
			fold = 0.1,
			cells = { 34, 6 },
			hem = function(u)
				local n = 1
				while n < #TORN - 1 and TORN[n + 1][1] < u do
					n += 1
				end
				local a, b = TORN[n], TORN[n + 1]
				local t = math.clamp((u - a[1]) / (b[1] - a[1]), 0, 1)
				return -(a[2] + (b[2] - a[2]) * t)
			end,
			outer = function(_, v)
				return mix(c.main, worn, v)
			end,
			inner = worn,
			paint = paint,
			fly = { lift = 14, curl = 11, spread = 19, ripple = 13 },
			collar = { colour = worn, wide = 0.1, clasp = c.second },
		})
	end,
}
