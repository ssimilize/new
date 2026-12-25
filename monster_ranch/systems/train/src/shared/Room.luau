--!strict
--[[
	Room: the inside of the train, larger than its outside: three wagons and the engine in one line, far below the land. Pure.
	right = to the right of whoever comes in, ahead = from the last platform to the engine; both from the middle of the back wall.

		Room.frame(land) -> CFrame                   +X is right, +Z is ahead
		Room.into(land, x, z) -> right, ahead        Room.out(land, right, ahead) -> x, z
		Room.start(n) -> ahead                       where wagon n begins; 4 is the engine
		Room.at(ahead) -> n                          in which of them that is
		Room.push(right, ahead, r, open) -> right, ahead, far      out of walls, door frames and doors that are shut (from number `open` on)
		Room.world(land, open: () -> n) -> world     floor, walls and roof for Mount:World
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

function Room.push(right: number, ahead: number, r: number, open: number): (number, number, number)
	local side = math.max(1, Room.HALF - 0.6 - r)
	local x = math.clamp(right, -side, side)
	local z = math.clamp(ahead, 0.6 + math.min(r, 3), Room.start(Room.N) + Room.ENGINE - 0.6 - r)
	for n = 1, Room.N - 1 do
		local line = Room.start(n + 1)
		local off = z - line
		if math.abs(off) < 0.8 + r then
			local gap = math.max(0.4, Room.DOOR / 2 - r)
			if open <= n and off < 0.8 or math.abs(x) > gap + 1.2 then
				z = if off < 0 or open <= n then line - 0.8 - r else line + 0.8 + r
			else
				x = math.clamp(x, -gap, gap)
			end
		end
	end
	return x, z, math.sqrt((x - right) ^ 2 + (z - ahead) ^ 2)
end

function Room.world(land: string, open: () -> number): any
	local base = Room.frame(land)
	return {
		inside = true,
		ground = function(): number
			return Config.UNDER
		end,
		floor = function(): (number?, any)
			return Config.UNDER, nil
		end,
		push = function(x: number, z: number, r: number): (number, number, any, number)
			local a, b, far = Room.push(x - base.X, z - base.Z, r, open())
			return base.X + a, base.Z + b, if far > 0 then "wall" else nil, far
		end,
		roof = function(): (number, any)
			return Config.UNDER + Room.TALL, "roof"
		end,
	}
end

return Room
