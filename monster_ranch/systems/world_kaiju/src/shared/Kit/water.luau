-- The sea of the film is a paddling pool: rings full of air, a floor of vinyl with fish printed on it, a duck, a toy ship. From below one
-- sees that floor, and the soles of whoever stands in it. One of them gives way like a bag of water, somebody has slept in there.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local RUBBER = 0xFFD23E

-- A ring of air, `r` thick, `far` from the middle, in `count` stripes. Lies flat.
local function tyre(Shape: any, far: number, r: number, count: number, a: any, b: any, sides: number): any
	local ring = Shape.tube(
		Bay.ring(count * 3, function()
			return far
		end),
		r,
		{ closed = true, sides = sides, smooth = 1, colour = a, soft = 180 }
	):Turn(90, 0, 0)
	ring:Split(function(x, _, z)
		return sin(math.atan2(z, x) * count / 2)
	end, b)
	return ring
end

-- A round sheet at height y that faces up or down, in rings of one tone each: rows = { { radius, colour }, ... }.
local function sheet(Shape: any, rows: any, y: number, down: boolean, count: number): any
	local out = Shape.new()
	local of = Shape.Colour.of
	local last
	for k, row in rows do
		local ring = {}
		for i = 1, if k == 1 then 1 else count do
			local a = i / count * 2 * pi
			local r = row[1] * (1 + (if k < #rows then 0.03 * sin(a * 5 + k) else 0))
			ring[i] = out:Vertex(cos(a) * r, y + (row[3] or 0), sin(a) * r)
		end
		for i = 1, if k == 1 then 0 else count do
			local n = i % count + 1
			if k == 2 then
				if down then
					out:Triangle(last[1], ring[i], ring[n], of(row[2]), -1, 0)
				else
					out:Triangle(last[1], ring[n], ring[i], of(row[2]), -1, 0)
				end
			elseif down then
				out:Quad(last[i], ring[i], ring[n], last[n], of(row[2]), -1, 0)
			else
				out:Quad(last[i], last[n], ring[n], ring[i], of(row[2]), -1, 0)
			end
		end
		last = ring
	end
	return out:Calm(0.9)
end

-- A fish as it is printed on such a floor, `size` long.
local function fish(Shape: any, size: number, colour: any): any
	local out = Bay.leaf(
		Shape,
		Shape.Outline.smooth(
			{ { 0.5, 0 }, { 0.2, 0.26 }, { -0.2, 0.2 }, { -0.34, 0 }, { -0.2, -0.2 }, { 0.2, -0.26 } },
			1
		),
		colour
	)
	out:Add(Bay.leaf(Shape, { { -0.28, 0 }, { -0.56, 0.24 }, { -0.5, 0 }, { -0.56, -0.24 } }, colour))
	out:Add(Bay.disc(Shape, 0.14, 0.14, Bay.INK, 7), 0.26, 0.06, 0.012)
	return out:Scale(size)
end

-- A duck of rubber, `size` high, looks along +z.
local function duck(Shape: any, size: number): (any, any)
	local body = Shape.ball(V(0.86, 0.56, 1.06), 3):Paint(RUBBER):Move(0, 0.24, 0)
	body:Add(Shape.ball(V(0.62, 0.62, 0.6), 3):Paint(RUBBER), 0, 0.68, 0.24)
	body:Add(
		Shape.lathe({ { 0, 0 }, { 0.17, 0.02 }, { 0, 0.26 } }, { sides = 7, colour = 0xFF7A2E })
			:Scale(1.3, 1, 0.6)
			:Turn(90, 0, 0),
		0,
		0.64,
		0.5
	)
	body:Add(
		Shape.lathe({ { 0, 0 }, { 0.2, 0.05 }, { 0, 0.42 } }, { sides = 7, colour = RUBBER })
			:Scale(1, 1, 0.6)
			:Turn(-55, 0, 0),
		0,
		0.36,
		-0.4
	)
	local face = Shape.new()
	for side = -1, 1, 2 do
		face:Add(Bay.disc(Shape, 0.14, 0.17, Bay.INK, 8):Turn(-8, side * 26, 0), side * 0.15, 0.78, 0.52)
	end
	return body:Scale(size), face:Scale(size)
end

local FLOOR = { { 0, 0 }, { 13, 0x16A2B4 }, { 25, 0x1CB2BE }, { 34, 0x2BC6C6 }, { 41, 0x7BE6D6 } }

local function pool(make: any): any
	local Shape = make.Shape
	local rings = tyre(Shape, 44, 6.6, 12, Bay.RED, Bay.CREAM, 9)
	rings:Add(tyre(Shape, 45, 6.6, 12, Bay.CREAM, 0xFF8A3C, 9), 0, 11, 0)
	-- The plug through which it was blown up.
	rings:Add(
		Shape.lathe({ { 0, 0 }, { 1.7, 0 }, { 1.7, 2.6 }, { 0, 3 } }, { sides = 7, colour = Bay.GOLD })
			:Turn(0, 0, -70),
		51,
		1,
		0
	)
	local body, dark = Shape.new(), Shape.new()
	for i, at in { { 16, 18, 12, 200 } } do
		local toy, face = duck(Shape, at[3])
		body:Add(toy:Turn(0, at[4], 0), at[1], 7.4, at[2])
		dark:Add(face:Turn(0, at[4], 0), at[1], 7.4 + i * 0, at[2])
	end
	rings:Add(body)
	local pieces = make.Craft.toon(rings, Bay.look(20, 0.42, { shade = 0.24 }))
	local all = pieces[1].shape
	all:Add(dark:Minor())
	-- The floor from below, and what is printed on it.
	all:Add(sheet(Shape, FLOOR, -3.2, true, 32))
	for i = 0, 7 do
		local a = i / 8 * 2 * pi + 0.3
		local far = if i % 2 == 0 then 31 else 21
		local colour = ({ 0xFFF1D0, 0xFF9A5C, 0xFFD23E, 0xFF9A5C })[i % 4 + 1]
		local print = if i % 2 == 0
			then fish(Shape, 13, colour)
			else Bay.leaf(Shape, Shape.Outline.star(5, 4.6, 2.2, 0.3), colour)
		all:Add(print:Turn(0, 0, i * 63):Turn(90, 0, 0):Minor(), cos(a) * far, -3.5, sin(a) * far)
	end
	-- The water from above, rings of light on it.
	all:Add(
		sheet(
			Shape,
			{ { 0, 0 }, { 12, 0x12859C }, { 24, 0x1899AC }, { 33, 0x25B4BC }, { 40, 0x8CEBDC } },
			7.6,
			false,
			32
		)
	)
	for i, at in { { 16, 18, 11 }, { -21, -11, 8 }, { -8, 22, 6 } } do
		all:Add(
			Shape.lathe(
				{ { at[3] + 0.9, 0 }, { at[3], 0.02 } },
				{ sides = 14, open = true, colour = Bay.FOAM }
			)
				:Minor()
				:Calm(0.9),
			at[1],
			8 + i * 0.05,
			at[2]
		)
	end
	return pieces
end

-- The roof leans to where the flyer is in the picture (Stack/Dough).
local function lean(shape: any): any
	for i = 1, #shape.z do
		shape.z[i] -= 0.24 * shape.y[i]
	end
	return shape
end

-- Light that comes in where it tears.
local function cracks(Shape: any): any
	local out = Shape.new()
	for i = 1, 7 do
		local points = {}
		for k = 0, 4 do
			local a = (i / 7 + (if k % 2 == 0 then 0.012 else -0.014) * (1 + i % 3)) * 2 * pi
			local wide = 46 * ({ 0.66, 0.8, 0.9, 0.94, 0.96 })[k + 1]
			points[k + 1] = { cos(a) * wide, 90 - k * (9 + i % 4 * 3), sin(a) * wide }
		end
		out:Add(Shape.tube(points, function(t)
			return 1.7 * (1 - t) + 0.15
		end, { sides = 3, smooth = 1, colour = 0xFFE7A0 }))
	end
	return out
end

-- The floor of the pool gives way: a bag of water; in its roof an octopus who plays the sea monster and has fallen asleep at work, its
-- cardboard hood on its head. kind "bag", "nap" or "wide".
local function dough(kind: string): any
	return function(make)
		local Shape = make.Shape
		local bag = Shape.lathe({
			{ 60, 2 },
			{ 63, -7 },
			{ 55, -13 },
			{ 50, 0 },
			{ 47, 20 },
			{ 49, 40 },
			{ 44, 62 },
			{ 43, 78 },
			{ 33, 91 },
			{ 17, 98 },
			{ 0, 100 },
		}, { sides = 20, open = true, soft = 180, colour = 0xFFFFFF })
		bag:Paint(function(_, y)
			local thin = math.clamp(y / 100, 0, 1)
			return Shape.Colour.mix(0x128AA4, 0xFF9A6C, math.clamp((thin - 0.42) / 0.3, 0, 1))
		end)
		bag:Calm(0.9)
		if kind == "bag" then
			return { make.Craft.piece(lean(bag), "SmoothPlastic") }
		end
		bag:Turn(-90, 0, 0) -- its roof is the front now
		local awake = kind == "wide"
		local face = Shape.new()
		for side = -1, 1, 2 do
			if awake then
				Bay.on(bag, Bay.eye(Shape, 15, { 0, 0.2 }), side * 13, 9, face, 2)
			else
				Bay.on(
					bag,
					Bay.line(Shape, { { -7, 1.6 }, { -3, -2.2 }, { 3, -2.2 }, { 7, 1.6 } }, 1.7),
					side * 15,
					6,
					face,
					2
				)
			end
			Bay.on(bag, Bay.disc(Shape, 9, 6, 0xF0584C, 10):Plain("ball"), side * 23, -4, face, 2)
			-- Two arms, suckers on them: they hold on to the floor.
			local arm, dots = {}, {}
			for k, p in { { 20, -34 }, { 32, -24 }, { 38, -8 }, { 34, 4 }, { 28, 2 } } do
				local y = p[2] + (if awake then 8 * (k / 5) else 0)
				arm[k] = { side * p[1], y, (bag:Front(side * p[1], y) or 56) + 2 }
				if k < 5 then
					dots[k] = arm[k]
				end
			end
			face:Add(
				Shape.tube(
					arm,
					{ 5, 4.6, 3.8, 2.8, 1.6 },
					{ sides = 6, smooth = 2, colour = 0xFF7A52, soft = 180 }
				)
					:Calm(0.8)
			)
			for k, p in dots do
				face:Add(
					Bay.disc(Shape, 4.4 - k * 0.6, 4.4 - k * 0.6, 0xFFD0B0, 8),
					p[1],
					p[2],
					p[3] + 5.2 - k * 0.6
				)
			end
		end
		-- The hood: a strip of a box over the forehead, teeth along its edge, its eyes on it. It slips when somebody wakes up.
		local slip = if awake then 6 else 0
		local hood = Shape.new()
		hood:Add(Bay.board(Shape, {
			{ -27, 0 },
			{ 27, 0 },
			{ 24, 17 },
			{ 9, 20 },
			{ -9, 20 },
			{ -24, 17 },
		}, 3))
		hood:Add(Bay.teeth(Shape, 52, 7, 8, 1.6), 0, 0.6, 1)
		for side = -1, 1, 2 do
			hood:Add(Bay.eye(Shape, 10, { side * 0.7, side * 0.5 }), side * 12, 12, 2.2)
			hood:Add(
				Bay.board(Shape, { { -4, 0 }, { 4, 0 }, { side * 3, 10 } }, 2.4, 0x24A89E):Minor(),
				side * 21,
				15,
				0
			)
		end
		hood:Add(Bay.tape(Shape, 16, 4.4, 24), 0, 14, 2.1)
		Bay.on(bag, hood:Turn(0, 0, if awake then 9 else -4), 0, 20 + slip, face, 4, 0.7)
		if awake then
			Bay.on(bag, Bay.gasp(Shape, 9, 11), 0, -8, face, 2)
		else
			Bay.on(bag, Bay.line(Shape, { { -5, 1 }, { 0, -1.4 }, { 5, 1 } }, 1.6), 0, -6, face, 2)
			-- Fast asleep: a bubble at its nose.
			Bay.on(bag, Bay.disc(Shape, 11, 11, 0x9FF0E4, 14), 9, -13, face, 3)
			Bay.on(bag, Bay.disc(Shape, 3, 3.6, 0xFFFFFF, 8), 6.6, -10.4, face, 3.6)
		end
		local pieces = { make.Craft.piece(lean(face:Turn(90, 0, 0)), "SmoothPlastic") }
		if awake then
			pieces[2] = make.Craft.piece(lean(cracks(Shape)), "Neon", { light = true })
		end
		return pieces
	end
end

return Far.Recipes(
	Skin.matte({
		["kaiju/pool"] = { landmark = true, make = pool },
		["kaiju/pool_bag"] = dough("bag"),
		["kaiju/pool_nap"] = dough("nap"),
		["kaiju/pool_wide"] = dough("wide"),
		-- What is left when somebody has gone through: a crown of water that stands still for a moment.
		["kaiju/splash"] = function(make)
			local Shape = make.Shape
			local crown = Shape.lathe(
				{ { 30, -2 }, { 34, 6 }, { 40, 22 }, { 38, 22 }, { 29, 6 }, { 25, -2 }, { 30, -2 } },
				{ sides = 42, open = true, colour = Bay.SEA }
			):Outward()
			crown:Warp(function(x, y, z)
				if y > 12 then
					local a = math.atan2(z, x)
					local tip = 0.5 + 0.5 * sin(a * 6 + 0.3) -- six round tongues of water, no spikes
					local out = 1 + 0.2 * tip
					return x * out, y - 10 + (15 + 5 * sin(a * 2)) * tip, z * out
				end
				return x, y, z
			end)
			crown:Split(function(_, y)
				return y - 15
			end, Bay.FOAM)
			local pieces = { make.Craft.piece(crown:Calm(0.8), "SmoothPlastic") }
			for i = 0, 5 do
				local a = (i + 0.2) / 6 * 2 * pi
				pieces[1].shape:Add(
					Shape.ball(4 + 2 * (i % 3), 2):Paint(if i % 2 == 0 then Bay.FOAM else Bay.SEA):Minor(),
					cos(a) * 46,
					32 + 7 * sin(i * 2.1),
					sin(a) * 46
				)
			end
			return pieces
		end,
		-- A ship out of the bath, 15 long, sails to +z: one funnel, a face, and it is not at ease.
		["kaiju/ship"] = function(make)
			local Shape = make.Shape
			local ship = Shape.slab(
				Shape.Outline.smooth({
					{ 3, -5.6 },
					{ 3.5, 0 },
					{ 2.6, 4.6 },
					{ 0, 8.4 },
					{ -2.6, 4.6 },
					{ -3.5, 0 },
					{ -3, -5.6 },
				}, 1),
				3.6,
				{ round = 0.5, steps = 1, colour = Bay.RED }
			):Turn(90, 0, 0)
			ship:Split(function(_, y)
				return y - 0.7
			end, Bay.CREAM)
			ship:Add(
				Shape.box(V(4.4, 3.2, 5.6), { round = 0.7, steps = 1, colour = Bay.CREAM }),
				0,
				3.3,
				-0.8
			)
			ship:Add(
				Shape.lathe(
					{ { 1.1, 0 }, { 1.2, 4 }, { 0.85, 4 }, { 0.85, 3 } },
					{ sides = 9, open = true, colour = 0xFF8A3C }
				)
					:Outward()
					:Turn(-7, 0, 0),
				0,
				4.8,
				-1.4
			)
			local pieces = make.Craft.toon(ship, Bay.look(9, 0.22))
			local face = pieces[1].shape
			for side = -1, 1, 2 do
				face:Add(Bay.eye(Shape, 1.35, { -side * 0.2, 0.7 }), side * 0.95, 3.7, 2.04)
			end
			face:Add(Bay.gasp(Shape, 1, 1.15), 0, 2.5, 2.04)
			return pieces
		end,
	}),
	{ { "kaiju/pool", 0.02 }, "kaiju/ship" },
	{ ["kaiju/pool"] = 0.008, ["kaiju/splash"] = 0.004 },
	{ ["kaiju/pool"] = 0.02 }
)
