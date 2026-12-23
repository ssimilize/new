--!strict
--[[
	Night: where the constellations of a ranch hang, in the frame of its plot (content/Ranch). They stand in rows on a
	dome over the ranch and look at its middle, the first ones left and right of the tower.

		Night.at(slot) -> CFrame     its middle; the picture's face (+z) looks at the ranch
		Night.SIZE                   studs across
		Night.points(line)           { { x, y, star } } per outline, in studs from the middle
		Night.eyes(line) -> x, y
		Night.spark(line, n) -> x, y the corner on which the big star of her n-th birth stands; the first is her highest
]]

local Figures: { [string]: any } = require(script.Parent.Figures)

local Night = {}

Night.SIZE = 46
Night.UNIT = Night.SIZE / 20 -- the pictures are 20 units big
Night.FAR = 250 -- studs from the middle of the ranch
-- Rows: degrees up, how many each side, the first one's degrees from the tower, degrees between two.
local ROWS = { { 28, 8, 26, 19 }, { 45, 6, 38, 24 }, { 63, 4, 48, 36 } }

-- All places, those beside the tower first: what flew first is seen first.
local places: { CFrame } = {}
do
	local spots = {}
	for row, one in ROWS do
		for n = 0, one[2] - 1 do
			for _, side in { -1, 1 } do
				table.insert(spots, {
					up = math.rad(one[1] + (if (n + row) % 2 == 0 then 2 else -2) + side),
					around = math.rad(side * (one[3] + n * one[4])),
					order = one[3] + n * one[4] + 14 * row + side,
				})
			end
		end
	end
	table.sort(spots, function(a, b)
		return a.order < b.order
	end)
	for index, spot in spots do
		local flat = math.cos(spot.up)
		local out =
			Vector3.new(math.sin(spot.around) * flat, math.sin(spot.up), -math.cos(spot.around) * flat)
		local right = Vector3.new(0, 1, 0):Cross(-out).Unit
		places[index] = CFrame.fromMatrix(out * Night.FAR, right, (-out):Cross(right), -out)
	end
end

function Night.at(slot: number): CFrame
	return places[(slot - 1) % #places + 1]
end

function Night.points(line: string): { { { number } } }
	local out = {}
	for n = 2, #Figures[line] do
		local stroke, points = Figures[line][n], {}
		for i = 1, #stroke, 3 do
			table.insert(points, { stroke[i] * Night.UNIT, stroke[i + 1] * Night.UNIT, stroke[i + 2] })
		end
		out[n - 1] = points
	end
	return out
end

function Night.eyes(line: string): (number, number)
	local eyes = Figures[line][1]
	return eyes[1] * Night.UNIT, eyes[2] * Night.UNIT
end

function Night.spark(line: string, n: number): (number, number)
	local corners, top = {}, 1
	for _, stroke in Night.points(line) do
		for _, point in stroke do
			if point[3] == 1 then
				table.insert(corners, point)
				if point[2] > corners[top][2] then
					top = #corners
				end
			end
		end
	end
	-- A stride that meets every corner once before it meets one twice.
	local stride = 1
	for _, one in { 7, 5, 3 } do
		if #corners % one ~= 0 then
			stride = one
			break
		end
	end
	local point = corners[(top - 1 + (n - 1) * stride) % #corners + 1]
	return point[1], point[2]
end

return Night
