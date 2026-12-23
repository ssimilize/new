--!strict
--[[
	Spots: the stage of the band on the plaza, between ranch 3 and 4. Its front (+z) looks away from the tower, at those who
	come from the ranches.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sky = require(ReplicatedStorage.Content.Sky)

local Spots = {}

Spots.OUT = 104 -- from the tower to the middle of the stage

local turn = -2.5 / Sky.PLOTS * 2 * math.pi
Spots.STAGE = CFrame.Angles(0, turn, 0) * (Sky.plot(1) * CFrame.new(0, 0, Spots.OUT - Sky.RING))

-- Where the feet of the one who plays a part stand, and the thing in front of her.
Spots.SEATS = {
	tune = Vector3.new(-4.8, 1.6, 8),
	second = Vector3.new(4.8, 1.6, 8),
	chop = Vector3.new(-13.4, 1.6, 4.6),
	arp = Vector3.new(13.4, 1.6, 4.6),
	drum = Vector3.new(0, 4.4, -4.4),
	bass = Vector3.new(-9, 4.4, -4),
	choir = Vector3.new(9, 4.4, -4),
	shake = Vector3.new(16.4, 1.6, -5),
} :: { [string]: Vector3 }

Spots.PODIUM = Vector3.new(0, 1.5, 26) -- the conductor's feet
Spots.LOOK = Vector3.new(0, 8, 0) -- where everybody looks

-- Feet on the stage, face to the conductor.
function Spots.seat(part: string): CFrame
	local at = Spots.SEATS[part]
	local to = Vector3.new(at.X * 0.35, at.Y, Spots.PODIUM.Z)
	local turned = math.atan2(-(to.X - at.X), -(to.Z - at.Z))
	return Spots.STAGE * CFrame.new(at) * CFrame.Angles(0, turned, 0)
end

-- How tall a musician is on the stage: a kitten can be seen, a mountain fits.
function Spots.tall(kg: number): number
	return math.clamp(4.6 + 0.72 * math.log(math.max(kg, 20) / 20), 4.6, 9.5)
end

return Spots
