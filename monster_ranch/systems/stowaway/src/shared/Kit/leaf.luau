--[[
	  folk/stow_leaf     who runs over her back: a round body under a leaf that is much too large, two eyes that look out in front, and
	                     six boots. 2 studs long, stands on the origin, front +z
]]
local LEAF, VEIN, BODY, BOOT, WHITE, NIGHT = 0x6FD35A, 0x4FAE48, 0xFFD9A0, 0xFF8A5C, 0xFFFFFF, 0x33204A

return {
	["folk/stow_leaf"] = function(make)
		local Shape = make.Shape
		local all = Shape.ball(Vector3.new(1.15, 0.8, 1.45), 2):Paint(BODY):Move(0, 0.62, 0.05)
		for side = -1, 1, 2 do
			for index = -1, 1 do
				all:Add(
					Shape.ball(Vector3.new(0.3, 0.3, 0.44), 1):Paint(BOOT),
					side * 0.52,
					0.15,
					index * 0.45 + 0.04
				)
			end
			all:Add(Shape.ball(Vector3.new(0.44, 0.5, 0.2), 2):Paint(WHITE), side * 0.24, 0.72, 0.72)
			all:Add(Shape.ball(Vector3.new(0.24, 0.32, 0.1), 2):Paint(NIGHT), side * 0.23, 0.71, 0.82)
			all:Add(Shape.ball(Vector3.new(0.09, 0.1, 0.05), 1):Paint(WHITE), side * 0.23 + 0.05, 0.8, 0.87)
		end
		local leaf = Shape.sheet(1.9, 2.5, {
			cells = { 6, 8 },
			thick = 0.12,
			at = function(u, v)
				-- u, v from 0 to 1: broad in the middle, pointed behind, rolled down at the rim
				local z = (v - 0.5) * 2
				local half = 0.98 * math.sqrt(math.max(0.02, 1 - z * z)) * (1 - 0.12 * z)
				local x = (u - 0.5) * 2 * half
				return x, 1.12 - 0.34 * x * x - 0.2 * z * z + 0.05 * math.sin(v * 9), z * 1.28 - 0.12
			end,
		}):Paint(LEAF)
		leaf:Split(function(x)
			return 0.07 - math.abs(x)
		end, VEIN)
		all:Add(leaf)
		all:Add(
			Shape.tube(
				{ { 0, 1.0, -1.35 }, { 0.05, 1.35, -1.62 }, { 0.22, 1.62, -1.6 } },
				0.08,
				{ sides = 5, smooth = 2, cap = "round", colour = VEIN }
			)
		)
		return make.Craft.toon(all, { unit = 2, line = 0.05, strokes = 0, shine = false, shade = 0.2 })
	end,
}
