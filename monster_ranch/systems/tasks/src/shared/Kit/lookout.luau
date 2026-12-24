-- The look-out: two painted footprints of a hill, and the mouse with the telescope who is much too small for it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local PAINT, EDGE = 0xFFF6E3, 0xFF8A5B

-- A paw as large as a cottage, lying on the ground: a heel and four toes, cream with an orange rim. 24 long, its toes to +z.
local function pads(Shape: any, grow: number, colour: any, up: number): any
	local out = Shape.new()
	local function pad(x: number, z: number, rx: number, rz: number)
		out:Add(
			Shape.slab(Shape.Outline.circle(1, 18), 0.3, { colour = colour })
				:Scale(rx + grow, rz + grow, 1)
				:Turn(-90, 0, 0)
				:Move(x, up, z)
		)
	end
	pad(0, -4, 7.6, 6.2)
	pad(-3.4, -5.6, 4.6, 4.4)
	pad(3.4, -5.6, 4.6, 4.4)
	pad(-8.4, 4.4, 2.5, 3.3)
	pad(-3.1, 8.2, 2.7, 3.6)
	pad(3.1, 8.2, 2.7, 3.6)
	pad(8.4, 4.4, 2.5, 3.3)
	return out
end

return {
	["toon/task_print"] = function(make)
		local Shape = make.Shape
		local paint = pads(Shape, 0.9, EDGE, 0.16)
		paint:Add(pads(Shape, 0, PAINT, 0.3))
		return { make.Craft.piece(paint, "SmoothPlastic") }
	end,

	-- A telescope on three legs, on an apple crate; it points up and to +z. 9 high.
	["toon/task_scope"] = function(make)
		local Shape = make.Shape
		local out = Shape.box(Vector3.new(5, 2.6, 4), { round = 0.3, steps = 1, colour = 0xC98A55 })
			:Move(0, 1.3, 0)
		for i = 0, 2 do
			local a = i / 3 * 2 * math.pi + 0.5
			out:Add(
				Shape.tube(
					{ { 0, 6.4, 0 }, { math.cos(a) * 1.7, 2.6, math.sin(a) * 1.7 } },
					0.2,
					{ sides = 5, smooth = 1, colour = Ink.BARK }
				)
			)
		end
		local pipe = Shape.lathe({
			{ 0, 5.4 },
			{ 1.15, 5.2 },
			{ 1.2, 3.6 },
			{ 0.9, 3.4 },
			{ 0.85, 0.2 },
			{ 0.62, 0 },
			{ 0.6, -2.4 },
			{ 0.75, -2.8 },
			{ 0, -2.8 },
		}, { sides = 12, colour = Ink.GOLD })
		pipe:Split(function(_, y)
			return math.min(y - 3.5, 5 - y)
		end, 0xFF5A5F)
		out:Add(pipe:Turn(62, 0, 0), 0, 6.9, 0)
		return make.Craft.toon(out, { unit = 4, line = 0.13, strokes = 0, shade = 0.22 })
	end,
}
