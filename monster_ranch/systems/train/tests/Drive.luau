--[[
	Drive: she plays the train with the real client: the same for the phone spec and for the pictures.
		local d = Drive.new(h, c, p, step, lights)      step(seconds): the time of whoever watches
		d:Come(land, kinds?)     d:Go(x, z, turn?)     d:Beside(part, right, turn?)     d:Size(size)     d.see()     d:Until(fn, most?)
		d:Hint() -> what she could do next      d:Do() -> one little step of it, through the client where a finger would do it
		d:Follow(fn?, most?)     does so until fn() is true (nil: until it has popped)
]]
local Real = require("../../tasks/tests/Real")
local FAST = 0.1

local Drive = {}
Drive.__index = Drive

function Drive.new(h: any, c: any, p: any, step: (number) -> (), lights: number?): any
	local self = setmetatable({ h = h, c = c, p = p, step = step }, Drive) :: any
	self.real = Real.new(h, c, p, lights or 3)
	self.Train, self.Mount, self.Big, self.Land =
		h:System("Train"), h:System("Mount"), h:System("Big"), h:System("Land")
	local Systems = c.globals.game:GetService("ReplicatedStorage").Systems
	self.Visit, self.Config = c:require(Systems.Train.Visit), c:require(Systems.Train.Config)
	return self
end

function Drive:Now(): number
	return self.h.kernel.Clock.Unix()
end

function Drive:See(): any
	return self.Train:Now()
end

function Drive:Come(land: string, kinds: any)
	return self.Train:Come(land, nil, kinds)
end

function Drive:Place(part: number): any
	return self.Visit.place(self:See(), self:Now(), part)
end

function Drive:Go(x: number, z: number, turn: number?)
	self.Mount:Put(self.p, x, self.Land:Height(x, z), z, "test", turn)
end

-- Beside him, and with him: whoever gallops along.
function Drive:Beside(part: number, right: number, turn: number?)
	if self.Train:Inside(self.p) then
		return -- she has got in: from outside she would only be put out again
	end
	local at = self:Place(part)
	local x, z = at.X + at.RightVector.X * right, at.Z + at.RightVector.Z * right
	self:Go(x, z, turn or math.atan2(-at.LookVector.X, -at.LookVector.Z))
end

function Drive:Size(size: number)
	self.real:Size(size)
end

function Drive:Until(fn: () -> any, most: number?): boolean
	for _ = 1, math.ceil((most or 60) / FAST) do
		if fn() then
			return true
		end
		self.step(FAST)
	end
	return false
end

function Drive:Hint(): any
	return self.Train:Hint(self.p)
end

function Drive:Do()
	local hint = self:Hint()
	if not hint then
		return
	end
	local size = self.Big:Size(self.Mount:Lead(self.p))
	if hint.key then
		if self.Big:Size(hint.key) ~= hint.to and (self.asked or 0) < self:Now() then
			self.asked = self:Now() + 1.2
			self.real:Slide(hint.key, hint.to)
		end
	elseif hint.size and size ~= hint.size then
		if (self.asked or 0) < self:Now() then
			self.asked = self:Now() + 1.2
			self:Size(hint.size)
		end
	else
		local at = self.Mount:Where(self.p)
		local dx, dz = hint.x - at.x, hint.z - at.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far > 0.3 then
			local k = math.min(far, 1.8) / far
			self.Mount:Put(self.p, at.x + dx * k, at.y, at.z + dz * k, "test", math.atan2(-dx, -dz))
		elseif hint.cast and self.h:Session(self.p, "Powers").ready <= self:Now() then
			self.h:Invoke(self.p, "Powers.Cast", { x = at.x, z = at.z + 10 })
		end
	end
end

function Drive:Follow(fn: (() -> any)?, most: number?): boolean
	return self:Until(function()
		local see = self:See()
		if fn and fn() or not see or see.phase ~= "rides" then
			return true
		end
		self:Do()
		return false
	end, most or 240)
end

return Drive
