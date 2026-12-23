-- Somebody alive in four crafts: the same round body, four moods of Craft.Faces.
local function head(craft: string, colour: number, options: any, face: any)
	return {
		landmark = true,
		make = function(make: any)
			local Shape, Craft = make.Shape, make.Craft
			local body = Shape.ball(Vector3.new(12, 11, 10), 6, 2.3):Paint(colour):Move(0, 5.5, 0)
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(3.4, 3.6, 2.4), 3):Paint(colour), side * 4.2, 11, 0)
			end
			if craft == "fluff" then
				options.where = Craft.Faces.free(face)
			end
			local pieces = Craft[craft](body, options)
			local list = if pieces.shape then { pieces } else pieces
			Craft.Faces.put(list[1].shape, face)
			return list
		end,
	}
end

return {
	["clay/fx_face"] = head(
		"clay",
		0xE8A33D,
		{ unit = 12, seed = 4 },
		{ y = 6.6, size = 3.2, mouth = "laugh", teeth = 2, wide = 1.25, brow = -6, hair = 0x9C4A38 }
	),
	["plush/fx_face"] = head(
		"plush",
		0xFF7FB2,
		{ unit = 12, seed = 4 },
		{ y = 6.6, size = 3.2, mouth = "smile", iris = 0x7A54D8, one = { lid = 1 } }
	),
	["fluff/fx_face"] = head(
		"fluff",
		0xF6EFE2,
		{ unit = 12, seed = 4 },
		{ y = 6.6, size = 3, mouth = "smile", happy = true, wide = 0.8 }
	),
	["foil/fx_face"] = head("foil", 0xF2C230, { unit = 12, seed = 4 }, {
		y = 6.6,
		size = 3.2,
		mouth = "grump",
		lid = 0.35,
		angle = 0.8,
		brow = 14,
		iris = 0xD8433B,
		cheeks = false,
	}),
}
