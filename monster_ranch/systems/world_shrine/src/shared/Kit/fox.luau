-- The fox as long as a train, in pieces that follow one line: head, neck with rope and bell, barrels that lie in each other so
-- that they read as one body, legs, tails that end in cold fire. All look along +z.
local Feast = require(script.Parent.Parent.Feast)
local Fox = require(script.Parent.Parent.Fox)
local Skin = require(script.Parent.Parent.Skin)

local cos, sin, pi = math.cos, math.sin, math.pi
local LOOK =
	{ unit = 16, line = 0.34, strokes = 0, shine = false, shade = 0.17, level = 0.02, ink = Feast.INK }

-- One barrel, 12 from its middle to the next: red flames along the back, a cold belly.
local BARREL = Skin.field({ { 0, 0, 5.5, 9.6, 0, 0, -5.5, 10.2 } }, 0.5)

local function barrel(Shape: any, seed: number, mane: boolean?): any
	local body =
		Skin.make(Shape, BARREL, { detail = 4, reach = 30, fine = 5.6, near = 0.4, colour = Feast.SNOW })
	body:Split(function(x, y, z)
		return -y - 6.4 - 0.9 * sin(z * 0.52 + seed)
	end, Feast.PALE)
	if mane ~= false then
		for k = 0, 2 do
			local lock = Fox.lock(Shape, 13 + 2.6 * sin(seed * 2 + k * 2.4), 3.2, 62, Feast.LACQUER)
				:Turn(0, 180, 0)
				:Turn(-34, 0, 9 * sin(seed + k * 2))
			body:Add(lock, 0.9 * sin(seed * 3 + k * 2.1), 8.4, 4.6 - k * 4)
		end
	end
	return body
end

-- Red on her side: a curl, as on a mask. side -1 left, 1 right.
local function curl(Shape: any, into: any, side: number, size: number, y: number, z: number)
	local points = {}
	for i = 0, 9 do
		local a = i / 9 * 1.55 * 2 * pi
		local r = size * (1 - i / 9 * 0.8)
		local py, pz = y + sin(a) * r, z - cos(a) * r - size * 0.2
		points[i + 1] = { side * math.sqrt(math.max(1, (10 - pz * 0.055) ^ 2 - py * py)), py, pz }
	end
	into:Add(Shape.tube(points, function(share)
		return size * (0.1 + 0.13 * sin(math.min(share * 1.2, 1) * pi))
	end, { sides = 4, smooth = 2, colour = Feast.LACQUER, soft = 180 })
		:Calm(0.92)
		:Minor())
end

local function finish(make: any, body: any, field: any, near: number?): any
	local pieces = make.Craft.toon(body, LOOK)
	Skin.smooth(pieces[1].shape, field, near or 0.3)
	return pieces
end

return {
	-- Its origin is where the neck joins.
	["shrine/fox_head"] = {
		landmark = true,
		make = function(make)
			local head, marks, field = Fox.head(make.Shape, 1, { look = { 0.2, -0.2 } })
			local pieces = finish(make, head, field)
			pieces[1].shape:Add(marks)
			pieces[1].shape:Move(0, 0, 9)
			return pieces
		end,
	},
	-- The same, content: eyes shut.
	["shrine/fox_nap"] = {
		landmark = true,
		make = function(make)
			local head, marks, field = Fox.head(make.Shape, 1, { eyes = "shut" })
			local pieces = finish(make, head, field)
			pieces[1].shape:Add(marks)
			pieces[1].shape:Move(0, 0, 9)
			return pieces
		end,
	},
	-- Neck and chest: a ruff of fur, a rope as for a holy tree, strips of paper, a bell as large as a hut.
	["shrine/fox_neck"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local neck = barrel(Shape, 1)
			for i = 1, 11 do
				local a = (i - 0.5) / 11 * 2 * pi
				local low = 0.5 - 0.5 * sin(a) -- 1 below
				local lock = Fox.lock(Shape, 8 + 5 * low + 1.2 * sin(i * 2.2), 3.4, 26)
					:Turn(0, 180, 0)
					:Turn(-62, 0, 0)
					:Turn(0, 0, math.deg(a) - 90)
				neck:Add(lock, cos(a) * 8.2, sin(a) * 8.2 - 0.6, 1.5)
			end
			local points = {}
			for i = 1, 12 do
				local a = i / 12 * 2 * pi
				points[i] = { cos(a) * 10.3, sin(a) * 10.3 - 0.6, 4.6 - 1.6 * sin(a) }
			end
			local rope =
				Shape.tube(points, 1.35, { closed = true, sides = 6, smooth = 1, colour = Feast.STRAW })
			rope:Split(function(x, y, z)
				return sin(math.atan2(y, x) * 12 + z * 0.9) - 0.3
			end, 0xD9A552)
			neck:Add(rope)
			local bell = Shape.lathe(
				{ { 0, 2.6 }, { 1.6, 2.2 }, { 2.7, 0.6 }, { 2.7, -0.8 }, { 1.6, -2.3 }, { 0, -2.6 } },
				{
					sides = 12,
					smooth = 1,
					colour = Feast.GOLD,
				}
			)
			bell:Split(function(_, y, z)
				return if z > 0 then 0.35 - math.abs(y + 0.9) else -1
			end, Feast.INK)
			neck:Add(bell:Scale(1.3), 0, -12.6, 7.6)
			local pieces = finish(make, neck, BARREL)
			for side = -1, 1, 2 do
				pieces[1].shape:Add(Feast.bolt(Shape, 5.6):Turn(0, side * 30, 0):Minor(), side * 6, -9.4, 8)
			end
			return pieces
		end,
	},
	["shrine/fox_body"] = function(make)
		local pieces = finish(make, barrel(make.Shape, 2), BARREL)
		for side = -1, 1, 2 do
			curl(make.Shape, pieces[1].shape, side, 3.4, 1, 0.5)
		end
		return pieces
	end,
	-- With a lamp on her back, on a pole of lacquer: she lights the way for those behind.
	["shrine/fox_lamp"] = function(make)
		local Shape = make.Shape
		local body = barrel(Shape, 5)
		body:Add(
			Shape.tube(
				{ { 0, 9, 0 }, { 0, 18, 0.5 }, { 0, 22, 2.6 }, { 0, 21, 5.6 } },
				0.55,
				{ sides = 5, smooth = 1, colour = Feast.WINE }
			)
		)
		local pieces = finish(make, body, BARREL)
		local lamp, cap = Feast.lantern(Shape, 7, { round = true, ribs = 2, sides = 9 })
		pieces[1].shape:Add(cap:Minor(), 0, 16.4, 5.6)
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(lamp:Move(0, 16.4, 5.6), "Neon", { light = true }) }
		)
	end,
	-- A leg, held at the hip, that ends in a paw with a red sock. 17 long.
	["shrine/fox_leg"] = function(make)
		local Shape = make.Shape
		local leg = Shape.tube(
			{ { 0, 2, -1 }, { 0, -4, -1.5 }, { 0, -9, 0.6 }, { 0, -13.5, 0 } },
			function(share)
				return 4.6 - 2.3 * share ^ 0.7
			end,
			{ sides = 8, smooth = 2, colour = Feast.SNOW }
		)
		leg:Split(function(_, y)
			return -y - 9.4
		end, Feast.LACQUER)
		leg:Add(Shape.ball(Vector3.new(6.2, 4.4, 7.6), 3, 2.5):Paint(Feast.LACQUER), 0, -14.4, 1.6)
		local pieces = make.Craft.toon(leg, LOOK)
		-- The sole: seen from below, where everybody is.
		pieces[1].shape:Add(Feast.paw(Shape, 5, Feast.PALE):Turn(90, 0, 0), 0, -16.72, 1.8)
		return pieces
	end,
	-- A tail, held at its root, 62 long to -z: thin, then fat, and at its end cold fire.
	["shrine/fox_tail"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 7 do
			local u = i / 7
			points[i + 1] = { 0, 15 * sin(u * 2.5) + 5 * u, -60 * u }
		end
		local tail = Shape.tube(points, function(share)
			return 1.3 + 8.6 * sin(math.min(share * 1.1, 1) ^ 1.45 * pi) ^ 0.85
		end, { sides = 10, smooth = 2, cap = "point", colour = Feast.SNOW, soft = 180 })
		local function wave(y: number, x: number, seed: number): number
			return 3.4 * sin(math.atan2(x, y - 14) * 5 + seed)
		end
		tail:Split(function(x, y, z)
			return -z - 38 - wave(y, x, 0)
		end, 0x9FEBFF)
		tail:Split(function(x, y, z)
			return -z - 48 - wave(y, x, 1)
		end, 0x46A8FF)
		tail:Split(function(x, y, z)
			return z + 11 + wave(y, x, 2) * 0.6
		end, Feast.LACQUER)
		return make.Craft.toon(tail, LOOK)
	end,
}
