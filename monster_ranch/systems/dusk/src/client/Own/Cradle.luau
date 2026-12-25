--[[
	Cradle, client: a print for a hill, a print for a house, her thread from the one to the other, and her ball that rolls down it. On the back of a
	hill the thread is high and tight, else it lies about in the grass. Who catches the ball sends it back up in a high arc.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Mark = require(script.Parent.Parent.Mark)
local Rule = require(Own.Cradle)

local Cradle = {}
Cradle.__index = Cradle

local C, V = CFrame.new, Vector3.new
local AWAY = C(0, -4000, 0)
local BITS = 9 -- pieces of the thread, each 10 long
local BACK, CHEST = 90, 25 -- where a hill and a house hold it
local FLIES = 1

function Cradle.Names(): { string }
	return { "dusk/thread", "dusk/wool", table.unpack(Mark.Names()) }
end

function Cradle.new(ctx: any, ground: any): any
	local Kit = ctx.World.Kit
	local self = setmetatable({ ctx = ctx, ground = ground, bits = {}, tight = 0 }, Cradle)
	for i = 1, BITS do
		local thing = Kit:Put("dusk/thread", AWAY)
		self.bits[i] = { thing = thing, life = ctx.World.Life:Add(thing, { far = 1600 }) }
	end
	self.hill, self.house = Mark.new(ctx, 3), Mark.new(ctx, 2)
	return self
end

function Cradle:_at(t: number): Vector3
	local a, b = self.from, self.to
	local sag = (1 - self.tight) * 6 + self.tight * 9 * math.sin(t * math.pi)
	local p = a:Lerp(b, t) - V(0, sag, 0)
	-- Loose it lies in loops, but never under the grass.
	local loose = (1 - self.tight) * 9 * math.sin(t * math.pi * 3)
	p += self.aside * loose
	return V(p.X, math.max(p.Y, self.ground(p.X, p.Z) + 0.8), p.Z)
end

function Cradle:Step(dt: number, now: number, see: any, up: number)
	local play = see.play
	if see.wish ~= "cradle" or not play or up <= 0 then
		for _, bit in self.bits do
			bit.thing:PivotTo(AWAY)
			if bit.life then
				bit.life:Move(AWAY)
			end
		end
		self.hill:Place(nil, dt)
		self.house:Place(nil, dt)
		self.ball = nil
		return
	end
	local hx, hz = Rule.high(see)
	local lx, lz = Rule.low(see, play.k)
	local out = math.atan2(hx - lx, hz - lz)
	self.hill:Place(C(hx, self.ground(hx, hz) + 0.2, hz) * CFrame.Angles(0, out + math.pi, 0), dt, play.hill)
	self.house:Place(C(lx, self.ground(lx, lz) + 0.2, lz) * CFrame.Angles(0, out, 0), dt, play.house)
	local ease = 1 - math.exp(-dt * 5)
	self.tight += ((if play.hill then 1 else 0) - self.tight) * ease
	local high = V(hx, self.ground(hx, hz) + 2 + (BACK - 2) * self.tight, hz)
	local low = V(lx, self.ground(lx, lz) + (if play.house then CHEST else 2), lz)
	-- The end of it hurries to where it is wanted next.
	self.from = high
	self.to = if self.to then self.to:Lerp(low, ease) else low
	local gone = self.to - self.from
	self.aside = V(-gone.Z, 0, gone.X).Unit
	local was = self:_at(0)
	for i, bit in self.bits do
		local spot = self:_at(i / BITS)
		local at = CFrame.lookAt(was, spot) * CFrame.Angles(0, math.pi, 0)
		if bit.life then
			bit.life:Move(at)
			bit.life:Stretch(V(1, 1, (spot - was).Magnitude / 10))
		else
			bit.thing:PivotTo(at)
		end
		was = spot
	end
	-- The ball: down the thread; caught it flies back up, missed it lies where it fell and is pulled up again.
	local t = Rule.ball(see, now)
	local round = CFrame.Angles(0, out + math.pi, 0)
	if t then
		self.t = t
		self.fly = nil
		self.ball = C(self:_at(t) + V(0, 3, 0)) * round * CFrame.Angles(t * 26, 0, 0)
	else
		if self.t then
			self.fly, self.t = { from = self:_at(1), at = now }, nil
		end
		local top = self:_at(0) + V(0, 3, 0)
		local f = if self.fly then math.clamp((now - self.fly.at) / FLIES, 0, 1) else 1
		local arc = if self.caught then 60 else 14
		self.ball = C(if self.fly then self.fly.from:Lerp(top, f) + V(0, arc * 4 * f * (1 - f), 0) else top)
			* round
			* CFrame.Angles(-f * 9, 0, 0)
		if f == 1 then
			self.caught = false
		end
	end
end

function Cradle:Pose(how: any, see: any)
	if see.wish == "cradle" and self.ball then
		how.wool = self.ball
		how.eyes = self.ball.Position
	end
end

function Cradle:Fact(fact: any)
	local Stage = self.ctx.Stage
	if fact.what == "caught" or fact.what == "dropped" then
		local at = V(fact.x, self.ground(fact.x, fact.z) + 10, fact.z)
		self.caught = fact.what == "caught"
		if self.caught then
			Stage.Fx:Burst("confetti", at + V(0, 18, 0), { size = 6 })
			Stage.Sound:Play("bounce", { at = at, pitch = 0.8 })
		else
			Stage.Fx:Burst("dust", at, { size = 5 })
			Stage.Sound:Play("thud", { at = at })
		end
	end
end

function Cradle:Destroy()
	for _, bit in self.bits do
		self.ctx.World.Kit:Drop(bit.thing)
	end
	self.hill:Destroy()
	self.house:Destroy()
end

return Cradle
