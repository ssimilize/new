--[[
	Thump, client: a plank over a log. They stand on its one end, the other one, with a pad, is up in the air and waits. Whoever lands on it presses it
	down, and they fly.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Mark = require(script.Parent.Parent.Mark)
local Rule = require(Own.Thump)

local Thump = {}
Thump.__index = Thump

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, -4000, 0)
local SCALE = 1.02
local PIVOT = Rule.AHEAD - 60 * SCALE -- where the log lies, before him; the pad is 60 further out
local TILT = 0.105

function Thump.Names(): { string }
	return { "sheep/plank", "sheep/log", table.unpack(Mark.Names()) }
end

function Thump.new(ctx: any, ground: any): any
	local Kit, Life = ctx.World.Kit, ctx.World.Life
	local self = setmetatable({ ctx = ctx, ground = ground, tilt = TILT, speed = 0 }, Thump)
	local thing = Kit:Put("sheep/plank", AWAY, { scale = SCALE })
	self.plank = { thing = thing, life = Life:Add(thing, { far = 1600 }) }
	self.log = Kit:Put("sheep/log", AWAY, { scale = 0.8 })
	self.mark = Mark.new(ctx, 2)
	return self
end

local function move(one: any, at: CFrame)
	if one.life then
		one.life:Move(at)
	else
		one.thing:PivotTo(at)
	end
end

function Thump:Step(dt: number, now: number, see: any, up: number)
	local play = if see.wish == "thump" and up > 0 then see.play else nil
	if not play then
		move(self.plank, AWAY)
		self.log:PivotTo(AWAY)
		self.mark:Place(nil, dt)
		self.lift = 0
		return
	end
	local high, share = Rule.fly(play, now)
	-- While they fly the pad is down; when they are back it is up again. A spring, as everything here.
	local want = if share < 0.96 then -TILT else TILT
	for _ = 1, 2 do
		local step = math.min(dt, 1 / 20) / 2
		self.speed += ((want - self.tilt) * 260 - self.speed * 13) * step
		self.tilt = math.clamp(self.tilt + self.speed * step, -TILT * 1.1, TILT * 1.25)
	end
	local x, z = see.x - see.fx * PIVOT, see.z - see.fz * PIVOT
	local y = self.ground(x, z) - (1 - up) * 30
	local at = C(x, y, z) * A(0, math.atan2(-see.fx, -see.fz), 0)
	self.log:PivotTo(at)
	local plank = at * C(0, 9.4, 0) * A(-self.tilt, 0, 0)
	move(self.plank, plank)
	self.mark:Place(plank * C(0, 5.6, 60 * SCALE) * A(0, math.pi, 0), dt, share >= 1)
	-- Their end of it lifts them, too.
	self.lift = high + math.max(0, (TILT - self.tilt) * 62) * 0.5
end

function Thump:Pose(how: any, see: any)
	if see.wish == "thump" then
		how.lift = self.lift or 0
		local x, z = Rule.spot(see)
		how.eyes = how.eyes or V(x, self.ground(x, z) + 12, z)
	end
end

function Thump:Fact(fact: any, mine: boolean?)
	if fact.what ~= "thump" then
		return
	end
	local Stage = self.ctx.Stage
	local at = V(fact.x, self.ground(fact.x, fact.z), fact.z)
	Stage.Fx:Burst("dust", at, { size = 2 + fact.high * 0.07, ground = at.Y })
	Stage.Sound:Play("thud", { at = at, pitch = 1.3 - fact.high * 0.006 })
	Stage.Sound:Play("bounce", { at = at, pitch = 1.2 - fact.high * 0.005 })
	if mine then
		Stage.Camera:Shake(0.1 + fact.high * 0.004)
	end
end

function Thump:Destroy()
	self.ctx.World.Kit:Drop(self.plank.thing)
	self.ctx.World.Kit:Drop(self.log)
	self.mark:Destroy()
end

return Thump
