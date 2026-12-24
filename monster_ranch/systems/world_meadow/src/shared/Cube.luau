--[[
	Cube: what the things of the Block Meadow have in common. Land is built of cubes as large as a door, animals of boxes with soft
	edges. No drawing on a face: eyes, noses and flowers are cubes too. Light from the upper front left, lilac in the shade.

		Cube.lit(shape, { deep })                      light and shade in three tones on whatever colours the shape has
		Cube.box(Shape, w, h, d, colour, round)        a box with soft edges, its middle at 0
		Cube.at(into, box, x, y, z)                    adds it with its middle there
		Cube.land(Shape, size, cells) -> shape         cells[x .. "," .. y .. "," .. z] = colour, whole numbers; one cube each, `size`
		                                               studs wide, only the faces one sees, no two cubes of quite the same colour
		Cube.set(cells, x, y, z, colour), Cube.fill(cells, x0, x1, y0, y1, z0, z1, colour)
		Cube.eye(Shape, into, x, y, z, size, look)     a box eye with a shine. look = "open" "shut" "happy" "side"
		Cube.with(make, body)                          the pieces of a recipe
]]

type Any = any

local Cube = {}

Cube.GRASS, Cube.LEAF, Cube.DEEP = 0x8ED654, 0x5FB04A, 0x3E8E52
Cube.EARTH, Cube.CLAY, Cube.STONE = 0xB97A4A, 0x9A5E3E, 0xA79BC4
Cube.WOOL, Cube.SNOW, Cube.WHEAT = 0xFFF6E6, 0xFFFFFF, 0xFFC94A
Cube.WOOD, Cube.BARK, Cube.ROSE, Cube.RED = 0xD79A5C, 0x8E5636, 0xFF9DB4, 0xF0524E
Cube.INK, Cube.BLUE = 0x33244C, 0x6FC4F2

function Cube.lit(shape: Any, options: Any?): Any
	local deep = (options and (options :: Any).deep) or 0.6
	local Colour = shape.Colour
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.5
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 170
			then 0xA58CD8
			elseif r > 200 and g > 150 then 0xC86A3A
			elseif r > 200 then 0x9A2C62
			elseif g > r then 0x2A7A6A
			elseif r - b > 40 then 0x6A3650
			else 0x4A3A8A
		local out = Colour.mix(old, shade, math.clamp(0.5 - light * 0.8, 0, 1) * deep)
		return Colour.mix(out, 0xFFF3C4, math.clamp(light - 0.45, 0, 1) * 0.5)
	end)
	return shape:Calm(0.75)
end

function Cube.box(Shape: Any, w: number, h: number, d: number, colour: any, round: number?): Any
	-- On a thin thing nobody sees a soft edge.
	local thin = math.min(w, h, d) < 0.7 or math.max(w, h, d) < 1.4
	return Shape.box(Vector3.new(w, h, d), {
		round = if thin then 0 else round or math.min(w, h, d) * 0.14,
		steps = 1,
		colour = colour,
	})
end

function Cube.at(into: Any, box: Any, x: number, y: number, z: number): Any
	return into:Add(box, x, y, z)
end

function Cube.set(cells: Any, x: number, y: number, z: number, colour: any)
	cells[x .. "," .. y .. "," .. z] = colour
end

function Cube.fill(
	cells: Any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	z0: number,
	z1: number,
	colour: any
)
	for x = x0, x1 do
		for y = y0, y1 do
			for z = z0, z1 do
				Cube.set(cells, x, y, z, colour)
			end
		end
	end
end

local SIDES = {
	{ 1, 0, 0, { { 1, 0, 1 }, { 1, 0, 0 }, { 1, 1, 0 }, { 1, 1, 1 } } },
	{ -1, 0, 0, { { 0, 0, 0 }, { 0, 0, 1 }, { 0, 1, 1 }, { 0, 1, 0 } } },
	{ 0, 1, 0, { { 0, 1, 1 }, { 1, 1, 1 }, { 1, 1, 0 }, { 0, 1, 0 } } },
	{ 0, -1, 0, { { 0, 0, 0 }, { 1, 0, 0 }, { 1, 0, 1 }, { 0, 0, 1 } } },
	{ 0, 0, 1, { { 0, 0, 1 }, { 1, 0, 1 }, { 1, 1, 1 }, { 0, 1, 1 } } },
	{ 0, 0, -1, { { 1, 0, 0 }, { 0, 0, 0 }, { 0, 1, 0 }, { 1, 1, 0 } } },
}

function Cube.land(Shape: Any, size: number, cells: Any): Any
	local out = Shape.new()
	local owner = out:Part("box")
	local list = {}
	for key in cells do
		table.insert(list, key)
	end
	table.sort(list)
	for _, key in list do
		local x, y, z = string.match(key, "^(-?%d+),(-?%d+),(-?%d+)$")
		local cx, cy, cz = tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number
		local base = Shape.Colour.of(cells[key])
		-- A little lighter or darker than its neighbour: one can count them.
		local n = (cx * 73 + cy * 151 + cz * 37) % 7
		local colour = if n < 3
			then Shape.Colour.mix(base, 0xFFFFFF, 0.05 + n * 0.035)
			elseif n > 4 then Shape.Colour.mix(base, 0x4A2A6A, (n - 4) * 0.05)
			else base
		for _, side in SIDES do
			if not cells[(cx + side[1]) .. "," .. (cy + side[2]) .. "," .. (cz + side[3])] then
				local v = {}
				for i, p in side[4] :: any do
					v[i] = out:Vertex((cx + p[1] - 0.5) * size, (cy + p[2]) * size, (cz + p[3] - 0.5) * size)
				end
				out:Quad(v[1], v[2], v[3], v[4], colour, 0.5, owner)
			end
		end
	end
	return out
end

function Cube.eye(Shape: Any, into: Any, x: number, y: number, z: number, size: number, look: string)
	local ink = Cube.INK
	if look == "shut" then
		into:Add(Cube.box(Shape, size * 1.1, size * 0.26, size * 0.3, ink), x, y - size * 0.1, z)
	elseif look == "happy" then
		into:Add(
			Cube.box(Shape, size * 0.6, size * 0.26, size * 0.3, ink):Turn(0, 0, 38),
			x - size * 0.2,
			y,
			z
		)
		into:Add(
			Cube.box(Shape, size * 0.6, size * 0.26, size * 0.3, ink):Turn(0, 0, -38),
			x + size * 0.2,
			y,
			z
		)
	else
		local aside = if look == "side" then size * 0.2 else 0
		into:Add(Cube.box(Shape, size, size * 1.16, size * 0.3, 0xFFFFFF), x, y, z)
		into:Add(
			Cube.box(Shape, size * 0.58, size * 0.8, size * 0.24, ink),
			x + aside,
			y - size * 0.06,
			z + size * 0.14
		)
		into:Add(
			Cube.box(Shape, size * 0.24, size * 0.24, size * 0.16, 0xFFFFFF),
			x + aside - size * 0.12,
			y + size * 0.18,
			z + size * 0.26
		)
	end
end

function Cube.with(make: Any, body: Any): { any }
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Cube
