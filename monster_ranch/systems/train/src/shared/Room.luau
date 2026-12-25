--!strict
--[[
	Room: the inside of the train, larger than its outside: three wagons and the engine in one line, far below the land. Pure.
	right = to the right of whoever comes in, ahead = from the last platform to the engine; both from the middle of the back wall.

		Room.frame(land) -> CFrame                   +X is right, +Z is ahead
		Room.into(land, x, z) -> right, ahead        Room.out(land, right, ahead) -> x, z
		Room.start(n) -> ahead                       where wagon n begins; 4 is the engine
		Room.at(ahead) -> n                          in which of them that is
]]

local Config = require(script.Parent.Config)
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local Room = {
	LONG = 46, -- a wagon
	HALF = 11, -- of its width
	TALL = 17,
	DOOR = 9.5, -- wide, and so high
	ENGINE = 54, -- so long is the last one
	N = 4,
}

function Room.frame(land: string): CFrame
	local row, at = Lands.ById[land], Config.Rooms[land]
	return CFrame.new(row.x + at.x, Config.UNDER, row.z + at.z)
end

function Room.into(land: string, x: number, z: number): (number, number)
	local at = Room.frame(land)
	return x - at.X, z - at.Z
end

function Room.out(land: string, right: number, ahead: number): (number, number)
	local at = Room.frame(land)
	return at.X + right, at.Z + ahead
end

function Room.start(n: number): number
	return (n - 1) * Room.LONG
end

function Room.at(ahead: number): number
	return math.clamp(math.floor(ahead / Room.LONG) + 1, 1, Room.N)
end

return Room
