--[[
	What an egg can lie in at home: nine fillings for toon/cradle, each in the craft of its land, and the basket it is carried in.

		nest/fill_<land>     its pivot is that of the cradle, on the ground; the egg stands on it at 0.62
		nest/basket_<land>     a small basket heaped with it, pivot on the ground
		nest/jar_<coat>        a jar of weather, pivot on the ground
]]

type Any = any

local replicated = game:GetService("ReplicatedStorage")
local Coats = require(replicated.Content.Coats)

local TAU = 2 * math.pi
local kit: { [string]: Any } = {}

-- colours of the heap, how large its lumps are and how many, how flat
local ROWS: { [string]: Any } = {
	toon = { colours = { 0x3B2C57, 0x5B4580, 0x2A1E42 }, lump = 0.62, count = 11, flat = 0.6 },
	jelly = { colours = { 0xFF7FB0, 0x7DE0D0, 0xFFB45E }, lump = 0.7, count = 10, flat = 0.8 },
	clay = { colours = { 0xE58A57, 0xF2B07A, 0xC96F45 }, lump = 0.72, count = 13, flat = 0.55 },
	plush = { colours = { 0xFFC7DD, 0xC9B4FF, 0xFFF0C9 }, lump = 0.78, count = 11, flat = 0.7 },
	foil = { colours = { 0xC9D6E8, 0x9FB6D9, 0xF0A9C4 }, lump = 0.62, count = 15, flat = 0.8 },
	painted = { colours = { 0x5FA777, 0x8CC59A, 0xE8B25C }, lump = 0.66, count = 15, flat = 0.6 },
	film = { colours = { 0xDDDDDD, 0x9A9A9A, 0x555555 }, lump = 0.62, count = 10, flat = 0.6 },
	fluff = { colours = { 0xFFFFFF, 0xEAF4FF, 0xD9ECFF }, lump = 0.86, count = 9, flat = 0.8 },
	moon = { colours = { 0xF5E9C8, 0xD9CCF2, 0xBFB2E8 }, lump = 0.66, count = 7, flat = 0.7, fine = 1 },
}

local function heap(
	Shape: Any,
	row: Any,
	radius: number,
	y: number,
	count: number,
	size: number,
	fine: number
): Any
	local all = Shape.lathe(
		{ { 0, y - 0.1 }, { radius * 0.75, y - 0.06 }, { radius, y + 0.12 }, { radius * 0.98, y - 0.3 } },
		{ sides = 12, smooth = 1, colour = row.colours[1] }
	)
	for index = 1, count do
		-- the lumps lie around the rim; the middle is where the egg stands
		local a = index / count * TAU + 0.2 * math.sin(index * 5)
		local far = radius * (0.9 + 0.1 * math.sin(index * 7))
		local wide = row.lump * size * (0.85 + 0.3 * ((index * 0.618) % 1))
		all:Add(
			Shape.ball(Vector3.new(wide * 1.2, wide * row.flat, wide * 1.1), fine)
				:Paint(row.colours[index % #row.colours + 1])
				:Turn(0, index * 47, 0),
			math.cos(a) * far,
			y + 0.14 + 0.08 * math.sin(index * 3),
			math.sin(a) * far
		)
	end
	return all
end

for land, row in ROWS do
	kit["nest/fill_" .. land] = function(make: Any)
		return make.Craft[land](heap(make.Shape, row, 1.72, 0.62, row.count, 1, row.fine or 2), {
			unit = 2.4,
			line = 0.06,
			strokes = 0,
			seed = 3,
			craters = 2,
		})
	end
	kit["nest/basket_" .. land] = function(make: Any)
		local Shape = make.Shape
		local wood = Shape.new()
		for ring = 0, 2 do
			local r, points = 0.62 + 0.12 * ring, {}
			for index = 1, 8 do
				local a = index / 8 * TAU
				points[index] = { math.cos(a) * r, 0.16 + 0.3 * ring, math.sin(a) * r }
			end
			wood:Add(Shape.tube(points, 0.19, {
				closed = true,
				sides = 3,
				smooth = 1,
				colour = if ring % 2 == 0 then 0xD9964F else 0xEDB873,
			}))
		end
		local top = heap(Shape, row, 0.6, 0.9, 4, 0.72, 1)
		top:Add(
			Shape.ball(Vector3.new(0.9, 0.62, 0.9) * (0.7 + 0.4 * row.lump), row.fine or 2)
				:Paint(row.colours[2]),
			0,
			1.02,
			0
		)
		return make.Craft.pieces(
			make.Craft.toon(wood, { unit = 1.6, line = 0.05, strokes = 0, shine = false }),
			make.Craft[land](top, { unit = 1.4, line = 0.05, strokes = 0, seed = 5, craters = 0 })
		)
	end
end

-- A jar of weather: thick glass, a cork, and in it a small sky that is far too big for it.
for _, coat in Coats.List do
	kit["nest/jar_" .. coat.id] = function(make: Any)
		local Shape = make.Shape
		local jar = Shape.new()
		jar:Add(Shape.ball(Vector3.new(1.5, 1.35, 1.5), 2):Paint(coat.colour), 0, 0.72, 0)
		for index = 1, 5 do
			local a = index / 5 * TAU
			jar:Add(
				Shape.ball(Vector3.new(0.62, 0.42, 0.62), 1):Paint(coat.glow),
				math.cos(a) * 0.55,
				0.55 + 0.22 * math.sin(index * 2.4),
				math.sin(a) * 0.55
			)
		end
		jar:Add(Shape.ball(Vector3.new(0.95, 0.3, 0.95), 1):Paint(0xE9F6FF), 0, 1.42, 0)
		jar:Add(Shape.ball(Vector3.new(0.72, 0.5, 0.72), 1):Paint(0xD9964F), 0, 1.66, 0)
		return make.Craft.toon(jar, { unit = 1.6, line = 0.05, strokes = 0 })
	end
end

return kit
