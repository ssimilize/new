--[[
	Top: what is on her head, over the clouds: a slide down each ear, clouds that throw one on to the next, a shoal of stars to fish, and a sky with stars
	by day. Everything stands in the numbers of her head (Ride), which carries whoever is on it (Mount:Frames "warm_head").

		local top = Top.new(ctx, place)
		top:Step(see, now, dt)       top:Caught(fact)       top:Catch()  the star that swims past me now       top:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Warm.Config)
local Ride = require(ReplicatedStorage.Systems.Warm.Ride) :: any
local Sizes = require(ReplicatedStorage.Content.Big)
local Toss = require(ReplicatedStorage.Systems.Hills.Toss) :: any

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, clamp, exp, sqrt = math.sin, math.clamp, math.exp, math.sqrt
local FLAT = V(1, 0, 1)
local NAMES = { "warm/step", "warm/fish", "warm/tuft", "warm/curl" }
local UP = 1.1 -- seconds from the tuft to the tip of the ear
local WHITE = Color3.new(1, 1, 1)
local SKY = {
	stars = 1,
	wash = 0.86,
	top = Color3.fromRGB(33, 30, 104),
	high = Color3.fromRGB(86, 64, 168),
	low = Color3.fromRGB(255, 150, 190),
	ground = Color3.fromRGB(255, 196, 206),
	air = Color3.fromRGB(196, 150, 214),
	bright = 2.2,
	exposure = 0.05,
	sunGlow = 0.8,
	bloom = 0.6,
}
-- Fur that stands up on her crown: so one feels how large she is. x, z in units of her body, how large, turn.
local LOCKS = {
	{ -15, 6, 0.5, 0.4 },
	{ 14, 8, 0.45, -0.5 },
	{ -6, -14, 0.5, 2 },
	{ 8, -15, 0.42, 3.6 },
	{ 3, 12, 0.36, 0.1 },
	{ -19, -6, 0.4, 1.3 },
	{ 19, -5, 0.44, -1.2 },
}

local Top = {}
Top.__index = Top

function Top.new(ctx: any, place: any): any
	local self = setmetatable(
		{ ctx = ctx, place = place, clouds = {}, stars = {}, tufts = {}, locks = {}, rest = 0, ride = nil },
		Top
	)
	self.light = ctx.Stage.Light:Push("warm_sky", SKY, 2.5)
	return self
end

function Top:_make(): boolean
	if self.made then
		return true
	elseif not self.ctx.World.Kit:Expect(NAMES) then
		return false
	end
	self.made = true
	local Kit = self.ctx.World.Kit
	local fur = self.place.kitten.pieces.head.colour or WHITE
	for i, c in Ride.CLOUDS do
		self.clouds[i] = {
			thing = Kit:Put("warm/step", C(), { scale = c[4] / 4.7, shadow = false }),
			c = c,
			dip = 0,
			speed = 0,
		}
	end
	for k = 1, Ride.STARS do
		local kind = (k - 1) % 3
		self.stars[k] = {
			thing = Kit:Put("warm/fish", C(), { scale = ({ 3.2, 5.4, 9 })[kind + 1], shadow = false }),
			kind = kind,
		}
	end
	for i, one in Ride.TUFTS do
		self.tufts[i] = {
			thing = Kit:Put("warm/tuft", C(), { scale = 4.6, colour = fur, shadow = false }),
			at = one,
			wob = 0,
		}
	end
	for i, one in LOCKS do
		local y = Ride.back(one[1] * Ride.S, one[2] * Ride.S) or 0
		self.locks[i] = {
			thing = Kit:Put("warm/curl", C(), { scale = Ride.S * one[3], colour = fur, shadow = false }),
			at = C(one[1] * Ride.S, y, one[2] * Ride.S) * A(0, one[4], 0),
		}
	end
	-- her ears are there, not only to look at
	return true
end

function Top:Caught(fact: any)
	local star = self.stars[fact.k]
	if not star then
		return
	end
	star.fly = { user = fact.user, t = 0, from = star.thing:GetPivot().Position }
end

-- The star I can reach now: the largest, then the nearest. Only its own size decides who has to be big: they swim further out.
function Top:_within(now: number): (number?, Vector3?)
	local me = self.mine
	if not me or self.ctx:Get("Mount"):Busy() then
		return nil
	end
	local reach = Config.TAIL[self.ctx:Get("Mount"):Size() + 1]
	local best, score, where = nil, -1, nil
	local caught = self.ctx.Store:Get("global.Warm.caught") or {}
	for k = 1, Ride.STARS do
		local x, y, z, kind = Ride.star(k, now)
		local far = (V(x, y, z) - me).Magnitude
		local s = kind * 10 + 5 - far / reach * 5
		if far < reach and s > score and now >= (caught["s" .. k] or 0) and not self.stars[k].fly then
			best, score, where = k, s, V(x, y, z)
		end
	end
	return best, where
end

function Top:Catch()
	local ctx, k = self.ctx, self.reach
	if not k then
		return
	end
	ctx.Stage.Sound:Play("whoosh", { pitch = 1.3 })
	ctx.Stage.Buzz("medium")
	local body = ctx:Get("Mount"):Body()
	if body then
		pcall(function()
			body:Do("jump")
		end)
	end
	self:Caught({ user = ctx.Player.UserId, k = k })
	self.reach = nil
	task.spawn(function()
		if not ctx.Net:Request("Catch", { k = k }) then
			local star = self.stars[k]
			if star then
				star.fly = nil
			end
		end
	end)
end

function Top:_offer(now: number)
	local Hud = self.ctx:Get("Hud")
	local k = self:_within(now)
	self.reach = k
	local want = k ~= nil
	if Hud and want ~= self.offered then
		self.offered = want
		if self.unoffer then
			self.unoffer()
			self.unoffer = nil
		end
		if want then
			self.unoffer = Hud:Offer("warm_star", {
				icon = "star",
				at = function()
					local star = self.reach and self.stars[self.reach]
					return star and star.thing:GetPivot().Position or nil
				end,
				reach = 120,
				order = 6,
				fn = function()
					self:Catch()
				end,
			})
		end
	end
end

-- ─── Clouds and ears ────────────────────────────────────────────────────────────────

function Top:_hop(head: CFrame, me: Vector3, dt: number)
	local Mount = self.ctx:Get("Mount")
	self.rest -= dt
	if Mount:Busy() or self.rest > 0 then
		return
	end
	for i, one in self.clouds do
		local c = one.c
		local dx, dz = me.X - c[1], me.Z - c[3]
		if
			dx * dx + dz * dz < c[4] * c[4]
			and math.abs(me.Y - (Ride.back(me.X, me.Z) or -999)) < 1
			and me.Y < c[2] + 9
		then
			-- on to where she looks: another cloud, or the crown
			local face = head:VectorToObjectSpace(Mount:Place().LookVector) * FLAT
			local goals = { V(0, Ride.back(0, 0) or 0, 0) }
			for j, other in self.clouds do
				if j ~= i then
					table.insert(goals, V(other.c[1], other.c[2] + 4, other.c[3]))
				end
			end
			local best, score = goals[1], -math.huge
			for _, goal in goals do
				local way = (goal - me) * FLAT
				local far = way.Magnitude
				if far > 20 and far < 190 and goal.Y - me.Y < 85 then
					local s = way.Unit:Dot(face) * 1.6 - far / 220
					if s > score then
						best, score = goal, s
					end
				end
			end
			local up = best.Y - me.Y
			local vy = clamp(sqrt(2 * 150 * (math.max(up, 0) + 24)), 80, 168)
			local vx, vz = Toss(Mount:Size(), best.X - me.X, best.Z - me.Z, up, vy, 150)
			local seen = Mount:Seen(self.ctx.Player.UserId)
			-- her numbers turn with her head, those of Fling are the ones of the world
			local throw = head:VectorToWorldSpace(V(vx, 0, vz))
				- (if seen then seen.velocity else Vector3.zero)
			Mount:Fling(vy, throw.X, throw.Z)
			one.speed -= 60
			self.rest = 0.5
			local at = head * me
			self.ctx.Stage.Sound:Play("bounce", { at = at, pitch = 1.1 - 0.12 * Mount:Size() })
			self.ctx.Stage.Fx:Burst("poof", at, { size = 3 + Mount:Size() * 2 })
			return
		end
	end
	for i, one in self.tufts do
		if (me - V(one.at.x, one.at.y, one.at.z)).Magnitude < Ride.TUFT + self.place:_tall() * 0.4 then
			if Mount:Take("warm_slide") then
				one.wob = 1
				self.ride = { side = one.at.side, t = 0, from = me, tuft = i }
				self.ctx.Stage.Sound:Play("boing", {})
				self.ctx.Stage.Sound:Play("launch", { volume = 0.6 })
			end
			return
		end
	end
end

function Top:_slide(head: CFrame, dt: number)
	local ride = self.ride
	local Mount = self.ctx:Get("Mount")
	if Mount:Busy() ~= "warm_slide" then -- a hand of the server has her
		self:_off()
		return
	end
	ride.t += dt
	local tx, ty, tz = Ride.slide(ride.side, 0)
	local at, ahead
	if ride.t < UP then
		local u = ride.t / UP
		local to = V(tx, ty, tz)
		local flat = ride.from:Lerp(to, u)
		at = V(flat.X, ride.from.Y + (ty - ride.from.Y) * u + 46 * 4 * u * (1 - u) * 0.5, flat.Z)
		ahead = to - ride.from
	else
		local u = clamp((ride.t - UP) / Ride.SLIDE, 0, 1)
		local s = 0.32 * u + 0.68 * u * u -- faster and faster
		local x, y, z = Ride.slide(ride.side, s)
		local nx, ny, nz = Ride.slide(ride.side, math.min(1, s + 0.02))
		at, ahead = V(x, y, z), V(nx, ny, nz) - V(x, y, z)
		if u >= 1 then
			self:_off()
			local off = head:VectorToWorldSpace(V(ride.side * 5, 0, 3)) -- the first cloud is under her
			Mount:Fling(24, off.X, off.Z)
			self.ctx.Stage.Sound:Play("cheer", { volume = 0.6 })
			return
		end
		if not ride.whee then
			ride.whee = true
			self.ctx.Stage.Sound:Play("giggle", { pitch = 1.1 })
			self.wind = self.ctx.Stage.Sound:Loop("wind", { volume = 0.1 })
		end
		if self.wind then
			self.wind:Set(0.1 + 0.6 * u, 0.8 + 0.6 * u)
		end
	end
	local flat = ahead * FLAT
	local world = head * at
	local look = head:VectorToWorldSpace(if flat.Magnitude > 0.01 then ahead.Unit else V(0, 0, 1))
	look = V(look.X, clamp(look.Y, -0.8, 0.5), look.Z)
	local frame = CFrame.lookAt(world, world + look)
	ride.at, ride.look = frame, look
	local body = Mount:Body()
	local studs = Sizes.SIZES[Mount:Size() + 1].studs
	if body then
		Mount:Carry({
			body = frame,
			hero = frame * body:Local("back"),
			pose = if ride.t < UP then "ride" else "cheer",
			studs = studs,
		})
	else
		Mount:Carry({ hero = frame, pose = "sit" })
	end
	if not self.eye then
		self.eye = self.ctx.Stage.Camera:Take({
			name = "WarmSlide",
			priority = 14,
			blend = 0.5,
			step = function(step: number)
				local r = self.ride or ride
				local tall = self.place:_tall()
				local way = r.look
				self.way = if self.way then self.way:Lerp(way, 1 - exp(-3.2 * step)) else way
				local eye = r.at.Position - self.way * (tall * 2 + 9) + V(0, tall * 0.9 + 4.5, 0)
				return CFrame.lookAt(eye, r.at.Position + self.way * 14 + V(0, tall * 0.4, 0)), 82
			end,
			subject = function()
				return (self.ride or ride).at.Position, self.place:_tall()
			end,
			through = function()
				return true
			end,
		})
	end
end

function Top:_off()
	self.ride, self.way = nil, nil
	if self.wind then
		self.wind:Stop(0.4)
		self.wind = nil
	end
	if self.eye then
		self.eye:Release(0.7)
		self.eye = nil
	end
	self.ctx:Get("Mount"):Give("warm_slide")
	self.rest = 0.6
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Top:Step(see: any, now: number, dt: number)
	if not self:_make() then
		return
	end
	local ctx = self.ctx
	local head = Ride.head(see, now, self.place:Ground())
	local out = if see.phase == "down" then clamp((now - see.since - 1) / 2.5, 0, 1) else 0
	for i, one in self.clouds do
		one.speed += (-one.dip * 90 - one.speed * 6) * math.min(dt, 0.05)
		one.dip = clamp(one.dip + one.speed * math.min(dt, 0.05), -6, 5)
		local c = one.c
		one.thing:PivotTo(
			head
				* C(c[1] * (1 + out), c[2] + one.dip + 5 + 0.3 * sin(now * 0.7 + i), c[3] * (1 + out))
				* A(0, i * 1.7, 0)
		)
	end
	for i, one in self.tufts do
		one.wob *= exp(-3 * dt)
		one.thing:PivotTo(
			head
				* C(one.at.x, one.at.y, one.at.z)
				* A(0.25 * one.wob * sin(now * 24), i, 0.06 * sin(now * 2 + i))
		)
	end
	for i, one in self.locks do
		one.thing:PivotTo(head * one.at * A(0.05 * sin(now * 1.2 + i), 0, 0.05 * sin(now * 0.9 + i * 2)))
	end
	-- the shoal
	local caught = ctx.Store:Get("global.Warm.caught") or {}
	for k, star in self.stars do
		local x, y, z = Ride.star(k, now)
		local nx, ny, nz = Ride.star(k, now + 0.25)
		local at = head * V(x, y, z)
		local fly = star.fly
		if fly then
			fly.t += dt / 0.7
			local seen = ctx:Get("Mount"):Seen(fly.user)
			local to = if seen then seen.at + V(0, seen.tall, 0) else fly.from
			local p = fly.from:Lerp(to, fly.t) + V(0, 14 * 4 * fly.t * (1 - fly.t), 0)
			star.thing:PivotTo(C(p) * A(now * 9, now * 7, 0))
			if fly.t >= 1 then
				star.fly = nil
				star.gone = now + 1 -- until the server has said so, too
				ctx.Stage.Fx:Burst("stars", to, { size = 1.5 + star.kind * 1.4 })
				ctx.Stage.Sound:Play("star", { at = to })
				ctx.Stage.Sound:Note(4 + star.kind * 3, { volume = 0.8 })
			end
		elseif now < (caught["s" .. k] or 0) or now < (star.gone or 0) then
			star.thing:PivotTo(C(0, -4000, 0))
		else
			-- it swims on, but its face is for whoever stands on her crown: an edge is no star
			local swim, inward = V(nx - x, ny - y, nz - z), V(-x, 30 - y, -z)
			local way = head:VectorToWorldSpace(swim.Unit * 0.7 + inward.Unit)
			local wave = 0.35 * sin(now * 5 + k)
			local near = k == self.reach
			star.thing:PivotTo(
				CFrame.lookAt(at, at - way)
					* A(-0.25, wave, 0.15 * sin(now * 3 + k))
					* C(0, if near then 1.2 * sin(now * 14) else 0, 0)
			)
		end
	end
	local Mount = ctx:Get("Mount")
	local mine = Mount:Place()
	self.mine = nil
	if mine then
		local me = head:PointToObjectSpace(mine.Position)
		local room = Ride.ROOM
		if
			math.abs(me.X) < room.half
			and math.abs(me.Z) < room.half
			and me.Y > room.low
			and me.Y < room.high
		then
			self.mine = me
			if self.ride then
				self:_slide(head, dt)
			elseif see.phase == "up" then
				self:_hop(head, me, dt)
			end
		end
	end
	self:_offer(now)
end

function Top:Destroy()
	self.light:Release(1.5)
	if self.ride then
		self:_off()
	end
	if self.unoffer then
		self.unoffer()
		self.unoffer = nil
	end
	local Kit = self.ctx.World.Kit
	for _, list in { self.clouds, self.stars, self.tufts, self.locks } do
		for _, one in list do
			Kit:Drop(one.thing)
		end
	end
end

return Top
