--[[
	Ribbon: lights that fly from one to the other, one after the other on one curve; and the tail of light behind a kitten
	that runs up a hill. THE LIGHT is drawn by Big (Big:Glow), so that it looks the same everywhere.

		ribbon:Fly(from, to, count, fn(left, arrived))      ribbon:Tail(fighter)  (1.1 s)      ribbon:Step(dt)
]]

local Track = require(script.Parent.Track)
local FLIGHT, GAP = 0.75, 0.11
local RUNS = 1.1 -- seconds of the tail behind a runner

local Ribbon = {}
Ribbon.__index = Ribbon

function Ribbon.new(ctx, stand)
	return setmetatable({ ctx = ctx, stand = stand, flying = {}, tail = nil }, Ribbon)
end

-- nil when too many are out in the land: what flies then is only heard and counted.
function Ribbon:_light(): any
	local Big = self.ctx:Get("Big")
	local light = Big and Big.Glow and Big:Glow(0.1)
	if light then
		light:Tail(true)
	end
	return light
end

function Ribbon:Fly(from, to, count: number, tell: (number, number) -> ())
	local arrived = 0
	for i = 1, count do
		table.insert(self.flying, {
			t = -GAP * (i - 1),
			from = from,
			to = to,
			start = function()
				tell(count - i, arrived)
			end,
			done = function()
				arrived += 1
				tell(0, arrived)
				self.ctx.Stage.Sound:Play("light", { count = i })
			end,
		})
	end
end

function Ribbon:Tail(fighter)
	local light = if self.tail then self.tail.light else self:_light()
	self.tail = { light = light, fighter = fighter, t = 0 }
end

function Ribbon:Step(dt: number)
	local stand = self.stand
	for i = #self.flying, 1, -1 do
		local one = self.flying[i]
		one.t += dt
		if one.t >= 0 and not one.a then
			one.light = self:_light()
			one.a = one.from.at + Vector3.new(0, one.from.tall * 0.6, 0)
			one.start()
		end
		if one.a then
			local u = Track.at(one.t, { 0, 0, "both", FLIGHT, 1 })
			local b = one.to.at + Vector3.new(0, one.to.tall * 0.5, 0)
			local high = one.a:Lerp(b, 0.5)
				+ Vector3.new(0, 0.3 * (one.a - b).Magnitude + 0.5 * one.to.tall, 0)
			local at = one.a:Lerp(high, u):Lerp(high:Lerp(b, u), u)
			if one.light then
				one.light:Put(stand:World(at), at.Magnitude * 0.03) -- the lens stands over 0, 0
			end
			if one.t >= FLIGHT then
				if one.light then
					one.light:Stop()
				end
				table.remove(self.flying, i)
				one.done()
			end
		end
	end
	local tail = self.tail
	if tail then
		tail.t += dt
		if tail.light then
			local at = tail.fighter.at + Vector3.new(0, tail.fighter.tall * 0.5, 0)
			tail.light:Put(stand:World(at), at.Magnitude * 0.012)
		end
		if tail.t > RUNS then
			self:_drop()
		end
	end
end

function Ribbon:_drop()
	if self.tail and self.tail.light then
		self.tail.light:Stop()
	end
	self.tail = nil
end

function Ribbon:Destroy()
	for _, one in self.flying do
		if one.light then
			one.light:Stop()
		end
	end
	self.flying = {}
	self:_drop()
end

return Ribbon
