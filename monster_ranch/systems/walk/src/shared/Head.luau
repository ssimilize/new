--!native
--[[
	Head: the recipes of his face. One skull out of one soft field (shared/Flesh), cut along the line of his lips: what is below it is the jaw, a
	thing of its own that fits to the hair and hangs open. Where everything sits says shared/Umble. Front +z, the neck ends at the origin.
]]
local Replicated = game:GetService("ReplicatedStorage")
local Skin = require(Replicated.Systems.Hills.Skin)
local Flesh = require(script.Parent.Flesh)
local Umble = require(script.Parent.Umble)

type Any = any

local FUR, CREAM, GOLD, ROSE = 0x35B8A6, 0xFFF0CF, 0xFFD45A, 0xFF8FA6
local LIGHT, SHADE = 0x5CD0BD, 0x2A9C93
local GRASS, FRESH, DEEP, BARK = 0x63C945, 0x8FE055, 0x45AE40, 0x8A5A3C
local WHITE, INK, BLOSSOM = 0xFFFFFF, 0x1B1B2F, 0xFFB7D5
local BLUSH = 0xFFB0BE
local PAD, GUM, MOUTH = 0xF59AA0, 0xE8707E, 0x9A2F4A
local CHEEK = 0x9A2F4B -- the inside of his cheeks: skin below the lips, mouth above them

local soft = Skin.soft
local exp, abs, sin, cos, rad, max, min = math.exp, math.abs, math.sin, math.cos, math.rad, math.max, math.min

local function step(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- How high his lips meet: two soft flews in front, and the corners go well up into the cheeks.
local function lips(x: number, z: number): number
	local a = math.atan2(abs(x), max(z - 22, -4)) -- 0 in front, pi/2 at the side
	return -6.6 - 1.6 * sin(min(a / 0.56, 1) * math.pi) + 8.8 * step(0.24, 1.15, a)
end
local BACK = Umble.HINGE.z
-- Above 0: jaw. His mouth ends in the corner: the cheeks belong to the head, and the jaw is cut round its hinge, so its edge slides along itself
-- when it opens and nothing gapes there. The jaw itself reaches further in (`tuck`), a little smaller, behind the cheeks.
local REACH, TUCK = 18, 5
local function reach(y: number, z: number): number
	return math.sqrt((y - Umble.HINGE.y) ^ 2 + (z - BACK) ^ 2)
end
local function under(x: number, y: number, z: number): number
	return min(lips(x, z) - y, reach(y, z) - REACH, z - BACK - 4)
end
local function deeper(x: number, y: number, z: number): number
	return min(lips(x, z) - y, reach(y, z) - REACH + TUCK, z - BACK - 4 + TUCK)
end
local function tuck(jaw: any): any
	return jaw:Warp(function(x, y, z)
		local t = math.clamp((0.6 - min(reach(y, z) - REACH, z - BACK - 4)) / 2, 0, 1)
		return x * (1 - 0.075 * t), y + (if y < -6 then 1.5 * t else 0), z
	end)
end

local E = Umble.EYE
local LUMPS, HOLLOWS = {
	{ 0, 12.5, 10, 26.5, 21, 22.5, 6 }, -- the skull
}, {}
do
	local function both(list: Any, x: number, ...: number)
		table.insert(list, { x, ... })
		table.insert(list, { -x, ... })
	end
	both(LUMPS, 16.4, 15, 19, 14.4, 14.4, 11.5, 7) -- what the eyes lie in
	both(LUMPS, 12.6, 26, 24, 9.4, 4.6, 7.4, 7) -- the bone over them
	table.insert(LUMPS, { 0, 6, 29, 8, 8.5, 15, 8 }) -- the bridge
	table.insert(LUMPS, { 0, -1.5, 36.5, 18, 10, 15.5, 7 }) -- the muzzle
	both(LUMPS, 9, -4.2, 41.8, 11, 8.6, 10.8, 5) -- his flews, heavy
	both(LUMPS, 22, -1.5, 18, 11.5, 12, 12.5, 8) -- the cheeks, a little low
	table.insert(LUMPS, { 0, -11.5, 30, 15, 7.6, 16.5, 5 }) -- the chin
	table.insert(LUMPS, { 0, -3, 5, 18.5, 16, 15, 8 }) -- the throat
	table.insert(LUMPS, { 0, 4, 42, 8.6, 3.6, 4.6, 3 }) -- where his nose sits -- a soft rim for each nostril
	both(HOLLOWS, E.x, E.y, E.z + 1.5, E.r + 0.7, E.r + 0.9, E.r, 2.4)
end
table.insert(HOLLOWS, { 0, -3.4, 54, 1.2, 5.6, 3.4, 2.2 }) -- the furrow from the nose to the lip
local flesh = Flesh.field(LUMPS, HOLLOWS)
local function field(x: number, y: number, z: number): number
	local d = flesh(x, y, z)
	if z > BACK - 2 and y < 9 then
		-- The upper lip lies over the lower one, and the corners press a dimple into the cheeks.
		local below = lips(x, z) - y
		d += 1.1 * step(BACK, BACK + 12, z) * exp(-((below - 1.1) / 1.9) ^ 2)
	end
	return d
end

local MIDDLE = { 0, 5, 17 }
local FINE = {
	{
		4.6,
		function(x, y, z) -- the muzzle, round and without corners
			return z > 34 and y < 12 and y > lips(x, z) - 1
		end,
	},
	{
		3,
		function(x, y, z)
			return z > BACK and abs(lips(x, z) - y - 0.6) < 1.8
		end,
	},
}
local function whole(Shape: Any, detail: number, fine: boolean): Any
	return Flesh.skin(
		Shape,
		field,
		{ at = MIDDLE, detail = detail, colour = FUR, fine = if fine then FINE else {} }
	)
end

-- The skin of a whole head is made once for the head, once for the jaw: cut where the lips meet.
local function halves(Shape: Any, detail: number, fine: boolean, jaw: boolean?): Any
	local up, low = Flesh.part(Shape, whole(Shape, detail, fine), if jaw then deeper else under, 5)
	return if jaw then tuck(low) else up
end

-- What is painted on him, the same above and below the lips: cream round the mouth and up to the eyes.
local function paint(shape: Any, jaw: boolean?): Any
	shape:Split(function(x, y, z)
		local wide = 21.6 + 0.8 * soft(y, z, 7, 3)
		local tall = 16 + 0.8 * soft(x, z, 8, 6)
		return min(
			1 - math.sqrt((x / wide) ^ 2 + ((y + 10) / tall) ^ 2) - 0.03 * max(0, 30 - z),
			(z - 8 - 28 * step(-5, 0, y)) / 9,
			if jaw then 1 else (y - lips(x, z) + 1) / 3
		)
	end, CREAM)
	return shape
end
-- Golden freckles, little domes on the skin.
local function dots(Shape: Any, head: Any, into: Any)
	for i, at in { { 19.6, 3, 2.4 }, { 23.2, 4.8, 2 }, { 23, 1, 1.7 } } do
		for _, side in { -1, 1 } do
			local x, y = side * (at[1] + (if side == 1 then 0 else i % 2 * 0.8)), at[2]
			local z, nx, ny, nz = head:Front(x, y)
			if z and z > 12 then
				local flat = Shape.ball(Vector3.new(at[3], at[3], 0.7), 2):Paint(GOLD)
				into:Add(
					flat:Bare(),
					CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(x - nx, y - ny, z - nz))
				)
			end
		end
	end
end

-- Warm cheeks: clean ovals on the skin, for pink that fades into green is grey.
local function blush(Shape: Any, skin: Any, into: Any)
	for _, side in { -1, 1 } do
		-- Turned until the cheek looks ahead, a patch is laid over it point by point, and both are turned back.
		skin:Turn(0, -side * 45, 0)
		local patch = Shape.new()
		local rings, sides = 3, 16
		local before: { number } = {}
		for ring = 0, rings do
			local now = {}
			for i = 1, if ring == 0 then 1 else sides do
				local a, share = i / sides * 2 * math.pi, ring / rings
				local x, y = side * 1 + cos(a) * 5.2 * share, -3.6 + sin(a) * 3.1 * share
				local z, nx, ny, nz = skin:Front(x, y)
				local up = if ring == rings then 0.25 else 0.4
				if z then
					now[i] = patch:Vertex(x + nx * up, y + ny * up, z + nz * up)
				end
			end
			for i = 1, if ring == 0 then 0 else sides do
				local j = i % sides + 1
				local a, b, c, d = before[i] or before[1], now[i], now[j], before[j] or before[1]
				if a and b and c and d then
					patch:Triangle(a, b, c, BLUSH, 0, 0)
					if d ~= a then
						patch:Triangle(a, c, d, BLUSH, 0, 0)
					end
				end
			end
			before = now
		end
		skin:Turn(0, side * 45, 0)
		into:Add(patch:Turn(0, side * 45, 0):Soft(180):Bare())
	end
end

local function toon(make: Any, shape: Any, line: number, ink: Any, extra: Any?): Any
	shape:Paint(
		function(_, _, _, _, ny, _, colour) -- as Skin.toon: take out beforehand what the ink makes warmer below
			local under_ = max(0, -ny)
			local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
			r = r * (1 + 0.24 * under_) / (1 + 0.855 * under_)
			g = g * (1 + 0.15 * under_) / (1 + 0.558 * under_)
			b = b * (1 + 0.08 * under_) / (1 + 0.27 * under_)
			return (r + 0.5) // 1 * 65536 + (g + 0.5) // 1 * 256 + (b + 0.5) // 1
		end
	)
	local pieces =
		make.Craft.toon(shape, { unit = 46, line = line, strokes = 0, shine = false, level = -9, body = ink })
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

-- A leaf of grass, soft and round at its tip.
local function blade(Shape: Any, tall: number, wide: number, colour: number): Any
	return Shape.lathe({
		{ 0, tall },
		{ wide * 0.5, tall * 0.88 },
		{ wide, tall * 0.5 },
		{ wide * 0.8, 0 },
		{ 0, -tall * 0.12 },
	}, { sides = 5, smooth = 1, colour = colour }):Scale(1, 1, 0.55)
end

-- A cap of a ball round +z, ring by ring: { degrees from the middle, radius, colour inside it }.
local function cap(Shape: Any, rings: { Any }, sides: number): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, rings[1][2])
	local before: number? = nil
	for _, ring in rings do
		local first = #out.x + 1
		for i = 0, sides - 1 do
			local a = i / sides * 2 * math.pi
			local across = sin(rad(ring[1])) * ring[2]
			out:Vertex(cos(a) * across, sin(a) * across, cos(rad(ring[1])) * ring[2])
		end
		for i = 0, sides - 1 do
			local j = (i + 1) % sides
			local function put(a: number, b: number, c: number)
				out:Triangle(a, b, c, 0, -1, 0)
				for e, n in { a, b, c } do
					out.c[#out.c - 3 + e] = if type(ring[3]) == "function"
						then ring[3](out.x[n], out.y[n])
						else ring[3]
				end
			end
			if before then
				put(before + i, first + i, first + j)
				put(before + i, first + j, before + j)
			else
				put(middle, first + i, first + j)
			end
		end
		before = first
	end
	return out
end

local function ball(Shape: Any, sides: number): Any
	local Colour, r = Shape.Colour, E.r
	local iris = 0xF09A2E
	local function amber(_, y: number): number
		local share = math.clamp(y / (r * 0.62) * 0.5 + 0.5, 0, 1)
		return Colour.mix(Colour.light(iris, 0.45), Colour.dark(iris, 0.28), share)
	end
	local function white(_, y: number): number -- the lid throws shade
		return Colour.mix(WHITE, 0xC4C0E4, 0.55 * step(0.2, 0.95, y / r))
	end
	local eye = cap(Shape, {
		{ 30, r * 1.02, INK },
		{ 39, r * 1.02, amber },
		{ 47, r * 1.015, amber },
		{ 52, r * 1.005, Colour.dark(iris, 0.62) },
		{ 60, r, white },
		{ 70, r, white },
		{ 80, r, white },
		{ 90, r, white },
		{ 112, r, SHADE }, -- what a shut lid leaves free behind it
	}, sides)
	for _, light in { { 20, -17, 14.5, 16 }, { -20, 19, 8.5, 12 } } do
		eye:Add(cap(Shape, { { light[3], r * 1.05, WHITE } }, light[4]):Turn(-light[1], light[2], 0))
	end
	eye:Soft(180):Bare()

	return eye:Add(Shape.ball(r * 1.2, 1):Paint(INK)):Calm(0.5) -- inside, for the plain version
end

-- A lid is a thick shell on the ball that turns round the line through both corners of the eye. Its edge looks straight ahead, all of it lies
-- above that; upside down it is the lower one.
local function lid(Shape: Any, upper: boolean, count: number): Any
	local out, r = Shape.new(), E.r
	local owner = out:Part("ball")
	local Colour = Shape.Colour
	local rows = if upper
		then { { 0, 1.03 }, { -4, 1.1 }, { 0, 1.2 }, { 12, 1.235 }, { 34, 1.23 }, { 66, 1.2 }, { 118, 1.1 } }
		else {
			{ 0, 1.03 },
			{ -3, 1.08 },
			{ 0, 1.15 },
			{ 12, 1.17 },
			{ 40, 1.15 },
			{ 70, 1.14 },
			{ 98, 1.13 },
			{ 126, 1.08 },
		}
	local tone = if upper then FUR else Colour.mix(FUR, LIGHT, 0.3)
	local before: Any = nil
	for i = 0, count do
		local a = i / count * math.pi
		local now = {}
		for k, row in rows do
			local b = rad(row[1])
			local thick = 1 + (row[2] - 1) * (0.45 + 0.55 * sin(a)) -- thin in the corners
			local across = max(sin(a), 0.02) * r * thick
			now[k] = out:Vertex(-cos(a) * r * thick, across * sin(b), across * cos(b))
		end
		if before then
			for k = 1, #rows - 1 do
				out:Quad(
					before[k],
					now[k],
					now[k + 1],
					before[k + 1],
					if k <= 2 then Colour.dark(tone, 0.12) else tone,
					-0.2,
					owner
				)
			end
		end
		before = now
	end
	if upper then -- the line of his lashes hangs under its rim
		local points = {}
		for i = 0, count do
			local a = i / count * math.pi
			points[i + 1] = { -cos(a) * r * 1.17, -0.35, max(sin(a), 0.02) * r * 1.17 }
		end
		out:Add(Shape.tube(points, function(t)
			return 0.2 + 0.74 * sin(math.clamp(t, 0, 1) * math.pi)
		end, { sides = 5, smooth = 1, soft = 180, cap = "point", colour = INK }):Bare())
	else
		out:Scale(1, -1, 1)
	end
	return out
end

-- Head and jaw closed inside: gums, palate, and the dark at the back.
local function palate(Shape: Any, head: Any): Any
	return Flesh.close(Shape, head, {
		{
			function(x, y, z, nx, ny, nz)
				return x - nx * 1.7, y - 0.2 + max(0, -ny) * 0.8, z - nz * 1.7
			end,
			GUM,
		},
		{ -- the thick of his cheeks: as far in as one looks past the jaw from ahead
			function(x, y, z)
				local t = 0.25
				return x * (1 - t), y + (1 - y) * t, z + (BACK + 8 - z) * t
			end,
			CHEEK,
		},
		{ 0, 0.5, BACK + 8, MOUTH, MOUTH },
	})
end
local function trough(Shape: Any, jaw: Any): Any
	return Flesh.close(Shape, jaw, {
		{
			function(x, y, z, nx, _, nz)
				return x - nx * 1.9, y + 0.3, z - nz * 1.9
			end,
			GUM,
		},
		{
			function(x, y, z)
				local t = 0.34
				return x * (1 - t), y + (-12 - y) * t, z + (BACK + 11 - z) * t
			end,
			MOUTH,
		},
		{ 0, -12, BACK + 11, MOUTH, MOUTH },
	})
end

local function crown(Shape: Any): (Any, Any)
	local tree, soft_ = Shape.new(), Shape.new()
	tree:Add(Shape.tube({ { 1, 29, 8 }, { 2.6, 37, 8 }, { 0.4, 44, 7 } }, function(t)
		return 2.2 - 1 * t
	end, { sides = 8, smooth = 2, colour = BARK }))
	tree:Add(Shape.tube({ { 1.6, 39, 8 }, { 5, 42, 9 } }, 0.8, { sides = 6, smooth = 2, colour = BARK }))
	tree:Add(Shape.puff({
		{ 0, 50, 7, 8 },
		{ -6.6, 46.5, 8, 5.6 },
		{ 7, 47.5, 7, 6 },
		{ 1.4, 55.5, 6, 5.4 },
		{ 0, 47, 13, 5 },
	}, { detail = 4, blend = 0.16, colour = BLOSSOM }))
	return tree, soft_
end

local kit: { [string]: Any } = {}

kit["toon/umble_head"] = {
	landmark = true,
	make = function(make: Any)
		local Shape = make.Shape
		local head = halves(Shape, 8, true)
		local ink = halves(Shape, 8, false)
		paint(head)
		-- Turf like a mane: from his brow over his crown down to the neck, in tongues.
		head:Split(function(x, y, z)
			local low = 10 + 16.6 * step(-16, 12, z)
			return y - low + 1.6 * soft(x, z, 9, 5) - 2 * cos(math.atan2(x, z - 6) * 11)
		end, GRASS)
		-- The lips drawn.
		head:Split(function(x, y, z)
			return min(
				0.66 * step(REACH - 2.5, REACH + 4, reach(y, z)) - abs(y - lips(x, z)) - 0.04,
				z - BACK - 6
			)
		end, INK)
		local inside = palate(Shape, head):Bare()
		inside:Paint(
			function(x, y, z, _, _, _, colour) -- behind the corners it is the thick of his cheek, not his gums
				local low = y < lips(x, z) - 1.2 and (abs(x) > 8 or colour == GUM)
				return if colour == CHEEK
					then (if low then SHADE else MOUTH)
					elseif colour == GUM and low then FUR
					else colour
			end
		)

		dots(Shape, head, inside)
		blush(Shape, head, inside)

		for _, side in { -1, 1 } do -- two small blunt teeth: one sees them when he yawns
			inside:Add(
				Shape.ball(Vector3.new(4.4, 5.6, 3.2), 2, 2.6):Paint(0xFFFBEA):Bare(),
				side * 5,
				-7.2,
				44
			)
		end
		return toon(make, head, 0.5, ink, inside)
	end,
}

local function jaws(make: Any): Any
	local Shape = make.Shape
	local jaw = halves(Shape, 8, true, true)
	local ink = halves(Shape, 7, false, true)
	paint(jaw, true)

	local inside = trough(Shape, jaw):Bare()

	local tongue = Shape.ball(Vector3.new(16, 5.4, 25), 2, 2.3)
	tongue:Warp(function(x, y, z)
		return x, y - (if y > 0 then 1.3 * exp(-(x / 2.2) ^ 2) else 0) + 0.004 * z * z, z
	end)
	tongue:Paint(function(_, y, z)
		return Shape.Colour.mix(0xE2607A, 0xFF9DAE, math.clamp(y / 5 + z / 30 + 0.4, 0, 1))
	end)
	inside:Add(tongue:Soft(180):Bare(), 0, -11, 29)
	-- Moss grows under his chin like a little beard.
	local beard = Shape.new()
	for i, at in
		{
			{ -6.4, -15.4, 33, 9 },
			{ 6.4, -15.4, 33, 8.4 },
			{ -2.4, -16.4, 38, 11.5 },
			{ 3, -16.4, 37, 10.6 },
			{ 0, -16.8, 32, 12.4 },
		}
	do
		beard:Add(
			Shape.lathe({
				{ 0, 4 },
				{ 3.4, 2 },
				{ 4.1, -2 },
				{ 3.2, -at[4] * 0.6 },
				{ 1.5, -at[4] * 0.93 },
				{ 0, -at[4] },
			}, {
				sides = 5,
				smooth = 1,
				colour = if i % 3 == 0 then FRESH elseif i % 3 == 1 then GRASS else DEEP,
			}):Turn(-10, 0, at[1] * 1.6),
			at[1],
			at[2] + 1.5,
			at[3]
		)
	end
	jaw:Add(beard)
	ink:Add(beard)
	return toon(make, jaw, 0.5, ink, inside)
end
kit["toon/umble_jaw"] = { landmark = true, make = jaws }

-- His nose, broad above, narrow where the furrow begins: a thing of its own, so that it can twitch. Umble.NOSE is its middle.
local BRIDGE = { { 0, 0.6, 0, 10.4, 3.7, 5.4, 1 }, { 0, -1.6, 0.4, 5.6, 3.6, 5, 3.4 } }
local FLAT = Flesh.field(BRIDGE)
local NOSE = Flesh.field(BRIDGE, {
	{ 5.4, -0.1, 4.6, 2.5, 1.5, 2.6, 0.9, 0, 0.5 },
	{ -5.4, -0.1, 4.6, 2.5, 1.5, 2.6, 0.9, 0, -0.5 },
	{ 0, -4.6, 5.6, 0.9, 3.4, 2.2, 1.4 },
})
kit["toon/umble_nose"] = function(make: Any)
	local Shape = make.Shape
	local nose = Flesh.skin(Shape, NOSE, {
		at = { 0, 0, -1 },
		detail = 6,
		colour = PAD,
		fine = {
			{
				2,
				function(x, y, z)
					return z > 1 and (abs(x) - 5.4) ^ 2 + (y + 0.1) ^ 2 < 11
				end,
			},
		},
	})
	nose:Paint(function(x, y, z, _, _, _, colour)
		local u, v = abs(x) - 5.4, y + 0.1
		local hole = ((u * 0.88 + v * 0.48) / 2.6) ^ 2 + ((v * 0.88 - u * 0.48) / 1.6) ^ 2
		colour = Shape.Colour.mix(colour, 0xFFC9C6, math.clamp((y - 1.5) / 5, 0, 0.55))
		return if z > 0 and hole < 1.3
			then Shape.Colour.mix(0x5A1A38, colour, math.clamp(hole * 1.2 - 0.5, 0, 1))
			else colour
	end)
	local pieces = toon(make, nose, 0.34, Flesh.skin(Shape, FLAT, { at = { 0, 0, -1 }, detail = 4 })) -- no ink in the nostrils
	pieces[1].shape:Add(
		Shape.ball(Vector3.new(4.6, 1.4, 1.4), 2):Paint(0xFFE9E4):Soft(180):Bare(),
		0,
		3.2,
		3.4
	) -- it is wet
	return pieces
end

-- What grows on his crown, and nobody has told him: a small tree in blossom, grass, two daisies.
kit["toon/umble_crown"] = function(make: Any)
	local Shape = make.Shape
	local tree = crown(Shape)
	for i, at in
		{
			{ -9, 30, 14, 18 },
			{ 9, 30, 13, -20 },
			{ -4, 32, 18, 8 },
			{ 14, 28, 8, -34 },
			{ -15, 27.5, 6, 32 },
			{ 5, 32, 2, -8 },
		}
	do
		tree:Add(
			blade(Shape, 7 + i % 2 * 3, 1.9, if i % 2 == 0 then FRESH else GRASS):Turn(0, 0, at[4]),
			at[1],
			at[2],
			at[3]
		)
	end
	local flowers = Shape.new()
	for _, at in { { -12, 30, 19, 7.4 }, { 11.5, 30.4, 17, 5.6 } } do
		local one = Shape.lathe({ { 0, at[4] * 0.1 }, { at[4] * 0.5, at[4] * 0.05 }, { 0, -at[4] * 0.05 } }, {
			sides = 20,
			colour = WHITE,
			wave = function(a)
				return 0.78 + 0.22 * cos(a * 5)
			end,
		})
		one:Add(
			Shape.ball(Vector3.new(at[4] * 0.36, at[4] * 0.26, at[4] * 0.36), 2):Paint(GOLD),
			0,
			at[4] * 0.08,
			0
		)
		flowers:Add(one:Turn(40, at[1] * 1.6, 0), at[1], at[2], at[3])
	end
	return Skin.toon(make, tree, 30, 0.42, flowers)
end

kit["toon/umble_eye"] = function(make: Any)
	return { make.Craft.piece(ball(make.Shape, 22), "SmoothPlastic") }
end
kit["toon/umble_lid"] = function(make: Any)
	return { make.Craft.piece(lid(make.Shape, true, 14):Calm(0.35), "SmoothPlastic") }
end
kit["toon/umble_low"] = function(make: Any)
	return { make.Craft.piece(lid(make.Shape, false, 12):Calm(0.35), "SmoothPlastic") }
end

-- Both eyes in one piece, where nobody moves them.
local function eyes(shut: number)
	return function(make: Any)
		local Shape = make.Shape
		local all = Shape.new()
		local face = Umble.face("awake")
		face.lid, face.low = shut, if shut > 0.9 then 0.4 else 0.2
		local at = Umble.parts(face)
		for _, name in { "_l", "_r" } do
			if shut < 0.95 then
				all:Add(ball(Shape, 16), at["eye" .. name])
			end
			all:Add(lid(Shape, true, 12):Calm(0.35), at["lid" .. name])
			all:Add(lid(Shape, false, 10):Calm(0.35), at["low" .. name])
			all:Add(Shape.ball(E.r * 1.5, 1):Paint(INK), at["eye" .. name] * CFrame.new(0, 0, -E.r * 0.3)) -- for the plain version
		end
		return { make.Craft.piece(all, "SmoothPlastic") }
	end
end
kit["toon/umble_eyes"] = eyes(0.5)
kit["toon/umble_eyes_shut"] = eyes(1)
kit["toon/umble_eyes_wide"] = eyes(0.05)

-- A tuft of turf over each eye: thick at its inner end, thin outside, two leaves that stand up from it. The inner end is at -side.
local function brow(side: number)
	return function(make: Any)
		local Shape = make.Shape
		local one = Shape.tube({
			{ -6.6 * side, -0.6, 0.6 },
			{ -2 * side, 1.3, 0.9 },
			{ 3.4 * side, 0.7, -0.4 },
			{ 8 * side, -2.4, -3 },
		}, function(t)
			return 2.5 * math.sqrt(max(0.05, 1 - t ^ 2.4)) - 0.3 * (1 - t)
		end, { sides = 7, smooth = 3, flat = 0.8, colour = GRASS, soft = 180 })
		for i, at in { { 5.6, -0.6, -84, 7.4 }, { 2.4, 1.2, -58, 6 }, { -1.6, 1.8, -36, 4.6 } } do -- leaves that lie outwards
			one:Add(
				blade(Shape, at[4], 1.7, if i == 2 then FRESH else GRASS):Turn(0, 0, side * at[3]),
				side * at[1],
				at[2],
				-0.1 * i
			)
		end
		return Skin.toon(make, one, 12, 0.34)
	end
end
kit["toon/umble_brow_l"] = brow(1)
kit["toon/umble_brow_r"] = brow(-1)

-- A leaf of an ear, hanging. The root at the origin, out to `side`; somebody has bitten a nick out of the left one, long ago.
local function ear(side: number)
	return function(make: Any)
		local Shape = make.Shape
		local spine =
			{ { -5, 0, 0 }, { 4, 2.6, 0 }, { 11, -1.6, 0 }, { 14.6, -12, 0 }, { 16, -24, 1 }, { 19, -37, 4 } }
		local many, across = 14, 5
		local out = Shape.new()
		local owner = out:Part("ball")
		-- Along the leaf: where its middle is, how wide, how thick.
		local function at(t: number): (number, number, number, number, number)
			local p = t * (#spine - 1)
			local i = min(p // 1, #spine - 2)
			local a, b, c, d = spine[max(i, 1)], spine[i + 1], spine[i + 2], spine[min(i + 3, #spine)]
			local u = p - i
			local v = {}
			for k = 1, 3 do
				v[k] = 0.5
					* (
						2 * b[k]
						+ (c[k] - a[k]) * u
						+ (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u
						+ (3 * b[k] - a[k] - 3 * c[k] + d[k]) * u ^ 3
					)
			end
			local wide = 4.6 + 4.6 * sin(math.clamp(t * 1.8 - 0.2, 0, 1) * math.pi * 0.5) ^ 2
			wide *= math.sqrt(max(1 - max(0, (t - 0.6) / 0.4) ^ 2.3, 0.002))
			return v[1], v[2], v[3], wide, (3.8 - 2.4 * min(t * 1.6, 1)) * min(1, wide / 3)
		end
		local function ring(t: number): { number }
			local x, y, z, wide, thick = at(t)
			local x2, y2 = at(min(t + 0.02, 1))
			local x1, y1 = at(max(t - 0.02, 0))
			local long = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
			local tx, ty = (x2 - x1) / long, (y2 - y1) / long
			local ids = {}
			for k = 0, across * 2 - 1 do
				local a = k / (across * 2) * 2 * math.pi
				local u, v = cos(a), sin(a)
				local w = u * wide
				if side == 1 and u < 0 then -- the nick
					w *= 1 - 0.6 * exp(-((t - 0.62) / 0.05) ^ 2)
				end
				-- The leaf is hollow in front: its edges come forward.
				local forward = v * thick
					+ 0.32 * wide * u * u * sin(min(t * 1.3, 1) * math.pi * 0.5)
					- (if v > 0 then 0.5 * thick * (1 - u * u) else 0)
				ids[k + 1] = out:Vertex(side * (x - ty * w * -1), y + tx * w * -1, z + forward)
			end
			return ids
		end
		local before = ring(0)
		local n = across * 2
		local first = before
		for i = 1, many do
			local t = 1 - (1 - i / many) ^ 1.6 -- closer together where the leaf ends

			local now = ring(t)
			for k = 1, n do
				local j = k % n + 1
				out:Quad(before[k], before[j], now[j], now[k], FUR, -0.1, owner)
			end
			before = now
		end
		for index, loop in { first, before } do
			local x, y, z = at(index - 1)
			local middle = out:Vertex(side * x, y, z + 0.6)
			for k = 1, n do
				if index == 1 then
					out:Triangle(middle, loop[k % n + 1], loop[k], FUR, -0.1, owner)
				else
					out:Triangle(middle, loop[k], loop[k % n + 1], FUR, -0.1, owner)
				end
			end
		end
		out:Outward()

		local Colour = Shape.Colour
		out:Split(function(x, y, _, _, _, nz)
			-- Rosy in front, inside its rim.
			local best = 99
			for i = 3, 20 do
				local ax, ay, _, wide = at(i / 21)
				best = min(best, math.sqrt((x * side - ax) ^ 2 + (y - ay) ^ 2) - wide * 0.7)
			end
			return if nz < 0.15 then -4 else -best
		end, function(_, y)
			return Colour.mix(ROSE, 0xFFC2C6, math.clamp((y + 30) / 30, 0, 0.8))
		end)
		return Skin.toon(make, out, 20, 0.42)
	end
end
kit["toon/umble_ear_l"] = ear(1)
kit["toon/umble_ear_r"] = ear(-1)

-- From far away: all of his head in one piece, a tenth of the triangles.
local function plain(asleep: boolean): (any) -> Any
	return function(make: Any)
		local Shape = make.Shape
		local head = whole(Shape, 4, false)
		paint(head)
		head:Split(function(x, y, z)
			return min(1 - math.sqrt((x / 10) ^ 2 + ((y - 4.8) / 4) ^ 2), (z - 40) / 3)
		end, PAD)
		head:Split(function(x, y, z)
			return y - 10 - 16.6 * step(-16, 12, z) + 1.6 * soft(x, z, 9, 5)
		end, GRASS)
		head:Split(function(x, y, z)
			return min(0.9 - abs(y - lips(x, z)), z - BACK - 2)
		end, INK)
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			local at = Umble.eye(side)
			if asleep then
				head:Add(Shape.ball(E.r * 2.3, 2):Paint(LIGHT), at)
				local points = {}
				for i = 0, 4 do
					local a = i / 4 * math.pi
					points[i + 1] = { -cos(a) * E.r * 1.17, -3 * sin(a), sin(a) * E.r * 1.17 }
				end
				extra:Add(Shape.tube(points, 1, { sides = 3, colour = INK, soft = 180 }):Bare(), at)
			else
				extra:Add(ball(Shape, 10), at)
				head:Add(lid(Shape, true, 6), at * CFrame.Angles(rad(-28), 0, 0))
			end
			local ear_ = Shape.lathe(
				{ { 0, 6 }, { 6, 0 }, { 9, -14 }, { 7.6, -28 }, { 0, -38 } },
				{ sides = 6, smooth = 0, colour = FUR }
			)
			ear_:Split(function(x, y, z)
				return min(1 - math.sqrt((x / 6) ^ 2 + ((y + 16) / 17) ^ 2), z)
			end, ROSE)
			head:Add(ear_:Scale(1, 1, 0.3):Turn(0, side * 8, side * 14), side * 31, 24, 9)
		end
		head:Add(Shape.ball(Vector3.new(22, 17, 18), 2):Paint(BLOSSOM), 0, 49, 7)
		head:Add(Shape.tube({ { 1, 29, 8 }, { 0.4, 44, 7 } }, 1.6, { sides = 4, colour = BARK }))
		head:Add(
			Shape.lathe({ { 0, 3 }, { 8, 0 }, { 5, -7 }, { 0, -11 } }, { sides = 6, colour = GRASS }),
			0,
			-15,
			33
		)
		return Skin.toon(make, head, 70, 0.9, extra)
	end
end
kit["toon/umble_far_head"] = plain(false)
kit["toon/umble_far_sleep"] = plain(true)

return {
	kit = kit,
	blade = blade,
	toon = toon,
	lips = lips,
	field = field,
	MIDDLE = MIDDLE,
	FINE = FINE,
	SHADE = SHADE,
}
