-- Somebody alive: the same round body with four moods of the flat Craft.Faces (fx_face), and giants with a carved face (fx_giant).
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

-- A giant of 100 studs, his face carved into the craft (packages/Craft/Carve.luau).
local function giant(craft: string, colour: number, face: any, more: any?)
	return {
		landmark = true,
		make = function(make: any)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, 0 },
				{ 30, 1 },
				{ 41, 12 },
				{ 46, 32 },
				{ 45, 54 },
				{ 38, 76 },
				{ 24, 90 },
				{ 0, 96 },
			}, { sides = 26, smooth = 1, colour = colour, soft = 180 })
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(24, 28, 16), 3):Paint(colour):Minor(), side * 29, 88, 0)
			end
			local options = { unit = 70, seed = 4, face = face }
			for key, value in more or {} do
				options[key] = value
			end
			local pieces = make.Craft[craft](body, options)
			return if pieces.shape then { pieces } else pieces
		end,
	}
end

return {
	["plush/fx_giant"] = giant("plush", 0xFF7FB2, {
		y = 60,
		size = 20,
		mouth = "smile",
		wide = 1.3,
		iris = 0x7A54D8,
		nose = { colour = 0x7A54D8, wide = 0.6, tall = 0.42, deep = 0.5 },
	}),
	["foil/fx_giant"] = giant("foil", 0xF2C230, {
		y = 60,
		size = 20,
		mouth = "grump",
		lid = 0.4,
		angle = 0.9,
		brow = 14,
		hair = 0xC0302B,
		iris = 0xD8433B,
		nose = true,
	}),
	["painted/fx_giant"] = giant("painted", 0x5FA85A, {
		y = 60,
		size = 20,
		mouth = "o",
		wide = 0.8,
		lid = 0,
		angle = -0.6,
		brow = -12,
		hair = 0x2F5D3A,
		iris = 0xE07A2B,
		nose = true,
	}),
	["fluff/fx_giant"] = giant("fluff", 0xF6EFE2, {
		y = 60,
		size = 20,
		mouth = "laugh",
		wide = 1.4,
		teeth = 2,
		happy = true,
		nose = { colour = 0xF08C9A, wide = 0.6, tall = 0.42, deep = 0.5 },
	}),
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
