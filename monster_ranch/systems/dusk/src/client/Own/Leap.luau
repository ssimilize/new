--[[
	Leap, client: the print where one has to stand, as large as one has to be, and one sheep that is as large as that and comes running in a
	curve, hop by hop; at the print she jumps. If nobody of her size is there she falls on her back, waves with her feet, and trots home.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Flock = require(script.Parent.Parent.Figures.Flock)
local Mark = require(script.Parent.Parent.Mark)
local Rule = require(Own.Leap)

local Leap = {}
Leap.__index = Leap

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local AWAY = C(0, -4000, 0)
local ONE = V(1, 1, 1)
local TALL = { [0] = 3.4, [1] = 9, [2] = 26, [3] = 78 } -- of the sheep that comes; one as small as a kitten has to be seen
local KIT = 62 -- studs high at scale 1
local WOOLS = { "cream", "rose", "sky" }

function Leap.Names(): { string }
	return Mark.Names()
end

function Leap.new(ctx: any, ground: any): any
	local self = setmetatable({ ctx = ctx, ground = ground, things = {}, marks = {}, n = 0 }, Leap)
	for size = 0, 3 do
		self.marks[size] = Mark.new(ctx, size, if size == 0 then 2.2 else 1)
	end
	return self
end

function Leap:_come(play: any)
	self:_drop()
	self.n = play.n
	self.scale = TALL[play.size] / KIT
	self.sheep = Flock.sheep(function(name: string, scale: number): any
		local thing = self.ctx.World.Kit:Put("sheep/" .. name, AWAY, { scale = scale })
		table.insert(self.things, thing)
		return { thing = thing, life = self.ctx.World.Life:Add(thing, { far = 1600 }) }
	end, WOOLS[play.n % 3 + 1], self.scale)
end

function Leap:_drop()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	table.clear(self.things)
	self.sheep = nil
end

function Leap:Step(dt: number, now: number, see: any, up: number)
	local play = if see.wish == "leap" and up > 0 then see.play else nil
	for size, mark in self.marks do
		if play and play.size == size then
			local at = C(play.x, self.ground(play.x, play.z) + 0.2, play.z)
				* A(0, math.atan2(see.x - play.x, see.z - play.z), 0)
			mark:Place(if play.done then nil else at, dt, play.at - now < 1)
		else
			mark:Place(nil, dt)
		end
	end
	if not play then
		if self.sheep then
			self:_drop()
		end
		self.spot = nil
		return
	end
	if self.n ~= play.n or not self.sheep then
		self:_come(play)
	end
	-- From behind him in a curve, past his side and over the print, on into the meadow.
	local half = TALL[play.size] / 2
	local dx, dz = play.x - see.x, play.z - see.z
	local far = math.sqrt(dx * dx + dz * dz)
	dx, dz = dx / far, dz / far
	local side = if play.n % 2 == 1 then 1 else -1
	local from = V(see.x + dz * side * 92, 0, see.z - dx * side * 92)
	local over = V(play.x, 0, play.z)
	-- She comes over the print along this line.
	local way = V(dx - dz * side * 0.9, 0, dz + dx * side * 0.9).Unit
	local t = (now - play.from) / (play.at - play.from)
	local p, ahead, high, turn, look, flat = nil, way, 0, 0, "look", 1
	local bend = over - way * 90
	local function on(u: number): Vector3
		return from:Lerp(bend, u):Lerp(bend:Lerp(over, u), u)
	end
	local after = now - play.at
	if t < 1 then
		local u = math.max(0, t)
		p = on(u)
		ahead = on(math.min(1, u + 0.02)) - p
		local hop = (u * 7) % 1
		high = 4 * hop * (1 - hop) * half * 0.7
		flat = 1 - 0.2 * math.max(0, 1 - math.min(hop, 1 - hop) * 8)
		-- The last hop is the jump over whoever is there: it begins before the print.
		if t > 0.9 then
			high = math.max(high, (t - 0.9) / 0.1 * half * 2.4)
		end
	elseif play.done == "bump" then
		-- On her back, feet up, and then home again.
		local fall = math.clamp(after / 0.35, 0, 1)
		p = over - way * half * 1.4 * fall
		high = 4 * fall * (1 - fall) * half
		turn = math.pi * fall * (1 - math.clamp((after - 1.1) / 0.3, 0, 1))
		look = "shut"
	else
		local u = after / 0.75
		p = over + way * u * half * 5
		high = if u < 1
			then half * 2.4 + 4 * u * (1 - u) * half * 1.6 - u * half * 2.4
			else math.abs(math.sin(u * 5)) * half * 0.6
		turn = if u < 1 then -math.pi * 2 * u * (if play.done == "over" then 1 else 0) else 0
		look = "joy"
	end
	if up < 1 or t < 0 then
		high -= (1 - math.min(up, 1)) * half * 2
	end
	local y = self.ground(p.X, p.Z)
	local face = if ahead.Magnitude > 1e-3 then math.atan2(ahead.X, ahead.Z) else 0
	local at = C(p.X, y + half * 1.02 * flat + high, p.Z) * A(0, face, 0) * A(turn, 0, 0)
	self.spot = at.Position
	Flock.pose(self.sheep, at, at, look, V(ONE.X * (2 - flat), flat, 2 - flat))
end

function Leap:Pose(how: any, see: any)
	if see.wish == "leap" and self.spot then
		how.eyes = self.spot
	end
end

function Leap:Fact(fact: any, mine: boolean?)
	local Stage = self.ctx.Stage
	local at = V(fact.x or 0, self.ground(fact.x or 0, fact.z or 0) + 12, fact.z or 0)
	if fact.what == "over" then
		Stage.Fx:Burst("stars", at, { size = 4 })
		Stage.Sound:Play("bounce", { at = at, pitch = 1.2 })
		if mine then
			Stage.Camera:Shake(0.15)
		end
	elseif fact.what == "bump" then
		Stage.Fx:Burst("poof", at, { size = 4 })
		Stage.Sound:Play("thud", { at = at, pitch = 1.2 })
	end
end

function Leap:Destroy()
	self:_drop()
	for _, mark in self.marks do
		mark:Destroy()
	end
end

return Leap
