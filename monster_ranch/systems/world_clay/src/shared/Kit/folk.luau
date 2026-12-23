-- Who lives in Clay Canyon. All of them move twelve pictures a second (World.Life does that for everything of clay).
local Clay = require(script.Parent.Parent.Clay)

local RED, OCHRE, CREAM, TEAL, BROWN = Clay.RED, Clay.OCHRE, Clay.CREAM, Clay.TEAL, Clay.BROWN

local function legs(Shape, body: any, spots: any, tall: number, thick: number, colour)
	for _, at in spots do
		body:Add(
			Shape.lathe(
				{ { thick * 1.25, 0 }, { thick, tall * 0.4 }, { thick, tall } },
				{ sides = 6, colour = colour, open = true, soft = 180 }
			),
			at[1],
			0,
			at[2]
		)
	end
end

-- The goat who throws and never hits: 11 high. raise = her arm (she stands on two legs), back or forward.
local function goat(make, arm: any, look: any, mouth: string)
	local Shape = make.Shape
	local body = Shape.lathe(
		{ { 0, 0.5 }, { 2.4, 0.8 }, { 2.9, 3 }, { 2.1, 6 }, { 1.5, 7.4 }, { 0, 8 } },
		{ sides = 10, smooth = 1, colour = CREAM }
	)
	legs(Shape, body, { { 1.2, 0.3 }, { -1.2, 0.3 } }, 1.6, 0.9, BROWN)
	body:Paint(TEAL, function(_, y)
		return y > 3.2 and y < 4.4
	end)
	local head = Shape.ball(Vector3.new(3.6, 3.5, 3.8), 2):Paint(CREAM):Move(0, 9.2, 0.7)
	head:Add(Shape.ball(Vector3.new(2.5, 1.9, 2.2), 2):Paint(Clay.PINK), 0, 8.3, 2.4)
	body:Add(head)
	for _, side in { -1, 1 } do
		body:Add(
			Clay.roll(
				Shape,
				{ { side * 0.9, 10.6, 0.2 }, { side * 1.5, 12.6, -0.6 }, { side * 2.6, 13.2, -1.8 } },
				function(t)
					return 0.62 - 0.35 * t
				end,
				OCHRE,
				5
			)
		)
		body:Add(
			Shape.ball(Vector3.new(2.6, 0.9, 1.3), 1):Paint(CREAM):Turn(0, 0, -side * 22),
			side * 2.5,
			9.5,
			0
		)
	end
	-- A beard, a tail, and the arms.
	body:Add(Clay.roll(Shape, { { 0, 7.4, 2.8 }, { 0.2, 5.9, 3.1 } }, 0.5, BROWN, 5))
	body:Add(Shape.ball(1.5, 1):Paint(CREAM), 0, 3, -2.8)
	body:Add(Clay.roll(Shape, { { 1.6, 6, 0.4 }, arm[1], arm[2] }, 0.7, CREAM, 5))
	body:Add(Clay.roll(Shape, { { -1.6, 6, 0.4 }, { -3.2, 5, 1.6 }, { -2.6, 3.6, 2.6 } }, 0.7, CREAM, 5))
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face:Add(Clay.eye(Shape, 1.35, { look = look, pupil = 0.45 }), side * 0.8, 9.9, 2.35)
	end
	face:Add(
		if mouth == "o"
			then Clay.mouth(Shape, 0.9, 0.9, { round = true, tongue = false })
			else Clay.line(Shape, { { -0.7, 0.1 }, { 0, -0.2 }, { 0.7, 0.1 } }, 0.13),
		0,
		8,
		3.5
	)
	return Clay.done(make, body, face, { unit = 6, dents = 0, print = 0.13, fine = 0.55 })
end

-- One picture of the hopper: squash = how flat, foot = where the feet are, up = how high the body.
local function hopper(squash: number, up: number, foot: number, lean: number, mouth: string)
	return function(make)
		local Shape = make.Shape
		local wide = 6 / math.sqrt(squash)
		local body = Shape.ball(Vector3.new(wide, 6.4 * squash, wide), 2, 2.2):Paint(OCHRE):Move(0, up, 0)
		body:Add(Shape.ball(Vector3.new(wide * 0.7, 1.6, wide * 0.7), 1):Paint(RED), 0, up + 3 * squash, 0)
		for _, side in { -1, 1 } do
			body:Add(Clay.roll(Shape, {
				{ side * 1.4, up - 2 * squash, 0 },
				{ side * 1.8, (up - 2 * squash) / 2 + foot * 0.5, -0.9 },
				{ side * 1.5, foot, 0.6 },
			}, 0.55, BROWN, 5))
			body:Add(Shape.ball(Vector3.new(1.7, 0.9, 2.4), 1):Paint(BROWN), side * 1.5, foot, 1)
			body:Add(
				Clay.roll(
					Shape,
					{ { side * wide * 0.44, up, 0 }, { side * (wide * 0.44 + 1.6), up + lean, 0.4 } },
					0.5,
					OCHRE,
					5
				)
			)
		end
		local face = Clay.face(
			Shape,
			body,
			0,
			up + 0.7 * squash,
			1.5,
			{ mouth = mouth, wide = 1.2, drop = 0.75, look = { 0, lean * 0.2 } }
		)
		return Clay.done(make, body, face, { unit = 6, dents = 1, print = 0.14, fine = 0.55 })
	end
end

return {
	-- A cloud that is a snail, or a snail that is a cloud: 44 long, one roll wound up on another.
	["clay/snail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local snail = Clay.roll(
				Shape,
				{ { -23, -10, 0 }, { -8, -12, 0 }, { 9, -11.4, 0 }, { 18, -8, 0 }, { 21, 1, 0 } },
				function(t)
					return 1.6 + 3.8 * math.sin(math.min(1, t * 1.3 + 0.1) * math.pi * 0.6)
				end,
				CREAM,
				8
			)
			-- The house: one coil on each side, a fat one between.
			snail:Add(
				Clay.coil(Shape, 14.5, 2.6, 5, Clay.WHITE, { rise = 3, sides = 5, steps = 7 }),
				-3,
				3,
				1.6
			)
			snail:Add(
				Clay.coil(Shape, 14.5, 2.6, 5, Clay.WHITE, { rise = -3, sides = 5, steps = 7 }),
				-3,
				3,
				-1.6
			)
			snail:Paint(0xF0A184, function(x, y)
				return math.sin(math.sqrt((x + 3) ^ 2 + (y - 3) ^ 2) * 0.9) > 0.55 and y > -6 and x < 14
			end)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				snail:Add(Clay.roll(Shape, { { 21, 3, side * 1.6 }, { 22.4, 9, side * 3 } }, 0.9, CREAM, 5))
				face:Add(Clay.eye(Shape, 4.4, { look = { 0.2, 0.1 } }):Turn(0, 52, 0), 23, 10.4, side * 3.4)
			end
			face:Add(
				Clay.line(Shape, { { -1.8, 0.6 }, { 0, -0.4 }, { 1.8, 0.6 } }, 0.42):Turn(0, 60, 0),
				24.6,
				-0.4,
				2.6
			)
			return Clay.done(
				make,
				snail,
				face,
				{ unit = 24, dents = 1, print = 0.12, fine = 0.55, lumps = 0.012 }
			)
		end,
	},
	["clay/goat"] = function(make)
		return goat(make, { { 4, 6.4, 0.6 }, { 4.8, 8.8, -1.6 } }, { 0.5, 0.2 }, "smile")
	end,
	["clay/goat_throw"] = function(make)
		return goat(make, { { 3.6, 7, 2 }, { 4.6, 6.2, 5 } }, { 0.6, -0.3 }, "o")
	end,
	-- What she throws: 4 across.
	["clay/clod"] = function(make)
		local Shape = make.Shape
		local clod = Shape.ball(Vector3.new(4, 3.7, 3.8), 3, 2.3):Paint(0x7A3A5E)
		clod:Paint(0x4F6E8C, function(_, y, z)
			return math.sin(y * 2 + z) > 0.4
		end)
		return Clay.craft(make, clod, { dents = 1, print = 0.18 })
	end,
	-- And what is left of it: 16 across, on a wall that faces +z.
	["clay/splat"] = function(make)
		local Shape = make.Shape
		local line = {}
		for i = 0, 24 do
			local a = i / 25 * 2 * math.pi
			local r = 5.6 + 1.5 * math.cos(a * 5) + 0.6 * math.sin(a * 2 + 1)
			line[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local splat = Shape.slab(line, 0.8, { puff = 0.8, rings = 1, colour = 0x7A3A5E })
		splat:Add(Shape.ball(Vector3.new(4.4, 4, 2.4), 2):Paint(0x4F6E8C), 0.4, 0.2, 0.6)
		return Clay.craft(make, splat, { unit = 8, dents = 3 })
	end,

	-- Out of a hole in the ground and in again, 12 high, front +z. He wears a pot.
	["clay/worm"] = function(make)
		local Shape = make.Shape
		local worm = Clay.roll(
			Shape,
			{ { 0, -3, 0 }, { 0.8, 4, 0 }, { -0.5, 9, 0.4 }, { 0, 11, 1.4 } },
			2.1,
			Clay.PINK,
			8
		)
		worm:Paint(0xE27460, function(_, y)
			return math.sin(y * 2.4) > 0.35 and y < 7
		end)
		worm:Add(
			Shape.lathe(
				{ { 1.8, 0 }, { 2.7, 0.4 }, { 2.4, 3 }, { 2.9, 3.6 }, { 0, 3.4 } },
				{ sides = 9, colour = TEAL, open = true }
			):Turn(8, 0, -12),
			0.2,
			11.4,
			0.6
		)
		worm:Add(
			Shape.lathe(
				{ { 3.4, -0.6 }, { 4.4, 0.8 }, { 5.4, -0.4 } },
				{ sides = 10, colour = BROWN, open = true, soft = 180 }
			)
		)
		local face = Clay.face(
			Shape,
			worm,
			0,
			10,
			1.7,
			{ apart = 0.5, mouth = "laugh", wide = 1.1, teeth = 1, cheeks = false }
		)
		return Clay.done(make, worm, face, { unit = 8, dents = 1, print = 0.12, fine = 0.55 })
	end,
	-- A tortoise whose house is a pot, lid and all: 14 long, front +z.
	["clay/tortoise"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 1.6 },
			{ 5.2, 1.6 },
			{ 6, 3.4 },
			{ 5, 6.4 },
			{ 2.4, 8.4 },
			{ 1.2, 8.8 },
			{ 1.4, 10 },
			{ 0, 10.4 },
		}, { sides = 12, smooth = 1, colour = RED })
		body:Split(function(x, y, z)
			return 0.8 - math.abs(y - 4.6 - 0.7 * math.sin(math.atan2(z, x) * 6))
		end, CREAM)
		legs(
			Shape,
			body,
			{ { 3.4, 3.4 }, { -3.4, 3.4 }, { 3.4, -3.2 }, { -3.4, -3.2 } },
			2.4,
			1.2,
			Clay.GREEN
		)
		body:Add(Clay.roll(Shape, { { 0, 3, 4.6 }, { 0, 3.8, 7.4 }, { 0, 5.4, 8.6 } }, 1.5, Clay.GREEN))
		body:Add(Shape.ball(Vector3.new(4, 3.6, 4), 2):Paint(Clay.GREEN), 0, 6.4, 9)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Clay.eye(Shape, 1.5, { look = { 0, 0.3 } }), side * 1, 7, 10.6)
		end
		face:Add(Clay.line(Shape, { { -1.1, -0.2 }, { 0, 0.1 }, { 1.1, -0.2 } }, 0.16), 0, 5.4, 10.9)
		return Clay.done(make, body, face, { unit = 9, dents = 1, print = 0.12, fine = 0.55 })
	end,
	-- A lizard flat on a wall that faces +z, head up, 20 long: it was yellow a moment ago.
	["clay/lizard"] = function(make)
		local Shape = make.Shape
		local body = Clay.roll(
			Shape,
			{ { 3, -12, 0.6 }, { -1.6, -7, 0.8 }, { 0.6, -2, 1.2 }, { 0, 4, 1.4 }, { 0.4, 7, 1.6 } },
			function(t)
				return 0.5 + 1.7 * math.sin(math.min(1, t * 1.15) * math.pi * 0.62)
			end,
			TEAL,
			7
		)
		body:Add(Shape.ball(Vector3.new(4.8, 5, 3.2), 2):Paint(TEAL), 0.4, 8.4, 1.8)
		for i, at in { { 1, 3 }, { -1, 3 }, { 1, -2.4 }, { -1, -2.4 } } do
			body:Add(Clay.roll(Shape, {
				{ at[1] * 1.4, at[2], 1 },
				{ at[1] * 4, at[2] + (if i < 3 then 1.2 else -1), 0.8 },
				{ at[1] * 4.6, at[2] + (if i < 3 then 3.4 else -3), 0.5 },
			}, 0.62, TEAL, 5))
			body:Add(
				Shape.ball(Vector3.new(1.9, 1.9, 0.8), 1):Paint(OCHRE),
				at[1] * 4.6,
				at[2] + (if i < 3 then 3.8 else -3.4),
				0.5
			)
		end
		body:Scatter(Shape.ball(1.2, 1):Paint(OCHRE), 4, 2, {
			apart = 1.8,
			where = function(_, y, _, _, _, nz)
				return nz > 0.6 and y < 6
			end,
		})
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Clay.eye(Shape, 2, { look = { side * 0.8, 0.2 } }), 0.4 + side * 1.5, 9.4, 3)
		end
		face:Add(Clay.line(Shape, { { -1.3, 0.2 }, { 0, -0.3 }, { 1.3, 0.2 } }, 0.17), 0.4, 7.3, 3.2)
		return Clay.done(make, body, face, { unit = 8, dents = 1, print = 0.12, fine = 0.55 })
	end,
	-- A llama who has seen everything, 22 high, front +z.
	["clay/llama"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(7.6, 7, 11), 2, 2.3):Paint(CREAM):Move(0, 7.4, 0)
		legs(Shape, body, { { 2, 3.4 }, { -2, 3.4 }, { 2, -3.4 }, { -2, -3.4 } }, 5, 1.05, CREAM)
		body:Add(Clay.roll(Shape, { { 0, 8.6, 4 }, { 0, 13, 5.4 }, { 0, 18, 5 } }, function(t)
			return 2 - 0.5 * t
		end, CREAM, 7))
		body:Add(Shape.ball(Vector3.new(4, 4, 5), 2):Paint(CREAM), 0, 19, 6)
		body:Add(Shape.ball(Vector3.new(2.7, 2.2, 2.6), 2):Paint(Clay.PINK), 0, 18.3, 8.2)
		-- A blanket, a tuft, ears like bananas.
		body:Add(
			Shape.lathe(
				{ { 0, 1 }, { 3, 0.9 }, { 4.7, -1.8 }, { 4.7, -4 } },
				{ sides = 10, colour = TEAL, open = true }
			)
				:Scale(1, 1, 0.8),
			0,
			10.6,
			-0.6
		)
		body:Add(Shape.ball(Vector3.new(3.4, 2.2, 3), 2):Paint(RED), 0, 21.2, 5.2)
		for _, side in { -1, 1 } do
			body:Add(
				Clay.roll(
					Shape,
					{ { side * 1.2, 20.6, 5 }, { side * 2.2, 22.6, 4.6 }, { side * 2, 24, 4.8 } },
					0.62,
					CREAM,
					5
				)
			)
			body:Add(Shape.ball(1.6, 1):Paint(RED), side * 4.4, 6.6, -0.6)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Clay.eye(Shape, 1.5, { look = { side * 0.4, -0.2 } }), side * 1.1, 19.8, 8.1)
			face:Add(
				Shape.box(Vector3.new(1.8, 0.8, 0.8), { round = 0.2, colour = CREAM }):Minor(),
				side * 1.1,
				20.5,
				8.4
			)
		end
		face:Add(Clay.line(Shape, { { -0.8, 0 }, { 0, 0.14 }, { 0.9, -0.14 } }, 0.14), 0, 17.9, 9.5)
		return Clay.done(make, body, face, { unit = 11, dents = 1, print = 0.11, fine = 0.55 })
	end,
	-- An owl that is a jar, 9 high: its lid jumps when somebody comes.
	["clay/owl"] = function(make)
		local Shape = make.Shape
		local owl = Shape.lathe(
			{ { 0, 0 }, { 2.8, 0 }, { 3.9, 2.6 }, { 3.7, 6 }, { 2.9, 7.8 }, { 0, 7.9 } },
			{ sides = 12, smooth = 1, colour = BROWN }
		)
		owl:Paint(CREAM, function(x, y, z)
			return z > 1.5 and math.abs(x) < 2 and y < 4.4 and math.sin(y * 3.4 + math.abs(x) * 1.4) > -0.2
		end)
		owl:Add(
			Shape.lathe(
				{ { 3.4, 0 }, { 3.5, 0.7 }, { 1, 1.4 }, { 1, 2.3 }, { 0, 2.6 } },
				{ sides = 11, colour = OCHRE }
			),
			0,
			7.6,
			0
		)
		for _, side in { -1, 1 } do
			owl:Add(
				Shape.ball(Vector3.new(1.4, 5, 3.4), 2):Paint(RED):Turn(0, 0, side * 10),
				side * 3.9,
				4,
				0
			)
			owl:Add(Shape.ball(Vector3.new(1.6, 0.8, 1.8), 1):Paint(OCHRE), side * 1.4, 0.1, 2.8)
		end
		local face =
			Clay.face(Shape, owl, 0, 5.6, 2.8, { apart = 0.52, mouth = false, cheeks = false, pupil = 0.42 })
		Clay.on(owl, Shape.ball(Vector3.new(1, 1.4, 1.2), 1):Paint(OCHRE), 0, 4.6, face, 0.2)
		return Clay.done(make, owl, face, { unit = 7, dents = 1, print = 0.12, fine = 0.55 })
	end,
	-- An armadillo; the second one is what it does when it is shy: a ball 8 across that rolls.
	["clay/dillo"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(7, 6, 10), 3, 2.2):Paint(OCHRE):Move(0, 4.4, 0):Flat(1.6)
		body:Paint(BROWN, function(_, y, z)
			return y > 3 and math.sin(z * 2.2) > 0.3
		end)
		legs(Shape, body, { { 2, 2.6 }, { -2, 2.6 }, { 2, -2.6 }, { -2, -2.6 } }, 2.2, 0.8, CREAM)
		body:Add(
			Shape.lathe(
				{ { 0, 6 }, { 0.8, 5.2 }, { 2.1, 0 }, { 0, 0 } },
				{ sides = 8, smooth = 1, colour = CREAM }
			)
				:Turn(96, 0, 0),
			0,
			4.4,
			3.8
		)
		body:Add(Clay.roll(Shape, { { 0, 3, -4.4 }, { 1, 2.4, -7.4 }, { 0, 3.6, -9.6 } }, function(t)
			return 0.9 - 0.6 * t
		end, CREAM, 5))
		local face = Shape.new()
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(Vector3.new(1.4, 2.4, 0.8), 1):Paint(Clay.PINK), side * 1.6, 7.2, 3.8)
			face:Add(Clay.eye(Shape, 1.3, { look = { 0, 0.2 } }):Turn(0, side * 28, 0), side * 1.05, 5.4, 5.6)
		end
		face:Add(Shape.ball(1.1, 1):Paint(Clay.INK), 0, 3.8, 9.8)
		return Clay.done(make, body, face, { unit = 7, dents = 1, print = 0.12, fine = 0.55 })
	end,
	["clay/dillo_ball"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(8, 4):Paint(OCHRE)
		ball:Paint(BROWN, function(x, y, z)
			return math.sin(math.atan2(y, z) * 7) > 0.35 and math.abs(x) < 3.4
		end)
		ball:Add(Shape.ball(Vector3.new(1.6, 2.4, 2.4), 1):Paint(CREAM), 3.6, 0, 0)
		return Clay.craft(make, ball, { dents = 1, print = 0.12 })
	end,
	-- A beetle that rolls a ball larger than itself uphill, 12 long, front +z. It is nearly there.
	["clay/beetle"] = function(make)
		local Shape = make.Shape
		local body =
			Shape.ball(Vector3.new(4.4, 3.4, 5.2), 2, 2.2):Paint(TEAL):Turn(-38, 0, 0):Move(0, 3.4, -3.4)
		body:Paint(0x1F6A67, function(x, _, z)
			return math.abs(x) < 0.28 and z < -3
		end)
		body:Add(Shape.ball(8.4, 3):Paint(RED), 0, 4.2, 3)
		body:Split(function(x, y, z)
			local far = math.sqrt(x * x + (y - 4.2) ^ 2 + (z - 3) ^ 2)
			return if far > 3.7 and far < 4.8 then math.sin(math.atan2(y - 4.2, x) * 3 + z) - 0.3 else -1
		end, OCHRE)
		for _, side in { -1, 1 } do
			for k = 0, 2 do
				body:Add(Clay.roll(Shape, {
					{ side * 1.6, 3 + k, -3 + k * 0.4 },
					{ side * 3.4, 3 + k * 1.4, -3 + k },
					{ side * (3.6 - k * 0.5), 0.6 + k * 2.4, -4 + k * 2.4 },
				}, 0.32, Clay.INK, 4))
			end
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			body:Add(
				Clay.roll(Shape, { { side * 0.7, 5.6, -2 }, { side * 1.6, 7.6, -1.6 } }, 0.24, Clay.INK, 4)
			)
			face:Add(Clay.eye(Shape, 1.5, { look = { 0, 0.5 } }), side * 1.9, 5.4, -1)
		end
		return Clay.done(make, body, face, { unit = 7, dents = 0, print = 0.13, fine = 0.55 })
	end,
	-- A bird on its way to a very important meeting, 14 across the wings, flies towards +z; wings up, wings down.
	["clay/bird_up"] = function(make)
		return Clay.bird(make, 34)
	end,
	["clay/bird_down"] = function(make)
		return Clay.bird(make, -28)
	end,

	-- The hopper, four pictures of one hop: only in the film ring and where somebody makes a film of it. 10 high.
	["clay/hop_1"] = hopper(0.62, 2.9, 0.4, -1.4, "wave"),
	["clay/hop_2"] = hopper(1.24, 6.4, 1.6, 1.4, "laugh"),
	["clay/hop_3"] = hopper(0.98, 10.4, 6.4, 2.2, "laugh"),
	["clay/hop_4"] = hopper(1.1, 6.6, 2.6, 2.6, "o"),
}
