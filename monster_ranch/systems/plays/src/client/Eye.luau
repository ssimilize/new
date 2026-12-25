--[[
	Eye: how one sees a round, and how one moves in it: from further away than one rides, over the whole of it, turned as always with the
	finger. Nobody runs off the lawn by mistake; whoever goes on running outwards for a moment is let go.
		eye:Step(dt, on, look)     on = I am in; look = { at, tall, far = studs more, share = 0..1 towards the middle, pace = 0..1 slower, free,
		                           bodies = { { at = feet, tall } }: the others, over whose heads it looks,
		                           towards = a place that should be in the picture as well, quiet = what Hud leaves on the screen,
		                           start = { id, to, by? }: with every new id it turns to this place at once, a little left of the
		                           middle (on the right lies the ladder), so that `by` is still in the picture;
		                           back = a place she should not lose: is it behind her, and no finger has turned the
		                           picture for a moment, it comes round to it slowly }. A finger always wins.
		eye:Film(fn | nil)         fn() -> cframe, fov, focus: instead of it (a flight, the picture)      eye:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plays.Config)

local Eye = {}
Eye.__index = Eye

local NAME = "plays"
local TURN = 0.45 -- seconds of the turn at a start
local LEFT, SIDE = 0.25, 0.62 -- radians: so far left of the middle stands where it goes, and so far to a side what is seen as well
local ALONE = 1.5 -- seconds without a finger
local LOST, FOUND, SLOW = 1.75, 0.8, 0.9 -- radians: behind her; seen again; a second
local PI = math.pi
local FLAT, STEEP = math.rad(33), math.rad(48) -- how it looks down, and how much at most when somebody large is in the way
local ROUND = 0.42 -- of its height a body is thick to each side

local function wrap(a: number): number
	return (a + PI) % (2 * PI) - PI
end

-- How steeply it has to look down from so far away to see her over whoever stands between: { { at = feet, tall } }.
function Eye.over(focus: Vector3, yaw: number, bodies: { any }): number
	local steep = FLAT
	local bx, bz = math.sin(yaw), math.cos(yaw)
	for _, body in bodies do
		local dx, dz = body.at.X - focus.X, body.at.Z - focus.Z
		local along, beside = dx * bx + dz * bz, math.abs(dx * bz - dz * bx)
		local thick = body.tall * ROUND
		if along > 0 and beside < thick + 1 then
			-- over its back edge, a little lower at its sides
			local high = body.at.Y + body.tall - focus.Y
			steep = math.max(steep, math.atan2(high, math.max(along - thick * 0.4, 0.5)))
		end
	end
	return math.min(steep, STEEP)
end

-- The yaw from which one looks from here to there. More yaw is further left.
function Eye.facing(from: Vector3, to: Vector3): number
	return math.atan2(from.X - to.X, from.Z - to.Z)
end

-- How the picture has to be turned to see `to` left of its middle and `by` as well.
function Eye.start(from: Vector3, to: Vector3, by: Vector3?): number
	local yaw = Eye.facing(from, to) - LEFT
	if by and ((by - from) * Vector3.new(1, 0, 1)).Magnitude > 3 then
		local off = wrap(Eye.facing(from, by) - yaw)
		yaw += off - math.clamp(off, -SIDE, SIDE)
	end
	return wrap(yaw)
end

function Eye.new(
	ctx: any,
	at: any,
	floor: (number, number) -> number,
	drift: (number, number) -> (number, number)
): any
	local self =
		setmetatable({ ctx = ctx, at = at, far = 30, pitch = FLAT, slow = 0, out = 0, focus = nil }, Eye)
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
		bodies = false, -- it looks over them (over): the guard would bring it down into the grass before every large one
		step = function()
			if self.other then
				return self.other()
			end
			local yaw = Mount:Eye().yaw
			local pitch = self.pitch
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
	local back = 0
	if look.towards then
		local way = (look.towards - look.at) * Vector3.new(1, 0, 1)
		wanted += way * math.min(0.3, self.far * 0.24 / math.max(way.Magnitude, 1))
		back = math.min(way.Magnitude * 0.3, 16) -- rather a step back than her at the edge
	end
	local off = (wanted - look.at) * Vector3.new(1, 0, 1)
	if off.Magnitude > self.far * 0.3 then
		wanted = look.at + off.Unit * self.far * 0.3
	end
	self.focus = self.focus:Lerp(wanted, s)
	local steep = Eye.over(self.focus, Mount:Eye().yaw, look.bodies or {})
	self.pitch += (steep - self.pitch) * (1 - math.exp(-dt * (if steep > self.pitch then 5 else 1.6)))
	self.far += (28 + (look.far or 0) + back - self.far) * (1 - math.exp(-dt * 2.2))
	self.slow = look.pace or 0
	self:_turn(dt, look, Mount:Eye())
	self:_law(not look.free)
	self:_leash(dt, look, Mount)
end

function Eye:_turn(dt: number, look: any, eye: any)
	if dt <= 0 then
		return
	end
	-- who has turned it since the last time: I, or a finger?
	local finger = eye.free and (self.set == nil or math.abs(wrap(eye.yaw - self.set)) > 0.01)
	self.alone = if finger then 0 else (self.alone or 0) + dt
	self.set = nil
	local start = look.start
	if start and start.id ~= self.id then
		self.id = start.id
		self.goal, self.left, self.alone = Eye.start(look.at, start.to, start.by), TURN, ALONE
	elseif finger then
		self.goal, self.brings = nil, false
	end
	local by = 0
	if self.goal then
		by = wrap(self.goal - eye.yaw) * math.min(dt / math.max(self.left, dt), 1)
		self.left -= dt
		if self.left <= 0 then
			self.goal = nil
		end
	elseif look.back and ((look.back - look.at) * Vector3.new(1, 0, 1)).Magnitude > 9 then
		local off = wrap(Eye.facing(look.at, look.back) - eye.yaw)
		self.brings = self.alone >= ALONE and math.abs(off) > (if self.brings then FOUND else LOST)
		by = if self.brings then math.clamp(off, -SLOW * dt, SLOW * dt) else 0
	end
	if by ~= 0 then
		eye:Look(by, 0)
		self.set = eye.yaw
	end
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
