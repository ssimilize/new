--[[
	Wool: how things look in Fluff Peaks. Strong pastels, never white on white; fur that lies one way, bare soft faces with a
	blush, pink pads under every paw, because the flyer comes from below.
	All sizes in studs, faces look at +z.
]]

type Any = any

local Wool = {
	INK = 0x4A4478,
	LILAC = 0xB4A2F4,
	PLUM = 0x8E7BDD,
	PEACH = 0xFFB08C,
	ROSE = 0xFF9BB5,
	PAD = 0xFF86A8,
	MINT = 0x86E0BF,
	BLUE = 0x8DB6FF,
	CREAM = 0xFFEBD0,
	LEMON = 0xFFDD78,
	GOLD = 0xFFC23A,
	SNOW = 0xFFFAF6,
	WOOD = 0xC98F6B,
	NIGHT = 0x5A62B8,
}

--[[
	The light in here, for Stage.Light:Push while the flyer is inside: the shadows of the look are lilac and turn gold and
	peach to mud. Everything in Fluff Peaks is seen from its shaded side, so the shade itself is warm and bright.
]]
Wool.AIR = {
	shade = Color3.fromRGB(236, 220, 226),
	dense = 0.15,
	clear = 220,
	blurFar = 0.08,
	exposure = 0.02,
}

function Wool.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 12
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * high / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95):Minor()
end

function Wool.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.55 + 0.45 * math.sin(share * math.pi))
	end, { sides = 3, smooth = 1, colour = colour or Wool.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

--[[
	A face around the origin: two eyes `size` high, a nose, a mouth, a blush.
	  nap      closed eyes      half     half closed, just woken       angry   slanted brows
	  mouth    "w" (default) "open" "o" "none"        nose  its size (0.4 of an eye), false = none
	  apart    1 = eyes 1.7 sizes from each other     look  x, y: where the light in the eye sits
	  blush    colour or false                        ink
]]
function Wool.face(make: Any, size: number, options: Any?): Any
	local Shape = make.Shape
	local o = options or {}
	local ink = o.ink or Wool.INK
	local out = Shape.new()
	local far = 0.85 * (o.apart or 1) * size
	for side = -1, 1, 2 do
		if o.nap then
			out:Add(
				Wool.line(
					Shape,
					{ { -size * 0.42, size * 0.08 }, { 0, -size * 0.2 }, { size * 0.42, size * 0.08 } },
					size * 0.1,
					ink
				),
				side * far,
				0,
				0
			)
		else
			out:Add(Wool.disc(Shape, size * 0.78, size, ink, 14), side * far, 0, 0)
			out:Add(
				Wool.disc(Shape, size * 0.32, size * 0.36, 0xFFFFFF, 8),
				side * far - size * 0.13,
				size * 0.22,
				size * 0.03
			)
			out:Add(
				Wool.disc(Shape, size * 0.15, size * 0.15, 0xFFFFFF, 6),
				side * far + size * 0.16,
				-size * 0.2,
				size * 0.03
			)
			if o.half then
				out:Add(
					Shape.box(Vector3.new(size * 0.95, size * 0.52, size * 0.08), { colour = o.half })
						:Calm(0.9)
						:Minor(),
					side * far,
					size * 0.32,
					size * 0.06
				)
			end
		end
		if o.angry then
			out:Add(
				Shape.box(Vector3.new(size * 0.95, size * 0.22, size * 0.1), { colour = ink })
					:Turn(0, 0, side * 22)
					:Calm(0.95)
					:Minor(),
				side * far,
				size * 0.6,
				size * 0.1
			)
		end
		if o.blush ~= false then
			out:Add(
				Wool.disc(Shape, size * 0.8, size * 0.5, o.blush or Wool.ROSE, 10),
				side * far * (o.cheek or 1.75),
				-size * 0.62,
				-size * 0.02
			)
		end
	end
	local y = -size * 0.42
	if o.nose ~= false then
		local nose = (o.nose or 0.42) * size
		out:Add(
			Shape.ball(Vector3.new(nose * 1.4, nose, nose * 0.8), 2):Paint(o.noseColour or Wool.PAD):Minor(),
			0,
			y,
			nose * 0.2
		)
		y -= nose * 0.6
	end
	local mouth = o.mouth or "w"
	if mouth == "w" then
		for side = -1, 1, 2 do
			out:Add(
				Wool.line(
					Shape,
					{ { 0, 0 }, { side * size * 0.2, -size * 0.2 }, { side * size * 0.46, -size * 0.04 } },
					size * 0.07,
					ink
				),
				0,
				y,
				0
			)
		end
	elseif mouth == "open" then
		out:Add(Wool.disc(Shape, size * 0.8, size * 0.8, ink, 12), 0, y - size * 0.4, 0)
		out:Add(Wool.disc(Shape, size * 0.5, size * 0.36, Wool.PAD, 9), 0, y - size * 0.58, size * 0.03)
	elseif mouth == "o" then
		out:Add(Wool.disc(Shape, size * 0.4, size * 0.48, ink, 10), 0, y - size * 0.32, 0)
	end
	return out:Minor()
end

-- Puts a flat thing on the front of a body, tilted like its skin.
function Wool.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local out = lift or 0.05
		into:Add(
			thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), math.deg(math.atan2(nx, nz)), 0),
			x + nx * out,
			y + ny * out,
			z + nz * out
		)
	end
	return into
end

-- The same, but the face lies on the skin like a sticker: for a small or strongly curved head.
function Wool.wrap(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local middle = body:Front(x, y)
	if middle then
		into:Add(thing:Move(x, y, 0):Warp(function(px, py, pz)
			return px, py, (body:Front(px, py) or middle) + pz + (lift or 0.05)
		end))
	end
	return into
end

-- No fur within `radius` of a face on the front (or of a belly, with a direction).
function Wool.bare(...: { number }): (number, number, number) -> boolean
	local spots = { ... }
	return function(x, y, z)
		for _, at in spots do
			if (x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (z - at[3]) ^ 2 < at[4] ^ 2 then
				return false
			end
		end
		return true
	end
end

-- A paw whose pads look at +z.
function Wool.paw(make: Any, size: number, colour: any): Any
	local Shape = make.Shape
	local paw = Shape.ball(Vector3.new(size, size, size * 0.8), 2, 2.4):Paint(colour)
	paw:Add(Wool.disc(Shape, size * 0.46, size * 0.38, Wool.PAD, 10), 0, -size * 0.12, size * 0.42)
	for i = -1, 1 do
		paw:Add(
			Wool.disc(Shape, size * 0.18, size * 0.22, Wool.PAD, 7):Turn(0, 0, i * -25),
			i * size * 0.23,
			size * (0.24 - 0.06 * math.abs(i)),
			size * 0.4
		)
	end
	return paw
end

function Wool.limb(Shape: Any, points: { { number } }, thick: any, colour: any, smooth: number?): Any
	return Shape.tube(points, thick, { sides = 6, smooth = smooth or 2, soft = 180, colour = colour })
end

-- A stuffed pillow, lying: corners pulled out, piping along the seam.
function Wool.pillow(
	Shape: Any,
	wide: number,
	high: number,
	deep: number,
	colour: any,
	piping: any?,
	detail: number?
): Any
	local body = Shape.ball(Vector3.new(wide, high, deep), detail or 4, 5):Paint(colour)
	local function pull(x: number, y: number, z: number): (number, number, number)
		local u, v = math.abs(x) / wide * 2, math.abs(z) / deep * 2
		local corner = math.clamp(u * v, 0, 1) ^ 2
		local edge = 1 - 0.13 * (1 - math.min(u, v) ^ 2) * math.max(u, v) ^ 4
		local out = edge * (1 + 0.1 * corner)
		return x * out, y * (1 - 0.6 * corner) * (1.12 - 0.35 * math.max(u, v) ^ 3), z * out
	end
	body:Warp(pull)
	if piping then
		local seam = {}
		for i = 1, 28 do
			local a = (i - 0.5) / 28 * 2 * math.pi
			local c, s = math.cos(a), math.sin(a)
			local long = (math.abs(c) ^ 5 + math.abs(s) ^ 5) ^ (1 / 5)
			local x, _, z = pull(c / long * wide / 2, 0, s / long * deep / 2)
			seam[i] = { x * 1.01, 0, z * 1.01 }
		end
		body:Add(
			Shape.tube(
				seam,
				math.min(wide, deep) * 0.022,
				{ closed = true, sides = 5, smooth = 1, soft = 180, colour = piping }
			):Minor()
		)
	end
	return body
end

-- Points on a circle, for closed tubes.
function Wool.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- Fur on the first shape; `bare` joins it without fur (faces, pads, limbs). One MeshPart.
function Wool.done(make: Any, fur: Any, options: Any, bare: Any?): Any
	local pieces = make.Craft.fluff(fur, options)
	if bare then
		pieces[1].shape:Add(bare)
	end
	return pieces
end

return Wool
