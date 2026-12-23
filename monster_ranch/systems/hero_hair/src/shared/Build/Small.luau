--!native
--[[
	Small: little things that hang and sit on heads. Shapes around their own middle; place them with Shape:Add(shape, CFrame).

		Small.ball(w, r, colour, { sides = 14, rows = 8, flat = 1 (its height), front = 1 })
		Small.bell(w, r, colour)      a round bell with its band, a hole and a slit, hanging down from the origin
]]

local Small = {}

function Small.ball(w: any, r: number, colour: any, options: any?): any
	local o = options or {}
	local many = if w.far then 4 else o.rows or 8
	local rows = {}
	for i = 0, many do
		local a = math.pi * i / many
		local wide = math.max(r * math.sin(a), 0.004)
		rows[i + 1] = { -r * (o.flat or 1) * math.cos(a), wide, wide * (o.front or 1) }
	end
	return w.Loft.make(rows, {
		sides = if w.far then 7 else o.sides or 14,
		colour = colour,
		crisp = 80,
		bottom = false,
		top = false,
	})
end

function Small.bell(w: any, r: number, colour: number): any
	local shape = w.Shape.new():Add(Small.ball(w, r, colour), CFrame.new(0, -r * 0.86, 0))
	local dark = w.Colour.mix(colour, 0x2A1008, 0.8)
	local band = w.Cut.shade(colour, 0.9)
	w.Cut.split(shape, function(_, y)
		return r * 0.09 - math.abs(y + r * 0.72)
	end, band)
	w.Cut.split(shape, function(x, y, z)
		if z > 0 then
			return -r
		end
		local hole = r * 0.15 - math.sqrt(x * x + (y + r * 1.02) ^ 2)
		local slit = math.min(r * 0.065 - math.abs(x), y + r * 1.62, -y - r * 1.02)
		return math.max(hole, slit)
	end, dark)
	return shape
end

return Small
