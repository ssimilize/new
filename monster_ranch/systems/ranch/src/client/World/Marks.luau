--[[
	Marks: where the keepsake of each world stands, in the frame of the plot, around the pond; all look at the lawn. The same on
	every ranch.

		Marks.At(place) -> CFrame
]]

local SPOTS = {
	{ -18, -20 }, -- Toon Meadows
	{ -20, -5 }, -- Jelly Lagoon
	{ -30, -23 }, -- Clay Canyon
	{ -25, 8 }, -- Plush Hills
	{ -42, -25 }, -- Foil Fair
	{ -36, 12 }, -- Painted Forest
	{ -53, -20 }, -- Film City
	{ -47, 11 }, -- Fluff Peaks
	{ -54.5, 1 }, -- The Moon
}

local Marks = {}

function Marks.At(place: number): CFrame
	local row = SPOTS[place] or SPOTS[1]
	-- +z is the face of a thing; it looks at somebody who comes from the pad.
	local x, z = 14 - row[1], 6 - row[2]
	return CFrame.new(row[1], 0, row[2]) * CFrame.Angles(0, math.atan2(x, z), 0)
end

return Marks
