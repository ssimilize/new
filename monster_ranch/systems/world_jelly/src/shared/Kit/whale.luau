--[[
	The whale of the second moment. One flies in at the mouth and out at the back: a tube along z, mouth at +z, 200 long,
	open for 44 studs around the middle. All pieces have the middle of the whale as their origin, except the lid at the back
	(jelly/whale_lid: its hinge, at 0, 36, -96) and the ribs (radius 50, clones in other sizes).
]]
local Goo = require(script.Parent.Parent.Goo)

local SKIN, BELLY, GOLD = 0x2BCBE0, 0xD9FFF8, 0xFFC24D

local function rib(lit: boolean)
	return function(make)
		local Shape = make.Shape
		local bone = if lit then 0xFFE27A else Goo.CREAM
		local out = Shape.tube(
			Goo.arc(20, function(a)
				return 50 + 0.8 * math.sin(a * 6)
			end),
			function(t)
				return 1.9 + 0.8 * math.abs(math.sin(t * 6 * math.pi))
			end,
			{ closed = true, sides = 5, smooth = 1, colour = bone, soft = 180 }
		)
		-- Two strings on each side: it is a harp.
		for _, side in { -1, 1 } do
			for k, x in { 31, 40 } do
				local high = math.sqrt(49 * 49 - x * x)
				out:Add(
					Shape.tube(
						{ { side * x, -high, 0 }, { side * x, high, 0 } },
						0.55 - 0.1 * k,
						{ sides = 4, smooth = 1, colour = if lit then 0xFFFFFF else Goo.GOLD }
					)
				)
			end
		end
		return {
			make.Craft.piece(
				out,
				if lit then "Neon" else "SmoothPlastic",
				if lit then { light = true } else {}
			),
		}
	end
end

return {
	["jelly/whale"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local skin = Shape.lathe(
				{ { 53, 100 }, { 62, 90 }, { 67, 52 }, { 65, 0 }, { 55, -50 }, { 42, -86 }, { 36, -97 } },
				{ sides = 22, smooth = 1, colour = SKIN, soft = 180, open = true }
			):Turn(90, 0, 0)
			skin:Split(function(_, y, z)
				return -14 - y + 0.12 * z
			end, BELLY)
			skin:Split(function(x, y, z)
				return if y < -20 + 0.12 * z then math.sin(math.atan2(x, -y) * 14) - 0.62 else -1
			end, 0x9BE3E6)
			local all = Goo.deep(
				make,
				skin,
				nil,
				{ unit = 90, gap = 5, out = 0.5, dusk = 0.74, glow = 0x7CF5FF, wobble = 0.004, bubbles = 16 }
			)
			local inside = Shape.lathe(
				{ { 33, -97 }, { 38.6, -86 }, { 51, -50 }, { 59, 0 }, { 59, 52 }, { 54, 90 }, { 53, 100 } },
				{ sides = 20, smooth = 1, colour = GOLD, soft = 180, open = true }
			):Turn(90, 0, 0)
			-- Folds of light, and darker towards the mouth like a throat.
			inside:Paint(function(x, y, z)
				local fold = 0.5 + 0.5 * math.sin(z * 0.16 + math.atan2(y, x) * 2)
				return Shape.Colour.mix(
					Shape.Colour.mix(0xFFB63A, 0xFFF3A6, fold),
					0xFF6F8E,
					math.clamp((z - 55) / 45, 0, 1)
				)
			end)
			all[1].shape:Add(inside)
			local face = Shape.new()
			-- Lips, a tongue, a row of brushes instead of teeth.
			face:Add(
				Shape.tube(
					Goo.arc(24, function()
						return 55
					end),
					5,
					{ closed = true, sides = 7, smooth = 1, colour = 0xFF7FA8, soft = 180 }
				),
				0,
				0,
				98
			)
			face:Add(Shape.ball(Vector3.new(52, 13, 96), 2):Paint(0xFF4F7E):Soft(180), 0, -50, 62)
			for i = -5, 5 do
				local a = math.rad(90 + i * 12)
				face:Add(
					Shape.lathe(
						{ { 0, 0 }, { 4, 0 }, { 3, -9 }, { 0, -13 + math.abs(i) } },
						{ sides = 6, colour = 0xFFFFFF, soft = 180 }
					):Turn(0, 0, math.deg(a) - 90),
					math.cos(a) * 53,
					math.sin(a) * 53,
					95
				)
			end
			-- Eyes under brows of her own skin, wide apart, and cheeks.
			local Faces = make.Craft.Faces
			for _, side in { -1, 1 } do
				local brow = Shape.ball(Vector3.new(46, 44, 40), 2):Paint(SKIN):Soft(180)
				face:Add(brow, side * 31, 62, 68)
				face:Add(
					Faces.eye(33, {
						side = side,
						iris = 0x7A2FB0,
						pupil = 0.68,
						ring = 0.43,
						lid = 0.12,
						skin = 0x57DCEC,
						sides = 14,
					}):Turn(-4, side * 7, 0),
					side * 32,
					63,
					85
				)
				face:Add(
					Shape.ball(Vector3.new(20, 13, 8), 2):Paint(Goo.CHEEK):Soft(180):Turn(0, side * 30, 0),
					side * 60,
					20,
					90
				)
			end
			all[1].shape:Add(face)
			return all
		end,
	},
	-- The back door: a lid with a tail on it. It hangs from its hinge; inside it is a door, for politeness.
	["jelly/whale_lid"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local lid = Shape.lathe(
				{ { 0, 0 }, { 37, 0 }, { 33, -16 }, { 20, -42 }, { 11, -66 }, { 9, -80 }, { 0, -84 } },
				{ sides = 18, smooth = 1, colour = SKIN, soft = 70 }
			):Turn(90, 0, 0)
			lid:Split(function(_, y)
				return -12 - y
			end, BELLY)
			for _, side in { -1, 1 } do
				lid:Add(
					Shape.ball(Vector3.new(62, 9, 32), 2):Paint(SKIN):Soft(180):Turn(0, side * 28, side * 10),
					side * 27,
					8,
					-90
				)
			end
			local door = Shape.lathe(
				{ { 0, 1 }, { 17, 1 }, { 17, 2.2 }, { 21, 2.2 }, { 21, 0 }, { 0, 0 } },
				{ sides = 18, colour = 0xB4502E }
			):Turn(90, 0, 0)
			door:Paint(0xFF7FA8, function(x, y)
				return x * x + y * y > 270
			end)
			door:Add(Shape.slab(Shape.Outline.heart(11, 8), 1.6, { colour = 0xD9F6FF }), 0, 4, 1.6)
			door:Add(Shape.ball(4, 2):Paint(0xFFFFFF), 11, -4, 3)
			lid:Add(door)
			local wall = Goo.disc(Shape, 74, 74, 0xFF7E22, 18):Move(0, -36, 0.5)
			local all = Goo.deep(
				make,
				lid:Move(0, -36, 0),
				nil,
				{ unit = 60, gap = 3, glow = 0x7CF5FF, wobble = 0, bubbles = 5 }
			)
			-- It shines by itself: no sun comes in here.
			table.insert(all, make.Craft.piece(wall, "Neon"))
			return all
		end,
	},
	["jelly/whale_fin"] = function(make)
		local fin = make.Shape.ball(Vector3.new(62, 10, 32), 3):Paint(0x1BAFC9):Move(24, 0, 0)
		return Goo.deep(make, fin:Bend(24, 180), nil, { unit = 30, gap = 1.6, bubbles = 4 })
	end,
	["jelly/whale_heart"] = function(make)
		local Shape = make.Shape
		local heart = Shape.slab(Shape.Outline.heart(20, 14), 5, { puff = 4, rings = 3, colour = 0xFF3D6E })
		return { make.Craft.piece(heart, "Neon", { light = true }) }
	end,
	["jelly/rib"] = rib(false),
	["jelly/rib_lit"] = rib(true),
}
