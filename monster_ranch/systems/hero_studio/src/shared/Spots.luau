--!strict
-- Where the stage stands on the plaza of `together`, left of the clock, clear of the giants and of the fence behind it. +z: its front.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plaza = require(ReplicatedStorage.Systems.Together.Spots).PLAZA

local AT = Vector3.new(-52, 0, -14)
local place = Plaza * AT
local front = Plaza * Vector3.new(0, 0, -8)

return {
	STAGE = CFrame.lookAt(place, Vector3.new(front.X, place.Y, front.Z)) * CFrame.Angles(0, math.pi, 0),
	NEAR = 20, -- studs: from here one can climb up and give a heart
	SEEN = 130, -- and from here it exists
}
