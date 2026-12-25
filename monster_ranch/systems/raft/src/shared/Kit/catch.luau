-- What hangs on a tail: small things for a kitten, one with somebody in it for a horse, furniture for a house, and once in a while a whale. Front +z.
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

local TAU = 2 * math.pi

local function fold(Shape: Any, out: Any, x: number, y: number, z: number, size: number, colour: number?)
	-- a shut eye: a bow that hangs down
	out:Add(
		Goo.line(Shape, {
			{ -size, size * 0.3 },
			{ -size * 0.45, -size * 0.35 },
			{ size * 0.45, -size * 0.35 },
			{ size, size * 0.3 },
		}, size * 0.32, colour, true),
		x,
		y,
		z
	)
end

return {
	["jelly/raft_button"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0.16 },
			{ 0.62, 0.16 },
			{ 0.72, 0.3 },
			{ 0.95, 0.34 },
			{ 1.05, 0.12 },
			{ 0.95, -0.14 },
			{ 0, -0.18 },
		}, { sides = 24, smooth = 1, colour = 0xFF4FA0, soft = 60 }):Turn(90, 0, 0)
		local solid = Shape.new()
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * TAU
			solid:Add(Goo.disc(Shape, 0.24, 0.24, 0x7A1F55, 12), math.cos(a) * 0.3, math.sin(a) * 0.3, 0.19)
		end
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.tube(
					{ { -0.2, side * 0.2, 0.22 }, { 0.2, -side * 0.2, 0.22 } },
					0.05,
					{ sides = 5, colour = 0x45D6C4, soft = 180 }
				)
			)
		end
		return Goo.glaze(make, out, solid, { unit = 2, gloss = 1 })
	end,
	-- A letter in a bottle, on its side.
	["jelly/raft_letter"] = function(make: Any)
		local Shape = make.Shape
		local glass = Shape.lathe({
			{ 0, -1.5 },
			{ 0.75, -1.45 },
			{ 0.85, -1.1 },
			{ 0.85, 0.3 },
			{ 0.6, 0.8 },
			{ 0.32, 1.1 },
			{ 0.32, 1.6 },
			{ 0.4, 1.7 },
		}, { sides = 18, smooth = 1, colour = 0x9BF2D8, soft = 180, open = true })
		local solid = Shape.lathe(
			{ { 0, -1.05 }, { 0.4, -1.05 }, { 0.4, 0.5 }, { 0, 0.5 } },
			{ sides = 14, colour = 0xFFF3DC }
		)
		solid:Add(
			Shape.lathe({ { 0.43, -0.2 }, { 0.43, 0.05 } }, { sides = 14, colour = 0xFF4F7E, open = true })
		)
		solid:Add(Shape.ball(Vector3.new(0.34, 0.34, 0.16), 2):Paint(0xD4315F), 0, -0.08, 0.44)
		solid:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 0.3, 1.4 }, { 0.36, 2.05 }, { 0, 2.1 } },
				{ sides = 12, colour = 0xC88A52, soft = 50 }
			)
		)
		return Goo.clear(
			make,
			glass:Turn(0, 0, 0),
			solid,
			{ unit = 2.4, clear = 0.55, gloss = 1, bubbles = 0 }
		)
	end,
	["jelly/raft_fish"] = function(make: Any)
		local Shape = make.Shape
		local fish = Shape.ball(Vector3.new(1.3, 1.7, 2.7), 4, 2.2):Paint(0x4FA8FF):Soft(180)
		fish:Split(function(_, y, z)
			return -0.15 - y + z * 0.1
		end, 0xEAF9FF)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(Goo.ball(Shape, 0.72, 0xFFB52E):Turn(0, side * 62, 0), side * 0.52, 0.28, 0.72)
			solid:Add(
				Shape.ball(Vector3.new(0.9, 0.16, 0.66), 2)
					:Paint(0xFFC93A)
					:Soft(180)
					:Turn(0, side * 24, side * -28),
				side * 0.78,
				-0.1,
				-0.1
			)
		end
		solid:Add(
			Shape.slab(
				{ { 0, 0.3 }, { 1.1, 1.05 }, { 0.75, 0 }, { 1.1, -1.05 }, { 0, -0.3 } },
				0.2,
				{ colour = 0xFFC93A, puff = 0.2, rings = 1 }
			)
				:Soft(180)
				:Turn(0, 90, 0),
			0,
			0,
			-1.2
		)
		solid:Add(
			Shape.slab(
				{ { -0.6, 0 }, { -0.2, 0.62 }, { 0.5, 0 } },
				0.2,
				{ colour = 0xFFC93A, puff = 0.15, rings = 1 }
			)
				:Soft(180)
				:Turn(0, 90, 0),
			0,
			0.74,
			0
		)
		solid:Add(
			Shape.tube(
				Goo.arc(10, function()
					return 0.2
				end),
				0.08,
				{ closed = true, sides = 6, colour = 0xFF6F9E, soft = 180 }
			),
			0,
			-0.05,
			1.33
		)
		return Goo.glaze(make, fish, solid, { unit = 2.4, gloss = 2, glow = 0xB6F4FF })
	end,
	-- An old boot; somebody lives in it and is not amused.
	["jelly/raft_boot"] = function(make: Any)
		local Shape = make.Shape
		local boot = Shape.puff({
			{ 0, 1.1, 1.6, 1.25 },
			{ 0, 1, 0.2, 1.15 },
			{ 0, 1.2, -0.9, 1.2 },
			{ 0, 2.4, -1, 1.15 },
			{ 0, 3.6, -1, 1.2 },
		}, { detail = 5, blend = 0.45, colour = 0x9A6BFF })
		local solid =
			Shape.ball(Vector3.new(2.7, 0.55, 5.1), 4, 3):Paint(0xFFD55C):Soft(180):Move(0, 0.12, 0.35)
		solid:Add(
			Shape.tube(
				Goo.arc(18, function()
					return 1.14
				end),
				0.24,
				{ closed = true, sides = 8, smooth = 1, colour = 0x6C3FE0, soft = 180 }
			):Turn(90, 0, 0),
			0,
			4.55,
			-1
		)
		solid:Add(
			Shape.lathe({ { 0, 4.42 }, { 1.06, 4.45 } }, { sides = 18, colour = 0x2A1250, open = true }),
			0,
			0,
			-1
		)
		for i = 0, 2 do
			solid:Add(Shape.tube({
				{ -0.75, 2.2 + i * 0.6, 0.14 - i * 0.03 },
				{ 0, 2.1 + i * 0.6, 0.34 },
				{ 0.75, 2.2 + i * 0.6, 0.14 - i * 0.03 },
			}, 0.12, { sides = 6, smooth = 3, colour = 0xFFF6EC, soft = 180 }))
		end
		-- the crab who lives there
		solid:Add(Shape.ball(Vector3.new(1.9, 1.15, 1.4), 3):Paint(0xFF6A4D):Soft(180), 0, 4.75, -0.95)
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.tube(
					{ { side * 0.36, 5.1, -0.75 }, { side * 0.42, 5.62, -0.66 } },
					0.1,
					{ sides = 6, colour = 0xFF6A4D, soft = 180 }
				)
			)
			solid:Add(Goo.ball(Shape, 0.52, 0x35B7A5), side * 0.42, 5.72, -0.55)
			solid:Add(
				Shape.tube(
					{ { side * 0.24, 6.02, -0.3 }, { side * 0.62, 5.94, -0.3 } },
					0.07,
					{ sides = 5, colour = Goo.INK }
				)
			)
			solid:Add(
				Shape.ball(Vector3.new(0.9, 0.62, 0.5), 3):Paint(0xFF6A4D):Soft(180):Turn(0, 0, side * 40),
				side * 1.2,
				4.95,
				-0.2
			)
			solid:Add(
				Shape.slab(
					{ { -0.22, 0 }, { 0.3, 0.1 }, { 0.1, 0.62 }, { -0.1, 0.24 }, { -0.36, 0.52 } },
					0.3,
					{ colour = 0xFF8A6B, puff = 0.1, rings = 1 }
				):Turn(0, 0, side * -20),
				side * 1.45,
				5.24,
				-0.2
			)
		end
		solid:Add(Goo.line(Shape, { { -0.24, -0.08 }, { 0, 0.08 }, { 0.24, -0.08 } }, 0.09), 0, 4.86, -0.2)
		return Goo.glaze(make, boot, solid, { unit = 4, gloss = 2, glow = 0xFFC9EE })
	end,
	-- A teapot that is still hot.
	["jelly/raft_teapot"] = function(make: Any)
		local Shape = make.Shape
		local pot = Shape.lathe(
			{ { 0, 0 }, { 1.2, 0 }, { 1.4, 0.3 }, { 2.1, 1.3 }, { 2.05, 2.3 }, { 1.4, 3.1 }, { 0, 3.25 } },
			{ sides = 24, smooth = 1, colour = 0x4FD8C8, soft = 180 }
		)
		pot:Add(
			Shape.lathe(
				{ { 0, 3.1 }, { 1.25, 3.2 }, { 1.1, 3.55 }, { 0.5, 3.85 }, { 0, 3.9 } },
				{ sides = 24, smooth = 1, colour = 0xFFF6EC, soft = 180 }
			)
		)
		pot:Add(Shape.ball(0.62, 3):Paint(0xFF4FA0):Soft(180), 0, 4.1, 0)
		pot:Add(Shape.tube({ { 1.7, 1.1, 0 }, { 2.7, 1.5, 0 }, { 3, 2.6, 0 }, { 3.6, 3.1, 0 } }, function(k)
			return 0.52 - 0.24 * k
		end, { sides = 10, smooth = 3, colour = 0x4FD8C8, soft = 180 }))
		pot:Add(
			Shape.tube(
				{ { -1.7, 2.7, 0 }, { -3, 2.9, 0 }, { -3.1, 1.6, 0 }, { -1.9, 1, 0 } },
				0.27,
				{ sides = 9, smooth = 4, colour = 0xFFF6EC, soft = 180 }
			)
		)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			fold(Shape, solid, side * 0.72, 1.95, 2.06, 0.36)
			solid:Add(
				Goo.disc(Shape, 0.62, 0.36, Goo.CHEEK, 14):Turn(0, side * 24, 0),
				side * 1.24,
				1.45,
				1.76
			)
		end
		solid:Add(Goo.line(Shape, { { -0.3, 0.05 }, { 0, -0.16 }, { 0.3, 0.05 } }, 0.12), 0, 1.4, 2.14)
		return Goo.glaze(make, pot, solid, { unit = 4, gloss = 2 })
	end,
	-- An armchair; the octopus was here first. As tall as a horse and a half.
	["jelly/raft_chair"] = function(make: Any)
		local Shape = make.Shape
		local chair = Shape.puff({
			{ 0, 2.2, 0, 3.4 },
			{ -2.6, 2.4, 0.6, 2 },
			{ 2.6, 2.4, 0.6, 2 },
			{ -1.6, 6, -2.2, 2.4 },
			{ 1.6, 6, -2.2, 2.4 },
			{ 0, 7.4, -2.4, 2.3 },
		}, { detail = 4, blend = 0.35, colour = 0xE0427A })
		local solid = Shape.ball(Vector3.new(5.4, 2.2, 5.2), 3, 3):Paint(0xFF7FA8):Soft(180):Move(0, 4.2, 1)
		for _, side in { -1, 1 } do
			for _, z in { -1.8, 2.2 } do
				solid:Add(
					Shape.lathe(
						{ { 0, -1.6 }, { 0.42, -1.5 }, { 0.6, 0 } },
						{ sides = 9, colour = 0xFFD55C, soft = 60 }
					),
					side * 2.4,
					0.3,
					z
				)
			end
			solid:Add(
				Shape.ball(Vector3.new(2.2, 0.5, 2.2), 3):Paint(0xFFD55C):Soft(180):Turn(90, 0, 0),
				side * 2.9,
				4,
				3.2
			)
		end
		local octo = Shape.ball(Vector3.new(4.2, 4.4, 3.9), 4):Paint(0x7A6BFF):Soft(180):Move(0, 7, 0.4)
		for i = -2, 2 do
			octo:Add(Shape.tube({
				{ i * 0.75, 5.4, 1.4 },
				{ i * 1.05, 5.1, 3.1 },
				{ i * 1.25, 3.8, 3.9 },
				{ i * 1.5, 3, 4.6 },
			}, function(k)
				return 0.62 - 0.4 * k
			end, { sides = 7, smooth = 2, colour = 0x7A6BFF, soft = 180 }))
		end
		for _, side in { -1, 1 } do
			octo:Add(Goo.ball(Shape, 1.05, 0xFFB52E), side * 0.92, 7.2, 2.28)
			octo:Add(Goo.disc(Shape, 0.9, 0.5, Goo.CHEEK, 14), side * 1.6, 6.3, 2.05)
		end
		octo:Add(Goo.disc(Shape, 0.4, 0.5, Goo.INK, 14), 0, 6.3, 2.42)
		-- reading glasses and a newspaper of weed
		octo:Add(
			Shape.slab(
				{ { -1.9, 0 }, { 0, 0.2 }, { 1.9, 0 }, { 1.9, 2.2 }, { 0, 2.4 }, { -1.9, 2.2 } },
				0.12,
				{ colour = 0xFFF6EC }
			):Turn(-26, 0, 0),
			0,
			3.7,
			4.6
		)
		for i = 0, 3 do
			octo:Add(
				Shape.tube(
					{ { -1.4, 4.4 + i * 0.36, 4.66 - i * 0.17 }, { -0.3, 4.44 + i * 0.36, 4.62 - i * 0.17 } },
					0.05,
					{ sides = 4, colour = 0x8AA6A0 }
				)
			)
			octo:Add(
				Shape.tube(
					{ { 0.3, 4.44 + i * 0.36, 4.62 - i * 0.17 }, { 1.4, 4.4 + i * 0.36, 4.66 - i * 0.17 } },
					0.05,
					{ sides = 4, colour = 0x8AA6A0 }
				)
			)
		end
		solid:Add(octo)
		return Goo.glaze(make, chair, solid, { unit = 8, gloss = 3, glow = 0xFFC9EE })
	end,
	-- What a hill catches: the moon out of the water, as a biscuit that glows. 20 high.
	["jelly/raft_moon"] = function(make: Any)
		local Shape = make.Shape
		local rim = {}
		for i = 0, 17 do
			local a = math.rad(50 + i / 17 * 260)
			table.insert(rim, { math.cos(a) * 10, math.sin(a) * 10 })
		end
		for i = 1, 12 do
			local a = math.rad(258 - i / 13 * 156)
			table.insert(rim, { 8 + math.cos(a) * 7.86, math.sin(a) * 7.86 })
		end
		local moon = Shape.slab(rim, 3.6, { colour = 0xFFE88A, puff = 1.5, rings = 3 }):Soft(180)
		local face = Shape.new()
		fold(Shape, face, -6.4, 2.6, 2.7, 1.1)
		face:Add(Goo.line(Shape, { { -1, 0.3 }, { 0, -0.5 }, { 1, 0.3 } }, 0.34, nil, true), -5.6, -1.6, 2.7)
		face:Add(Goo.disc(Shape, 2.2, 1.3, 0xFF9E8A, 16), -7.6, 0.4, 2.62)
		return {
			make.Craft.piece(moon:Move(0, 10, 0), "SmoothPlastic", { dusk = 1, reflectance = 0.02 }),
			make.Craft.piece(face:Move(0, 10, 0), "SmoothPlastic"),
		}
	end,
	-- A whale of forty studs, fast asleep, in a nightcap; a tail in her mouth is a dream of being tickled. She swims towards +z.
	["jelly/raft_whale"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local whale = Shape.puff(
				{ { 0, 0, 8, 10.5 }, { 0, 0.4, -3, 10 }, { 0, 1, -13, 6.6 }, { 0, 2.4, -20, 3.6 } },
				{ detail = 6, blend = 0.5, colour = 0x3FB4E8 }
			)
			whale:Split(function(x, y, z)
				return -2.4 - y + 0.14 * z - math.abs(x) * 0.05
			end, 0xEAFBFF)
			local skull = whale:Clone()
			local solid = Shape.new()
			for _, side in { -1, 1 } do
				local z, nx, _, nz = skull:Front(side * 6.4, 1.6)
				local eye = Shape.new()
				fold(Shape, eye, 0, 0, 0, 1.5)
				solid:Add(
					eye:Turn(0, math.deg(math.atan2(nx or side, nz or 1)), 0),
					side * 6.5,
					1.6,
					(z or 16) + 0.2
				)
				Goo.on(skull, Goo.disc(Shape, 3, 1.8, Goo.CHEEK, 18), side * 7.4, -1, solid, 0.12)
				solid:Add(
					Shape.ball(Vector3.new(11, 1.7, 5.6), 4)
						:Paint(0x2E9BD6)
						:Soft(180)
						:Turn(0, side * 26, side * -20),
					side * 12.4,
					-3.6,
					2
				)
				solid:Add(
					Shape.ball(Vector3.new(10, 1.5, 5.4), 4)
						:Paint(0x2E9BD6)
						:Soft(180)
						:Turn(8, side * 34, side * 8),
					side * 4.4,
					4.4,
					-25
				)
			end
			local points = {}
			for i = -7, 7 do
				local u = i / 7
				local x, y = u * 5.6, -3.2 + 1.5 * u * u
				table.insert(points, { x, y, (skull:Front(x, y) or 17) + 0.1 })
			end
			solid:Add(Shape.tube(points, 0.28, { sides = 6, smooth = 1, colour = Goo.INK }))
			for i = -3, 3 do -- folds under her chin
				local fold_ = {}
				for k = 0, 5 do
					local y = -5.6 - k * 0.5
					table.insert(fold_, { i * 1.9, y, (skull:Front(i * 1.9, y) or 12) + 0.05 })
				end
				solid:Add(Shape.tube(fold_, 0.16, { sides = 5, smooth = 1, colour = 0xA9DCEB }))
			end
			-- the nightcap
			solid:Add(
				Shape.tube(
					Goo.arc(20, function()
						return 5
					end),
					1.15,
					{ closed = true, sides = 9, smooth = 1, colour = 0xFFFFFF, soft = 180 }
				):Turn(74, 0, -16),
				2.4,
				9.6,
				7
			)
			solid:Add(
				Shape.tube(
					{ { 2.4, 9.6, 7 }, { 3.4, 13.4, 6 }, { 7.4, 14.6, 4.6 }, { 10.6, 11, 4 } },
					function(k)
						return 4.7 * (1 - k) ^ 0.75 + 0.5
					end,
					{ sides = 14, smooth = 4, colour = 0xFF5F7E, soft = 180 }
				)
			)
			solid:Add(Shape.ball(2.7, 3):Paint(0xFFFFFF):Soft(180), 11, 10, 4)
			return Goo.glaze(make, whale, solid, { unit = 30, gloss = 4, glow = 0x9BF2FF })
		end,
	},
	-- The float at the end of a tail.
	["jelly/raft_float"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.ball(1.3, 4):Paint(0xFFFFFF):Soft(180)
		out:Split(function(_, y)
			return y
		end, 0xFF3F5F)
		out:Add(
			Shape.tube({ { 0, 0.5, 0 }, { 0, 1.5, 0 } }, 0.1, { sides = 7, colour = 0xFFD55C, soft = 180 })
		)
		out:Add(Shape.ball(0.36, 2):Paint(0xFFD55C):Soft(180), 0, 1.55, 0)
		return Goo.glaze(make, out, nil, { unit = 1.4, gloss = 1 })
	end,
}
