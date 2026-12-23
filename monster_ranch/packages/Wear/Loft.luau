--!native
--!optimize 2
--[[
	Loft: rings laid over each other and joined: belts, cuffs, hems, soles, skirts, collars, hats. Few triangles and crisp
	edges where Field and Skin would need many.

		Loft.make(rows, options) -> Shape
			rows     from below to above: { y, half width, front?, back?, x?, z?, square? }; front and back are how far it reaches
			         to -Z and +Z (default: the half width)
			sides    16                  wave   fn(degrees around, row) -> factor for the radius (folds, teeth)
			lift     fn(degrees around, row) -> studs added to y (a hem that hangs lower behind)
			colour   0xRRGGBB, a list with one for every piece between two rows, or fn(row, degrees) -> colour
			crisp    45: edges sharper than so many degrees stay hard
			bottom, top     true (default) = closed there; false = open, for what is hidden anyway
			from, to  degrees: only a part of the way around (a collar that is open in front). 0 = front, 90 = her right
		Loft.ring({ y, wide, front, back, high, thick, ... }, options)     a band with round edges: belt, cuff, hem
]]

local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Loft = {}

function Loft.make(rows: { Any }, options: Any?): Any
	local o: Any = options or {}
	Shape.Rest()
	local sides = o.sides or 16
	local shape = Shape.new()
	local owner = shape:Part("lathe")
	local crease = math.cos(math.rad(o.crisp or 45))
	local wave, lift = o.wave, o.lift
	local from, to = o.from or 0, o.to or 360
	local whole = to - from >= 360
	local steps = if whole then sides else sides + 1
	local first = {}
	for r, row in rows do
		local y, wide = row[1], row[2]
		local front, back = row[3] or wide, row[4] or row[3] or wide
		local x, z, power = row[5] or 0, row[6] or 0, 2 / (row[7] or 2)
		for i = 0, steps - 1 do
			local degrees = from + (to - from) * i / sides
			local a = math.rad(degrees)
			local s, c = math.sin(a), -math.cos(a) -- 0 = front = -Z, 90 = +X
			local f = if wave then wave(degrees, r) else 1
			local p = math.sign(s) * math.abs(s) ^ power * wide * f
			local q = math.sign(c) * math.abs(c) ^ power * (if c < 0 then front else back) * f
			local index = shape:Vertex(x + p, y + (if lift then lift(degrees, r) else 0), z + q)
			if i == 0 then
				first[r] = index
			end
		end
	end
	local colour = o.colour or 0xFFFFFF
	local function tint(r: number, degrees: number): number
		if type(colour) == "table" then
			return colour[math.min(r, #colour)]
		elseif type(colour) == "function" then
			return colour(r, degrees)
		end
		return colour
	end
	for r = 1, #rows - 1 do
		local a, b = first[r], first[r + 1]
		for i = 0, sides - 1 do
			local j = if whole then (i + 1) % sides else i + 1
			shape:Quad(
				a + i,
				b + i,
				b + j,
				a + j,
				tint(r, from + (to - from) * (i + 0.5) / sides),
				crease,
				owner
			)
		end
	end
	local function lid(r: number, up: boolean)
		local row = rows[r]
		local middle = shape:Vertex(row[5] or 0, row[1], row[6] or 0)
		local base, tone = first[r], tint(if up then #rows - 1 else 1, 0)
		for i = 0, sides - 1 do
			local j = if whole then (i + 1) % sides else i + 1
			if up then
				shape:Triangle(middle, base + j, base + i, tone, crease, owner)
			else
				shape:Triangle(middle, base + i, base + j, tone, crease, owner)
			end
		end
	end
	if o.bottom ~= false then
		lid(1, false)
	end
	if o.top ~= false then
		lid(#rows, true)
	end
	shape:Touch()
	return shape
end

-- A band with soft edges around the body. y = its middle, high = its height, thick = how far it stands out.
function Loft.ring(band: Any, options: Any?): Any
	local h, t = band.high / 2, band.thick or 0.04
	local function row(y: number, out: number): Any
		return {
			band.y + y,
			band.wide + out,
			(band.front or band.wide) + out,
			(band.back or band.front or band.wide) + out,
			band.x,
			band.z,
			band.square,
		}
	end
	local soft = math.min(h * 0.6, t)
	return Loft.make({ row(-h, 0), row(-h + soft, t), row(h - soft, t), row(h, 0) }, options)
end

-- A flat hoop with a hole, lying on the ground plane: r = the middle of its band.
function Loft.hoop(r: number, wide: number, high: number, options: Any?): Any
	local o = table.clone(options or {})
	o.top, o.bottom = false, false
	local h, w = high / 2, wide / 2
	return Loft.make({ { -h, r - w }, { -h, r + w }, { h, r + w }, { h, r - w }, { -h, r - w } }, o)
end

-- A thick little star that lies on the ground plane, with a raised middle.
function Loft.star(r: number, inner: number, high: number, colour: any, points: number?): Any
	local sides = (points or 5) * 2
	return Loft.make({ { -high / 2, r }, { high / 2, r }, { high * 0.9, r * 0.12 } }, {
		sides = sides,
		crisp = 20,
		colour = colour,
		wave = function(degrees: number): number
			return if math.floor(degrees / 360 * sides + 0.5) % 2 == 0 then 1 else inner
		end,
	})
end

return Loft
