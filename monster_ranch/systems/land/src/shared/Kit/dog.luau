-- The dog of Toon Meadows as he lies on the ground (shared/Dog.luau): his body in three pieces and his tail. Head, ears, lids, paws
-- and the tag are those of world_toon. The origin of all pieces is his middle, (0, 20) of the world, at height 0.
local Dog = require(script.Parent.Parent.Dog)

local RED = 0xFF5A5F

local function toon(make, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

local function piece(from: number, till: number, collar: boolean?): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Dog.body(Shape, from, till, 42, 14)
			if collar then
				local ring = {}
				for i = 0, 14 do
					local x, y, z = Dog.skin(0.03, i / 14)
					local dx, dz = x - Dog.X, z - Dog.Z
					local out = 1 + (i / 14 - 0.5) * 0.02
					ring[i + 1] = { dx * out, y * 1.05, dz * out }
				end
				body:Add(Shape.tube(ring, 5, { sides = 8, smooth = 1, colour = RED, soft = 180 }))
			end
			return toon(make, body, 70, 1)
		end,
	}
end

return {
	["toon/hound_1"] = piece(0, 0.336, true),
	["toon/hound_2"] = piece(0.33, 0.668),
	["toon/hound_3"] = piece(0.662, 1),
	["toon/hound_tail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local points = {}
			for i, at in Dog.TAIL do
				points[i] = { at[1] - Dog.X, at[2], at[3] - Dog.Z }
			end
			local many = #Dog.TAIL
			local tail = Shape.tube(points, function(t)
				local k = t * (many - 1)
				local i = math.min(math.floor(k) + 1, many - 1)
				local a, b = Dog.TAIL[i][4], Dog.TAIL[i + 1][4]
				return a + (b - a) * (k - i + 1)
			end, { sides = 12, smooth = 3, colour = 0xFFDD94, soft = 180, flat = 0.8 })
			tail:Split(function(_, _, z)
				return z + Dog.Z - 262
			end, 0xC98444)
			return toon(make, tail, 60, 1)
		end,
	},
}
