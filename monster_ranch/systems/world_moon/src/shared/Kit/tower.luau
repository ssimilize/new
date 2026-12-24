-- The tower of the Moon: four hares on each other's shoulders, the last one holds tonight's moon up to its hook (Giant.luau).
-- And the old moons, that sleep far out and wake when somebody comes.
local Giant = require(script.Parent.Parent.Giant)

-- An old moon, 78 across, its middle at the origin. The hares have polished one side; the other one is night.
local function old(face: any)
	return {
		landmark = true,
		make = function(make)
			local Shape, Faces = make.Shape, make.Craft.Faces
			local moon = Shape.ball(78, 5):Paint(0xFFF0C4)
			moon:Paint(0x7F88C4, function(x, y, z)
				return x * 0.7 - z * 0.9 + y * 0.25 > 16
			end)
			face.cute, face.cell, face.sides = true, 0.7, 14
			local pieces = make.Craft.moon(moon, {
				unit = 60,
				craters = 5,
				crater = 0.11,
				crystals = 0,
				veins = false,
				dust = false,
				seed = 6,
				facet = 40,
				fine = 0.3,
				where = Faces.free(face),
			})
			Faces.put(pieces[1].shape, face)
			return pieces
		end,
	}
end

local recipes: { [string]: any } = {
	["moon/old_nap"] = old({
		y = 5,
		size = 20,
		apart = 0.86,
		lid = 1,
		mouth = "smile",
		wide = 0.62,
		cheeks = 0xFFA5B8,
		skin = 0xF2DBA0,
	}),
	["moon/old_wake"] = old({
		y = 5,
		size = 22,
		apart = 0.84,
		lid = 0,
		mouth = "o",
		wide = 0.5,
		iris = 0x4DA3FF,
		cheeks = 0xFFA5B8,
		skin = 0xF2DBA0,
	}),
	["moon/giant_lids"] = Giant.lids,
}
for _, name in Giant.Kinds do
	recipes["moon/giant_" .. name] = {
		landmark = true,
		make = function(make)
			return Giant.make(make, name)
		end,
	}
end
return recipes
