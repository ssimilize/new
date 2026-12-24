--[[
	Stand: lays the space of the picture (shared/Places: the lens over 0, 0, 0, looking along -z) into the land, where it is
	flat and empty, and speaks for the stage in that space. What stands in the way ducks into the ground and comes back.

		Stand.pick(land, x, z, near?) -> x, z, yaw             the best direction for a picture whose middle row is at x, z; pure
		Stand.new(ctx, { x, z, yaw }) -> stand
		stand:World(point) -> Vector3                          y counts from the ground there
		stand:Local(world) -> Vector3                          and back
		stand:Frame(cframe) -> CFrame                          the same for a body
		stand:Eye(y, z, pitch) -> CFrame                       for the lens; never below the grass
		stand.stage                                            Fx, Sound, Camera, Freeze, Buzz with places in this space
		stand:Clear(far)                                       things nearer than `far` studs, between the lens and there, duck
		stand:Step(dt)                                         stand:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local rad, sin, cos, max, abs = math.rad, math.sin, math.cos, math.max, math.abs
local DUCK = 0.35 -- seconds

local Stand = {}
Stand.__index = Stand

local function turned(yaw: number, x: number, z: number): (number, number)
	local s, c = sin(yaw), cos(yaw)
	return x * c + z * s, z * c - x * s
end

-- Where it is flat: the rows of the picture are looked at in sixteen directions. Water counts as a hole.
function Stand.pick(land: any, x: number, z: number, size: number?): (number, number, number)
	local best, bx, bz, byaw = math.huge, x, z, 0
	local deep = Places.deep(size or 2)
	for n = 0, 15 do
		local yaw = n * math.pi / 8
		-- The foe's place in the picture is where it stands now.
		local hx, hz = turned(yaw, 0.2 * deep * 0.92, -deep)
		local ox, oz = x - hx, z - hz
		local base = land:Height(ox, oz)
		local worst, sum = 0, 0
		for row = 0, 3 do
			local away = Places.deep(row)
			for _, across in { -0.6, 0, 0.4 } do
				local px, pz = turned(yaw, across * away, -away)
				local h = land:Height(ox + px, oz + pz)
				-- A step counts by how much of the picture it is.
				local off = abs(h - base) / away + (if h < 0 then 1 else 0)
				worst, sum = max(worst, off), sum + off
			end
		end
		local score = worst * 2 + sum / 12
		if land.Things then
			for _, thing in land:Things(ox + (x - ox) * 0.5, oz + (z - oz) * 0.5, deep * 0.6) do
				score += 0.02 * (thing.natural or 0)
			end
		end
		if score < best - 1e-6 then
			best, bx, bz, byaw = score, ox, oz, yaw
		end
	end
	return bx, bz, byaw
end

function Stand.new(ctx, options)
	local land = ctx:Get("Land")
	local self = setmetatable({
		ctx = ctx,
		land = land,
		x = options.x,
		z = options.z,
		yaw = options.yaw or 0,
		ducked = {}, -- { root, home, down, u, goal }
	}, Stand) :: any
	self.y = self:_height(options.x, options.z)
	self.base = CFrame.new(options.x, 0, options.z) * CFrame.Angles(0, self.yaw, 0)

	local stage = ctx.Stage
	local function moved(options_: any): any
		if options_ and options_.at then
			options_ = table.clone(options_)
			options_.at = self:World(options_.at)
		end
		return options_
	end
	self.stage = {
		Fx = {
			Burst = function(_, name, at, more)
				return stage.Fx:Burst(name, self:World(at), more)
			end,
			Wave = function(_, at, more)
				return stage.Fx:Wave(self:World(at), more)
			end,
			Trail = function(_, ...)
				return stage.Fx:Trail(...)
			end,
			Confetti = function()
				return stage.Fx:Confetti()
			end,
		},
		Sound = {
			Play = function(_, name, more)
				return stage.Sound:Play(name, moved(more))
			end,
			Voice = function(_, line, act, more)
				return stage.Sound:Voice(line, act, moved(more))
			end,
		},
		Camera = {
			Kick = function(_, more)
				stage.Camera:Kick(more)
			end,
			Shake = function(_, much, at)
				stage.Camera:Shake(much, at and self:World(at))
			end,
		},
		Freeze = stage.Freeze,
		Buzz = stage.Buzz,
		Time = stage.Time,
	}
	return self
end

function Stand:_height(x: number, z: number): number
	return if self.land and self.land.Height then self.land:Height(x, z) else 0
end

function Stand:World(point: Vector3): Vector3
	local flat = self.base * Vector3.new(point.X, 0, point.Z)
	return Vector3.new(flat.X, self:_height(flat.X, flat.Z) + point.Y, flat.Z)
end

-- Back again: a place of the world in the picture's space.
function Stand:Local(world: Vector3): Vector3
	local flat = self.base:PointToObjectSpace(Vector3.new(world.X, 0, world.Z))
	return Vector3.new(flat.X, world.Y - self:_height(world.X, world.Z), flat.Z)
end

function Stand:Frame(frame: CFrame): CFrame
	local at = self:World(frame.Position)
	return CFrame.new(at) * self.base.Rotation * frame.Rotation
end

function Stand:Eye(y: number, z: number, pitch: number): CFrame
	local at = self:World(Vector3.new(0, y, z))
	return CFrame.new(at) * self.base.Rotation * CFrame.Angles(rad(pitch), 0, 0)
end

-- Out of the picture: everything that would stand between the lens and the row of the larger one.
function Stand:Clear(far: number)
	local land = self.land
	if not land or not land.Things or not land.Root then
		return
	end
	local mid = self.base * Vector3.new(0, 0, -far * 0.55)
	local wanted = {}
	for _, thing in land:Things(mid.X, mid.Z, far * 0.75) do
		local p = self.base:PointToObjectSpace(Vector3.new(thing.x, 0, thing.z))
		local r = thing.r or 1
		if p.Z < r and p.Z > -far - r and abs(p.X) < -p.Z * 0.62 + r + 2 then
			wanted[thing.key] = true
		end
	end
	for key in wanted do
		local root = not self.ducked[key] and land:Root(key)
		if root and root.Parent then
			local model = root:IsA("Model")
			local tall = if model then root:GetExtentsSize().Y else root.Size.Y
			self.ducked[key] = {
				root = root,
				home = if model then root:GetPivot() else root.CFrame,
				down = tall * 1.15 + 1,
				u = 0,
				goal = 1,
			}
		end
	end
	for key, one in self.ducked do
		one.goal = if wanted[key] then 1 else 0
	end
end

function Stand:Step(dt: number)
	for key, one in self.ducked do
		if one.u ~= one.goal then
			local step = dt / DUCK
			one.u = if one.goal > one.u then math.min(1, one.u + step) else max(0, one.u - step)
			local ease = one.u * one.u * (3 - 2 * one.u)
			if one.root.Parent then
				one.root:PivotTo(one.home * CFrame.new(0, -one.down * ease, 0))
			end
		elseif one.goal == 0 then
			self.ducked[key] = nil
		end
	end
end

function Stand:Destroy()
	for _, one in self.ducked do
		if one.root.Parent then
			one.root:PivotTo(one.home)
		end
	end
	table.clear(self.ducked)
end

return Stand
