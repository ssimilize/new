--!strict
--[[
	Spots: where the things of together stand. The plaza's seesaw stands in a frame like that of a ranch
	(content/Ranch.luau: plank along X, -Z looks at the tower), only closer to the tower, between ranch 2 and 3: so the
	show of the seesaw plays here as it does at home.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sky = require(ReplicatedStorage.Content.Sky)

local Spots = {}

Spots.STUDS = 24 -- the plank stands here as if somebody that tall jumped
Spots.OUT = 134 -- from the tower to the middle of the frame: the plank is 100 away
Spots.CLOCK = Vector3.new(30, 0, -56)
Spots.FLOWER = Vector3.new(58, 0, -30)
Spots.STAND = Vector3.new(30, 0, -18) -- where a bubble lets a rider out
Spots.BOARD = Vector3.new(15, 0, -56) -- the sticker board, in the frame of a ranch, beside its gate
Spots.VISIT = Vector3.new(6, 0, -48) -- where a visitor lands on a ranch
Spots.GUEST = Vector3.new(-30, 0, -14) -- where a neighbour's pet waits for her turn
-- For those who wait, away from the giants and from the picture of the launch. The fences of ranch 2 and 3 run from
-- (-8, 53) to (-126, 4) and from (8, 53) to (126, 4): all of this stays before them.
Spots.CIRCLE = Vector3.new(-20, 0, 27) -- cushions around a fire, open towards the clock
Spots.CIRCLE_RADIUS = 7.6
Spots.WALL = Vector3.new(-25, 0, 40.5)
Spots.WALL_TURN = math.pi - math.pi / 8 -- along the fence
Spots.TOWER = Vector3.new(15, 0, 31) -- beside the flowers of the Toon Meadows

local turn = -1.5 / Sky.PLOTS * 2 * math.pi
Spots.PLAZA = CFrame.Angles(0, turn, 0) * (Sky.plot(1) * CFrame.new(0, 0, Spots.OUT - Sky.RING))

-- The giants of the riders stand in a half circle around it, left and right in turn, and look at the plank.
function Spots.giant(place: number): CFrame
	local side = if place % 2 == 1 then -1 else 1
	local angle = side * (0.42 + 0.3 * ((place - 1) // 2)) + (if side == 1 then 0.12 else 0)
	local middle = Vector3.new(0, Spots.PLAZA.Y, 0)
	local at = CFrame.Angles(0, -angle, 0) * (Spots.PLAZA.Position * (122 / Spots.OUT))
	return CFrame.lookAt(at, middle + Spots.PLAZA.Position * 0.72)
end

-- A cushion: whoever sits on it looks into the fire. Behind the fire the ring is open.
function Spots.cushion(index: number, count: number): CFrame
	local angle = ((index - 1) / (count - 1) - 0.5) * 2 * 2.2
	local middle = Spots.PLAZA * Spots.CIRCLE
	local at = Spots.PLAZA
		* (Spots.CIRCLE + Vector3.new(math.sin(angle), 0, math.cos(angle)) * Spots.CIRCLE_RADIUS)
	return CFrame.lookAt(at, middle)
end

-- Beside the player on the low end of the plank: studs along the plank's width.
function Spots.beside(place: number): number
	return (if place % 2 == 1 then 1 else -1) * ((place + 1) // 2) * 1.75
end

return Spots
