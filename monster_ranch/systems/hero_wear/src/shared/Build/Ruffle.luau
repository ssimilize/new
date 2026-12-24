--!native
--[[
	Ruffle: one row of a big ruffled skirt: it swells out, rolls in below, and its hem hangs in round scallops that meet in sharp
	notches. Closed below up to the next row, so nobody looks into it. Its ink is made with it: even, also in the notches.

		local row = Ruffle.new(w, {
			rows = { { y, wide, front, back }, ... }     from above over the widest place to the hem
			tuck = { { y, wide, front, back } }          the inside, from the hem up: ends in the row below (or in a lining)
			lobes = 8, half = true                       scallops all around; half: one of them straight in front, not a notch
			up, pull = 0.1, 0.07                         a notch lies so much higher, and that share of the radius farther in
			round = 0.6                                  1 = a soft wave, 0.5 = round scallops with sharp notches
			per, far = 6, 3                              sides of one scallop, near and from afar
			from = 2                                     its line begins at this row; those above are hidden
			colour, inside, thick
			push = fn(x, y, z, q, h) -> x, y, z          bends it (a hand that lies on it)
		})
		row.shape                          for w:Put. Its rules are also given p, q, h: the height without the scallops, cosine and sine
		                                   of the way around (1, 0 in front): right wherever the cloth was pushed to; p = -1 inside
		row.hem(q, h) -> y                 how low it hangs there
		row.notch(q, h) -> studs, number   from the nearest notch, + to her right, and which one it is
]]
type Any = any
local Ruffle = {}

local rad, deg, sin, cos, atan2, floor, max, sqrt =
	math.rad, math.deg, math.sin, math.cos, math.atan2, math.floor, math.max, math.sqrt

function Ruffle.new(w: Any, o: Any): Any
	local rows, n = o.rows, #o.rows
	local lobes, off = o.lobes, if o.half then 0.5 else 0
	local per = if w.far then o.far or 3 else o.per or 6
	local sides = lobes * per
	local up, pull, round, thick = o.up or 0.1, o.pull or 0.07, o.round or 0.6, o.thick or 0.03
	local top, low = rows[1][1], rows[n][1]
	-- 0 in a notch, 1 in the middle of a scallop.
	local function bow(degrees: number): number
		local s = (degrees / 360 * lobes + off) % 1
		return sin(math.pi * s) ^ round
	end
	-- How much of the scallop a height has.
	local function share(y: number): number
		local t = math.clamp((top - y) / (top - low), 0, 1)
		return t * t * (0.4 + 0.6 * t)
	end
	-- From below to above: the inside first.
	local list, own = {}, {}
	for i = #o.tuck, 1, -1 do
		table.insert(list, o.tuck[i])
		table.insert(own, if i == 1 then 0.75 else 0.25)
	end
	local hem = rows[n]
	table.insert(list, { hem[1] + 0.008, hem[2] - thick, hem[3] - thick, hem[4] - thick })
	table.insert(own, 1)
	local first = #list + 1
	for i = n, 1, -1 do
		table.insert(list, rows[i])
		table.insert(own, share(rows[i][1]))
	end
	local function loft(from: number, to: number, colour: any): Any
		local some, much = {}, {}
		for i = from, to do
			table.insert(some, list[i])
			table.insert(much, own[i])
		end
		local shape = w.Loft.make(some, {
			sides = sides,
			bottom = false,
			top = false,
			crisp = 80,
			colour = colour,
			wave = function(degrees, r)
				return 1 - pull * much[r] * (1 - bow(degrees))
			end,
			lift = function(degrees, r)
				return up * much[r] * (1 - bow(degrees))
			end,
		})
		local p, q, h = {}, {}, {}
		for r = 1, #some do
			for i = 0, sides - 1 do
				local a = rad(i * 360 / sides)
				local k = (r - 1) * sides + i + 1
				p[k], q[k], h[k] = if from + r - 1 < first then -1 else some[r][1], cos(a), sin(a)
				if o.push then
					shape.x[k], shape.y[k], shape.z[k] =
						o.push(shape.x[k], shape.y[k], shape.z[k], cos(a), sin(a))
				end
			end
		end
		shape:Touch()
		return shape, p, q, h
	end
	local shape, p, q, h = loft(1, #list, function(row)
		return if row < first - 1 then o.inside else o.colour
	end)
	shape.p, shape.q, shape.h = p, q, h
	-- The line: the outer wall, moved out along its own profile, under the hem and a little up the inside.
	shape._hull = function(line: number): Any
		local last = #list + 1 - (o.from or 2)
		local hull = loft(first - 2, last, 0)
		local count = last - first + 3
		for r = 1, count do
			local i = first - 3 + r
			local a, b = list[math.max(i - 1, first - 2)], list[math.min(i + 1, #list)]
			-- Up the cloth; out of it to the right of that.
			local dr, dy = b[2] - a[2], b[1] - a[1]
			local size = sqrt(dr * dr + dy * dy)
			local out, down = dy / size, -dr / size
			if r == 1 then
				-- Up the inside: that is the line one sees under the hem.
				out, down = -0.25, 0
			elseif r == 2 then
				out, down = -0.25, -1
			elseif r == 3 then
				out, down = 0.8, -1
			end
			local much = if i == #list + 1 - (o.from or 2) and (o.from or 2) > 1 then -0.4 else 1
			local nx, nz = {}, {}
			for j = 0, sides - 1 do
				-- Out of the ring as it lies there, also where it was pushed in.
				local before, after =
					(r - 1) * sides + (j - 1) % sides + 1, (r - 1) * sides + (j + 1) % sides + 1
				local tx, tz = hull.x[after] - hull.x[before], hull.z[after] - hull.z[before]
				local long = max(sqrt(tx * tx + tz * tz), 1e-4)
				nx[j], nz[j] = tz / long, -tx / long
			end
			for j = 0, sides - 1 do
				local k = (r - 1) * sides + j + 1
				local d = j * 360 / sides
				-- Where the hem runs steeply the line must go farther down to be as thick.
				local step = 360 / sides / 2
				local slope = up * own[i] * (bow(d + step) - bow(d - step)) / rad(step * 2) / list[i][2]
				local steep = if out > 0.9 then 1 else math.min(sqrt(1 + slope * slope), 1.7)
				hull.x[k] += nx[j] * out * line * much
				hull.z[k] += nz[j] * out * line * much
				hull.y[k] += down * line * steep * much
			end
		end
		hull:Touch()
		return hull
	end
	local row = { shape = shape }
	function row.hem(c: number, s: number): number
		return low + up * (1 - bow(deg(atan2(s, c)) % 360))
	end
	local around = (hem[2] + hem[3]) / 2
	function row.notch(c: number, s: number): (number, number)
		local t = (deg(atan2(s, c)) % 360) / 360 * lobes + off
		local which = floor(t + 0.5)
		return (t - which) / lobes * 2 * math.pi * around, which % lobes
	end
	return row
end

return Ruffle
