-- Quilt: what a Hill of Plush Hills lies in, and what of the land it still wears when it gets up. Pets stand 150 high; a piece to wear has its
-- anchor at the origin, y out of the body, -z where the pet looks (Forms.luau, `load`).
local Skin = require(script.Parent.Parent.Skin)
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush)

type Any = any

local PATCH = { 0xA5D6A0, 0xF59BBB, 0xFBD46D, 0x86C5EA, 0xB39DE6, 0xFFF3E0 }

return {
	-- The dent in the blanket where it lay, 176 across.
	["plush/hill_hole"] = function(make: Any)
		local Shape = make.Shape
		local hole = Shape.lathe(
			{ { 0, 0.5 }, { 40, 0.8 }, { 66, 1.4 }, { 80, 7 }, { 90, 5 }, { 98, -1 } },
			{ sides = 30, smooth = 1, colour = 0x8FC48C, soft = 180 }
		)
		hole:Split(function(x, _, z)
			return 70 + 3 * Skin.soft(x, z, 18, 4) - math.sqrt(x * x + z * z)
		end, 0xF7C6D2)
		-- Creases run to the middle, as in a pillow somebody has slept on.
		for i = 0, 8 do
			local a = i * 0.7 + 0.2
			local c, s = math.cos(a), math.sin(a)
			hole:Add(Shape.tube({
				{ c * 70, 1, s * 70 },
				{ c * 52, 2.4, s * 52 + 3 },
				{ c * (30 - i % 3 * 6), 0.6, s * 28 },
			}, function(t)
				return 3.4 - 2.6 * t
			end, { sides = 5, smooth = 2, colour = 0xF9D5DE, soft = 180 }))
		end
		return Plush.plain(make, hole)
	end,
	-- A piece of the great quilt over the back, patches and all, and its hem hangs down both flanks.
	["plush/quilt_rug"] = function(make: Any)
		local Shape = make.Shape
		local rug = Shape.ball(Vector3.new(100, 38, 90), 4, 2.4):Paint(PATCH[1]):Move(0, -13, 8)
		for i = -2, 2 do
			for k = -1, 1 do
				local n = (i * 3 + k * 5) % #PATCH + 1
				rug:Split(function(x, y, z)
					return math.min(9.6 - math.abs(x - i * 20), 13 - math.abs(z - 8 - k * 27), y + 8)
				end, PATCH[n])
			end
		end
		for i = 0, 17 do -- tassels
			local a = i / 18 * 2 * math.pi
			local x, z = math.cos(a) * 48, 8 + math.sin(a) * 43
			rug:Add(
				Shape.ball(Vector3.new(6, 13, 6), 1, 2):Paint(PATCH[i % #PATCH + 1]):Soft(180),
				x,
				-25 - i % 2 * 3,
				z
			)
		end
		return Plush.plain(make, rug:Soft(60))
	end,
}
