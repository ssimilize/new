--[[
	Fond: a finger that stays on her own monster while she is on her own feet is a hand (design/wild/HERO.md 7.4). It comes close, she
	strokes it as one strokes somebody of that size (Packages/Wear/Fond), and it leans into her hand and purrs. It lasts as long as
	the finger; whoever walks off or does something else has stopped.

		Fond.new(ctx, system) -> fond
		fond:Begin(user?) -> boolean      false: she rides, she is not there, or it stands too far away and nobody can call it
		fond:End(user?)
		fond:On(user?) -> boolean         a hand is in the fur just now
		fond:Step(dt)                     after the walkers

	Lane body brings the monster to her, and turns the two to each other: Mount:Cuddle(on). Until that is there it has to stand near.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)

local Fond = {}
Fond.__index = Fond

local COMES = 5 -- seconds it may take until it is beside her
local SIDE = 0.35 -- radians: what is at least so far to one side of it gets its head on that side
local BEHIND = -0.25 -- so far round (as the cosine) she still reaches: further behind her is behind her
local HEARTS = 2.1 -- seconds
local LARGE = { 0.5, 0.8, 1, 1.2 } -- how large they are

function Fond.new(ctx: any, system: any): any
	return setmetatable({ ctx = ctx, system = system, list = {} }, Fond)
end

function Fond:Begin(user: number?): boolean
	local Mount = self.ctx:Get("Mount")
	local walker = self.system:Of(user)
	local critter = Mount and Mount.Body and Mount:Body(user)
	if not walker or not critter or not critter.body or walker:Riding() or not walker.Hero:Ready() then
		return false
	elseif self.list[walker] then
		return true
	end
	local size = math.clamp((critter.form or 1) - 1, 0, 3)
	local love = {
		critter = critter,
		user = user,
		size = size,
		name = Wear.Poses.Fond.NAME[size + 1],
		reach = Wear.Poses.Fond.REACH[size + 1],
		t = 0,
		hearts = 0.7,
		calls = user == nil and Mount.Cuddle ~= nil,
	}
	local gap = walker.Hero:Side(critter)
	if not gap or not love.calls and gap > love.reach then
		return false
	end
	if love.calls and Mount:Cuddle(true) == false then
		return false
	end
	self.list[walker] = love
	return true
end

function Fond:On(user: number?): boolean
	local walker = self.system:Of(user)
	local love = walker and self.list[walker]
	return love ~= nil and love.on == true
end

function Fond:_ends(walker: any, love: any)
	self.list[walker] = nil
	if love.act then
		love.act:Stop()
	end
	if love.calls then
		self.ctx:Get("Mount"):Cuddle(false)
	end
	if walker.Hero._gone then
		return
	end
	if walker._gesture == love.name then
		walker:Pose(nil)
	end
	if walker.Hero:Deeds() == love.name then
		walker.Hero:Do(nil)
	end
end

function Fond:End(user: number?)
	local walker = self.system:Of(user)
	local love = walker and self.list[walker]
	if love then
		self:_ends(walker, love)
	end
end

function Fond:_starts(walker: any, love: any)
	local critter, hero = love.critter, walker.Hero
	love.on = true
	walker:Pose(love.name, math.huge)
	hero:Do(love.name, {
		critter = critter,
		seconds = math.huge,
		at = function()
			local _, spot = hero:Side(critter)
			return spot
		end,
	})
	local to = critter.place:PointToObjectSpace(hero:Feet().Position)
	local side = math.atan2(to.X, -to.Z)
	love.act = critter:Do("pet", { side = if side < -SIDE then -1 else 1 })
	if love.user == nil then
		walker.Mind:React("pet")
	end
end

function Fond:Step(dt: number)
	for walker, love in table.clone(self.list) do
		local critter, hero = love.critter, walker.Hero
		if hero._gone or critter.gone or walker:Riding() or love.on and walker._gesture ~= love.name then
			self:_ends(walker, love)
			continue
		end
		love.t += dt
		local gap, spot = hero:Side(critter)
		if not love.on then
			if gap and gap <= love.reach and walker.Doing == "stand" then
				local way = (spot - hero:Feet().Position) * Vector3.new(1, 0, 1)
				if way.Magnitude < 0.1 or way.Unit:Dot(hero:Feet().LookVector) > BEHIND then
					self:_starts(walker, love)
				end
			end
			if not love.on and love.t > COMES then
				self:_ends(walker, love)
			end
			continue
		end
		love.hearts -= dt
		if love.hearts <= 0 and spot then
			love.hearts = HEARTS
			self.ctx.Stage.Fx:Burst("hearts", spot + Vector3.new(0, 0.8, 0), { size = LARGE[love.size + 1] })
		end
	end
end

return Fond
