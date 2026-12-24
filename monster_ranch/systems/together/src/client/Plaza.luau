--[[
	Plaza: what together puts there, for everybody at the same spot: the big seesaw, the alarm clock that sleeps until the
	Great Launch is near, and the flower of the weekly course.

		local plaza = Plaza.new(world)
		plaza.plank          Plank of the seesaw system, or nil
		plaza:Press(share)   somebody stands on the flower and it goes down; plaza:Spring() throws
		plaza:Step(dt)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bin = require(ReplicatedStorage.Packages.Bin)
local Spring = require(ReplicatedStorage.Packages.Spring)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Near = require(script.Parent.Near)

local FACE = CFrame.new(0, 11, 2.35) -- where the hand turns
local AWAY = CFrame.new(0, -5000, 0)
local TOP = 2.6 -- of the flower
local EARLY = 40 -- seconds before it wakes the other clock is made: it would wake up without a body

local Plaza = {}
Plaza.__index = Plaza

function Plaza.new(world: any)
	local ctx = world.ctx
	local self = setmetatable({
		world = world,
		bin = Bin.new(),
		plank = nil :: any,
		awake = false,
		tick = 0,
		turn = Spring.new(0, 5, 0.45),
		flower = Spring.new(0, 3.2, 0.24),
		down = 0,
		snore = 3,
		shake = 0,
		hops = { clock = CFrame.identity, flower = CFrame.identity },
	}, Plaza)
	local Plank = Near.plank()
	if Plank then
		self.plank = self.bin:Add(Plank.new(ctx, Spots.PLAZA))
		self.plank:Size(Spots.STUDS)
	end
	-- The clock looks along the plank at those who come from the ranches.
	local at = Spots.PLAZA * Spots.CLOCK
	self.clockAt = CFrame.lookAt(at, Vector3.new(0, at.Y, 0)) -- its front is +z: away from the tower
	self.flowerAt = Spots.PLAZA * CFrame.new(Spots.FLOWER) * CFrame.Angles(0, 0.5, 0)
	local Kit = ctx.World.Kit
	self.clock = Kit:Put("toon/great_clock", self.clockAt, { parent = world.folder, shadow = true })
	self.hand = Kit:Put("toon/great_hand", self.clockAt * FACE, { parent = world.folder, shadow = false })
	self.blossom = Kit:Put("toon/course_flower", self.flowerAt, { parent = world.folder, scale = 1.25 })
	-- A giant lands: both hop. They move by themselves, so they are told how high.
	for name, where in { clock = self.clockAt, flower = self.flowerAt } do
		self.bin:Add(ctx.Stage.Ground:Add(function(rise, tilt)
			self.hops[name] = CFrame.new(0, rise, 0) * tilt
			if name == "flower" then
				self:_flower()
			end
		end, where.Position))
	end
	self.bin:Add(function()
		for _, thing in { self.clock, self.hand, self.blossom, self.other } do
			Kit:Drop(thing)
		end
	end)
	return self
end

function Plaza:Destroy()
	self.bin:Destroy()
end

-- Where somebody stands on the flower right now.
function Plaza:Top(): CFrame
	return Spots.PLAZA.Rotation + self.flowerAt.Position + Vector3.yAxis * (TOP * 1.25 + self.flower.Position)
end

function Plaza:Press(share: number)
	self.flower.Goal = -1.5 * share
end

function Plaza:Spring()
	self.flower.Goal = 0
	self.flower:Kick(34)
end

function Plaza:_flower()
	self.blossom:PivotTo(self.flowerAt * CFrame.new(0, self.flower.Position * 0.8, 0) * self.hops.flower)
end

function Plaza:_wake(on: boolean)
	self.awake = on
	self.clock, self.other = self.other, self.clock
	self.other:PivotTo(AWAY)
	self.clock:PivotTo(self.clockAt)
	if not on then
		self.world.ctx.World.Kit:Drop(self.other)
		self.other = nil
	end
end

function Plaza:Step(dt: number)
	local ctx, Stage = self.world.ctx, self.world.ctx.Stage
	if self.plank then
		self.plank:Step(dt)
	end
	local near = self.world.near(self.clockAt.Position, 330)
	if not self.flower:Asleep() then
		self.flower:Step(dt)
		self:_flower()
	end
	local now = ctx:Now()
	local left = Rules.great(now) - now
	local awake = left <= Config.GREAT_JOIN
	if not self.other and left <= Config.GREAT_JOIN + EARLY then
		self.other =
			ctx.World.Kit:Put("toon/great_clock_awake", AWAY, { parent = self.world.folder, shadow = true })
	end
	if awake ~= self.awake then
		self:_wake(awake)
		if awake then
			ctx.Cue:Publish("GreatSoon", left)
			if near then
				Stage.Sound:Play("alarm", { at = self.clockAt.Position, pitch = 0.7 })
			end
		end
	end
	if not near then
		return
	end
	-- The hand walks once around in a quarter of an hour: a small step every second, a big swing in the last ones.
	local second = math.floor(now)
	if second ~= self.tick then
		self.tick = second
		self.turn.Goal = (1 - (left - left % 1) / Config.GREAT_EVERY) * 2 * math.pi
		if self.turn.Goal < self.turn.Position - math.pi then
			self.turn:Set(self.turn.Position - 2 * math.pi)
		end
		self.turn:Kick(if awake then 1.6 else 0.5)
		if awake then
			self.shake = 1
			Stage.Sound:Play("tick", { at = self.clockAt.Position, pitch = if left < 5 then 1.5 else 1.1 })
		end
	end
	self.turn:Step(dt)
	self.shake = math.max(0, self.shake - dt * 3)
	local wild = self.shake * (if left < 5 then 0.13 else 0.06)
	local beat = Stage.Beat()
	local body = self.clockAt
		* self.hops.clock
		* CFrame.new(0, wild * 6 * math.abs(math.sin(beat * 12)), 0)
		* CFrame.Angles(
			0,
			0,
			if awake then wild * math.sin(beat * 25) else 0.035 * math.sin(beat * math.pi / 4)
		)
	self.clock:PivotTo(body)
	self.hand:PivotTo(body * FACE * CFrame.Angles(0, 0, -self.turn.Position))
	if not awake then
		self.snore -= dt
		if self.snore <= 0 then
			self.snore = 3.2
			Stage.Fx:Burst("zzz", (body * CFrame.new(3, 14, 2.5)).Position, { size = 2 })
		end
	end
end

return Plaza
