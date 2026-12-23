--!native
--!optimize 2
--[[
	Hem: the lower edge of a coat, a vest, a cape as a few places read off the drawn sheet, for the Skirt that hangs from it.

		local hem = Hem.new({ { degrees, y }, ... }, { top = y, wide, deep })
			0 = front, 90 = her right, from -180 to 180 or 0 to 360, in order; wide, deep = half sizes there, for even studs
		hem.at(degrees) -> y             how low the cloth hangs
		hem.lift(rows) -> lift           every row goes up with the hem, none crosses another (Skirt.make { hem = hem } does it)
		hem.far(x, y, z) -> studs        to the edge, above 0 on the cloth: borders of even width go around its corners
]]
local Hem = {}

local atan2, deg, rad, sqrt, clamp, huge = math.atan2, math.deg, math.rad, math.sqrt, math.clamp, math.huge

function Hem.new(places: { { number } }, o: any): any
	local n = #places
	local first, last = places[1], places[n]
	local round = (o.wide + o.deep) / 2
	local list = table.clone(places)
	-- Around the back it goes on.
	table.insert(list, 1, { last[1] - 360, last[2] })
	table.insert(list, { first[1] + 360, first[2] })
	local function at(degrees: number): number
		local a = degrees
		while a > list[#list][1] do
			a -= 360
		end
		while a < list[1][1] do
			a += 360
		end
		for i = 2, #list do
			local p, q = list[i - 1], list[i]
			if a <= q[1] then
				return p[2] + (q[2] - p[2]) * (a - p[1]) / math.max(q[1] - p[1], 1e-6)
			end
		end
		return last[2]
	end
	local hem = { at = at }
	function hem.lift(rows: { { number } }): (number, number) -> number
		local top, low = rows[1][1], rows[#rows][1]
		return function(degrees, i)
			return (top - rows[i][1]) * (1 - (top - at(degrees)) / (top - low))
		end
	end
	function hem.far(x: number, y: number, z: number): number
		local a = deg(atan2(x / o.wide, -z / o.deep))
		local best = huge
		for turn = -360, 360, 360 do
			for i = 2, #list do
				local p, q = list[i - 1], list[i]
				local px, qx = rad(p[1] + turn - a) * round, rad(q[1] + turn - a) * round
				if px > 0.6 or qx < -0.6 then
					continue
				end
				local dx, dy = qx - px, q[2] - p[2]
				local t = clamp((-px * dx + (y - p[2]) * dy) / math.max(dx * dx + dy * dy, 1e-9), 0, 1)
				local ex, ey = px + dx * t, p[2] + dy * t - y
				best = math.min(best, ex * ex + ey * ey)
			end
		end
		best = math.min(sqrt(best), 0.6)
		return if y > at(a) then best else -best
	end
	return hem
end

return Hem
