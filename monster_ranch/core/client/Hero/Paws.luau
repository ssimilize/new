--!native
--[[
	Paws: the hero as her footsteps see her while she rides: their feet are the paws of her monster, and everything they leave is as
	large as it is. Not one of the pieces (systems/hero_fx, slot steps) knows of it.

		local paws = Paws.new(hero, size)       for one size of her monster, 0..3
		paws:Step(dt, ride)                     ride = what Walker:Carry is told: critter, size, speed
		hero:Effect(piece, true, paws)

	Its space is that of the world, made smaller around the place where it began: a print stays where it was made. Which paw is
	down it does not ask the monster: a kitten, a snail and a train go in different ways, and under a body nobody sees it. One comes
	down whenever it has gone as far as such a body steps.
]]

local Paws = {}

local V3 = Vector3.new
local LARGE = { 0.6, 1.4, 3.6, 9 } -- times as large as under her own shoes
local STEP = { 1.5, 4.6, 13, 40 } -- studs from paw to paw when it walks
local SOON = 0.17 -- seconds from paw to paw at least: running, it steps further, not more often
local WIDE, AHEAD = 0.2, 0.12 -- shares of its height
local LIFTED = 0.7

local own = {}

function own:_unit(place: Vector3): Vector3
	local about = self.Whole._about
	return about + (place - about) / self.Whole._k
end

function own:Feet(): CFrame
	return self.at
end

function own:At(name: string): CFrame
	return if name == "leftankle" then self.left elseif name == "rightankle" then self.right else self.at
end

function own:Step(dt: number, ride: any)
	local place = ride.critter.place
	if not self.Whole._about then
		self.Whole._about = place.Position
	end
	local speed, tall = ride.speed or 0, ride.critter.height or 2
	self.went += speed * dt
	if self.went > math.max(STEP[ride.size + 1], speed * SOON) then
		self.went = 0
		self.isleft = not self.isleft
	end
	local x, z = tall * WIDE, -tall * AHEAD
	local up = V3(0, LIFTED, 0)
	self.at = place.Rotation + self:_unit(place.Position)
	self.Floor = self.at.Y
	self.left = CFrame.new(self:_unit(place * V3(-x, 0, z)) + (if self.isleft then Vector3.zero else up))
	self.right = CFrame.new(self:_unit(place * V3(x, 0, z)) + (if self.isleft then up else Vector3.zero))
	-- However it leans: a paw that is down is on the ground.
	local flat = if self.isleft then "left" else "right"
	self[flat] = CFrame.new(self[flat].X, self.Floor, self[flat].Z)
end

function Paws.new(hero: any, size: number): any
	return setmetatable({
		Whole = { _k = LARGE[size + 1], _about = nil },
		_k = 1,
		size = size,
		went = 0,
		isleft = false,
		at = CFrame.identity,
		left = CFrame.identity,
		right = CFrame.identity,
		Floor = 0,
	}, {
		__index = function(_, key)
			return own[key] or hero[key]
		end,
	})
end

Paws.LARGE = LARGE

return Paws
