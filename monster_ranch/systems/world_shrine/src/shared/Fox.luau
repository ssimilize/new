--[[
	Fox: the face all foxes of Blossom Shrine have, from the one that fits into a sleeve to the one as long as a train.
	Snow white, red strokes as on a mask, eyes of gold that are always up to something. Faces +z. `Shape` comes from `make`.
]]

local Feast = require(script.Parent.Feast)
local Skin = require(script.Parent.Skin)

type Any = any

local Fox = {}

local cos, sin, pi = math.cos, math.sin, math.pi

-- Puts a flat thing on the front of a body, turned with its skin; soft < 1: it follows the skin only a part of the way.
function Fox.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?, soft: number?)
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local share, off = soft or 1, lift or 0.05
		thing:Turn(
			-math.deg(math.asin(math.clamp(ny, -1, 1))) * share,
			math.deg(math.atan2(nx, nz)) * share,
			0
		)
		into:Add(thing, x + nx * off, y + ny * off, z + nz * off)
	end
end

-- A stroke of a brush on the front of a body, through points { x, y }: thick where it begins, thin where it ends.
function Fox.stroke(
	Shape: Any,
	body: Any,
	points: { { number } },
	thick: number,
	colour: any,
	into: Any,
	fine: number?
)
	local list = {}
	for _, p in points do
		local z, nx, ny, nz = body:Front(p[1], p[2])
		if z then
			table.insert(list, { p[1] + nx * thick * 0.12, p[2] + ny * thick * 0.12, z + nz * thick * 0.12 })
		end
	end
	if #list > 1 then
		into:Add(Shape.tube(list, function(share)
			return thick * (0.22 + 0.78 * (1 - share) ^ 0.6 * math.min(1, share * 7 + 0.35))
		end, { sides = 4, smooth = fine or 2, colour = colour, soft = 180 })
			:Calm(0.92)
			:Minor())
	end
end

-- An almond: the outline of an eye, `w` wide, its outer corner (to +x) drawn up.
local function almond(w: number, h: number, up: number): { { number } }
	return {
		{ -w * 0.5, -h * 0.12 },
		{ -w * 0.22, -h * 0.46 },
		{ w * 0.14, -h * 0.44 },
		{ w * 0.42, -h * 0.08 + up * 0.6 },
		{ w * 0.56, h * 0.3 + up },
		{ w * 0.24, h * 0.5 + up * 0.4 },
		{ -w * 0.12, h * 0.46 },
		{ -w * 0.4, h * 0.18 },
	}
end

-- An open eye that faces +z, for the right side (+x); its mirror image for the other. A dark almond, gold in it, a slit.
function Fox.eye(Shape: Any, w: number, side: number, options: any?): Any
	local o = options or {}
	local h = w * (o.high or 0.86)
	local out = Shape.new()
	local function layer(scale: number, z: number, colour: any, puff: number)
		local list = {}
		for i, p in almond(w, h, h * 0.16) do
			list[i] = { p[1] * scale * side, p[2] * scale }
		end
		if side < 0 then -- counter-clockwise again
			local turned = {}
			for i = #list, 1, -1 do
				table.insert(turned, list[i])
			end
			list = turned
		end
		out:Add(Feast.leaf(Shape, Shape.Outline.smooth(list, o.fine or 2), colour, w * puff), 0, 0, z * w)
	end
	layer(1.24, -0.05, Feast.INK, 0.02)
	layer(0.98, 0, Feast.GOLD, 0.1)
	out:Split(function(x, y, z)
		return if z > w * 0.02 then y - h * 0.12 else -1
	end, 0xFF9A2E)
	local look = o.look or { 0, 0 }
	local x, y = look[1] * w * 0.12, h * 0.02 + look[2] * h * 0.12
	out:Add(Feast.disc(Shape, w * 0.36, h * 0.84, Feast.INK, 12), x, y, w * 0.17)
	out:Add(Feast.disc(Shape, w * 0.17, h * 0.24, 0xFFFFFF, 8), x - w * 0.1, y + h * 0.2, w * 0.2)
	out:Add(Feast.disc(Shape, w * 0.08, h * 0.11, 0xFFFFFF, 6), x + w * 0.09, y - h * 0.2, w * 0.2)
	return out:Calm(0.9):Minor()
end

-- A lock of fur from the origin up to y = long, bent to +z at its tip, flat across z.
function Fox.lock(Shape: Any, long: number, thick: number, bend: number?, colour: any?): Any
	return Shape.lathe({
		{ 0, -thick * 0.8 },
		{ thick * 0.8, -thick * 0.4 },
		{ thick, long * 0.18 },
		{ thick * 0.74, long * 0.5 },
		{ thick * 0.34, long * 0.8 },
		{ 0, long },
	}, { sides = 5, smooth = 1, colour = colour or Feast.SNOW, soft = 180 })
		:Scale(1, 1, 0.55)
		:Bend(bend or 40, 0)
end

--[[
	Fur as a brush draws it: a flat cushion with tongues, its root along y at x = 0, its tongues to +x and bent up. `tips` is
	a list of { x, y } from the top one to the lowest; between two of them the outline goes back to `deep` (a share of x).
]]
function Fox.fur(Shape: Any, root: number, tips: { { number } }, options: any?): Any
	local o = options or {}
	local deep = o.deep or 0.52
	local list = { { 0, root }, { 0, -root } }
	for i = #tips, 1, -1 do
		local tip, above = tips[i], tips[i - 1]
		-- A tongue is fat below and hollow above, so it looks blown upwards.
		table.insert(list, { tip[1] * 0.6, tip[2] - (tip.fat or 1.5) * 1.15 })
		table.insert(list, { tip[1], tip[2] })
		if above then
			table.insert(list, { math.min(tip[1], above[1]) * deep, (tip[2] * 0.55 + above[2] * 0.45) })
		else
			table.insert(list, { tip[1] * 0.46, root * 0.8 + (tip[2] - root) * 0.1 })
		end
	end
	return Shape.slab(Shape.Outline.smooth(list, o.fine or 2), (o.thick or 1) * 0.7, {
		puff = o.thick or 1,
		rings = 1,
		colour = o.colour or Feast.SNOW,
		soft = 100,
	})
end

--[[
	The volume of white fur, by paint: what looks down lies in lilac, what looks far down in violet. A white thing in this
	light has no shade of its own (the first fox was a paper cut-out from the side).
]]
Fox.LILAC, Fox.VIOLET = 0xC3AEF0, 0x8F79D2
function Fox.tone(Shape: Any, body: Any, level: number?, deep: (number | boolean)?): Any
	local first, second = level or 0.08, if deep == nil then 0.62 else deep
	local function paint(to: number)
		return function(_, _, _, _, _, _, colour)
			if colour == Feast.SNOW or colour == Fox.LILAC then
				return to
			end
			return Shape.Colour.dark(colour, 0.16)
		end
	end
	body:Split(function(x, y, z, nx, ny, nz)
		return -ny - nz * 0.18 - first + 0.12 * math.noise(x * 0.2, y * 0.2 + 3, z * 0.2)
	end, paint(Fox.LILAC))
	if type(second) == "number" then
		body:Split(function(x, _, z, _, ny)
			return -ny - second + 0.12 * math.noise(x * 0.17, 7, z * 0.17)
		end, paint(Fox.VIOLET))
	end
	return body
end

-- The skin of a head, before fur, ears and paint.
function Fox.field(s: number): any
	return Skin.field({
		{ 0, 2 * s, -2.6 * s, 9.3 * s },
		-- cheeks, wide and low: a fox is a triangle from the front
		{ -5.4 * s, -1.8 * s, 0.2 * s, 6 * s },
		{ 5.4 * s, -1.8 * s, 0.2 * s, 6 * s },
		-- muzzle: short and soft, a step under the forehead, its tip turned up a little
		{ 0, -2.7 * s, 4.6 * s, 5.2 * s, 0, -2.9 * s, 10.6 * s, 3 * s },
		-- brows
		{ -3.8 * s, 4.5 * s, 3.4 * s, 2.7 * s },
		{ 3.8 * s, 4.5 * s, 3.4 * s, 2.7 * s },
		-- chin
		{ 0, -5.6 * s, 7.4 * s, 2.2 * s },
	}, 1.15 * s)
end

--[[
	A head, `s` = 1: 24 wide, 20 high without its ears, its nose 17 before the origin, which lies in the middle of the skull.
	-> the body for the craft, a shape with everything drawn on it (added after the craft), the field of its skin (Skin.smooth
	after the craft).
	o.small = a head for a small fox: a third of the triangles. o.detail, o.fine, o.eyes = "open" | "shut", o.ears (length), o.look = { x, y }
]]
function Fox.head(Shape: Any, s: number, options: any?): (Any, Any, any)
	local o = options or {}
	local field = Fox.field(s)
	local head = Skin.make(Shape, field, {
		detail = o.detail or (if o.small then 3 else 4),
		centre = { 0, -1 * s, 2.5 * s },
		reach = 34 * s,
		fine = if o.small then nil else (o.fine or 3.7) * s,
		near = (if o.small then 0.6 else 0.25) * s,
		colour = Feast.SNOW,
	})
	local skin = head:Clone()
	local marks = Shape.new()

	-- Cheeks that end in fur: three soft tongues on each side, swept back as by wind.
	for side = -1, 1, 2 do
		local ruff = Fox.fur(Shape, 5.2 * s, {
			{ 9.4 * s, 6.4 * s, fat = 1.8 * s },
			{ 13.6 * s, 0.6 * s, fat = 2.2 * s },
			{ 9.6 * s, -4.6 * s, fat = 1.8 * s },
		}, { thick = 2.2 * s, fine = if o.small then 1 else 2 }):Turn(0, 50, 0)
		ruff:Split(function(x, y)
			return -y - 1.2 * s + 0.12 * math.abs(x)
		end, Fox.LILAC)
		if side < 0 then
			ruff:Mirror("x")
		end
		head:Add(ruff, side * 6.8 * s, -1.6 * s, -1.6 * s)
	end

	-- Ears as high as the head, red inside, with fur in front of the red.
	local long = (o.ears or 18) * s
	local wide = long * 0.56
	for side = -1, 1, 2 do
		local outline = Shape.Outline.smooth({
			{ -wide * 0.42, -long * 0.06 },
			{ wide * 0.46, -long * 0.06 },
			{ wide * 0.54, long * 0.26 },
			{ wide * 0.34, long * 0.68 },
			{ wide * 0.02, long },
			{ -wide * 0.14, long * 0.9 },
			{ -wide * 0.42, long * 0.42 },
		}, 2)
		local ear = Shape.slab(outline, 1 * s, { puff = 1.5 * s, rings = 1, colour = Feast.SNOW, soft = 80 })
		ear:Split(function(x, y)
			return y - long * 0.76 + x * 0.25
		end, Feast.NIGHT)
		local inner = Feast.leaf(
			Shape,
			Shape.Outline.smooth({
				{ -wide * 0.24, long * 0.04 },
				{ wide * 0.3, long * 0.04 },
				{ wide * 0.36, long * 0.28 },
				{ wide * 0.2, long * 0.58 },
				{ wide * 0.02, long * 0.74 },
				{ -wide * 0.22, long * 0.42 },
			}, 1),
			Feast.LACQUER,
			0.5 * s
		)
		-- Painted: dark at the root, one light brush along the rim.
		inner:Split(function(x, y)
			return long * 0.36 - y - x * 0.5 + 0.02 * long * sin(x * 2 / s)
		end, Feast.WINE)
		inner:Split(function(x, y)
			return x - wide * (0.27 - 0.42 * math.max(0, y / long - 0.3)) + 0.04 * wide
		end, 0xFF8A7A)
		local tufts = Shape.new() -- what stands before the red has no ink
		tufts:Add(inner, 0, 0, 2.15 * s)
		for k = -1, if o.small then -2 else 1 do
			tufts:Add(
				Fox.lock(Shape, long * (0.4 - 0.07 * math.abs(k)), 1.35 * s, 16)
					:Turn(4, 0, -k * 20 - 3)
					:Minor(),
				(k * 0.2 + 0.04) * wide,
				0.2 * s,
				2.5 * s
			)
		end
		if side > 0 then
			ear:Mirror("x")
			tufts:Mirror("x")
		end
		head:Add(ear:Turn(-10, side * 24, -side * 17), side * 6 * s, 8.2 * s, -2.2 * s)
		marks:Add(tufts:Turn(-10, side * 24, -side * 17), side * 6 * s, 8.2 * s, -2.2 * s)
	end
	-- A tuft on the forehead between them, red as a flame.
	for k = -1, if o.small then -2 else 1 do
		head:Add(
			Fox.lock(Shape, (6.5 - 1.6 * math.abs(k)) * s, 1.7 * s, 60, Feast.LACQUER)
				:Turn(0, 180, 0)
				:Turn(-28, 0, -k * 26),
			k * 1.7 * s,
			10 * s,
			-1.6 * s
		)
	end

	Fox.tone(Shape, head, 0.2, if o.small then false else 0.7)

	-- What is painted on the mask.
	local fine = if o.small then 1 else 2
	local red = Feast.LACQUER
	local flame = Feast.leaf(
		Shape,
		Shape.Outline.smooth({
			{ 0, -2.4 * s },
			{ 1.15 * s, -0.5 * s },
			{ 0.5 * s, 0.9 * s },
			{ 0, 2.8 * s },
			{ -0.5 * s, 0.9 * s },
			{ -1.15 * s, -0.5 * s },
		}, 2),
		red
	)
	Fox.on(skin, flame:Minor(), 0, 6.6 * s, marks, 0.12 * s)
	for side = -1, 1, 2 do
		if not o.small then
			Fox.stroke(Shape, skin, {
				{ side * 2 * s, 5 * s },
				{ side * 3.2 * s, 7 * s },
				{ side * 5.4 * s, 8 * s },
			}, 0.62 * s, red, marks)
		end
		for k = 0, 2 do
			Fox.stroke(Shape, skin, {
				{ side * (10.4 - k * 0.8) * s, (-1.2 - k * 1.9) * s },
				{ side * (8.8 - k * 0.7) * s, (-2.4 - k * 1.7) * s },
				{ side * (6.9 - k * 0.7) * s, (-3 - k * 1.5) * s },
			}, 0.56 * s, red, marks, fine)
		end
		local ex, ey = side * 5.3 * s, 1.5 * s
		if o.eyes == "shut" then
			Fox.stroke(Shape, skin, {
				{ ex + side * 4 * s, ey + 0.5 * s },
				{ ex + side * 1.4 * s, ey - 1.5 * s },
				{ ex - side * 1.2 * s, ey - 1.7 * s },
				{ ex - side * 3 * s, ey - 0.2 * s },
			}, 0.9 * s, Feast.INK, marks, fine)
			Fox.stroke(Shape, skin, {
				{ ex + side * 1.8 * s, ey - 2.7 * s },
				{ ex + side * 3.6 * s, ey - 1.5 * s },
				{ ex + side * 5.2 * s, ey + 1 * s },
			}, 0.5 * s, red, marks, fine)
		else
			local eye =
				Fox.eye(Shape, 5.9 * s, side, { look = o.look, high = 0.76, fine = if o.small then 1 else 2 })
					:Turn(0, 0, side * 16)
			Fox.on(skin, eye, ex, ey, marks, 0.3 * s, 0.88)
			-- Under the lid: a red stroke that runs out to the side.
			Fox.stroke(Shape, skin, {
				{ ex + side * 1 * s, ey - 3.2 * s },
				{ ex + side * 3.6 * s, ey - 1.6 * s },
				{ ex + side * 5.6 * s, ey + 2.4 * s },
			}, 0.55 * s, red, marks, fine)
		end
	end
	-- Nose, and the smile of somebody who has eaten the offerings.
	local tip = skin:Front(0, -2.6 * s) or 13.5 * s
	marks:Add(
		Shape.ball(Vector3.new(3.4, 2.5, 2.2) * s, if o.small then 2 else 3, 2.3)
			:Paint(Feast.INK)
			:Calm(0.7)
			:Minor(),
		0,
		-1.5 * s,
		tip - 0.2 * s
	)
	marks:Add(Feast.disc(Shape, 1.2 * s, 0.7 * s, 0xFFFFFF, 7):Minor(), -0.6 * s, -0.8 * s, tip + 0.86 * s)
	for side = -1, 1, 2 do
		Fox.stroke(Shape, skin, {
			{ 0, -4.1 * s },
			{ side * 0.8 * s, -5 * s },
			{ side * 2.2 * s, -5.1 * s },
			{ side * 3.6 * s, -4.2 * s },
			{ side * 4.8 * s, -2.7 * s },
		}, 0.44 * s, Feast.INK, marks, fine)
		Fox.on(
			skin,
			Shape.slab({ { -0.6 * s, 0 }, { 0, -1.7 * s }, { 0.6 * s, 0 } }, 0.4 * s, { colour = 0xFFFFFF })
				:Calm(0.95)
				:Minor(),
			side * 2.3 * s,
			-5 * s,
			marks,
			0.12 * s,
			0.6
		)
	end
	return head, marks, field
end

-- What shuts the eyes of a head of the same size: two lids with a line that smiles. Goes where the head is.
function Fox.lids(Shape: Any, s: number): Any
	local out = Shape.new()
	local skin =
		Skin.make(Shape, Fox.field(s), { detail = 4, centre = { 0, -1 * s, 2.5 * s }, reach = 34 * s })
	for side = -1, 1, 2 do
		local lid = Shape.new()
		lid:Add(Feast.leaf(
			Shape,
			Shape.Outline.smooth({
				{ -4 * s, 0 },
				{ -2 * s, -3 * s },
				{ 2 * s, -3 * s },
				{ 4.4 * s, 0.6 * s },
				{ 3 * s, 3.6 * s },
				{ -2 * s, 3.4 * s },
			}, 2),
			Feast.SNOW,
			1.1 * s
		))
		lid:Add(
			Feast.line(Shape, {
				{ -3.2 * s, -1 * s },
				{ -1.2 * s, 1 * s },
				{ 1.4 * s, 1.1 * s },
				{ 3.8 * s, -0.4 * s },
			}, 0.62 * s),
			0,
			0,
			1.15 * s
		)
		if side < 0 then
			lid:Mirror("x")
		end
		Fox.on(skin, lid:Turn(0, 0, side * 10), side * 5.3 * s, 1.5 * s, out, 0.9 * s, 0.88)
	end
	return out:Calm(0.85):Plain("ball")
end

return Fox
