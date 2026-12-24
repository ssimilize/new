--!native
--[[
	Stitch: big stitches of thread, as on a mended toy: short round bars across a seam, painted. They cost no triangle.

		Stitch.field({ { u, v, degrees, half long, half thick } ... }, place?) -> field     above 0 on a bar. degrees: 0 lies along u, 90 along v.
			place = function(x, y, z) -> u, v (nil = not on this side); without it u = x, v = y on the front
		Stitch.paint(w, shape, list, colour, place?, line?)      the bars with their ink
		Stitch.seam(w, shape, field, line?)                      the seam itself: a line where the field is 0
]]
local Lay = require(script.Parent.Lay)

local Stitch = {}

function Stitch.field(list: { any }, place: any?): any
	local bars = {}
	for n, one in list do
		local a = math.rad(one[3] or 0)
		local long, thick = one[4] or 0.12, one[5] or 0.048
		bars[n] = { one[1], one[2], math.cos(a), math.sin(a), long, thick, math.min(long, thick) * 0.7 }
	end
	return function(x: number, y: number, z: number): number
		local u, v
		if place then
			u, v = place(x, y, z)
		elseif z < 0 then
			u, v = x, y
		end
		if not u then
			return -0.3
		end
		local best = -0.3
		for _, one in bars do
			local a, b = u - one[1], v - one[2]
			local p = math.abs(a * one[3] + b * one[4]) - one[5] + one[7]
			local q = math.abs(b * one[3] - a * one[4]) - one[6] + one[7]
			local s, t = math.max(p, 0), math.max(q, 0)
			best = math.max(best, one[7] - math.sqrt(s * s + t * t) - math.min(math.max(p, q), 0))
		end
		return best
	end
end

function Stitch.paint(w: any, shape: any, list: { any }, colour: number, place: any?, line: number?)
	Lay.on(w, shape, Stitch.field(list, place), colour, line or 0.022)
end

function Stitch.seam(w: any, shape: any, field: any, line: number?)
	if not w.far then
		w.Cut.line(shape, field, line or 0.026, w.ink)
	end
end

return Stitch
