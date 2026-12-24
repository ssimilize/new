-- The burrow in which a giant sticks, and his nose, which looks out behind it. Studs as Kinds/Cork.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local EARTH, LEAF, ROOT, DEEP = 0xB9784A, 0x7BD36B, 0x9A6B3E, 0x6E3F2A

return {
	-- A hill 52 wide and 30 high, middle at the origin; its opening looks to +z, 21 studs from the middle, 13 wide each way.
	["toon/task_burrow_hill"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local hill = Shape.ball(Vector3.new(54, 58, 48), 3, 2.3):Paint(LEAF)
			hill:Split(function(x, y, z)
				-- the grass hangs down in tongues, below them lies earth
				return 7 + 3 * math.sin(math.atan2(x, z) * 9) - y
			end, EARTH)
			hill:Flat(0)
			local pieces = make.Craft.toon(hill, { unit = 26, line = 0.5, strokes = 2, shade = 0.24 })
			local face = Shape.new()
			face:Add(Ink.disc(Shape, 14, 14.5, DEEP, 18):Turn(-12, 0, 0), 0, 11.5, 21.6)
			face:Add(Ink.disc(Shape, 12.6, 13, Ink.INK, 18):Turn(-12, 0, 0), 0, 11.3, 22.3)
			-- a wreath of earth he has pushed up, and two roots like brows
			for n = 0, 10 do
				local a = -0.35 + n * (math.pi + 0.7) / 10
				face:Add(
					Shape.ball(Vector3.new(6, 5, 5) * (0.8 + 0.3 * math.abs(math.sin(n * 2.3))), 1)
						:Paint(EARTH),
					math.cos(a) * 14.5,
					11 + math.sin(a) * 14,
					21 - math.sin(a) * 2
				)
			end
			for _, side in { -1, 1 } do
				face:Add(Shape.tube({
					{ side * 2, 29, 17 },
					{ side * 9, 28, 20 },
					{ side * 16, 22, 21 },
					{ side * 21, 12, 19 },
				}, function(u)
					return 1.6 - 1 * u
				end, { sides = 6, smooth = 2, colour = ROOT }))
			end
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- His nose in a hole of its own, 8 wide, looking to +z from the ground.
	["toon/task_nose"] = function(make)
		local Shape = make.Shape
		local nose = Shape.ball(Vector3.new(7.4, 5.4, 5), 2, 2.4):Paint(0xFF9FB2)
		nose:Move(0, 3.4, 0.6)
		for _, side in { -1, 1 } do
			nose:Add(Ink.disc(Shape, 0.75, 1.05, 0x8C3B55, 9):Turn(0, side * 16, 0), side * 1.5, 3.2, 3.15)
		end
		nose:Add(Ink.disc(Shape, 5.4, 5, Ink.INK, 14), 0, 3, -0.2)
		return make.Craft.toon(nose, { unit = 7, line = 0.2, strokes = 0, shade = 0.2 })
	end,
}
