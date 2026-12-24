--[[
	Chain, the things: the brick with a sleepy face. A wooden toy block 8 studs high, 5 wide and 2.6 deep; its foot is its origin and
	it looks along +z, and along -z as well: whichever way it falls, one sees a face. The face is three things of which one is seen:
	asleep, "oh!", and giggling.
]]

local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local CORAL, WOOD = 0xFF7A6B, 0xE89A5C
local FRONT = 1.27

local recipes: { [string]: any } = {}

recipes["toon/home_brick"] = function(make)
	local Shape = make.Shape
	local brick = Shape.box(Vector3.new(4.8, 7, 2.4), { round = 0.3, steps = 2, colour = CORAL })
		:Move(0, 4, 0)
	-- A cap of bare wood at each end, a little wider: what it stands on, and what it knocks with.
	for _, y in { 0.65, 7.35 } do
		brick:Add(Shape.box(Vector3.new(5, 1.3, 2.6), { round = 0.4, steps = 2, colour = WOOD }), 0, y, 0)
	end
	local pieces = make.Craft.toon(brick, { unit = 5, line = 0.16, strokes = 0, shine = false, shade = 0.22 })
	return pieces
end

local function face(build: (any, any) -> ()): any
	return function(make)
		local Shape = make.Shape
		local it = Shape.new()
		for _, side in { -1, 1 } do
			-- Round, not painted: the plain version of a face for a weak phone is its cheeks.
			it:Add(
				Shape.ball(Vector3.new(0.88, 0.52, 0.2), 1):Paint(Shape.Colour.of(Ink.CHEEK)):Soft(180),
				side * 1.72,
				3.5,
				FRONT - 0.03
			)
		end
		build(Shape, it)
		it:Add(it:Clone():Turn(0, 180, 0))
		return { make.Craft.piece(it, "SmoothPlastic") }
	end
end

-- Lids like two hammocks, a small mouth that is a little open.
recipes["toon/home_brick_sleep"] = face(function(Shape, it)
	for _, side in { -1, 1 } do
		it:Add(
			Ink.line(Shape, { { -0.6, 0.12 }, { 0, -0.28 }, { 0.6, 0.12 } }, 0.15),
			side * 1.05,
			4.5,
			FRONT
		)
	end
	it:Add(Ink.disc(Shape, 0.42, 0.34, Ink.INK, 9):Minor(), 0, 3.3, FRONT)
end)

recipes["toon/home_brick_oh"] = face(function(Shape, it)
	for _, side in { -1, 1 } do
		it:Add(Ink.eye(Shape, 1.5, { look = { 0, 0.5 } }), side * 1.05, 4.6, FRONT)
	end
	it:Add(Ink.disc(Shape, 0.8, 1.05, Ink.INK, 12):Minor(), 0, 2.85, FRONT)
	it:Add(Ink.disc(Shape, 0.45, 0.4, 0xE0566B, 10):Minor(), 0, 2.6, FRONT + 0.05)
end)

recipes["toon/home_brick_giggle"] = face(function(Shape, it)
	for _, side in { -1, 1 } do
		it:Add(Ink.line(Shape, { { -0.6, -0.2 }, { 0, 0.36 }, { 0.6, -0.2 } }, 0.17), side * 1.05, 4.5, FRONT)
	end
	it:Add(Ink.mouth(Shape, 1.9, 1.15), 0, 3.6, FRONT)
end)

return recipes
