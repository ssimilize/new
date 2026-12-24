--!strict
--[[
	Swing: a rope that hangs, and somebody on its end. She pumps with the thumb, lets go, and flies as fast as she was. Pure.

		local swing = Swing.new(long)                      a rope so many studs long; everything counts from where it is tied
		swing:Set(x, y, z, vx, vy, vz)                     somebody bites into it, with the speed she has
		swing:Step(dt, wishX, wishZ)                       wish = the thumb, 0..1
		swing.x, .y, .z   swing.vx, .vy, .vz               where its end is, and how fast
		swing:Lean() -> degrees                            away from straight down
		swing:Off() -> vx, vy, vz                          her speed when she lets go: a little more, and up
	Swing.near(row, x, z) -> boolean                       may she bite: the same for server and client (row of Config.SWINGS)
]]

local GRAVITY = 140 -- Mount's
local PUMP, REST = 46, 0.06 -- studs/s² of a thumb; the share of speed the air takes in a second
local WIDEST = math.rad(68)
local SLICE = 1 / 120
local OFF = { more = 1.12, up = 26, most = 150 }

local Swing = {}
Swing.__index = Swing

function Swing.new(long: number): any
	return setmetatable({ long = long, x = 0, y = -long, z = 0, vx = 0, vy = 0, vz = 0 }, Swing)
end

-- Back onto the ball the end can move on, and no speed along the rope.
function Swing._holds(self: any)
	local long = math.max(1e-3, math.sqrt(self.x ^ 2 + self.y ^ 2 + self.z ^ 2))
	local nx, ny, nz = self.x / long, self.y / long, self.z / long
	local low = -math.cos(WIDEST)
	if ny > low then -- higher it does not go: it hangs there for a moment, and comes back
		local flat = math.max(1e-3, math.sqrt(nx * nx + nz * nz))
		local wide = math.sin(WIDEST)
		nx, ny, nz = nx / flat * wide, low, nz / flat * wide
		self.vx, self.vy, self.vz = self.vx * 0.5, math.min(self.vy, 0), self.vz * 0.5
	end
	self.x, self.y, self.z = nx * self.long, ny * self.long, nz * self.long
	local along = self.vx * nx + self.vy * ny + self.vz * nz
	self.vx -= along * nx
	self.vy -= along * ny
	self.vz -= along * nz
end

function Swing.Set(self: any, x: number, y: number, z: number, vx: number, vy: number, vz: number)
	self.x, self.y, self.z = x, math.min(y, -1), z
	self.vx, self.vy, self.vz = vx, vy, vz
	self:_holds()
end

function Swing.Step(self: any, dt: number, wishX: number, wishZ: number)
	local left = math.min(dt, 0.25)
	while left > 1e-6 do
		local d = math.min(left, SLICE)
		left -= d
		local calm = 1 - REST * d
		self.vx = (self.vx + wishX * PUMP * d) * calm
		self.vy = (self.vy - GRAVITY * d) * calm
		self.vz = (self.vz + wishZ * PUMP * d) * calm
		self.x += self.vx * d
		self.y += self.vy * d
		self.z += self.vz * d
		self:_holds()
	end
end

function Swing.Lean(self: any): number
	return math.deg(math.acos(math.clamp(-self.y / self.long, -1, 1)))
end

function Swing.Off(self: any): (number, number, number)
	local vx, vz = self.vx * OFF.more, self.vz * OFF.more
	return vx, math.min(OFF.most, math.max(self.vy, 0) * OFF.more + OFF.up), vz
end

function Swing.near(row: any, x: number, z: number): boolean
	return (x - row.x) ^ 2 + (z - row.z) ^ 2 <= row.r * row.r
end

return Swing
