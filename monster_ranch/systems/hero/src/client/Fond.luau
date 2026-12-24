--[[
	Fond: a finger that stays on her own monster while she is on her own feet is a hand (design/wild/HERO.md 7.4). When it stands
	further off she calls it with her hand; it comes; a kitten and a horse touch her nose with theirs; and she strokes it as one strokes
	somebody of that size (Packages/Wear/Fond), and it leans into her hand and purrs. It lasts as long as the finger; whoever walks off
	or does something else has stopped. When it grows under her hand she jumps, looks up, and goes on.

		Fond.new(ctx, system) -> fond
		fond:Begin(user?) -> boolean      false: she rides, she is not there, or it stands too far away and nobody can call it
		fond:End(user?)
		fond:On(user?) -> boolean         a hand is in its fur, or was, and it has only just changed its size
		fond:Has(user?) -> boolean        the same from the first moment on, while she still calls it
		fond:Step(dt)                     after the walkers

	Mount:Cuddle brings the monster to her and turns the two to each other: its nose to hers ("nose"), then a cheek for the hand (true).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)

local Fond = {}
Fond.__index = Fond

local CALLS = 0.8 -- studs further away than her hand: she calls it
local NOSES = 45 -- seconds until two noses are news again
local MEETS = 1.9 -- studs aside its mouth may be from her head for their noses to touch
local TURNS = 0.9 -- seconds it may take to turn its nose to her
local HOPES = 8 -- studs: is its mouth further off than that, it does not try
local KISS = 2.4 -- studs from the middle of her head: was its nose so near, there are hearts
local DIPS = 2.6 -- seconds its nose would take to the ground and up again
local COME = 0.7 -- seconds of that call, at least, when it is there at once
local GROWN = 0.9 -- seconds until she has got over it, and strokes it again
local COMES = 5 -- seconds it may take until it is beside her
local SIDE = 0.35 -- radians: what is at least so far to one side of it gets its head on that side
local BEHIND = -0.25 -- so far round (as the cosine) she still reaches: further behind her is behind her
local HEARTS = 2.1 -- seconds
local LARGE = { 0.5, 0.8, 1, 1.2 } -- how large they are

function Fond.new(ctx: any, system: any): any
	return setmetatable(
		{ ctx = ctx, system = system, list = {}, nosed = setmetatable({}, { __mode = "k" }) },
		Fond
	)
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
	local love: any = {
		critter = critter,
		user = user,
		t = 0,
		busy = 0, -- seconds of a scene of hers that come before
		hearts = 0.7,
		calls = Mount.Cuddle ~= nil,
	}
	self:_sized(love)
	local last = self.nosed[walker]
	if not last or os.clock() - last >= NOSES then
		love.nose = Wear.Poses.Fond.NOSE[love.size + 1] or nil
	end
	local gap = walker.Hero:Side(critter)
	if not gap or not love.calls and gap > love.reach then
		return false
	end
	if love.calls and Mount:Cuddle(if love.nose then "nose" else true, user) == false then
		return false
	end
	self.list[walker] = love
	if gap > love.reach + CALLS then
		self:_shows(walker, love, "beckon")
		love.busy = COME
	end
	return true
end

function Fond:On(user: number?): boolean
	local walker = self.system:Of(user)
	local love = walker and self.list[walker]
	return love ~= nil and love.was == true
end

-- Asked for, and not over yet: she calls it, it comes, or she strokes it.
function Fond:Has(user: number?): boolean
	local walker = self.system:Of(user)
	return walker ~= nil and self.list[walker] ~= nil
end

function Fond:_shows(walker: any, love: any, name: string)
	love.shows = name
	love.busy = Wear.Poses.seconds(name)
	walker:Pose(name)
end

local function mouth(critter: any): Vector3
	return (critter.place * critter:Local("mouth")).Position
end

-- Two noses, once in a while: it turns its nose to her and brings it down to her face, or she goes down to it. true: that comes first.
function Fond:_noses(walker: any, love: any, dt: number): boolean
	local critter, name = love.critter, love.nose
	if not name then
		return false
	end
	local head = walker.Hero:Head().Position
	local way = mouth(critter) - head
	local aside = math.sqrt(way.X * way.X + way.Z * way.Z)
	if aside > MEETS then
		love.turns = (love.turns or 0) + dt
		if aside < HOPES and love.turns < TURNS then
			return true
		end
		self:_nosed(love)
		return false
	end
	self.nosed[walker] = os.clock()
	self:_shows(walker, love, name)
	if love.size > 0 then
		love.dip = critter:Own("nose", { seconds = DIPS })
	else
		critter:LookAt(head)
		love.dip = critter:Own("boop")
	end
	love.touch = { t = 0, least = math.huge, back = 0 }
	return true
end

-- From now on it gives her a cheek.
function Fond:_nosed(love: any)
	love.nose, love.touch = nil, nil
	if love.calls then
		self.ctx:Get("Mount"):Cuddle(true, love.user)
	end
end

-- On the way to each other. Where they touch it stays for a breath, and lifts its head again.
function Fond:_touches(walker: any, love: any, dt: number)
	local touch, critter, hero = love.touch, love.critter, walker.Hero
	touch.t += dt
	local at, head = mouth(critter), hero:Head().Position
	local back, there = Wear.Poses.Fond.meet(at, head, hero:Feet().LookVector, touch.back)
	touch.back = back
	hero:Back(back)
	local far = (at - head).Magnitude
	local past = touch.t > 0.4 and far > touch.least + 0.05 -- it does not come nearer than that
	touch.least = math.min(touch.least, far)
	if not there and not past and touch.t < 1.1 then
		return
	end
	hero:Back(0)
	if touch.least < KISS then
		self.ctx.Stage.Sound:Play("heart", { at = at })
		self.ctx.Stage.Fx:Burst("hearts", at, { size = LARGE[love.size + 1] })
	end
	if love.size > 0 and love.dip then
		love.dip:Stop()
		love.dip = nil
	end
	love.busy = math.max(love.busy, 0.6)
	self:_nosed(love)
end

function Fond:_sized(love: any)
	local size = math.clamp((love.critter.form or 1) - 1, 0, 3)
	love.size = size
	love.name = Wear.Poses.Fond.NAME[size + 1]
	love.reach = Wear.Poses.Fond.REACH[size + 1]
end

function Fond:_lets(walker: any, love: any)
	love.on = false
	for _, key in { "act", "dip" } do
		if love[key] then
			love[key]:Stop()
			love[key] = nil
		end
	end
	if love.touch then
		love.touch = nil
		walker.Hero:Back(0)
	end
	if walker.Hero._gone then
		return
	end
	if walker._gesture == love.name or walker._gesture ~= nil and walker._gesture == love.shows then
		walker:Pose(nil)
	end
	if walker.Hero:Deeds() == love.name then
		walker.Hero:Do(nil)
	end
end

function Fond:_ends(walker: any, love: any)
	self.list[walker] = nil
	self:_lets(walker, love)
	love.critter:LookAt(nil)
	if love.calls then
		self.ctx:Get("Mount"):Cuddle(false, love.user)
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
	love.on, love.was, love.dip = true, true, nil
	critter:LookAt(nil)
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
		if not hero._gone and not critter.gone and (critter.form or 1) - 1 ~= love.size then
			-- It grows, or shrinks, under her hand.
			self:_lets(walker, love)
			self:_sized(love)
			love.t, love.busy = 0, GROWN
			walker.Mind:Notice(function()
				return if critter.gone then nil else (critter.place * critter:Local("head")).Position
			end, GROWN + 0.4, 0.9)
			walker.Mind:React(if love.size > 0 then "awe" else "pet")
		end
		if hero._gone or critter.gone or walker:Riding() or love.on and walker._gesture ~= love.name then
			self:_ends(walker, love)
			continue
		end
		love.t += dt
		love.busy -= dt
		if love.touch then
			self:_touches(walker, love, dt)
			continue
		end
		local gap, spot = hero:Side(critter)
		if not love.on then
			if love.busy <= 0 and gap and gap <= love.reach and walker.Doing == "stand" then
				local way = (spot - hero:Feet().Position) * Vector3.new(1, 0, 1)
				if way.Magnitude < 0.1 or way.Unit:Dot(hero:Feet().LookVector) > BEHIND then
					if love.was or not self:_noses(walker, love, dt) then
						self:_starts(walker, love)
					end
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
