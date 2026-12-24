-- The parcel throw: a parcel with a ribbon, and the seesaw it flies from.
local function parcel(paper: number, ribbon: number): any
	return function(make)
		local Shape = make.Shape
		local box = Shape.ball(Vector3.new(8, 6.6, 8), 2, 5):Paint(paper):Move(0, 3.3, 0)
		box:Split(function(x, _, z)
			return 0.9 - math.min(math.abs(x), math.abs(z))
		end, ribbon)
		for _, side in { -1, 1 } do
			box:Add(
				Shape.tube(
					{ { 0, 0, 0 }, { 1.4, 1.3, 0.3 }, { 2.4, 0.9, 0 }, { 1.5, 0.1, -0.2 }, { 0, 0, 0 } },
					0.4,
					{ sides = 5, smooth = 1, colour = ribbon }
				):Turn(0, if side < 0 then 180 else 0, 0),
				0,
				6.5,
				0
			)
		end
		return make.Craft.toon(box, { unit = 6, line = 0.2, strokes = 0, shade = 0.2 })
	end
end

-- 24 long along z, its top at 1, over the point it turns on (4 high, on a cushion of its own).
local function plank(wood: number, ends: number): any
	return function(make)
		local Shape = make.Shape
		local board = Shape.box(Vector3.new(7, 1.2, 26), { colour = wood }):Move(0, 0.4, 0)
		board:Split(function(_, _, z)
			return math.abs(z) - 7.5
		end, ends)
		for _, side in { -1, 1 } do
			board:Add(Shape.box(Vector3.new(7.6, 1.8, 1.2), { colour = ends }), 0, 0.5, side * 13)
		end
		return make.Craft.toon(board, { unit = 7, line = 0.2, strokes = 0, shade = 0.18 })
	end
end

local function hump(colour: number): any
	return function(make)
		local Shape = make.Shape
		local drum = Shape.ball(Vector3.new(9, 9, 5), 2, 2.4):Paint(colour):Flat(-0.5)
		return make.Craft.toon(drum, { unit = 5, line = 0.2, strokes = 0, shade = 0.2 })
	end
end

return {
	["plush/task_parcel"] = parcel(0xFFD36E, 0xE8476A),
	["plush/task_seesaw"] = plank(0xC98F5A, 0x7FB2F0),
	["plush/task_hump"] = hump(0xE88BB5),
	["jelly/task_parcel"] = parcel(0xB6F0E2, 0xFF5FA2),
	["jelly/task_seesaw"] = plank(0xFFF1FA, 0xFF8CC6),
	["jelly/task_hump"] = hump(0x7CE0C3),
}
