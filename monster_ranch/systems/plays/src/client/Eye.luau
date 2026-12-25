--[[
	Eye: how one sees a round, and how one moves in it: from further away than one rides, over the whole of it, turned as always with the
	finger. Nobody runs off the lawn by mistake; whoever goes on running outwards for a moment is let go.
		eye:Step(dt, on, look)     on = I am in; look = { at, tall, far = studs more, share = 0..1 towards the middle, pace = 0..1 slower, free,
		                           towards = a place that should be in the picture as well, quiet = what Hud leaves on the screen }
		eye:Film(fn | nil)         fn() -> cframe, fov, focus: instead of it (a flight, the picture)      eye:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plays.Config)

local Eye = {}
Eye.__index = Eye

local NAME = "plays"

function Eye.new(
	ctx: any,
	at: any,
	floor: (number, number) -> number,
	drift: (number, number) -> (number, number)
): any
	local self = setmetatable({ ctx = ctx, at = at, far = 30, slow = 0, out = 0, focus = nil }, Eye)
	-- The lawn as a world of its own: flat, nothing stands on it, and what is large is slow here.
	self.world = {
		ground = floor,
		floor = function(): (number?, any)
			return nil, nil
		end,
		push = function(x: number, z: number): (number, number, any, number)
			x, z = drift(x, z)
			return x, z, nil, 0
		end,
		roof = function(): (number, any)
			return math.huge, nil
		end,
		air = function(): (number, number, number)
			return 0, 0, self.slow
		end,
	}
	return self
end

function Eye:_take(look: any)
	local Camera, Mount = self.ctx.Stage.Camera, self.ctx:Get("Mount")
	self.focus, self.yaw = look.at, Mount:Eye().yaw
	self.film = Camera:Take({
		name = "Plays",
		priority = 5,
		blend = 0.7,
		step = function()
			if self.other then
				return self.other()
			end
			local yaw = Mount:Eye().yaw
			local pitch = math.rad(33)
			local focus = self.focus + Vector3.new(0, 2 + self.far * 0.06, 0)
			local back =
				Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
			return Camera.look(focus + back * self.far, focus), 58, self.focus
		end,
	})
end

function Eye:Film(fn: any)
	self.other = fn
end

function Eye:Step(dt: number, on: boolean, look: any)
	local Mount = self.ctx:Get("Mount")
	if on and not self.on then
		self.on = true
		self:_take(look)
		self.quiet = look.quiet or NAME
		self.ctx:Get("Hud"):Quiet(self.quiet, true)
	elseif not on and self.on then
		self.on, self.other = false, nil
		self.film:Release(0.7)
		self.film = nil
		self.ctx:Get("Hud"):Quiet(self.quiet, false)
		self:_law(false)
		Mount:Leash(nil)
		self.tied = false
	end
	if not self.on then
		return
	end
	local s = 1 - math.exp(-dt * 7)
	local middle = Vector3.new(self.at.x, look.at.Y, self.at.z)
	local wanted = look.at:Lerp(middle, look.share or 0.22)
	if look.towards then
		local way = (look.towards - look.at) * Vector3.new(1, 0, 1)
		wanted += way * math.min(0.42, 14 / math.max(way.Magnitude, 1))
	end
	self.focus = self.focus:Lerp(wanted, s)
	self.far += (28 + (look.far or 0) - self.far) * (1 - math.exp(-dt * 2.2))
	self.slow = look.pace or 0
	self:_law(not look.free)
	self:_leash(dt, look, Mount)
end

function Eye:_law(on: boolean)
	if self.law ~= on then
		self.law = on
		self.ctx:Get("Mount"):World(if on then self.world else nil)
	end
end

function Eye:_leash(dt: number, look: any, Mount: any)
	local dx, dz = look.at.X - self.at.x, look.at.Z - self.at.z
	local r = math.sqrt(dx * dx + dz * dz)
	local tie = not look.free and not self.gone and r < Config.PLAY + 1.5
	if tie or self.tied and not look.free and not self.gone then
		if not self.tied then
			self.tied = true
			Mount:Leash({ x = self.at.x, z = self.at.z, far = Config.PLAY })
		end
	elseif self.tied then
		self.tied = false
		Mount:Leash(nil)
	end
	local char = self.ctx.Player.Character
	local human = char and char:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection
	if way and r > Config.PLAY - 2 and (way.X * dx + way.Z * dz) / r > 0.6 then
		self.out += dt
		if self.out > Config.OUT + 0.4 then
			self.gone = true
		end
	else
		self.out = 0
		if r < Config.PLAY - 4 then
			self.gone = false
		end
	end
end

function Eye:Destroy()
	self:Step(0, false, nil)
end

return Eye
