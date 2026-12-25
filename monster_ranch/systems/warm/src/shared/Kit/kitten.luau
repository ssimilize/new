--[[
	The small cold kitten (client/Kitten puts her together). Her fur is painted in light and shade only, cool and pale: its colour comes from outside
	(part.Color), grey, rose, gold. Whatever keeps its own colour is a piece of its own: eyes, nose, the inside of her ears, the beans under her paws.
	Units and origins: shared/Form. Head: its middle. Ears: their foot. Arm: her shoulder, hanging down -y. Paw: the wrist, toes +z.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Form = require(script.Parent.Parent.Form) :: any
local Skin = require(Systems.Dusk.Skin) :: any
local Wood = require(Systems.Dusk.Wood) :: any

local FUR, PALE, STRIPE = 0xBFC2CE, 0xFFFFFF, 0x83869A
local SHADE, INK, PINK = 0x97869A, 0x2B2240, 0xFF93A6
local GOLDEN = math.pi * (3 - math.sqrt(5))

local clamp, sin, cos, sqrt, abs = math.clamp, math.sin, math.cos, math.sqrt, math.abs

-- Light from the upper front left, soft: what looks down is in the shade, and her colour goes over all of it.
local function lit(shape: any, deep: number?): any
	local Colour = shape.Colour
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.35 + ny * 0.7 + nz * 0.5
		return Colour.mix(old, SHADE, clamp(0.4 - light * 0.62, 0, 1) * (deep or 0.62))
	end)
	return shape:Calm(0.55)
end

-- Places all over a skin, seen from `centre`: { { x, y, z } }.
local function spots(field: any, centre: { number }, reach: number, count: number): { { number } }
	local list = {}
	for n = 0, count - 1 do
		local y = 1 - 2 * (n + 0.5) / count
		local r = sqrt(1 - y * y)
		local dx, dy, dz = cos(n * GOLDEN) * r, y, sin(n * GOLDEN) * r
		local far = reach
		for _ = 1, 40 do
			local d = field(centre[1] + dx * far, centre[2] + dy * far, centre[3] + dz * far)
			far -= d * 0.9
			if abs(d) < 0.02 then
				break
			end
		end
		list[n + 1] = { centre[1] + dx * far, centre[2] + dy * far, centre[3] + dz * far }
	end
	return list
end

-- Locks that stand up from the skin and lie down along `way`: soft leaves, bent, lit as the skin under them is, so that one sees a
-- fluffy outline and no thorns on her.
local function locks(Shape: any, field: any, places: { { number } }, options: any): any
	local out = Shape.new()
	out.u, out.v, out.w = {}, {}, {}
	local long, wide = options.long, options.wide
	for n, place in places do
		local x, py, z = place[1], place[2], place[3]
		local size = if options.where then options.where(x, py, z) else 1
		if size <= 0 then
			continue
		end
		local e = 0.3
		local N = Vector3.new(
			field(x + e, py, z) - field(x - e, py, z),
			field(x, py + e, z) - field(x, py - e, z),
			field(x, py, z + e) - field(x, py, z - e)
		).Unit
		local wx, wy, wz = options.way(x, py, z)
		local W = Vector3.new(wx, wy, wz).Unit + Vector3.new(sin(n * 2.4), sin(n * 1.7), cos(n * 3.1)) * 0.22
		W -= N * W:Dot(N)
		W = if W.Magnitude < 1e-3 then N:Cross(Vector3.xAxis).Unit else W.Unit
		local side = W:Cross(N).Unit
		local at = Vector3.new(x, py, z) - N * 0.6
		local l, b = long * size * (0.8 + 0.4 * sin(n * 5.1) ^ 2), wide * size
		local colour = options.colour(x, py, z)
		local tip = Shape.Colour.mix(colour, PALE, 0.05)
		-- across it is bowed, along it bends away from her and back again
		local rows = { { 0, 0, 0.9 }, { 0.34, 0.2, 1 }, { 0.72, 0.3, 0.66 } }
		local first = #out.x
		local points = {}
		local function put(p: Vector3)
			table.insert(points, p)
			local i = out:Vertex(p.X, p.Y, p.Z)
			out.u[i], out.v[i], out.w[i] = N.X, N.Y, N.Z
		end
		for _, row in rows do
			local middle = at + W * l * row[1] + N * l * row[2]
			put(middle - side * b * row[3])
			put(middle + N * b * 0.3 * row[3])
			put(middle + side * b * row[3])
		end
		put(at + W * l + N * l * 0.3)
		local function tri(i, j, k, paint)
			if (points[j] - points[i]):Cross(points[k] - points[i]):Dot(N) < 0 then
				j, k = k, j
			end
			out:Triangle(first + i, first + j, first + k, paint, -1, 0)
		end
		for row = 0, 1 do
			local a = row * 3
			local paint = if row == 0 then colour else tip
			for i = 1, 2 do
				tri(a + i, a + i + 1, a + i + 4, paint)
				tri(a + i, a + i + 4, a + i + 3, paint)
			end
		end
		tri(7, 8, 10, tip)
		tri(8, 9, 10, tip)
	end
	return out
end

-- Darker stripes, soft at their edges, as every kitten of the street has them.
local function band(v: number, wide: number): number
	return clamp((cos(v * 2 * math.pi) - 1 + wide * 2) / (wide * 1.7), 0, 1)
end

-- ─── Head ───────────────────────────────────────────────────────────────────────────

local function headColour(Shape: any): any
	local mix = Shape.Colour.mix
	return function(x: number, y: number, z: number): number
		local colour = FUR
		-- an M on her brow, running back over her crown
		if y > 7 then
			local wave = band(x / 11 + 0.5, 0.3) * clamp((y - 9) / 5, 0, 1) * clamp((13 - abs(x)) / 4, 0, 1)
			colour = mix(colour, STRIPE, wave * 0.85)
		end
		-- two on each cheek
		if abs(x) > 17 then
			local cheek = band((y + 0.12 * z) / 8, 0.22)
				* clamp((abs(x) - 18) / 5, 0, 1)
				* clamp((6 - y) / 4, 0, 1)
				* clamp((14 - z) / 6, 0, 1)
			colour = mix(colour, STRIPE, cheek * 0.8)
		end
		-- muzzle, chin and a drop between her eyes are pale
		local pale = clamp(1.6 - sqrt((x / 10) ^ 2 + ((y + 11.5) / 8.5) ^ 2), 0, 1) * clamp((z - 6) / 6, 0, 1)
		local drop = clamp(1.4 - sqrt((x / 3.6) ^ 2 + ((y + 1) / 9) ^ 2), 0, 1) * clamp((z - 8) / 5, 0, 1)
		return mix(colour, PALE, math.max(pale, drop * 0.8))
	end
end

local function skull(Shape: any, detail: number): any
	return Skin.make(Shape, Form.head, { detail = detail, centre = { 0, -1, 0 }, reach = 34, colour = FUR })
end

local function head(make)
	local Shape = make.Shape
	local colour = headColour(Shape)
	local out = skull(Shape, 15)
	out:Paint(function(x, y, z)
		return colour(x, y, z)
	end)
	out:Add(locks(Shape, Form.head, spots(Form.head, { 0, -1, 0 }, 34, 330), {
		long = 6.4,
		wide = 2.5,
		colour = colour,
		way = function(x, y, z)
			-- away from her nose, over cheeks and crown to the back, and down at the sides
			return x * 0.05, 0.25 - abs(x) * 0.045 + (if y > 14 then 0.2 else 0), -1
		end,
		where = function(x, y, z)
			if z > 9 and y < 13 and abs(x) < 23 then
				return 0 -- her face is free
			end
			-- only where fur stands up: the cheeks, a parting on her crown, the nape
			local cheek = clamp((abs(x) - 18) / 6, 0, 1) * clamp((4 - y) / 7, 0, 1)
			local crown = clamp(1.3 - abs(x) / 7, 0, 1) * clamp((y - 15) / 5, 0, 1)
			local nape = clamp((-8 - y) / 5, 0, 1) * clamp((4 - z) / 6, 0, 1)
			local most = math.max(cheek * 1.5, crown, nape * 1.1)
			return if most < 0.35 then 0 else most
		end,
	}))
	return Wood.with(make, lit(out))
end

-- Three curls that fall over her brow: whoever is on her head stands among such ones.
local function curl(make)
	local Shape = make.Shape
	local out = Shape.new()
	for k = -1, 1 do
		out:Add(Shape.tube({
			{ k * 1.6, -2, -3 },
			{ k * 3.2, 4.4, -1 },
			{ k * 4.6, 6.4, 3.4 },
			{ k * 4.8, 4.8, 6.6 },
			{ k * 4, 3.4, 6.4 },
		}, function(t)
			return 1.9 * (1 - t) ^ 0.6 + 0.12
		end, { sides = 9, smooth = 3, colour = if k == 0 then PALE else FUR }))
	end
	return Wood.with(make, lit(out, 0.5))
end

local function earOutline(Shape: any, k: number): any
	return Shape.Outline.smooth({
		{ -10.5 * k, -3 },
		{ 10.5 * k, -3 },
		{ 10 * k, 6 * k },
		{ 7 * k, 14.4 * k },
		{ 2.6 * k, 20.6 * k },
		{ -2.6 * k, 20.6 * k },
		{ -7 * k, 14.4 * k },
		{ -10 * k, 6 * k },
	}, 3)
end

local function ear(make)
	local Shape = make.Shape
	local out = Shape.slab(earOutline(Shape, 1), 5.4, { puff = 2.2, rings = 3, colour = FUR })
	out:Paint(function(_, y, z, _, _, _, old)
		return Shape.Colour.mix(old, STRIPE, clamp((y - 10) / 12, 0, 1) * (if z < 0 then 0.9 else 0.5))
	end)
	-- the brush at its tip
	for k = -1, 1 do
		out:Add(Shape.tube({ { k * 1, 18.5, 0 }, { k * 1.8, 22, 0.6 }, { k * 2.3, 24, 1.8 } }, function(t)
			return 1.6 * (1 - t) ^ 0.7 + 0.1
		end, { sides = 7, smooth = 2, colour = STRIPE }))
	end
	-- wool that comes out at its foot
	for k = -2, 2 do
		out:Add(
			Shape.tube({ { k * 2.4, -2, 1.5 }, { k * 3, 4, 4.4 }, { k * 3.7, 8 - abs(k), 4.2 } }, function(t)
				return 1.8 * (1 - t) ^ 0.7 + 0.1
			end, { sides = 7, smooth = 2, colour = PALE })
		)
	end
	return Wood.with(make, lit(out, 0.5))
end

local function earIn(make)
	local Shape = make.Shape
	local out = Shape.slab(earOutline(Shape, 0.68), 1.2, { puff = 1.1, rings = 3, colour = PINK })
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xE4637F, 0xFFB3BC, clamp(y / 15, 0, 1))
	end)
	return Wood.with(make, out:Move(0, 0.8, 4.3):Calm(0.8))
end

-- ─── What lies on her face ──────────────────────────────────────────────────────────

-- Laid over her eyes: fn(side) -> a flat drawing.
local function look(draw: any, lift: number)
	return function(make)
		local Shape = make.Shape
		local body = skull(Shape, 10)
		local out = Shape.new()
		for side = -1, 1, 2 do
			Wood.on(body, draw(Shape, side), side * Form.EYE.x, Form.EYE.y, out, lift)
		end
		return Wood.with(make, out:Plain("ball"))
	end
end

-- Wet and deep: ink around, an iris like a lake at dusk with light falling through from above, a great pupil, three lights.
local function eye(
	Shape: any,
	wide: number,
	tall: number,
	pupil: number,
	colours: { number },
	lights: any
): any
	local function dome(w: number, h: number, deep: number): any
		return Shape.lathe({
			{ 0.5, -0.8, true },
			{ 0.49, 0.1 },
			{ 0.44, 0.45 },
			{ 0.35, 0.75 },
			{ 0.22, 0.94 },
			{ 0, 1 },
		}, { sides = 30, colour = INK, open = true })
			:Outward()
			:Turn(90, 0, 0)
			:Scale(w, h, deep)
	end
	local out = dome(wide, tall, 2.6)
	local mix = Shape.Colour.mix
	out:Paint(function(x, y)
		local far = sqrt((x / wide) ^ 2 + (y / tall) ^ 2) * 2
		if far > 0.91 then
			return INK
		end
		local low = clamp(0.5 - y / tall * 1.2, 0, 1)
		local colour = mix(colours[1], colours[2], low)
		return mix(colour, INK, clamp((far - 0.74) * 4, 0, 0.7))
	end)
	-- pupil and lights lie on the dome: caps of the same curve, a little further out
	local function on(w: number, h: number, x: number, y: number, up: number, colour: any, points: number)
		local cap = Shape.new()
		local middle = cap:Vertex(0, 0, 0)
		local RINGS = 5
		for ring = 1, RINGS do
			for i = 0, points - 1 do
				local a = i / points * 2 * math.pi
				cap:Vertex(cos(a) * w / 2 * ring / RINGS, sin(a) * h / 2 * ring / RINGS, 0)
			end
		end
		local paint = Shape.Colour.of(colour)
		for i = 0, points - 1 do
			local j = (i + 1) % points
			cap:Triangle(middle, middle + 1 + i, middle + 1 + j, paint, -1, 0)
			for ring = 1, RINGS - 1 do
				local a, b = middle + 1 + (ring - 1) * points, middle + 1 + ring * points
				cap:Triangle(a + i, b + i, b + j, paint, -1, 0)
				cap:Triangle(a + i, b + j, a + j, paint, -1, 0)
			end
		end
		cap:Warp(function(px, py)
			local far = clamp(sqrt(((px + x) / wide) ^ 2 + ((py + y) / tall) ^ 2), 0, 0.5)
			-- the profile of the dome
			local last, high = { 0, 1 }, 0
			for _, one in { { 0.22, 0.94 }, { 0.35, 0.75 }, { 0.44, 0.45 }, { 0.49, 0.1 }, { 0.5, -0.8 } } do
				if far <= one[1] then
					high = last[2] + (one[2] - last[2]) * (far - last[1]) / (one[1] - last[1])
					break
				end
				last = one
			end
			return px, py, 2.6 * high
		end)
		out:Add(cap, x, y, up)
	end
	on(wide * pupil, tall * pupil * 1.06, 0, tall * 0.02, 0.22, INK, 26)
	for _, one in lights do
		on(one[3] * wide, one[3] * tall * 1.05, one[1] * wide, one[2] * tall, 0.36, one[4] or 0xFFFFFF, 14)
	end
	return out:Calm(0.95)
end

local LAKE, DAWN = { 0x3E4C9C, 0x8FE3F2 }, { 0x7A3FA0, 0xFFC869 }

-- A lid as thick as fur over the upper part of the eye: down at the outer end is sad, down at the inner end is cross.
local function brow(Shape: any, wide: number, y: number, slope: number, thick: number): any
	local points = {}
	for i = 0, 8 do
		local t = i / 8 * 2 - 1
		points[i + 1] = { t * wide * 0.56, y + slope * t - 2.6 * t * t, 1.9 - 1.5 * t * t }
	end
	return Shape.tube(points, function(t)
		return thick * (0.55 + 0.45 * sin(t * math.pi))
	end, { sides = 8, smooth = 1, colour = INK }):Calm(0.95)
end

local sad = look(function(Shape, side)
	local w, h = Form.EYE.wide, Form.EYE.tall
	local out = eye(Shape, w, h, 0.6, LAKE, {
		{ -0.17, 0.2, 0.3 },
		{ 0.18, -0.2, 0.17 },
		{ -0.05, -0.34, 0.1, 0xC9F6FF },
	})
	out:Add(brow(Shape, w, h * 0.47, -side * 3, 1))
	return out
end, 0.4)

-- She has seen something nobody has ever seen: no lid, a small ring of iris, and stars in it.
local big = look(function(Shape)
	return eye(Shape, Form.EYE.wide * 1.08, Form.EYE.tall * 1.08, 0.74, LAKE, {
		{ -0.16, 0.19, 0.36 },
		{ 0.19, -0.17, 0.2 },
		{ 0.2, 0.2, 0.1 },
		{ -0.17, -0.24, 0.1, 0xC9F6FF },
	})
end, 0.4)

local glad = look(function(Shape)
	return eye(Shape, Form.EYE.wide, Form.EYE.tall, 0.62, DAWN, {
		{ -0.17, 0.2, 0.3 },
		{ 0.18, -0.2, 0.17 },
		{ 0.2, 0.21, 0.08, 0xFFF3C4 },
	})
end, 0.4)

-- A bow in fur: asleep it hangs, laughing it stands.
local function lids(up: number)
	return look(function(Shape)
		local w = Form.EYE.wide
		local points = {}
		for i = 0, 10 do
			local t = i / 10 * 2 - 1
			points[i + 1] = { t * w * 0.46, up * (3.4 - 5.6 * t * t), 0.9 - 0.7 * t * t }
		end
		local out = Shape.tube(points, function(t)
			return 0.5 + 0.55 * sin(t * math.pi)
		end, { sides = 8, smooth = 1, colour = INK })
		-- lashes at the outer end
		for _, x in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { x * w * 0.45, up * -1.9, 0.3 }, { x * w * 0.56, up * -2.4 + 0.6, 0.6 } },
					0.45,
					{
						sides = 6,
						colour = INK,
					}
				)
			)
		end
		return out:Calm(0.95)
	end, 0.35)
end

-- Nose, cheeks, whiskers: always there.
local function face(make)
	local Shape = make.Shape
	local body = skull(Shape, 12)
	local out = Shape.new()
	local nose = Shape.slab(Wood.round({ { -2.5, 1.2 }, { 2.5, 1.2 }, { 0, -1.8 } }, 1, 3), 1.5, {
		puff = 0.8,
		rings = 2,
		colour = 0xF0728C,
	})
	Wood.on(body, Wood.lit(nose, { deep = 0.35 }), 0, -5.6, out, 0.9)
	for side = -1, 1, 2 do
		local blush = Wood.disc(Shape, 7, 4, 0xFFA3A8, 18)
		Wood.on(body, blush, side * 19.6, -9.2, out, 0.75)
		for k = -1, 1 do
			out:Add(Shape.tube({
				{ side * 8, -10.4 + k * 1.3, 18 },
				{ side * 17, -10.2 + k * 3, 20 },
				{ side * 27, -12 + k * 5, 15.5 },
			}, function(t)
				return 0.32 - 0.24 * t
			end, { sides = 5, smooth = 3, colour = 0xFFFFFF }):Calm(0.9))
		end
	end
	return Wood.with(make, out)
end

-- Her mouth: a small w that trembles, or wide open.
local function mouth(open: boolean)
	return function(make)
		local Shape = make.Shape
		local body = skull(Shape, 12)
		local out = Shape.new()
		if open then
			local hole = Wood.bowl(Shape, 8.4, 7, 0x8A1F45, 26)
			hole:Add(Wood.bowl(Shape, 5.2, 3.8, 0xFF8294, 16):Turn(0, 0, 180), 0, -6, 0.2)
			hole:Move(0, 3, 0)
			Wood.on(body, hole, 0, -12.6, out, 1)
		end
		for side = -1, 1, 2 do
			local bow = {}
			for i = 0, 6 do
				local a = math.pi * (1 + i / 6)
				local x, y = side * 2.3 + cos(a) * 2.3, -9 + sin(a) * 1.9
				bow[i + 1] = { x, y, (body:Front(x, y) or 20) + 0.15 }
			end
			out:Add(Shape.tube(bow, 0.42, { sides = 5, smooth = 1, colour = 0x5C3350 }):Calm(0.9))
		end
		return Wood.with(make, out)
	end
end

-- ─── Body, arms, tail ───────────────────────────────────────────────────────────────

local function bodyColour(Shape: any): any
	local mix = Shape.Colour.mix
	return function(x: number, y: number, z: number): number
		local back = clamp((2 - z) / 8, 0, 1)
		local colour = mix(FUR, STRIPE, band(y / 9.5 + 0.1 * sin(x * 0.3), 0.3) * back * 0.85)
		-- a bib, and toes she has dipped into milk
		local bib = clamp(1.7 - sqrt((x / 9) ^ 2 + ((y - 32) / 15) ^ 2), 0, 1) * clamp((z - 4) / 4, 0, 1)
		local toes = clamp((z - 15) / 4, 0, 1) * clamp((9 - y) / 3, 0, 1)
		return mix(colour, PALE, math.max(bib, toes))
	end
end

local function body(make)
	local Shape = make.Shape
	local colour = bodyColour(Shape)
	local out = Skin.make(Shape, Form.body, { detail = 14, centre = { 0, 17, 0 }, reach = 46, colour = FUR })
	out:Paint(function(x, y, z)
		return colour(x, y, z)
	end)
	out:Add(locks(Shape, Form.body, spots(Form.body, { 0, 17, 0 }, 46, 250), {
		long = 6.4,
		wide = 2.7,
		colour = colour,
		way = function(x, _, z)
			return x * 0.03, -1, z * 0.02
		end,
		where = function(x, y, z)
			if y < 3 or z > 13 and y < 10 then
				return 0
			end
			-- the bib, a ridge down her back, the edge of her haunches
			local bib = clamp(1.5 - sqrt((x / 8) ^ 2 + ((y - 31) / 12) ^ 2), 0, 1) * clamp((z - 5) / 4, 0, 1)
			local ridge = clamp(1.4 - abs(x) / 5, 0, 1) * clamp((-6 - z) / 4, 0, 1)
			local haunch = clamp((abs(x) - 17) / 5, 0, 1) * clamp((13 - y) / 5, 0, 1)
			local most = math.max(bib * 1.25, ridge, haunch)
			return if most < 0.35 then 0 else most
		end,
	}))
	return Wood.with(make, lit(out))
end

local function arm(make)
	local Shape = make.Shape
	local long = Form.ARM.long
	local function skin(x, y, z)
		local t = clamp(-y / long, 0, 1)
		local r = 6.6 - 1.5 * t
		local dy = if y > 0 then y elseif y < -long then y + long else 0
		return sqrt(x * x + dy * dy + z * z) - r
	end
	local mix = Shape.Colour.mix
	local function colour(_, y, z): number
		return mix(FUR, STRIPE, band(y / 8.5, 0.18) * clamp((4 - z) / 5, 0, 1) * 0.8)
	end
	local out = Shape.tube({ { 0, 1, 0 }, { 0, -long * 0.5, 0 }, { 0, -long - 1, 0 } }, function(t)
		return 6.6 - 1.5 * t
	end, { sides = 18, smooth = 5, colour = FUR })
	out:Paint(function(x, y, z)
		return colour(x, y, z)
	end)
	out:Add(locks(Shape, skin, spots(skin, { 0, -long / 2, 0 }, 24, 64), {
		long = 4.6,
		wide = 2,
		colour = colour,
		way = function()
			return 0, -1, 0
		end,
		where = function(_, y)
			return if y < -long * 0.45 or y > -4 then 0 else 0.9
		end,
	}))
	return Wood.with(make, lit(out, 0.5))
end

local PAW = Skin.field({
	{ 0, 0, 0, 5.4 },
	{ 0, 0, 5.4, 6.4 },
	{ -5.4, -0.4, 9.4, 3.6 },
	{ -1.9, 0.2, 12, 3.8 },
	{ 1.9, 0.2, 12, 3.8 },
	{ 5.4, -0.4, 9.4, 3.6 },
}, 0.6)

local function paw(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, PAW, { detail = 9, centre = { 0, 0, 6 }, reach = 17, colour = PALE })
	lit(out, 0.45)
	for k = -1, 1 do
		local line = {}
		for i = 0, 5 do
			local y, z = 3 - i * 0.7, 7
			local x = k * 3.6
			while PAW(x, y, z) < 0 and z < 18 do
				z += 0.2
			end
			line[i + 1] = { x, y, z - 0.1 }
		end
		out:Add(Shape.tube(line, 0.28, { sides = 4, smooth = 1, colour = 0x8F8AA8 }):Calm(0.9))
	end
	return Wood.with(make, out)
end

local function beans(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function bean(x: number, z: number, wide: number, long: number)
		local pad = Shape.ball(Vector3.new(wide, 2.4, long), 5):Paint(PINK)
		Wood.lit(pad, { deep = 0.35 })
		local y = -2
		while PAW(x, y, z) < 0 and y > -12 do
			y -= 0.2
		end
		out:Add(pad, x, y + 0.35, z)
	end
	bean(0, 5, 7.4, 5.8)
	bean(-5.5, 10.2, 2.9, 3.7)
	bean(-1.85, 13.2, 3.1, 3.9)
	bean(1.85, 13.2, 3.1, 3.9)
	bean(5.5, 10.2, 2.9, 3.7)
	return Wood.with(make, out)
end

-- From her back it comes round to her right side and ends before her hind paw, as thick as a bottle brush.
local function tail(make)
	local Shape = make.Shape
	local points = {}
	for i = 0, 10 do
		local t = i / 10
		local a = math.rad(-90 + t * 158)
		local r = 25 + 5 * sin(t * math.pi)
		points[i + 1] = { cos(a) * r, -4 + 2.4 * sin(t * 5), 21 + sin(a) * r }
	end
	local out = Shape.tube(points, function(t)
		return 3.2 + 3.6 * sin(math.min(1, t * 1.05 + 0.05) * math.pi * 0.86)
	end, { sides = 16, smooth = 3, colour = FUR })
	local mix = Shape.Colour.mix
	out:Paint(function(x, _, z)
		local a = math.atan2(z - 21, x)
		return mix(mix(FUR, STRIPE, band(a * 1.6, 0.24) * 0.9), PALE, clamp((a - math.rad(48)) * 5, 0, 1))
	end)
	-- wool along it
	local function thickAt(t: number): number
		return 3.2 + 3.6 * sin(math.min(1, t * 1.05 + 0.05) * math.pi * 0.86)
	end
	local function middle(t: number): (number, number, number)
		local a = math.rad(-90 + t * 158)
		local r = 25 + 5 * sin(t * math.pi)
		return cos(a) * r, -4 + 2.4 * sin(t * 5), 21 + sin(a) * r
	end
	local function near(x: number, z: number): number
		return clamp((math.deg(math.atan2(z - 21, x)) + 90) / 158, 0, 1)
	end
	local function skin(x: number, y: number, z: number): number
		local t = near(x, z)
		local mx, my, mz = middle(t)
		return sqrt((x - mx) ^ 2 + (y - my) ^ 2 + (z - mz) ^ 2) - thickAt(t)
	end
	local places = {}
	for i = 1, 96 do
		local t = 0.05 + 0.95 * i / 96
		local mx, my, mz = middle(t)
		local a, round, thick = math.rad(-90 + t * 158), i * 2.4, thickAt(t)
		if sin(round) > -0.5 then
			table.insert(places, {
				mx + cos(a) * cos(round) * thick,
				my + sin(round) * thick,
				mz + sin(a) * cos(round) * thick,
			})
		end
	end
	out:Add(locks(Shape, skin, places, {
		long = 6,
		wide = 2.3,
		colour = function(x, _, z)
			local a = math.atan2(z - 21, x)
			return mix(mix(FUR, STRIPE, band(a * 1.6, 0.24) * 0.9), PALE, clamp((a - math.rad(48)) * 5, 0, 1))
		end,
		way = function(x, _, z)
			return -(z - 21), 1.5, x
		end,
	}))
	return Wood.with(make, lit(out, 0.5))
end

return Far.Recipes({
	["warm/head"] = { landmark = true, make = head },
	["warm/curl"] = curl,
	["warm/ear"] = ear,
	["warm/ear_in"] = earIn,
	["warm/face"] = face,
	["warm/eyes_sad"] = { landmark = true, make = sad },
	["warm/eyes_big"] = { landmark = true, make = big },
	["warm/eyes_glad"] = { landmark = true, make = glad },
	["warm/eyes_shut"] = lids(-1),
	["warm/eyes_smile"] = lids(1),
	["warm/mouth"] = mouth(false),
	["warm/meow"] = mouth(true),
	["warm/body"] = { landmark = true, make = body },
	["warm/arm"] = arm,
	["warm/paw"] = paw,
	["warm/beans"] = beans,
	["warm/tail"] = { landmark = true, make = tail },
}, {}, {})
