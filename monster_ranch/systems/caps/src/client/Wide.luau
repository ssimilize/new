--[[
	Wide: how large something of the Kit is as it was made, and where its middle is. Known as soon as its real form is here.

	  Wide.of(thing) -> studs, middle, turn      turn = a rotation: what lies flat (a book, a heart, a pancake) turns its upper side to whoever
	                                             looks at its front (+z), else she sees a line. thing = Folk:Thing(..); thing.rows is another table when its real form has come
]]

local V3 = Vector3.new

local Wide = {}

local FLAT = 0.24 -- lower than so much of its other sides: it lies
local UPRIGHT, LIES = CFrame.identity, CFrame.Angles(math.pi / 2, 0, 0)

function Wide.of(thing: any): (number, Vector3, CFrame)
	local low, high = V3(math.huge, math.huge, math.huge), V3(-math.huge, -math.huge, -math.huge)
	for _, row in thing.rows do
		local size, at = row.size, row.offset
		local x, y, z = at.XVector * size.X, at.YVector * size.Y, at.ZVector * size.Z
		local half = V3(
			math.abs(x.X) + math.abs(y.X) + math.abs(z.X),
			math.abs(x.Y) + math.abs(y.Y) + math.abs(z.Y),
			math.abs(x.Z) + math.abs(y.Z) + math.abs(z.Z)
		) / 2
		low, high = low:Min(at.Position - half), high:Max(at.Position + half)
	end
	local size = high - low
	if size.X < 0 then
		return 1, Vector3.zero, UPRIGHT -- nothing of it is here yet
	end
	local lies = size.Y < FLAT * math.min(size.X, size.Z)
	return math.max(size.X, size.Y, size.Z, 0.01), (low + high) / 2, if lies then LIES else UPRIGHT
end

return Wide
