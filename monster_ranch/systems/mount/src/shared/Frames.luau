--!strict
--[[
	Frames: ground that moves (a ranch on the back of its giant). Whoever stands on it lives in ITS numbers: she runs, jumps and bumps
	there as on land that lies still, and only the last step of a picture puts her into the world. Pure; server and client alike.

		local frames = Frames.new()
		frames:Set("h_17_0", fn(now) -> CFrame | nil, { half = 60, low = -6, high = 260 })
		                                        how large it is, from its middle: in here one is on board. nil takes it away.
		                                        ground = fn(x, z) -> studs | nil, in its numbers: a back that is no flat deck; nil =
		                                        nothing there, she falls, and below `low` she is in the world again
		frames:At(name, now) -> CFrame | nil    where it is, always level: only its place and its turn count, a deck that rocks
		                                        is a picture, not a floor
		frames:In(name, now, x, y, z, yaw) -> x, y, z, yaw         from the world into its numbers | nil: it is not there
		frames:Out(name, now, x, y, z, yaw) -> x, y, z, yaw        and back
		frames:Way(name, now, x, z) -> vx, vy, vz                  how fast the deck goes there, in the world; x, z in its numbers
		frames:Turn(name, now, vx, vz, into) -> vx, vz             a speed from the world into its numbers (into = true), or out
		frames:Find(now, x, y, z) -> name | nil                    whose deck is that place of the world

	Getting on takes the speed of the deck off her, getting down gives it to her: who jumps off a walking giant flies on.
]]

export type Room = { half: number, low: number, high: number, ground: ((x: number, z: number) -> number?)? }
export type Where = (now: number) -> CFrame?

local STEP = 1 / 30 -- seconds over which the speed of a deck is measured

local Frames = {}
Frames.__index = Frames

function Frames.new(): any
	return setmetatable({ rows = {} }, Frames)
end

function Frames.Set(self: any, name: string, where: Where?, room: Room?)
	self.rows[name] = if where
		then { where = where, room = room or { half = 60, low = -6, high = 260 } }
		else nil
end

local function yawOf(cf: CFrame): number
	local look = cf.LookVector
	return math.atan2(-look.X, -look.Z)
end

function Frames.At(self: any, name: string, now: number): CFrame?
	local row = self.rows[name]
	local at = row and row.where(now)
	return at and CFrame.new(at.Position) * CFrame.Angles(0, yawOf(at), 0) or nil
end

local function wrap(yaw: number): number
	return (yaw + math.pi) % (2 * math.pi) - math.pi
end

-- x, z turned by yaw, as CFrame.Angles(0, yaw, 0) does it.
local function turned(x: number, z: number, yaw: number): (number, number)
	local c, s = math.cos(yaw), math.sin(yaw)
	return x * c + z * s, z * c - x * s
end

function Frames.In(self: any, name: string, now: number, x: number, y: number, z: number, yaw: number?): any
	local at = self:At(name, now)
	if not at then
		return nil
	end
	local turn = yawOf(at)
	local ix, iz = turned(x - at.X, z - at.Z, -turn)
	return ix, y - at.Y, iz, wrap((yaw or 0) - turn)
end

function Frames.Out(self: any, name: string, now: number, x: number, y: number, z: number, yaw: number?): any
	local at = self:At(name, now)
	if not at then
		return nil
	end
	local turn = yawOf(at)
	local ox, oz = turned(x, z, turn)
	return at.X + ox, at.Y + y, at.Z + oz, wrap((yaw or 0) + turn)
end

function Frames.Way(self: any, name: string, now: number, x: number, z: number): (number, number, number)
	local ax, ay, az = self:Out(name, now - STEP, x, 0, z)
	local bx, by, bz = self:Out(name, now, x, 0, z)
	if not ax or not bx then
		return 0, 0, 0
	end
	return (bx - ax) / STEP, (by - ay) / STEP, (bz - az) / STEP
end

function Frames.Turn(
	self: any,
	name: string,
	now: number,
	vx: number,
	vz: number,
	into: boolean
): (number, number)
	local at = self:At(name, now)
	if not at then
		return vx, vz
	end
	local turn = yawOf(at)
	return turned(vx, vz, if into then -turn else turn)
end

function Frames.Find(self: any, now: number, x: number, y: number, z: number): string?
	local best: string?, near = nil, math.huge
	for name, row in self.rows do
		local ix, iy, iz = self:In(name, now, x, y, z)
		local room = row.room
		if ix and iy >= room.low and iy <= room.high then
			local far = math.max(math.abs(ix), math.abs(iz))
			if far <= room.half and far < near then
				best, near = name, far
			end
		end
	end
	return best
end

return Frames
