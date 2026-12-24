--[[
	Round: the three rounds the dog turns before he lies down again, as ground that moves (Mount:Frames), on both sides. While he only stands or
	gets up, his back is a top of the land as always (land's Dog); only for the 46 seconds of the rounds it carries whoever rides on it.

	  Round.where(now) -> CFrame | nil      Round.room
]]
local Dog = require(game:GetService("ReplicatedStorage").Systems.Land.Dog)

local Round = {}

function Round.where(now: number): CFrame?
	local since = Dog.since(now)
	if not since or since <= Dog.TURNS[1] or since >= Dog.TURNS[2] then
		return nil
	end
	local lift, turn = Dog.pose(since)
	return CFrame.new(Dog.X, lift, Dog.Z) * CFrame.Angles(0, turn, 0)
end

Round.room = {
	half = Dog.RADIUS + 75,
	low = 2, -- of his back, not of the grass under him
	high = 260,
	ground = function(x: number, z: number): number?
		return Dog.lying(Dog.X + x, Dog.Z + z, true)
	end,
}

return Round
