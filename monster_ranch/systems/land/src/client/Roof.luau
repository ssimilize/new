--[[
	Roof: where somebody has built a room on the ground of the lands: no tuft grows through its floor, and nothing falls from the sky
	on whoever looks from inside. Houses and mouse holes say it themselves (Land:Roof).

		Roof.set(id, { x, z, r, low, high } | nil) -> the room that was there     low, high: floor and ceiling in studs
		Roof.floor(x, z) -> boolean        a floor lies there
		Roof.inside(eye) -> boolean
]]

local Roof = {}

export type Room = { x: number, z: number, r: number, low: number, high: number }

local rooms: { [string]: Room } = {}

function Roof.set(id: string, room: Room?): Room?
	local was = rooms[id]
	rooms[id] = room :: any
	return was
end

local function over(room: Room, x: number, z: number): boolean
	return (room.x - x) ^ 2 + (room.z - z) ^ 2 < room.r * room.r
end

function Roof.floor(x: number, z: number): boolean
	for _, room in rooms do
		if over(room, x, z) then
			return true
		end
	end
	return false
end

function Roof.inside(eye: Vector3): boolean
	for _, room in rooms do
		if eye.Y > room.low - 1 and eye.Y < room.high and over(room, eye.X, eye.Z) then
			return true
		end
	end
	return false
end

return Roof
