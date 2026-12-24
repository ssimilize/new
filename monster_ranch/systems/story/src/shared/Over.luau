--[[
	Over: the jump over the bale on the way to the bridge, in numbers (Config.HOP). Whoever comes at it fast enough is thrown over; a
	tap while she rises, and she is led through the middle of the ring behind it, however fast she is.

		local over = Over.new()
		over:Step(dt, at, tall, vx, vz, tapped, ringUp) -> what, vy
		     at = her feet; tapped = jump was pressed since the last step; ringUp = height of the middle of the ring
		     "throw", vy = up with her    "tap", vy = the first moment of the way to the ring    "rise", vy = every moment after it
		     "ring" = she is through      nil = nothing
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage.Systems.Story.Config).HOP

local LEAST = 24 -- studs a second: slower than that nobody is thrown
local WIDE = 11 -- studs beside the row that still count
local AGAIN = 1.5 -- seconds between two throws
local FAST = 170 -- never faster than that upwards

local dx, dz = C.ring.x - C.bale.x, C.ring.z - C.bale.z
local far = math.sqrt(dx * dx + dz * dz)
local wx, wz = dx / far, dz / far

local Over = { WAY = Vector3.new(wx, 0, wz) }
Over.__index = Over

function Over.new(): any
	return setmetatable({ rest = 0, t = nil :: number?, up = false :: any }, Over)
end

function Over:Step(
	dt: number,
	at: Vector3,
	tall: number,
	vx: number,
	vz: number,
	tapped: boolean,
	ringUp: number
): (string?, number?)
	self.rest -= dt
	local x, z = at.X - C.bale.x, at.Z - C.bale.z
	local along, beside = x * wx + z * wz, math.abs(x * wz - z * wx)
	local pace = vx * wx + vz * wz
	if beside > WIDE then
		self.t = nil
		return nil
	end
	if not self.t then
		-- The faster she is, the earlier she has to leave the ground.
		local from = C.leaps + math.max(0, pace - 30) * 0.2
		if self.rest <= 0 and pace > LEAST and along < -5 and along > -from then
			self.rest, self.t, self.up = AGAIN, 0, false
			return "throw", C.throw
		end
		return nil
	end
	self.t += dt
	local left = far - along
	if not self.up then
		if self.t > 1.2 or left < 3 or pace < 8 then
			self.t = nil
		elseif tapped then
			self.up = true
		end
		if not self.up then
			return nil
		end
	end
	if left <= 1 then
		self.t = nil
		return "ring"
	elseif pace < 8 then
		self.t = nil
		return nil
	end
	-- So fast that she is at the middle of the ring when she arrives, and no longer rises there.
	local want = ringUp - (at.Y + tall * 0.45)
	local first = self.up ~= "led"
	self.up = "led"
	return if first then "tap" else "rise", math.clamp(2 * want * pace / left, -20, FAST)
end

return Over
