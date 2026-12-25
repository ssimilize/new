--[[
	Mouse, client: a shadow in the shape of a paw that grows where she aims, and the paw itself (the figure has it: how.paw). As long as nobody
	is as small as a mouse she hunts the one of tin, and that shows how it goes: it runs, turns on its heel, and is gone between the toes.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Rule = require(Own.Mouse)

local Mouse = {}
Mouse.__index = Mouse

local C, V = CFrame.new, Vector3.new
local AWAY = C(0, -4000, 0)

function Mouse.Names(): { string }
	return { "dusk/pawshade", "dusk/mouse" }
end

function Mouse.new(ctx: any, ground: any): any
	local Kit = ctx.World.Kit
	local self = setmetatable({ ctx = ctx, ground = ground, n = 0, slams = 0 }, Mouse)
	self.shade = Kit:Put("dusk/pawshade", AWAY, { shadow = false })
	self.life = ctx.World.Life:Add(self.shade, { far = 1200 })
	self.tin = Kit:Put("dusk/mouse", AWAY, { scale = 0.6 })
	self.spot = nil
	return self
end

local function shade(self: any, at: CFrame, size: number)
	if self.life then
		self.life:Move(at)
		self.life:Stretch(V(size, 1, size))
	else
		self.shade:PivotTo(at)
	end
end

-- The tin one runs its little rounds; when the paw is over it, it turns at the last moment.
function Mouse:_tin(dt: number, now: number, see: any, play: any)
	local x, z = see.x - see.fx * 104, see.z - see.fz * 104
	local goal
	if play.nobody and now < play.at + 0.2 then
		local t = (now - play.from) / (play.at - play.from)
		local a = math.atan2(play.z - see.z, play.x - see.x) + (if t < 0.72 then 0.05 else -0.34)
		goal = V(see.x + math.cos(a) * 104, 0, see.z + math.sin(a) * 104)
	else
		goal = V(x + math.cos(now * 0.9) * 26, 0, z + math.sin(now * 1.3) * 22)
	end
	local at = self.spot or goal
	local gone = goal - at
	local go = math.min(gone.Magnitude, dt * (if play.nobody then 60 else 26))
	if gone.Magnitude > 0.1 then
		at += gone.Unit * go
		self.way = (self.way or gone.Unit):Lerp(gone.Unit, math.min(1, dt * 12))
	end
	self.spot = at
	local way = self.way or V(0, 0, 1)
	self.tin:PivotTo(
		C(at.X, self.ground(at.X, at.Z) + math.abs(math.sin(now * 14)) * 0.5, at.Z)
			* CFrame.Angles(0, math.atan2(way.X, way.Z), 0)
	)
end

function Mouse:Step(dt: number, now: number, see: any, up: number)
	local play = see.play
	if see.wish ~= "mouse" or not play or up <= 0 then
		shade(self, AWAY, 1)
		self.tin:PivotTo(AWAY)
		return
	end
	self:_tin(dt, now, see, play)
	local high, share = Rule.paw(play, now)
	if share <= 0.02 or play.n == 0 then
		shade(self, AWAY, 1)
	else
		local out = math.atan2(play.x - see.x, play.z - see.z)
		shade(
			self,
			C(play.x, self.ground(play.x, play.z) + 0.25, play.z) * CFrame.Angles(0, out, 0),
			(0.55 + 0.5 * (1 - high)) * share
		)
	end
	if self.slams ~= play.n and play.n > 0 and now >= play.at and now < play.at + 1 then
		self.slams = play.n
		local at = V(play.x, self.ground(play.x, play.z), play.z)
		local Stage = self.ctx.Stage
		Stage.Sound:Play("thud", { at = at, pitch = 0.8 })
		Stage.Fx:Burst("dust", at, { size = 5, ground = at.Y })
		Stage.Fx:Wave(at + V(0, 1, 0), { size = 6, colour = Color3.fromRGB(255, 214, 224) })
		Stage.Camera:Shake(0.22, at)
	end
end

function Mouse:Pose(how: any, see: any, now: number)
	local play = see.play
	if see.wish ~= "mouse" or see.mood ~= "wish" or not play then
		return
	end
	local high, share = Rule.paw(play, now)
	local y = self.ground(play.x, play.z)
	how.eyes = if share > 0.05 or not self.spot
		then V(play.x, y + 4, play.z)
		else V(self.spot.X, y + 3, self.spot.Z)
	if play.n > 0 and share > 0 then
		how.paw = { at = V(play.x, y, play.z), lift = high * 46, share = share, n = play.n }
	end
end

function Mouse:Fact(fact: any, mine: boolean?)
	local ctx = self.ctx
	if fact.what == "missed" then
		local at = V(fact.x, self.ground(fact.x, fact.z) + 6, fact.z)
		ctx.Stage.Fx:Burst("stars", at, { size = 3 })
		ctx.Stage.Sound:Play("giggle", { at = at })
	elseif fact.what == "flat" and mine then
		ctx:Get("Mount"):Fling(46)
		ctx.Stage.Sound:Play("squeak")
		ctx.Stage.Camera:Shake(0.4)
	end
end

function Mouse:Destroy()
	self.ctx.World.Kit:Drop(self.shade)
	self.ctx.World.Kit:Drop(self.tin)
end

return Mouse
