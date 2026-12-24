-- The runaway sack, one of its feet, and the pole it climbs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local CLOTH, SHADE, PATCH, ROPE = 0xF0C27B, 0xDDA45A, 0x5CC6FF, 0xFF6B6B

return {
	-- 7 high, 7 wide, origin between its feet, front +z. It looks to the side, for it knows what it has done.
	["toon/task_sack"] = function(make)
		local Shape = make.Shape
		local sack = Shape.lathe({
			{ 0, 6.4 },
			{ 1.7, 7 },
			{ 1.9, 6.7 },
			{ 0.85, 5.6 },
			{ 1.9, 4.8 },
			{ 3.2, 3 },
			{ 3.5, 1.7 },
			{ 2.6, 0.6 },
			{ 0, 0.5 },
		}, {
			sides = 14,
			smooth = 2,
			colour = CLOTH,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 5)
			end,
		})
		sack:Split(function(x, y, z)
			return math.sin(y * 1.7 + math.sin(math.atan2(x, z) * 3) * 0.8) - 0.86
		end, SHADE)
		-- a patch behind, where it has torn before
		sack:Split(function(x, y, z)
			return if z < 0 then math.min(1.1 - math.abs(x - 0.7), 1.1 - math.abs(y - 2.5)) else -1
		end, PATCH)
		local ring = {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			ring[i + 1] = { math.cos(a) * 1.05, 5.55, math.sin(a) * 1.05 }
		end
		sack:Add(Shape.tube(ring, 0.27, { sides = 5, smooth = 1, colour = ROPE }))
		sack:Add(
			Shape.tube(
				{ { 0.6, 5.5, 0.9 }, { 1.4, 4.9, 1.9 }, { 1.7, 3.9, 2.7 } },
				0.2,
				{ sides = 5, smooth = 2, colour = ROPE }
			)
		)
		local pieces =
			make.Craft.toon(sack, { unit = 5, line = 0.17, strokes = 0, shine = false, shade = 0.24 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 1.7, { look = { 0.8, 0.2 }, points = 12 }):Turn(-14, side * 17, 0),
				side * 0.95,
				3.5,
				3.02
			)
			face:Add(Ink.disc(Shape, 0.8, 0.55, Ink.CHEEK, 8):Turn(4, side * 34, 0), side * 2, 2.1, 2.95)
		end
		face:Add(
			Shape.tube(
				{ { -0.6, 1.75, 3.5 }, { 0, 2.05, 3.58 }, { 0.6, 1.8, 3.5 } },
				0.12,
				{ sides = 4, smooth = 2, colour = Ink.INK }
			)
		)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A boot that was somebody else's; origin = the ankle, toes to +z.
	["toon/task_sackfoot"] = function(make)
		local Shape = make.Shape
		local boot = Shape.ball(Vector3.new(1.5, 1.3, 2.5), 2, 2.4):Paint(ROPE):Move(0, -0.75, 0.45)
		boot:Add(Shape.lathe({ { 0, 0.5 }, { 0.62, 0.4 }, { 0.6, -0.7 } }, { sides = 8, colour = 0xFFF3DC }))
		return make.Craft.toon(boot, { unit = 4, line = 0.14, strokes = 0, shade = 0.22 })
	end,

	-- 19 high, a plate on top to sit on; a horse only sees the underside of it.
	["toon/task_perch"] = function(make)
		local Shape = make.Shape
		local pole = Shape.lathe({
			{ 0, 19 },
			{ 4.2, 19 },
			{ 4.4, 18.4 },
			{ 3.6, 17.7 },
			{ 1.3, 17 },
			{ 1.1, 9 },
			{ 1.5, 0 },
			{ 2.6, -1 },
		}, { sides = 12, smooth = 1, colour = 0xFFF3DC })
		pole:Split(function(x, y, z)
			return if y < 17.4 then math.sin(y * 1.1 + math.atan2(x, z)) else -1
		end, 0xFF6B6B)
		return make.Craft.toon(pole, { unit = 7, line = 0.22, strokes = 0, shade = 0.22 })
	end,
}
