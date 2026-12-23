-- The star pictures of all lines, one mesh each: a thread of light through her outline, stars on its corners, her eyes.
-- birth/<line>: 46 studs across, face to +z. birth/spark is the big star that a birth adds.
local Lines = require(game:GetService("ReplicatedStorage").Content.Lines)
local Night = require(script.Parent.Parent.Night)

local THREAD, STAR, EYE = 0x9CC2FF, 0xFFF4D2, 0xFFE282

local function sparkle(Shape: any, size: number, colour: number): any
	local points = {}
	for i = 0, 7 do
		local a = i / 8 * 2 * math.pi
		local r = if i % 2 == 0 then size / 2 else size / 6
		points[i + 1] = { math.sin(-a) * r, math.cos(a) * r }
	end
	return Shape.slab(points, size * 0.12, { colour = colour })
end

local kit = {}
for _, line in Lines.List do
	kit["birth/" .. line.id] = function(make: any)
		local Shape = make.Shape
		local whole = Shape.new()
		for _, stroke in Night.points(line.id) do
			local path = {}
			for i, point in stroke do
				path[i] = { point[1], point[2], 0 }
			end
			path[#path + 1] = path[1]
			whole:Add(Shape.tube(path, 0.3, { sides = 3, smooth = 2, cap = "flat" }):Paint(THREAD))
			for i, point in stroke do
				if point[3] == 1 then
					-- No two the same size: a sky, not a string of lamps.
					local size = 2.7 + 1.7 * math.abs(math.sin(i * 7.3))
					whole:Add(sparkle(Shape, size, STAR), point[1], point[2], 0)
				end
			end
		end
		local x, y = Night.eyes(line.id)
		for _, side in { -1, 1 } do
			whole:Add(Shape.ball(Vector3.new(2.5, 3.1, 0.8), 2):Paint(EYE), x + side * 2.1, y, 0)
		end
		return { make.Craft.piece(whole, "Neon", { light = true }) }
	end
end

kit["birth/spark"] = function(make: any)
	local Shape = make.Shape
	local star = sparkle(Shape, 9, 0xFFD25A)
	star:Add(sparkle(Shape, 5.4, 0xFFF1C2):Turn(0, 0, 45), 0, 0, 0.3)
	return { make.Craft.piece(star, "Neon", { light = true }) }
end

return kit
