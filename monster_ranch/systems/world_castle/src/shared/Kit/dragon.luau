--[[
	The dragon, in pieces that src/client/Dragon.luau puts together. One unit is a tenth of his head; he stands in the world 3.5 times
	as large. Head, jaw, links and body look to +z. The right wing lies along +x, its hand turns about the wrist; the left one is
	the right one turned over.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Stone = require(script.Parent.Parent.Stone)

local RED, WINE, BELLY = 0xF0405A, 0xB81F56, 0xFFD08A
local HORN, HIDE, HEM = 0xFFF0CE, 0xFF9E45, 0xE5376E -- HIDE, HEM: the skin of the wings, near the bone and at the edge

-- From above one sees his back, before a night of indigo: the moon lies on it.
local function moonlit(shape: any): any
	return shape:Paint(function(_, _, _, _, ny, _, old)
		return shape.Colour.mix(old, 0xFF9A7A, math.clamp(ny - 0.15, 0, 1) * 0.5)
	end)
end

-- Scales: a second red in soft spots along the back, so that a large surface is not empty.
local function scales(body: any, where: (number, number, number) -> number)
	body:Split(function(x, y, z)
		return math.min(where(x, y, z), math.sin(x * 1.5 + z * 0.4) * math.sin(z * 1.35) - 0.42)
	end, function()
		return 0xFF6670
	end)
	return body
end

local function cone(Shape: any, radius: number, high: number, colour: any, sides: number?): any
	return Shape.lathe(
		{ { radius, 0 }, { radius * 0.72, high * 0.45 }, { radius * 0.12, high }, { 0, high * 1.02 } },
		{ sides = sides or 7, colour = colour, open = true }
	):Outward()
end

-- ─── Head: from its joint at the neck (0) 14 to the front, 10 wide ──────────────────

local SKULL = {
	{ 0, 3, 1.6, 4 },
	{ -2.4, 5, 3.4, 2 }, -- brows
	{ 2.4, 5, 3.4, 2 },
	{ 0, 2.4, 5, 3.1, 0, 2, 10.6, 2.6 }, -- snout
	{ -1.5, 3.4, 11.8, 1.25 }, -- nostrils
	{ 1.5, 3.4, 11.8, 1.25 },
	{ -3.1, 1.1, 3.2, 2.5 }, -- cheeks
	{ 3.1, 1.1, 3.2, 2.5 },
}

local function head(make)
	local Shape = make.Shape
	local field = Skin.field(SKULL, 0.5)
	local skull = Skin.make(Shape, field, { detail = 11, centre = { 0, 2.4, 5 }, reach = 16, colour = RED })
	-- Flat below: there the jaw closes, and there his mouth begins.
	skull:Warp(function(x, y, z)
		return x, if y < 0 and z > 1.5 then y * 0.12 else y, z
	end)
	scales(skull, function(_, y, z)
		return math.min(y - 4.4, 4 - z)
	end)
	skull:Split(function(_, y, z)
		return math.min(0.05 - y, z - 1.8)
	end, function()
		return Stone.MOUTH
	end)
	-- A lip in a deeper red, and a pale stripe down the nose.
	skull:Split(function(_, y, z)
		return math.min(0.75 - y, y - 0.05, z - 2.6)
	end, function()
		return WINE
	end)
	Skin.smooth(skull, field, 0.25)
	moonlit(Stone.lit(skull, { calm = 0.7, deep = 0.6 }))
	local more = Shape.new()
	for side = -1, 1, 2 do
		local eye = Stone.eye(Shape, 3.1, { iris = 0x1FCFA4, points = 22, look = { -side * 0.6, -0.3 } })
		Stone.on(skull, eye, side * 2.35, 5.35, more, 0.12)
		Stone.on(skull, Stone.disc(Shape, 1.7, 1, Stone.CHEEK, 16), side * 4.1, 2.3, more, 0.1)
		Stone.on(skull, Stone.disc(Shape, 0.85, 1.05, 0x5E1048, 12), side * 1.45, 3.7, more, 0.08)
		-- Horns: they swing back and up, with three rings of gold.
		local horn = Shape.tube({
			{ side * 2.6, 5.6, 0.4 },
			{ side * 4.3, 8.4, -2 },
			{ side * 4.9, 10.4, -5.4 },
			{ side * 3.9, 13, -8 },
		}, function(t)
			return 1.35 * (1 - t) ^ 0.75 + 0.1
		end, { sides = 9, smooth = 4, colour = HORN })
		for _, ring in
			{
				{ Vector3.new(side * 3.5, 7, -0.7), Vector3.new(side * 0.5, 0.8, -0.65), 0.3 },
				{ Vector3.new(side * 4.4, 8.7, -2.5), Vector3.new(side * 0.25, 0.65, -0.95), 0.26 },
				{ Vector3.new(side * 4.8, 10, -4.7), Vector3.new(0, 0.6, -1), 0.22 },
			}
		do
			local ahead = ring[2].Unit
			horn:Split(function(x, y, z)
				local off = Vector3.new(x, y, z) - ring[1]
				return if off.Magnitude < 2.4 then ring[3] - math.abs(off:Dot(ahead)) else -1
			end, function()
				return Stone.GOLD
			end)
		end
		more:Add(Stone.lit(horn, { deep = 0.45 }))
		-- Ears like small fans.
		local root = Vector3.new(side * 4.1, 3.6, 0)
		local fan = Shape.new()
		local tips = {
			Vector3.new(side * 6.6, 7.6, -3),
			Vector3.new(side * 8.6, 5.2, -3.6),
			Vector3.new(side * 8, 2.4, -3.4),
		}
		for i = 1, 2 do
			local a, b = tips[i], tips[i + 1]
			local notch = root:Lerp((a + b) / 2, 0.74)
			local list = { root, a, notch, b }
			local v = {}
			for k, p in list do
				v[k] = fan:Vertex(p.X, p.Y, p.Z)
			end
			for face = 1, 2 do
				local p, q = if face == 1 then 1 else 3, if face == 1 then 3 else 1
				fan:Triangle(v[p], v[2], v[q], Shape.Colour.of(HIDE), 0.2, 0)
				fan:Triangle(v[p], v[q], v[4], Shape.Colour.of(HIDE), 0.2, 0)
			end
		end
		for _, tip in tips do
			fan:Add(Shape.tube({ root, tip }, function(t)
				return 0.42 * (1 - t) + 0.12
			end, { sides = 5, colour = RED }))
		end
		more:Add(Stone.lit(fan, { deep = 0.4 }))
	end
	-- One small horn on the nose, a crest between the large ones.
	more:Add(Stone.lit(cone(Shape, 0.85, 2, HORN, 9)):Turn(18, 0, 0), 0, 4, 10.4)
	for i, p in { { 6.7, 2.6, 1 }, { 6.9, 0.4, 1.25 }, { 6, -1.8, 1.1 } } do
		more:Add(
			Stone.lit(cone(Shape, 0.8, 2.6 * p[3], HORN, 7)):Turn(-18 - i * 12, 0, 0),
			0,
			p[1] - 0.4,
			p[2]
		)
	end
	-- Teeth, round enough to be kind.
	for side = -1, 1, 2 do
		for i, p in { { 1.1, 12.3, 1 }, { 2.2, 10.6, 1.5 }, { 2.75, 8.6, 0.9 }, { 3, 6.8, 0.9 } } do
			local tooth = Shape.lathe(
				{ { 0.62, 0.2 }, { 0.52, -0.5 * p[3] }, { 0.16, -1.15 * p[3] }, { 0, -1.2 * p[3] } },
				{ sides = 9, colour = 0xFFFDF4, open = true }
			):Calm(0.85)
			more:Add(tooth, side * p[1], 0.15, p[2] - (if i == 1 then 0.4 else 0))
		end
	end
	return Stone.with(make, skull, more)
end

-- The lower jaw: it turns about 0, a tongue lies in it. 11 long.
local function jaw(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, -0.9, 0.6, 2.6, 0, -0.7, 8.6, 1.95 },
		{ -2, -0.7, 1, 1.7 },
		{ 2, -0.7, 1, 1.7 },
	}, 0.45)
	local out = Skin.make(Shape, field, { detail = 6, centre = { 0, -0.8, 4.5 }, reach = 12, colour = BELLY })
	out:Warp(function(x, y, z)
		return x, if y > -0.1 then -0.1 + (y + 0.1) * 0.08 else y, z
	end)
	out:Split(function(x, y, z)
		return math.min(y + 0.22, 1 - (x / 2.3) ^ 2 - ((z - 4.4) / 5.4) ^ 2)
	end, function()
		return Stone.MOUTH
	end)
	out:Split(function(_, y, _, _, ny)
		return if ny > 0.7 then -1 else y + 1.15
	end, function()
		return RED
	end)
	Skin.smooth(out, field, 0.12)
	moonlit(Stone.lit(out, { calm = 0.7, deep = 0.55 }))
	local more = Shape.new()
	more:Add(Shape.ball(Vector3.new(2.9, 1.1, 7.2), 4):Paint(Stone.TONGUE), 0, 0.1, 5)
	for side = -1, 1, 2 do
		for _, p in { { 0.9, 9.9, 0.9 }, { 1.85, 8.2, 1.3 }, { 2.25, 5.8, 0.8 } } do
			more:Add(
				Shape.lathe(
					{ { 0.5, -0.2 }, { 0.42, 0.55 * p[3] }, { 0.1, 1.3 * p[3] }, { 0, 1.35 * p[3] } },
					{ sides = 9, colour = 0xFFFDF4, open = true }
				)
					:Outward()
					:Calm(0.85),
				side * p[1],
				-0.1,
				p[2]
			)
		end
	end
	return Stone.with(make, out, more)
end

-- A brow, 4 long: he frowns with two of them.
local function brow(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { -2.1, -0.1, -0.2 }, { -0.6, 0.35, 0.2 }, { 1, 0.3, 0.2 }, { 2.2, -0.2, -0.3 } },
		function(t)
			return 0.25 + 0.55 * math.sin((t * 0.8 + 0.12) * math.pi)
		end,
		{ sides = 8, smooth = 3, colour = WINE }
	)
	return Stone.with(make, Stone.lit(out, { deep = 0.4 }))
end

-- ─── Neck and tail: links that lie over each other like scales. 3 in radius, front +z ──────

local function link(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 2.2, 2.5 },
		{ 2.85, 1.5 },
		{ 3.12, 0 },
		{ 3.3, -1.7, true },
		{ 2.5, -2.3 },
	}, { sides = 16, open = true, colour = RED })
	out:Turn(90, 0, 0)
	out:Split(function(x, y)
		return -y - 1.35 - math.abs(x) * 0.15
	end, function()
		return BELLY
	end)
	moonlit(Stone.lit(out, { calm = 0.7, deep = 0.55 }))
	local spike = cone(Shape, 0.95, 2.6, HORN, 7):Scale(0.7, 1, 1.25)
	return Stone.with(make, out, Stone.lit(spike, { deep = 0.4 }):Turn(-32, 0, 0):Move(0, 2.7, -0.4))
end

-- The end of the tail: a flame of gold, flat, 9 long, to -z.
local function tip(make)
	local Shape = make.Shape
	local out = Shape.slab(
		Shape.Outline.smooth({
			{ 0, 0 },
			{ 3.4, 2.2 },
			{ 2, 5 },
			{ 2.4, 6.4 },
			{ 0, 10 },
			{ -2.4, 6.4 },
			{ -2, 5 },
			{ -3.4, 2.2 },
		}, 3),
		1.1,
		{ puff = 0.7, rings = 2, colour = HIDE }
	)
	out:Paint(function(_, y)
		return Shape.Colour.mix(HEM, 0xFFD25A, math.clamp(y / 9, 0, 1))
	end)
	return Stone.with(make, Stone.lit(out:Turn(-90, 0, 0), { deep = 0.35, calm = 0.8 }))
end

-- ─── Body: 24 long, the neck begins at (0, 2, 8), the tail at (0, 0, -11) ───────────

local BODY = {
	{ 0, 0.4, 3.6, 5.2 },
	{ 0, -0.8, -2.6, 5.4 },
	{ 0, 0, -8, 3.6, 0, 0.2, -11.4, 2.9 },
	{ 0, 1.6, 6, 3.8, 0, 2, 8.6, 3.4 },
	{ -4, 2.4, 3.4, 2.5 }, -- where the wings grow
	{ 4, 2.4, 3.4, 2.5 },
	{ -3.8, -1.4, -6, 3 }, -- thighs
	{ 3.8, -1.4, -6, 3 },
}

local function body(make)
	local Shape = make.Shape
	local field = Skin.field(BODY, 0.6)
	local out = Skin.make(Shape, field, { detail = 10, centre = { 0, 0, -1 }, reach = 18, colour = RED })
	-- Plates across the belly, one a little darker than the next.
	out:Split(function(x, y, z)
		return -y - 1.4 - math.abs(x) * 0.42 - math.max(0, -z - 6) * 0.2
	end, function(_, _, z)
		return if math.floor((z + 20) / 2.6) % 2 == 0 then BELLY else 0xFFBE70
	end)
	scales(out, function(_, y)
		return y - 1.6
	end)
	Skin.smooth(out, field, 0.25)
	moonlit(Stone.lit(out, { calm = 0.7, deep = 0.6 }))
	local more = Shape.new()
	for i = 0, 5 do
		local z = 6 - i * 3
		local y = out:Top(0, z)
		more:Add(
			Stone.lit(
				cone(Shape, 1.15, 3.6 - math.abs(i - 2) * 0.35, HORN, 7):Scale(0.7, 1, 1.25),
				{ deep = 0.4 }
			)
				:Turn(-24, 0, 0),
			0,
			(y or 5) - 0.4,
			z
		)
	end
	return Stone.with(make, out, more)
end

-- A leg from its hip (0) down and to the front, three claws of horn. 8 long. The same left and right.
local function leg(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 0.6, -0.4 }, { 0, -2.6, -0.6 }, { 0, -5.2, 1.6 }, { 0, -6.6, 2.2 } },
		function(t)
			return 2.3 - 1.05 * t
		end,
		{ sides = 10, smooth = 3, colour = RED }
	)
	out:Add(Shape.ball(Vector3.new(3.6, 2, 4), 4):Paint(RED), 0, -6.9, 3)
	moonlit(Stone.lit(out, { calm = 0.7, deep = 0.6 }))
	local more = Shape.new()
	for i = -1, 1 do
		more:Add(Shape.ball(Vector3.new(1.35, 1.3, 2.2), 3):Paint(RED), i * 1.15, -7, 4.6)
		more:Add(Stone.lit(cone(Shape, 0.5, 1.7, HORN, 7)):Turn(104, 0, 0), i * 1.2, -7, 5.4)
	end
	return Stone.with(make, out, more)
end

-- ─── Wings: skin between bones, seen from both sides, brighter where the moon shines through ────────

local function glow(Shape: any, t: number): number
	return Shape.Colour.mix(
		Shape.Colour.mix(0xFFCB66, HIDE, math.clamp(t * 2.2, 0, 1)),
		HEM,
		math.clamp(t * 1.5 - 0.55, 0, 1)
	)
end

-- Both sides of a field of four corners { vertex, colour }, soft from corner to corner.
local function field4(out: any, p: any, q: any, r: any, s: any)
	for _, three in { { p, q, r }, { p, r, s }, { q, p, r }, { r, p, s } } do
		out:Triangle(three[1][1], three[2][1], three[3][1], three[1][2], 0.1, 0)
		local n = #out.c
		out.c[n - 1], out.c[n] = three[2][2], three[3][2]
	end
end

local function field3(out: any, p: any, r: any, s: any)
	for _, three in { { p, r, s }, { r, p, s } } do
		out:Triangle(three[1][1], three[2][1], three[3][1], three[1][2], 0.1, 0)
		local n = #out.c
		out.c[n - 1], out.c[n] = three[2][2], three[3][2]
	end
end

-- a, b: the two bones as functions of 0 to 1 -> x, y, z. The hem between them is cut in like that of an umbrella.
local function skin(
	Shape: any,
	out: any,
	a: any,
	b: any,
	rows: number,
	across: number,
	bite: number,
	sag: number
)
	local grid = {}
	for i = 0, rows do
		grid[i] = {}
		for k = 0, across do
			local s = k / across
			local bow = math.sin(math.pi * s)
			local t = i / rows * (1 - bite * bow)
			local ax, ay, az = a(t)
			local bx, by, bz = b(t)
			grid[i][k] = {
				out:Vertex(
					ax + (bx - ax) * s,
					ay + (by - ay) * s - sag * bow * math.sin(math.pi * math.min(1, t + 0.15)),
					az + (bz - az) * s
				),
				glow(Shape, t),
			}
		end
	end
	for i = 0, rows - 1 do
		for k = 0, across - 1 do
			local p, q, r, s = grid[i][k], grid[i][k + 1], grid[i + 1][k + 1], grid[i + 1][k]
			if i > 0 then
				field4(out, p, q, r, s)
			else -- all fingers begin in one point
				field3(out, p, r, s)
			end
		end
	end
end

local function straight(x: number, y: number, z: number, lift: number?): any
	return function(t)
		return x * t, y * t + (lift or 0) * math.sin(math.pi * t), z * t
	end
end
local function bone(Shape: any, along: any, from: number, to: number, till: number?): any
	local list = {}
	for i = 0, 5 do
		local x, y, z = along(i / 5 * (till or 1.03))
		list[i + 1] = { x, y, z }
	end
	return Shape.tube(list, function(t)
		return from + (to - from) * t
	end, { sides = 7, smooth = 2, colour = RED })
end

-- From the shoulder to the wrist at (22, 0, 0).
local function wing_arm(make)
	local Shape = make.Shape
	local out = Shape.new()
	local arm = function(t)
		return 22 * t, 1.6 * math.sin(math.pi * t), 3 * math.sin(math.pi * t)
	end
	-- Between the arm and the hem: strips from front to back.
	local rows, across = 5, 7
	local grid = {}
	for k = 0, across do
		local s = k / across
		local ax, ay, az = arm(s)
		local hem = -(13 + 7 * s) * (1 - 0.3 * math.sin(math.pi * s))
		for i = 0, rows do
			local t = i / rows
			grid[i * 20 + k] = {
				out:Vertex(
					ax,
					ay * (1 - t) - 1.6 * math.sin(math.pi * s) * math.sin(math.pi * t),
					az + (hem - az) * t
				),
				glow(Shape, t),
			}
		end
	end
	for i = 0, rows - 1 do
		for k = 0, across - 1 do
			field4(out, grid[i * 20 + k], grid[i * 20 + k + 1], grid[i * 20 + 21 + k], grid[i * 20 + 20 + k])
		end
	end
	out:Add(bone(Shape, arm, 1.7, 1.15, 1))
	return Stone.with(make, Stone.lit(out, { deep = 0.4, calm = 0.75 }))
end

-- From the wrist (0): four fingers, the last one lies along -z, where the arm's skin ends.
local function wing_hand(make)
	local Shape = make.Shape
	local fingers = {
		straight(31, 0, 4, 1.4),
		straight(29, 0, -11, 1),
		straight(17, 0, -21, 0.6),
		straight(0, 0, -20, 0),
	}
	local out = Shape.new()
	for i = 1, 3 do
		skin(Shape, out, fingers[i], fingers[i + 1], 5, 5, 0.2, 1.3)
	end
	for i, finger in fingers do
		out:Add(bone(Shape, finger, if i == 1 then 1.15 else 0.75, 0.2))
	end
	Stone.lit(out, { deep = 0.4, calm = 0.75 })
	-- A thumb of horn.
	out:Add(Stone.lit(cone(Shape, 0.8, 4.2, HORN, 7)):Turn(66, 24, 0), 0.4, 0.5, 0.4)
	return Stone.with(make, out)
end

return Far.Recipes({
	["castle/dragon_head"] = { landmark = true, make = head },
	["castle/dragon_jaw"] = jaw,
	["castle/dragon_brow"] = brow,
	["castle/dragon_link"] = link,
	["castle/dragon_tip"] = tip,
	["castle/dragon_body"] = { landmark = true, make = body },
	["castle/dragon_leg"] = leg,
	["castle/dragon_arm"] = wing_arm,
	["castle/dragon_hand"] = wing_hand,
}, {}, {
	["castle/dragon_body"] = 0.003,
	["castle/dragon_hand"] = 0.004,
	["castle/dragon_head"] = 0.003,
	["castle/dragon_jaw"] = 0.004,
	["castle/dragon_leg"] = 0.006,
})
