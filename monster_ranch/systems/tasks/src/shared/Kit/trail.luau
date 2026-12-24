-- A footprint, 10 wide, toes to +z: the dent in the ground, and the warm light that lies in it.
local TOES = { { -3.6, 2.2, 1.25 }, { -1.35, 4.1, 1.4 }, { 1.35, 4.1, 1.4 }, { 3.6, 2.2, 1.25 } }

local function paw(make: any, grow: number, y: number, colour: number): any
	local Shape = make.Shape
	local out = Shape.new()
	local function pad(wide: number, long: number, x: number, z: number)
		out:Add(
			Shape.slab(Shape.Outline.circle(1, 12), 0.16, { colour = colour })
				:Turn(-90, 0, 0)
				:Scale(wide, 1, long),
			x,
			y,
			z
		)
	end
	pad(3 + grow, 2.5 + grow, 0, -1.6)
	for _, toe in TOES do
		pad(toe[3] + grow, toe[3] * 1.15 + grow, toe[1], toe[2])
	end
	return out
end

return {
	["toon/task_paw"] = function(make)
		local rim = paw(make, 0.55, 0.12, 0x7A4B2E)
		rim:Add(paw(make, 0, 0.2, 0xA9693D))
		return { make.Craft.piece(rim, "SmoothPlastic") }
	end,
	["toon/task_pawglow"] = function(make)
		return { make.Craft.piece(paw(make, -0.1, 0.3, 0xFFD257), "Neon") }
	end,
}
