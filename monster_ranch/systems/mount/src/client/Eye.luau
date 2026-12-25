--[[
	Eye: the camera behind the body. An arm's length in the grass as a kitten, over the clouds as a hill. One looks around with a
	finger anywhere on the right half, with the right mouse button or the right stick; when one does not, it comes round behind
	her by itself, slowly, so that one thumb is enough. On a house or a hill it is right behind the hero on her head; a change of size,
	turning round or a finger take it out until one sees all of her. Nothing stands between eye and rider: shared/Sight.

		local eye = Eye.new(ctx, height(x, z) -> studs, look() -> look of shared/Sight, see({ [thing] = true }))
		eye:Follow(who)       who() -> { at = feet (Vector3), yaw, size, tall, speed (share of the full one), moving,
		                      head = where her head is from her feet (Vector3, front -z) | nil,
		                      seats = her row of shared/Seats | nil, aim = studs higher | nil, critter = the body } | nil
		eye:Look(yaw, pitch)  turns it (radians); eye:Behind() at once behind her
		eye:Take(on)          somebody else has her, and films over this one (Mount:Take)
		eye.yaw, eye.pitch, eye.free (somebody looks around right now)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Sight = require(ReplicatedStorage.Systems.Mount.Sight)

local exp, sin, cos, clamp, rad, abs, max, min =
	math.exp, math.sin, math.cos, math.clamp, math.rad, math.abs, math.max, math.min
local pi = math.pi

local Eye = {}
Eye.__index = Eye

local HIM = 5 -- studs, the hero
local OVER = 0.9 -- so much higher for what it is nearer, when it is pressed towards the hero on her head
local TOUCH, MOUSE, STICK = 0.0062, 0.0055, 2.6 -- radians a pixel, a pixel, a second

local function wrap(a: number): number
	return (a + pi) % (2 * pi) - pi
end

-- Is it the thumb that walks? Roblox's stick does not say so: it lets the touch pass. Left, in the lower two thirds.
function Eye.Walks(at: any): boolean
	local size = workspace.CurrentCamera.ViewportSize
	return at.X < size.X * 0.42 and at.Y > size.Y * 0.33
end

function Eye.new(ctx: any, height: any, look: any, see: any): any
	local self = setmetatable({
		ctx = ctx,
		height = height,
		look = look,
		see = see,
		yaw = 0,
		pitch = 0, -- away from what the size likes
		idle = 9,
		as = 1, -- the size it is at, on its way between two
		asV = 0,
		fast = 0,
		share = 1,
		near = 0, -- 1: right behind the hero on the head of a house or a hill
		whole = 0, -- seconds that one still sees all of her
		rise = 0, -- degrees higher, to look over what is in the way: wanted, and now
		lift = 0,
		wait = 0,
		comes = 1, -- share of its way it wants to go with a slope at her back (Sight.nearer), and how far it is now
		close = 1,
		slope = 0, -- seconds until it looks there again
		focus = nil :: Vector3?,
		chase = {}, -- Sight.follow
		seeks = false, -- she has just become smaller: is there air where the eye wants to be?
		aside = nil :: number?, -- so far beside the middle she is to stand (Mount:Aside), and how far she does
		beside = 0,
		over = 0, -- degrees higher, so that it passes over her own wings on its way to the hero on her head
		arch = 0, -- how high that way has to be in its middle,
		arc = 0, -- and how high it is
		peak = 0.5, -- where on the way it is highest
		asks = 0, -- seconds until it looks for that again
		nearV = 0,
		tight = 0, -- seconds that somebody large has been pressing the eye against her neck
		nearing = 0, -- 1: on its way to him, 0: away
		own = {}, -- her own body, as shared/Sight wants it
		around = {}, -- [critter] = seconds: she stands in their bodies
		glass = {}, -- [critter] = seconds: these are seen through
		drift = Vector3.zero, -- of the focus, studs a second
		turn = 0, -- radians it still has to go round to where there is air
		seeing = {}, -- the things that are glass just now
		stick = Vector2.zero,
		fingers = {},
		claimed = {},
		free = false,
	}, Eye) :: any
	local bin = ctx.Bin
	local function turns(delta: Vector2, by: number)
		self:Look(-delta.X * by, -delta.Y * by)
	end
	bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		if input.UserInputType == Enum.UserInputType.Touch and not taken then
			if not Eye.Walks(input.Position) then
				self.fingers[input] = input.Position
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not taken then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			self.mouse = true
		end
	end))
	bin:Add(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			local was = self.fingers[input]
			if was and not self.claimed[input] then
				turns(Vector2.new(input.Position.X - was.X, input.Position.Y - was.Y), TOUCH)
				self.fingers[input] = input.Position
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			if self.mouse then
				turns(Vector2.new(input.Delta.X, input.Delta.Y), MOUSE)
			end
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local v = input.Position
			self.stick = if v.Magnitude > 0.15 then Vector2.new(v.X, v.Y) else Vector2.zero
		end
	end))
	bin:Add(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			self.fingers[input], self.claimed[input] = nil, nil
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			self:_letGo()
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			self.stick = Vector2.zero
		end
	end))
	bin:Add(UserInputService.GamepadDisconnected:Connect(function()
		self.stick = Vector2.zero -- the engine says nothing more about a stick that is gone
	end))
	bin:Add(function()
		self:_letGo()
	end)
	return self
end

function Eye:_letGo()
	if self.mouse then
		self.mouse = nil
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end

-- This finger slides on a thing (big, Touch): it does not turn the picture meanwhile.
function Eye:Claim(input: any)
	self.claimed[input] = true
end

-- It looks around after all, from where it is now.
function Eye:Unclaim(input: any)
	self.claimed[input] = nil
	if self.fingers[input] then
		self.fingers[input] = input.Position
	end
end

function Eye:Look(yaw: number, pitch: number)
	self.yaw = wrap(self.yaw + yaw)
	self.pitch = clamp(self.pitch - pitch, rad(-34), rad(46))
	self.idle = 0
end

function Eye:Behind()
	local who = self.who and self.who()
	if who then
		self.yaw, self.pitch, self.focus, self.base, self.as, self.asV = who.yaw, 0, nil, nil, who.size, 0
		self.nearV, self.nearing, self.arc, self.over = 0, 0, 0, 0
		self.share, self.lift, self.rise, self.near, self.wait = 1, 0, 0, 0, 0
		self.was, self.whole = who.size, 0
	end
end

function Eye:Follow(who: any)
	self.who = who
	self:Behind()
	self:Take(false)
end

-- It keeps the lowest place among the cameras all the time: whoever has her films over it. When he has let go and she is not
-- given back yet (a slow server after a skipped film), one sees the land where she stands, and not the ground under it.
function Eye:Take(away: boolean)
	self.away = away
	if away then
		self:_letGo()
		self.seeing = {}
		self.see({})
	end
	if not self.take then
		self.take = self.ctx.Stage.Camera:Take({
			name = "Mount",
			priority = 1,
			blend = 0.5,
			step = function(dt)
				return self:_step(dt)
			end,
			-- for the guard behind every camera (Stage/Guard): him on the head of a house or a hill, else all of her
			subject = function(): (Vector3?, number, any)
				local now = self.who and self.who()
				if not now or not self.focus then
					return nil, 0, nil
				end
				return self.focus, if self.near > 0.5 then HIM else now.tall, now.critter
			end,
			through = function(thing: any): boolean
				return self.seeing[thing] == true
			end,
			-- up there one looks out over the land: the sky stands free over her head
			bodies = false, -- it keeps out of them by itself, and knows their true shape
			horizon = function(): boolean
				local now = self.who and self.who()
				return now ~= nil and now.size == 3
			end,
		})
	end
end

local PULL = 140 -- of the spring from size to size
local CHANGES = 12 -- a second: how fast the eye leaves the seat behind him when she becomes another size

-- Smaller beside somebody large, or somebody has grown over her: first it looks where there is air for an eye as she is now, then it goes
-- round there in one move while it comes in. The only time the picture turns by itself, and never against a finger.
function Eye:_air(dt: number, look: any, who: any)
	if self.seeks or self.tight > 0.5 and self.idle > 1 and abs(self.turn) < 0.01 then
		self.seeks, self.tight = false, 0
		if #look.bodies > 0 then
			local rig = Sight.rig(who.size, 0, who.tall, nil, nil)
			local at = Vector3.new(who.at.X, who.at.Y + (rig.up + (who.aim or 0)), who.at.Z)
			self.turn = wrap(Sight.air(look, rig, at, self.yaw, self.pitch) - self.yaw)
		end
	end
	if self.idle < 0.1 then
		self.turn = 0
	elseif self.turn ~= 0 then
		local part = self.turn * (1 - exp(-dt * 9))
		self.yaw = wrap(self.yaw + part)
		self.turn = if abs(self.turn - part) < 0.002 then 0 else self.turn - part
	end
end

local AHEAD = { 0.22, 0.11 } -- seconds: where everybody will be then, the eye makes room for now
local QUICK, SLOW = 20, 2.6 -- a second: how fast it comes in, and how it goes back
local FUR, NEAR = 0.1, 0.6 -- studs: so near to a body she gets into it; and out of it again, so that nothing flickers at its edge
local GLASS = 0.5 -- seconds somebody is glass at least
local LEAST = 0.06 -- of its way

-- How far along its way the eye is, `share` = where it may be as far as land and things go. It always glides: it makes room before somebody
-- is there. Who comes too fast for that, or stands around her, is glass until there is air again (glass[critter] = seconds left).
function Eye:_reach(dt: number, look: any, focus: Vector3, from: Vector3, share: number): number
	local way = from - focus
	local far = way.Magnitude
	local now, glass = self.share, self.glass
	if far > 0.5 then
		for _, body in look.small or {} do
			if Sight.between(focus, way / far, now * far, body) then
				glass[body.critter] = GLASS
			end
		end
	end
	if #look.bodies == 0 or far < 0.5 then
		return now + (share - now) * (1 - exp(-dt * (if share < now then 34 else SLOW)))
	end
	local dir = way / far
	local goal = Sight.wall(look, focus, dir, far, share * far, 0)
	for _, later in AHEAD do
		goal = min(goal, Sight.wall(look, focus + self.drift * later, dir, far, share * far, later))
	end
	goal = max(goal / far, LEAST)
	now = if goal < now then max(goal, now * exp(-QUICK * dt)) else now + (goal - now) * (1 - exp(-dt * SLOW))
	for _, body in look.bodies do
		if body.critter and Sight.blocks(focus, dir, now * far, body) then
			glass[body.critter] = GLASS
		end
	end
	return now
end

-- Who stands around her: neither wall nor fur, she is seen through them.
function Eye:_around(dt: number, look: any, focus: Vector3)
	local around, glass, eye = self.around, self.glass, workspace.CurrentCamera.CFrame.Position
	for critter, left in glass do
		glass[critter] = if left > dt then left - dt else nil
	end
	for critter, left in around do
		around[critter] = if left > dt then left - dt else nil
	end
	for _, body in look.bodies do
		local critter = body.critter
		if critter and Sight.within(body, focus, if around[critter] then NEAR else FUR) then
			around[critter], glass[critter] = GLASS, GLASS
		elseif critter and Sight.within(body, eye, FUR) then -- the guard has lifted the eye over a hill, into somebody
			glass[critter] = GLASS
		end
	end
	look.skip = around
end

-- A house and a hill have wings, drums and a castle on their backs. The way between the whole picture of her and the seat behind the hero
-- goes over them in an arc, as high as she needs it: looked for along the whole way, so it never has to jump when something comes.
local WAY, HIGHER, TRIES = 9, 7, 9 -- places along the way; degrees a try
local PEAKS = { 0.5, 0.65 } -- where on the way it is highest

local function bow(near: number, peak: number): number
	return if near <= 0 or near >= 1
		then 0
		else (near / peak) ^ (peak * 4) * ((1 - near) / (1 - peak)) ^ ((1 - peak) * 4)
end

function Eye:_arc(dt: number, who: any)
	self.asks -= dt
	local still = self.near < 0.005 or self.near > 0.995
	if self.asks <= 0 and who.size >= 2 and who.hull then
		self.asks = if still then 0.5 else 0.12 -- it knows the way before it sets off
		local s, c = sin(who.yaw), cos(who.yaw)
		local own = self.own
		own.x, own.y, own.z, own.rx, own.rz = who.at.X, who.at.Y, who.at.Z, c, -s
		own.tall, own.hull = who.tall, who.hull
		local pad, pitch = who.tall * 0.01, self.pitch + rad(self.lift)
		local rigs, spots = {}, {}
		for n = 1, WAY - 1 do -- the last bit is the seat: measured with every feather, her hull is only rough
			local rig = Sight.rig(self.as, n / WAY, who.tall, who.head, who.seats)
			rigs[n] = rig
			spots[n] = who.at
				+ Vector3.new(
					c * rig.side - s * rig.ahead,
					rig.up + (who.aim or 0),
					-s * rig.side - c * rig.ahead
				)
		end
		local least = math.huge
		for _, peak in PEAKS do
			for try = 0, TRIES do
				local hits = 0
				if least > 0 and (still or peak == self.peak) then
					for n = 1, WAY - 1 do
						local over = rad(try * HIGHER * bow(n / WAY, peak))
						local at = Sight.from(rigs[n], spots[n], self.yaw, pitch + over, self.height)
						hits += if Sight.within(own, at, pad) then 1 else 0
					end
					if hits < least then
						self.arch, self.peak, least = try * HIGHER, peak, hits
					end
				end
			end
		end
	end
	self.arc += (self.arch - self.arc) * (if still then 1 else 1 - exp(-dt * 7))
	self.over = self.arc * bow(self.near, self.peak)
end

function Eye:_step(real: number): (CFrame?, number, Vector3?)
	if self.away and self.take and not self.take.Filming() then
		if next(self.seeing) then
			self.seeing = {}
			self.see({})
		end
		return nil, 70, nil
	end
	local dt = min(real, 0.25) -- after a long halt it goes on from where it was
	local who = self.who and self.who()
	if not who then
		return nil, 70, nil
	end
	self.idle += dt
	if self.stick ~= Vector2.zero then
		self:Look(-self.stick.X * STICK * dt, self.stick.Y * STICK * 0.7 * dt)
	end
	self.free = self.idle < 0.2
	-- the way from size to size: a spring that goes a little too far, like she does
	-- in small steps: with ten pictures a second it would swing up instead of down
	local parts = math.ceil(dt / 0.02)
	for _ = 1, parts do
		self.asV += ((who.size - self.as) * PULL - self.asV * 17) * dt / parts
		self.as += self.asV * dt / parts
	end
	local as = self.as

	-- round behind her when nobody looks around
	if who.moving and self.idle > 0.9 then
		local k = min((self.idle - 0.9) * 1.5, 1)
		self.yaw = Sight.follow(self.chase, self.yaw, who.yaw, k * min(who.speed, 1), dt)
		self.pitch += (0 - self.pitch) * (1 - exp(-dt * 1.7 * k))
	else
		table.clear(self.chase)
	end

	-- Behind the hero on the head of a house or a hill, whether she runs or stands. All of her one sees for a moment when she has
	-- become so large, and as long as a finger looks around. The picture never goes round to her side by itself.
	local off = abs(wrap(who.yaw - self.yaw))
	if who.size ~= self.was then
		if who.size < self.was then
			self.seeks = true
		end
		self.was, self.whole = who.size, Config.WHOLE
		self.nearV = -CHANGES * self.near
	end
	self.whole -= dt
	local looks = self.idle < (if who.moving then 0.9 else Config.REST)
	if who.size < 2 or not who.head or self.whole > 0 or looks or off > 1.6 then
		self.nearing = 0
	elseif off < 1.1 then
		self.nearing = 1
	end
	-- it sets off softly and arrives softly; when she grows under it, it has to be out of her wings at once
	local pull = if self.whole > Config.WHOLE - 0.8 then CHANGES elseif self.nearing == 1 then 3.2 else 4
	for _ = 1, parts do
		self.nearV += ((self.nearing - self.near) * pull * pull - self.nearV * 2 * pull) * dt / parts
		self.near = clamp(self.near + self.nearV * dt / parts, 0, 1)
	end

	local tall = who.tall
	local rig = Sight.rig(as, self.near, tall, who.head, who.seats)
	rig.up += who.aim or 0
	local s, c = sin(who.yaw), cos(who.yaw)
	-- Only where she goes is followed softly. What is of her own size (how high her head is) is there at once: when a hill becomes a
	-- kitten the picture keeps her in its middle, and the world shoots up around her.
	local base = self.base or who.at
	if (base - who.at).Magnitude > max(90, tall * 3) then
		base = who.at -- put somewhere else: a cut
	end
	local lag = rig.lag
	local flat = 1 - exp(-dt / lag)
	local up = 1 - exp(-dt / (lag * (if who.air then 1.9 else 1.2)))
	local most = 0.5 * rig.far * math.tan(rad(rig.fov / 2)) -- so high or low she may get in the picture when she falls
	base = Vector3.new(
		base.X + (who.at.X - base.X) * flat,
		clamp(base.Y + (who.at.Y - base.Y) * up, who.at.Y - most, who.at.Y + most),
		base.Z + (who.at.Z - base.Z) * flat
	)
	self.base = base
	local focus = base + Vector3.new(c * rig.side - s * rig.ahead, rig.up, -s * rig.side - c * rig.ahead)
	local moved = if self.focus and dt > 0 then (focus - self.focus) / dt else Vector3.zero
	self.drift = if moved.Magnitude < 400 then self.drift:Lerp(moved, 1 - exp(-dt * 20)) else Vector3.zero
	self.focus = focus

	self.fast += (clamp(who.speed, 0, 1.6) - self.fast) * (1 - exp(-dt * 3.5))
	local look = self.look(who)
	self:_around(dt, look, focus)
	self:_air(dt, look, who)
	self.wait -= dt
	if self.wait <= 0 then
		self.wait = 0.12
		self.rise = Sight.rise(look, rig, focus, self.yaw, self.pitch, self.rise, self.close)
	end
	self.lift += (self.rise - self.lift) * (1 - exp(-dt * 4))
	rig.far *= 1 + 0.1 * self.fast
	self:_arc(dt, who)
	local pitch = self.pitch + rad(self.lift + self.over)
	self.slope -= dt
	if self.slope <= 0 then
		self.slope = 0.05
		self.comes = Sight.nearer(rig, focus, self.yaw, pitch, self.height, look.low)
	end
	self.close += (self.comes - self.close) * (1 - exp(-dt * (if self.comes < self.close then 7 else 2.5)))
	local from = Sight.from(rig, focus, self.yaw, pitch, self.height, self.close)
	-- in at once, out slowly
	local share, see, _, free = Sight.clear(look, focus, from, true)
	self.share = self:_reach(dt, look, focus, from, share)
	if who.rides then -- on foot she looks through her own hill; up on it again it is there at once
		self.glass[who.critter], self.around[who.critter] = nil, nil
	end
	self.ctx.Critters.Through(look.bodies, self.glass, who.critter)
	self.tight = if self.share < 0.4 and free < 1 then self.tight + dt else 0
	self.seeing = see
	self.see(see)
	from = focus:Lerp(from, max(self.share, 0.05))
	-- Right behind the hero and pressed nearer by a wall, her ears would be large and he behind them: so it looks down on him, over them.
	from += Vector3.new(0, self.near * rig.far * min((1 - self.share) * OVER, 0.4), 0)
	local fov = rig.fov + rig.rush * self.fast
	-- Somebody has something to show in the middle: the two stand beside it. Eye and focus go the same way, nothing turns.
	self.beside += ((self.aside or 0) - self.beside) * (1 - exp(-dt * 12))
	local to = focus
	if abs(self.beside) > 0.002 then
		local off = -self.beside * math.tan(rad(fov / 2)) * (from - focus).Magnitude
		local right = Vector3.new(cos(self.yaw), 0, -sin(self.yaw)) * off
		from += right
		to += right
	end
	return self.ctx.Stage.Camera.look(from, to + Vector3.new(0, tall * 0.08 * (1 - self.near), 0), self.yaw),
		fov,
		focus
end

return Eye
