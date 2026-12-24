-- Shore: what a Hill of Jelly Lagoon lies in, and what of the land it still wears when it gets up. Pets stand 150 high; a piece to wear has its
-- anchor at the origin, y out of the body, -z where the pet looks (Forms.luau, `load`).
local Skin = require(script.Parent.Parent.Skin)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

return {
	-- Where it lay the ground still wobbles: a dent with a puddle, 180 across.
	["jelly/hill_hole"] = function(make: Any)
		local Shape = make.Shape
		local hole = Shape.lathe(
			{ { 0, 0.6 }, { 40, 0.8 }, { 64, 1.6 }, { 78, 8 }, { 89, 5.4 }, { 98, -1 } },
			{ sides = 32, smooth = 1, colour = 0xFFC2DC, soft = 180 }
		)
		hole:Split(function(x, _, z)
			return 68 + 4 * Skin.soft(x, z, 18, 4) - math.sqrt(x * x + z * z)
		end, 0xFFE9B8)
		hole:Split(function(x, _, z)
			return 44 + 6 * Skin.soft(x, z, 20, 2) - math.sqrt(x * x + z * z)
		end, 0x5FD6EA)
		Goo.around(9, function(a, i)
			local far = 54 + i % 3 * 6
			hole:Add(
				Shape.ball(6 + i % 3 * 3, 2):Paint(if i % 2 == 0 then 0xFFFFFF else 0xBDF3FF):Soft(180),
				math.cos(a) * far,
				3,
				math.sin(a) * far
			)
		end)
		return Goo.glaze(make, hole, nil, { unit = 60, gloss = 4 })
	end,
	-- A piece of the shore on its back: meadow, sand under it, and syrup that runs down both flanks.
	["jelly/shore_rug"] = function(make: Any)
		local Shape = make.Shape
		local rug = Shape.ball(Vector3.new(96, 36, 88), 4, 2.4):Paint(0xFFE3A8):Move(0, -12, 8)
		rug:Split(function(x, y, z)
			return y + 3 + 3 * Skin.soft(x, z, 14, 3)
		end, 0x86DC6A)
		Goo.around(16, function(a, i)
			local x, z = math.cos(a) * 44, 8 + math.sin(a) * 40
			rug:Add(Goo.drip(Shape, 3, 16 + i % 3 * 7, if i % 2 == 0 then Goo.PINK else 0xFF8FC4), x, -16, z)
		end, 0.2)
		return Goo.glaze(make, rug:Soft(70), nil, { unit = 60, gloss = 3 })
	end,
}
