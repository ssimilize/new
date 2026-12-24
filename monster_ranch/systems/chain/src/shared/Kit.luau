--[[
	Chain, the things: the brick with a sleepy face. A wooden toy block 8 studs high, 5 wide and 2.6 deep; its foot is its origin and
	it looks along +z, and along -z as well: whichever way it falls, one sees a face. The face is three things of which one is seen:
	asleep, "oh!", and giggling.
	And what a chain earns: the bow on its first link, the cords over the gate with a flag for each kind of thing, the paw of the one below.
]]

local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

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

-- 4 across, its foot is its origin: it sits on whatever begins the best chain.
recipes["toon/chain_bow"] = function(make)
	local Shape = make.Shape
	local bow = Bits.bow(Shape, 4, 0xFF4F8B):Move(0, 1, 0)
	return make.Craft.toon(bow, { unit = 3, line = 0.1, strokes = 0, shine = false })
end

-- One flag, 1.4 wide and 2 long, hanging from its origin. Its colour is that of its thing.
recipes["toon/chain_flag"] = function(make)
	local Shape = make.Shape
	local cloth = Shape.slab(
		{ { -0.7, 0 }, { 0.7, 0 }, { 0.62, -1.1 }, { 0, -2.1 }, { -0.62, -1.1 } },
		0.16,
		{
			round = 0.05,
			steps = 1,
			colour = 0xFFFFFF,
		}
	)
	return make.Craft.toon(cloth, { unit = 2, line = 0.07, strokes = 0, shine = false })
end

-- Two poles 19 apart beside the gate, with one cord or two; client/Honours knows how far a cord sags.
for rows = 1, 2 do
	recipes["toon/chain_cord_" .. rows] = function(make)
		local Shape = make.Shape
		local high = 15.2 + 3 * rows
		local poles = Shape.new()
		for _, side in { -1, 1 } do
			poles:Add(
				Shape.tube(
					{ { side * 9.5, 0, 0 }, { side * 9.6, high / 2, 0.15 }, { side * 9.5, high, 0 } },
					0.34,
					{
						sides = 7,
						smooth = 2,
						cap = "round",
						colour = Bits.CREAM,
					}
				)
			)
			poles:Add(Shape.ball(1.2, 2):Paint(Bits.GOLD), side * 9.5, high + 0.4, 0)
			poles:Add(Bits.pebble(Shape, 1.8, 0xB9C4D8, side + 5), side * 9.5, 0, 0.3)
		end
		local cords = Shape.new()
		for row = 1, rows do
			local line = {}
			for i = 0, 10 do
				local u = i / 5 - 1
				line[i + 1] = { u * 9.4, 15 + 3 * row - 2.4 * (1 - u * u), 0 }
			end
			cords:Add(Shape.tube(line, 0.1, { sides = 4, smooth = 0, colour = 0x8A5148 }))
		end
		local pieces = make.Craft.toon(poles, { unit = 5, line = 0.12, strokes = 0, shine = false })
		pieces[1].shape:Add(cords)
		return pieces
	end
end

-- The paw of the one who carries it all, in the green of its fur: an arm out of the slope and a palm that looks up and to +z. Made for a
-- brick 96 high: what it catches lies 30 over its origin.
recipes["toon/chain_paw"] = function(make)
	local Shape = make.Shape
	local FUR, PAD = 0x6CCB58, 0xFF9FC4
	local arm = Shape.tube({ { 0, -9, -9 }, { 0, 4, -8 }, { 0, 15, -4 }, { 0, 21, 0 } }, function(t)
		return 9.5 - 2.5 * t
	end, { sides = 10, smooth = 1, cap = "round", colour = FUR })
	-- built lying flat, then tilted towards what falls
	local hand = Shape.ball(Vector3.new(27, 11, 25), 3, 2.4):Paint(FUR)
	for i = -1.5, 1.5 do
		local a = math.rad(i * 27)
		hand:Add(
			Shape.ball(Vector3.new(9, 9.5, 10.5), 2):Paint(FUR),
			math.sin(a) * 13.5,
			1.4,
			math.cos(a) * 13.5
		)
	end
	local pads = Shape.new()
	pads:Add(Shape.ball(Vector3.new(14, 3.4, 11), 2, 2.4):Paint(PAD), 0, 4.6, -2)
	for i = -1.5, 1.5 do
		local a = math.rad(i * 27)
		pads:Add(
			Shape.ball(Vector3.new(5, 2.4, 5.4), 2):Paint(PAD),
			math.sin(a) * 13.3,
			5.7,
			math.cos(a) * 13.3
		)
	end
	for _, shape in { hand, pads } do
		shape:Turn(26, 0, 0):Move(0, 24.6, 0)
	end
	arm:Add(hand)
	for i = 0, 6 do
		local a = i / 7 * 2 * math.pi
		pads:Add(Bits.tuft(Shape, 5, 0x4FBF45, 4, i), math.cos(a) * 11, 0, math.sin(a) * 9 - 6)
	end
	local pieces = make.Craft.toon(arm, { unit = 24, line = 0.5, strokes = 0, shine = false })
	pieces[1].shape:Add(pads)
	return pieces
end

return recipes
