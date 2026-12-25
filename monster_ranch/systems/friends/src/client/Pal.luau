--[[
	Pal: one of the two who go along, on this screen. It runs behind its rider and jumps on her when she gallops; when she stands it
	finds something to do, alone or with the other one. Where it runs is nobody else's business, so nothing of it is ever sent.

		Pal.new(env, row, index) -> pal      env = { Critters, Height(x, z), rng }      row = { key, line, stuff, coat, hat }
		pal:Think(now, leader, other)        six times a second; leader = { at, r, height, speed, vx, vz, still = seconds, head, back }
		pal:Step(dt, leader)                 every picture: whoever rides is carried
		pal:Stand(x, z, r, size)             it was set down there, in that size (nil = it comes back)
		pal:Destroy()
]]

local Hats = require(script.Parent.Hats)
local Rules = require(game:GetService("ReplicatedStorage").Content.Big)

local Pal = {}
Pal.__index = Pal

local LIMBO = Instance.new("Folder")
local GALLOP, REST = 17, 5 -- studs a second: from here on it wants to ride, below it gets off
local TALL = 6 -- studs: on whom one can ride
local LOST = 90 -- studs: it does not run so far, it is simply there
local SOLO =
	{ "shake", "scratch", "stretch", "nibble", "headTilt", "boing", "happy", "tailspin", "bigyawn", "strut" }

local sin, cos, atan2, clamp, sqrt = math.sin, math.cos, math.atan2, math.clamp, math.sqrt

local function wear(env, row, size: number, studs: number): any
	local critter = env.Critters.New({
		line = row.line,
		form = size + 1,
		stuff = row.stuff,
		coat = row.coat or nil,
		outfit = row.hat and { hat = Hats.piece(row.hat) } or nil,
		size = studs,
		own = row.mine,
		still = true,
	})
	critter.palHome, critter.palWaits = critter.model.Parent, true
	critter.home = LIMBO
	critter.model.Parent = LIMBO
	return critter
end

-- Out of sight until it has its body: nobody sees an egg run behind a horse.
local function ready(critter): boolean
	if critter.palWaits and critter.mesh and critter.level ~= "off" then
		critter.palWaits, critter.home = nil, nil
		critter.model.Parent = critter.palHome
	end
	return not critter.palWaits
end

-- One to the left of her, one to the right.
function Pal.side(index: number): number
	return if index % 2 == 0 then 1 else -1
end

function Pal.new(env, row, index: number): any
	local self = setmetatable({
		env = env,
		row = row,
		index = index,
		side = Pal.side(index),
		size = 0,
		studs = Rules.SIZES[1].studs * (1 + 0.12 * index),
		state = "new", -- new follow idle leap ride out
		till = 0,
		next = nil :: any,
	}, Pal)
	self.critter = wear(env, row, 0, self.studs)
	return self
end

function Pal:_at(x: number, z: number): Vector3
	return Vector3.new(x, self.env.Height(x, z), z)
end

-- Its place behind her: one to the left, one to the right.
function Pal:_behind(leader): Vector3
	local h = leader.height
	local side, back = self.side * (0.3 * h + 1.8), 0.4 * h + 2.4 + 0.9 * self.index
	local fx, fz = -sin(leader.r), -cos(leader.r)
	return self:_at(leader.at.X - fx * back - fz * side, leader.at.Z - fz * back + fx * side)
end

function Pal:_put(at: Vector3, r: number)
	self.critter:Stop()
	self.critter:Place(CFrame.new(at) * CFrame.Angles(0, r, 0))
end

-- Where it sits while she runs: the first on her back, the second on her head once she is as large as a house.
local function seat(self, leader): CFrame?
	local mark = if self.perch or self.index == 2 and leader.height > 16 then leader.head else leader.back
	if not mark then
		return nil
	end
	local flat = CFrame.new(mark.Position) * CFrame.Angles(0, leader.r, 0)
	if mark == leader.back then
		-- Behind the hero, and if both are on the back, next to each other.
		local side = if leader.height > 16 then 0 else self.side * 0.08 * leader.height
		return flat * CFrame.new(side, -0.02 * leader.height, 0.16 * leader.height + 0.4)
	end
	return flat * CFrame.new(0, -0.02 * leader.height, 0)
end

function Pal:_leap(to: Vector3, seconds: number, height: number, after: string, now: number)
	self.critter:Stop()
	self.critter:Do("jump", { seconds = seconds, to = to, height = height, crouch = 0.08 })
	self.state, self.after, self.till = "leap", after, now + seconds
end

-- Something to do while she stands. other = the second one of the team.
function Pal:_idle(now: number, leader, other)
	local critter, rng = self.critter, self.env.rng
	local at = critter.place.Position
	if leader.still > 34 and (at - leader.at).Magnitude < 3 * leader.height + 14 then
		if critter:Doing() ~= "sleep" then
			critter:Do(if self.index == 1 then "sleep" else "curl")
		end
		self.till = now + 3
		return
	end
	local roll = rng:Next()
	if other and other.state == "idle" and roll < 0.35 then
		local to = other.critter.place.Position
		local away = Vector3.new(to.X - at.X, 0, to.Z - at.Z)
		if away.Magnitude < 2.2 * self.studs then
			-- Nose to nose, and then: catch me.
			critter:Face(to)
			critter:Own("boop")
			other.critter:Face(at)
			other.critter:Own(if rng:Next() < 0.5 then "play" else "boop")
			self.till, other.till = now + 2.6, now + 2.6
		elseif away.Magnitude < 40 then
			critter:WalkTo(
				to - away.Unit * 1.5 * self.studs,
				{ speed = if rng:Next() < 0.5 then 15 else 6, face = to }
			)
			other.till = now + away.Magnitude / 6 + 1
			self.till = now + away.Magnitude / 9 + 0.6
		end
	elseif roll < 0.7 then
		local a = rng:Next() * 6.28
		local far = 0.45 * leader.height + 3 + rng:Next() * 7
		critter:WalkTo(self:_at(leader.at.X + cos(a) * far, leader.at.Z + sin(a) * far), {
			speed = if rng:Next() < 0.3 then 14 else 4,
		})
		self.till = now + 1.5 + rng:Next() * 3
	else
		critter:Own(SOLO[rng:Int(1, #SOLO)])
		self.till = now + 2.5 + rng:Next() * 2
	end
end

function Pal:Think(now: number, leader, other)
	local critter = self.critter
	if self.next and ready(self.next) then
		self.next.height = critter.height
		self.next:Place(critter.place)
		self.next:Resize(self.studs, 0.35)
		critter:Destroy()
		critter, self.critter, self.next = self.next, self.next, nil
	end
	ready(critter)
	if self.state == "out" then
		return
	elseif self.state == "new" then
		self:_put(self:_behind(leader), leader.r)
		self.state, self.till = "idle", now + 1
		return
	elseif self.state == "leap" then
		if now >= self.till then
			self.state = self.after
			if self.state == "ride" then
				critter:Do("sit")
				critter:Mood("happy")
			end
			self.till = now + 0.6
		end
		return
	elseif self.perch and self.state ~= "ride" and leader.head then
		-- Told to: up onto her head, out of the place where it is.
		local place = seat(self, leader)
		if place then
			self:_leap(place.Position, 0.7, 3 + 0.2 * leader.height, "ride", now)
			return
		end
	elseif self.state == "ride" then
		if self.perch then
			return
		elseif leader.speed < REST and leader.height >= TALL then
			self.slow = (self.slow or now)
		else
			self.slow = nil
		end
		if leader.height < TALL or self.slow and now > self.slow + 0.9 then
			self.slow = nil
			self:_leap(self:_behind(leader), 0.5, 1.5 + 0.1 * leader.height, "idle", now)
		end
		return
	end
	local at = critter.place.Position
	local goal = self:_behind(leader)
	local away = sqrt((goal.X - at.X) ^ 2 + (goal.Z - at.Z) ^ 2)
	if away > LOST then
		self:_put(goal, leader.r)
		return
	end
	if leader.speed > GALLOP and leader.height >= TALL then
		local place = seat(self, leader)
		if place and away < 14 + 1.2 * leader.height then
			local seconds = 0.42
			self:_leap(
				place.Position + Vector3.new(leader.vx, 0, leader.vz) * seconds,
				seconds,
				1 + 0.12 * leader.height,
				"ride",
				now
			)
			return
		end
	end
	if leader.speed > 1.5 or away > 0.8 * leader.height + 14 then
		if self.state == "idle" then
			critter:Stop()
			critter:Mood("happy")
			self.state = "follow"
		end
		if away > 1 then
			critter:WalkTo(goal, { speed = clamp(leader.speed + away * 1.4, 4, 46) })
		end
		self.till = now + 0.8
	elseif self.state == "follow" then
		if now > self.till then
			self.state = "idle"
			critter:Mood("calm")
		end
	elseif now > self.till then
		self:_idle(now, leader, other)
	end
end

function Pal:Step(dt: number, leader)
	if self.state == "ride" then
		local place = seat(self, leader)
		if place then
			local was = self.critter.place
			local k = 1 - math.exp(-dt * 22)
			-- Only the height swings after her: on the way it would be left behind.
			local y = was.Position.Y + (place.Position.Y - was.Position.Y) * k
			self.critter:Place(place - Vector3.new(0, place.Position.Y - y, 0))
		end
	end
end

function Pal:Stand(x: number?, z: number?, r: number?, size: number?)
	local want = size or 0
	if want ~= self.size then
		self.size = want
		self.studs = if want == 0
			then Rules.SIZES[1].studs * (1 + 0.12 * self.index)
			else Rules.SIZES[want + 1].studs
		self.critter:Resize(self.studs, 0.35)
		self.critter:Squash(-0.2)
		if self.next then
			self.next:Destroy()
		end
		self.next = wear(self.env, self.row, want, self.studs)
	end
	if x and z then
		if self.state ~= "out" or self.x ~= x or self.z ~= z then
			self.state, self.x, self.z = "out", x, z
			self.critter:Stop()
			self.critter.still = false -- here it waits and has its own ideas
			local at = self:_at(x, z)
			local far = (at - self.critter.place.Position).Magnitude
			if far < 40 and far > 0.5 then
				self.critter:WalkTo(
					at,
					{ speed = "run", face = at + Vector3.new(-sin(r or 0), 0, -cos(r or 0)) * 9 }
				)
			else
				self:_put(at, r or 0)
			end
		end
	elseif self.state == "out" then
		self.critter.still = true
		self.state, self.till = "follow", 0
	end
end

function Pal:Destroy()
	self.critter:Destroy()
	if self.next then
		self.next:Destroy()
	end
end

Pal.angle = function(x: number, z: number): number
	return atan2(-x, -z)
end

return Pal
