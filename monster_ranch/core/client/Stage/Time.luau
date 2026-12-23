--[[
	Time: how fast the world goes: 1, 0 while a picture is held, 0.3 in slow motion. Everything on the stage takes
	its steps in this time; the music does not.

		time.Speed()               Live number, read only by habit
		time:Freeze(seconds)       holds the picture, at most 0.15 s. Blows in quick succession hold it once, or it stutters
		time:Slow(factor, seconds) -> cancel   glides into slow motion and out again; the slowest one counts
		time:Tick()                every frame
]]

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local LONGEST = 0.15
local REST = 0.25 -- seconds after a held picture in which only a longer one counts
local IN, OUT = 0.1, 0.3

local Time = {}
Time.__index = Time

function Time.new()
	return setmetatable(
		{ Speed = Live.Value(1), _speed = 1, _until = -math.huge, _held = 0, _slows = {} },
		Time
	)
end

function Time:Freeze(seconds: number)
	local now = os.clock()
	local length = math.min(seconds, LONGEST)
	if now < self._until + REST and length <= self._held then
		return
	end
	self._until, self._held = now + length, length
	self:_set(0)
end

function Time:Slow(factor: number, seconds: number): () -> ()
	local slow = { factor = math.clamp(factor, 0.05, 1), from = os.clock(), till = os.clock() + seconds }
	table.insert(self._slows, slow)
	return function()
		slow.till = math.min(slow.till, os.clock() + OUT)
	end
end

function Time:_set(speed: number)
	if speed ~= self._speed then
		self._speed = speed
		self.Speed(speed)
	end
end

function Time:Tick()
	local now = os.clock()
	local speed = 1
	for index = #self._slows, 1, -1 do
		local slow = self._slows[index]
		if now >= slow.till then
			table.remove(self._slows, index)
		else
			local depth =
				math.min(Ease.inOutSine((now - slow.from) / IN), Ease.inOutSine((slow.till - now) / OUT))
			speed = math.min(speed, 1 + (slow.factor - 1) * depth)
		end
	end
	if now < self._until then
		speed = 0
	end
	self:_set(speed)
end

return Time
