--!native
--[[
	Ribbon: a flat band that hangs or flies and is cut off askew, with its line all around: ends of sashes, bows, scarves.

		Ribbon.make(w, {
			path = { Vector3 }        from the knot to the end, made soft
			wide = 0.25               at the end; near the knot it is gathered
			out = Vector3             where its face looks;   twist = degrees on the way
			slant = 0.08              so many studs one corner hangs lower: above 0 her right one, when it hangs in front
			colour, shade             shade: of the fold that runs down one side;   fold = -1 .. 1, where it begins (-0.35)
		}) -> Shape, points (for a chain)
]]
local Ribbon = {}

local WIDE = { 0.42, 0.74, 0.88, 0.95, 1 }

function Ribbon.make(w: any, o: any): (any, any)
	local wide, slant = o.wide, o.slant or 0.08
	local widths, thicks = {}, {}
	for i, share in WIDE do
		widths[i] = wide * share
		thicks[i] = 0.034 / widths[i]
	end
	local shape, points = w.Lock.make({
		path = o.path,
		wide = widths,
		thick = thicks,
		out = o.out or Vector3.new(0, 0, -1),
		rings = o.rings or 9,
		flat = true,
		twist = o.twist,
		across = { -1, 0, 1 },
		colour = o.colour,
	})
	-- The end is cut askew, on the cloth as on its line, which stands out below it too.
	local last = (points[#points] - points[#points - 1]).Unit
	local function cut(one: any, more: number): any
		for i, t in one.p do
			if t > 0.999 then
				local by = one.q[i] * slant / 2 + more
				one.x[i] += last.X * by
				one.y[i] += last.Y * by
				one.z[i] += last.Z * by
			end
		end
		return one:Touch()
	end
	cut(shape, 0)
	local hull = shape._hull
	shape._hull = function(thick: number): any
		return cut(hull(thick), thick)
	end
	local half = wide / 2
	local fold = o.fold or -0.35
	shape.rules = {
		{
			field = function(_, _, _, _, _, _, p, q)
				return (fold - q + 0.16 * math.sin(p * 5 + (o.twist or 0))) * half
			end,
			inside = o.shade or o.colour,
		},
	}
	return shape, points
end

return Ribbon
