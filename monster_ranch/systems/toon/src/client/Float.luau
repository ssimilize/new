--[[
	Float: the balloon post. Four baskets tug at their ropes; whoever hops into one goes where the wind blows, once round the land. How high
	is how light she is: pour yourself small and you go up to the clouds, turn large and it groans, sinks and bursts. A house takes two, a
	hill all four: she holds them by their ropes until they are enough, hangs over the grass, and they burst one after the other.

	  Float.new(ctx, stick) -> float      stick() -> x, z of the thumb      float:Offer(at) -> offer | nil
	  float:Go()  one balloon more      float:Press()  she lets go      float:Step(dt, at, near)
	  float.trip    mine, or nil      float.held    so many I hold on the ground, or nil
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Toon
local Tells = require(script.Parent.Tells)
local Balloon = require(Shared.Balloon)
local Config = require(Shared.Config)

local P = Config.POST
local HANGS = P.floor * P.scale -- from the floor of the basket up to the middle of the balloon
local TAU = 2 * math.pi
local SPREAD = { { 0, 0 }, { 0.3, 0.12 }, { -0.24, 0.24 }, { 0.02, -0.3 } } -- over a large back, in her own height
local UPS = { 0, 6, -4, 10 }

local Float = {}
Float.__index = Float

function Float.new(ctx: any, stick: () -> (number, number)): any
	return setmetatable({
		ctx = ctx,
		stick = stick,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		stands = {}, -- [n] = the balloon that waits there
		flying = {}, -- [user] = the balloons over somebody
		held = nil :: number?,
		trip = nil :: any,
		asks = false,
		tells = Tells.new(ctx),
		time = 0,
	}, Float)
end

function Float:_basket(n: number): Vector3
	local basket = P.baskets[n]
	local x, z = P.x + basket[1], P.z + basket[2]
	return Vector3.new(x, self.Land:Height(x, z), z)
end

function Float:_there(n: number): boolean
	local empty = self.ctx.Store:Get("global.Toon.empty")
	return empty == nil or (empty[n] or 0) <= self.ctx:Now()
end

function Float:Offer(at: Vector3): any
	local size = self.Mount:Size()
	if self.trip or self.asks or self.Mount:Busy() or Balloon.lifts(size, self.held or 0) then
		return nil
	end
	local reach = P.reach + P.wide[size + 1]
	for n in P.baskets do
		local place = self:_basket(n)
		local dx, dz = place.X - at.X, place.Z - at.Z
		if dx * dx + dz * dz < reach * reach and self:_there(n) then
			return {
				what = "balloon" .. n,
				icon = "jump",
				x = place.X,
				z = place.Z,
				y = place.Y + 6,
				up = 4,
				reach = reach + 10,
				fn = function()
					self:Go()
				end,
			}
		end
	end
	return nil
end

function Float:Go()
	if self.trip or self.asks or self.Mount:Busy() then
		return
	end
	self.asks = true
	local ok, said = self.ctx.Net:Request("Float", { on = true })
	self.asks = false
	if not ok or not said.ok or self.Mount:Busy() then
		self.ctx.Stage.Sound:Play("nope")
		if ok and said.ok then -- it was given, and somebody else has her meanwhile: back with it, or the server lets her fly on
			self.ctx.Net:Request("Float", { on = false })
		end
		return
	end
	local at = self.Mount:Place()
	if not said.up then
		-- Not enough yet. They tug at her, and she hops: higher with every one.
		self.held, self.since = said.held, self.time
		self.ctx.Stage.Sound:Play("creak", { at = at.Position, pitch = 1.1 + 0.15 * said.held })
		self.ctx.Stage.Sound:Play("jump", { at = at.Position, pitch = 0.6 + 0.12 * said.held })
		self.Mount:Fling(14 + 9 * said.held)
		return
	end
	self.held = nil
	local trip = Balloon.new(said.held)
	self.trip = trip
	self.at, self.speed, self.yaw = at.Position, Vector3.zero, select(2, at:ToOrientation())
	self.groans = 0
	self.Mount:Take(
		"balloon",
		function() -- a fight, a hand: somebody else has her now, and the balloon goes on alone
			if self.trip == trip then
				self:_over(nil)
			end
		end
	)
	self.carry = { hero = nil, body = at, pose = "ride", studs = 1 }
	self.ctx.Stage.Sound:Play("creak", { at = self.at, pitch = 1.3 })
	self.ctx.Stage.Sound:Play("whoosh", { at = self.at, pitch = 0.7 })
	local Camera = self.ctx.Stage.Camera
	self.film = Camera:Take({
		name = "ToonBalloon",
		priority = 6,
		blend = 1.2,
		step = function()
			-- Behind and a little above, and slowly round her: one is up here to look.
			local a = self.yaw + 0.5 * math.sin(self.time / 14 * TAU)
			local out = Vector3.new(math.sin(a), 0, math.cos(a))
			local tall = self.carry.studs
			local k = math.max(1, tall / 34)
			local eye = self.at + out * 74 * k + Vector3.new(0, 34 * k, 0)
			return Camera.look(eye, self.at + Vector3.new(0, 12 + tall * 0.35, 0)), 68, self.at
		end,
	})
end

function Float:Press()
	if self.trip and self.trip.t > 1 then
		self:_over(nil)
	end
end

function Float:_over(why: string?)
	local Stage = self.ctx.Stage
	local top = self:_top(self.at, self.carry.studs, 1)
	self.trip = nil
	self.film:Release(0.7)
	self.carry.body = CFrame.new(self.at) * CFrame.Angles(0, self.yaw, 0)
	self.Mount:Give("balloon")
	if why == "bang" then
		Stage.Sound:Play("pop", { at = top, pitch = 0.6, volume = 1 })
		Stage.Sound:Play("bang", { at = top })
		Stage.Fx:Burst("confetti", top, { size = 9 })
		Stage.Fx:Burst("poof", top, { size = 7 })
		Stage.Camera:Shake(0.5, top)
	else
		Stage.Sound:Play("deflate", { at = top })
	end
	self:_drop(self.ctx.Player.UserId, 0)
	task.spawn(function()
		self.ctx.Net:Request("Float", { on = false })
	end)
end

function Float:_fly(dt: number)
	local size = self.Mount:Size()
	local sx, sz = self.stick()
	local at = self.at
	local Land = self.Land
	local ground = math.max(Land:Height(at.X, at.Z), Land:Water(at.X, at.Z))
	local vx, vy, vz, over = Balloon.step(self.trip, dt, at.X, at.Y, at.Z, size, sx, sz, ground)
	local soft = 1 - math.exp(-1.6 * dt)
	self.speed = self.speed:Lerp(Vector3.new(vx, vy, vz), soft)
	self.at = at + self.speed * dt
	self.at = Vector3.new(self.at.X, math.max(self.at.Y, ground), self.at.Z)
	if self.speed.X ^ 2 + self.speed.Z ^ 2 > 4 then
		local to = math.atan2(-self.speed.X, -self.speed.Z)
		self.yaw += ((to - self.yaw + math.pi) % TAU - math.pi) * soft
	end
	local swing = 0.05 * math.sin(self.time * 1.7)
	self.carry.studs = Big.SIZES[size + 1].studs
	self.carry.body = CFrame.new(self.at)
		* CFrame.Angles(0, self.yaw, 0)
		* CFrame.Angles(swing, 0, swing * 0.7)
	self.Mount:Carry(self.carry)
	local pet = self.Mount:Body()
	self.carry.hero = pet and pet:Local("back") or self.carry.body
	self.tells:Step(dt, self.carry.body)
	if size >= 2 and math.floor(self.trip.heavy) > self.groans then
		self.groans = math.floor(self.trip.heavy)
		self.ctx.Stage.Sound:Play("creak", { at = self.at, pitch = 0.8 - 0.06 * self.groans })
	elseif size < 2 then
		self.groans = 0
	end
	if over == "pop" then
		task.spawn(function()
			self.ctx.Net:Request("Float", { on = true, pop = true })
		end)
	elseif over then
		self:_over(over)
	end
end

-- The middle of her nth balloon: a small one sits in the basket, on a large one it stands on her head.
function Float:_top(at: Vector3, tall: number, n: number): Vector3
	local up = if tall > 12 then HANGS + tall * 0.86 else HANGS
	local wide = if tall > 12 then tall else 26
	return at + Vector3.new(SPREAD[n][1] * wide, up + (if n > 1 then UPS[n] else 0), SPREAD[n][2] * wide)
end

-- She has only `held` any more: the others are gone, and burst if they were seen.
function Float:_drop(user: number, held: number, burst: boolean?)
	local list = self.flying[user]
	if not list then
		return
	end
	local Stage = self.ctx.Stage
	for n = #list, held + 1, -1 do
		local at = list[n]:GetPivot().Position
		self.ctx.World.Kit:Drop(list[n])
		list[n] = nil
		if burst then
			Stage.Sound:Play("pop", { at = at, pitch = 0.6 + 0.08 * n, volume = 1 })
			Stage.Fx:Burst("confetti", at, { size = 8 })
			Stage.Fx:Burst("poof", at, { size = 6 })
			Stage.Camera:Shake(0.3, at)
		end
	end
	if held == 0 then
		self.flying[user] = nil
	end
end

-- Over whoever hangs under them, wherever that is; they lean back against the way they go.
function Float:_over_head(user: number, at: Vector3, speed: Vector3, tall: number, held: number)
	local Kit = self.ctx.World.Kit
	local list = self.flying[user]
	if not list then
		list = {}
		self.flying[user] = list
	end
	held = math.min(held, #SPREAD)
	if #list > held then
		self:_drop(user, held, true)
	end
	local lean = Vector3.new(speed.X, 0, speed.Z) * 0.004
	for n = 1, held do
		local place = self:_top(at, tall, n)
			+ Vector3.new(0, 0.8 * math.sin(self.time * 1.3 + user + n * 2.1), 0)
		local cframe = CFrame.new(place)
			* CFrame.Angles(lean.Z, 0, -lean.X)
			* CFrame.Angles(0, self.time * 0.12 + user + n, 0)
		if list[n] then
			list[n]:PivotTo(cframe)
		else
			list[n] = Kit:Put("toon/balloon", cframe, { scale = P.scale, shadow = true })
		end
	end
end

-- I hold some, and they are too few. They wait for me until I am light enough, or until the server has let them go.
function Float:_holds()
	local one = self.ctx.Store:Get("global.Toon.floats.u" .. self.ctx.Player.UserId)
	local at = self.Mount:Place().Position
	if not one and self.time - self.since > 1.5 then
		self.held = nil
		self:_drop(self.ctx.Player.UserId, 0)
		self.ctx.Stage.Sound:Play("deflate", { at = at + Vector3.new(0, HANGS, 0) })
		return
	end
	local seen = self.Mount:Seen(self.ctx.Player.UserId)
	self:_over_head(
		self.ctx.Player.UserId,
		at,
		seen and seen.velocity or Vector3.zero,
		Big.SIZES[self.Mount:Size() + 1].studs,
		self.held
	)
	if
		Balloon.lifts(self.Mount:Size(), self.held)
		and not self.asks
		and not self.Mount:Busy()
		and self.time > (self.again or 0)
	then
		self.again = self.time + 1
		task.spawn(function()
			self:Go()
		end)
	end
end

function Float:_stands(near: boolean)
	local Kit = self.ctx.World.Kit
	for n in P.baskets do
		local thing = self.stands[n]
		local there = near and self:_there(n)
		if there then
			local place = self:_basket(n)
			local up = HANGS + 0.7 + 0.7 * math.sin(self.time * 1.1 + n * 1.9)
			local at = CFrame.new(place + Vector3.new(0, up, 0))
				* CFrame.Angles(
					0.03 * math.sin(self.time * 0.9 + n),
					n * 1.3,
					0.04 * math.sin(self.time * 0.7 + n * 2)
				)
			if not thing then
				self.stands[n] = Kit:Put("toon/balloon", at, { scale = P.scale, shadow = true })
				if self.settled then
					self.ctx.Stage.Fx:Burst("poof", place + Vector3.new(0, HANGS, 0), { size = 5 })
				end
			else
				thing:PivotTo(at)
			end
		elseif thing then
			Kit:Drop(thing)
			self.stands[n] = nil
		end
	end
	self.settled = near
end

function Float:Step(dt: number, at: Vector3, near: boolean)
	self.time += dt
	if self.trip then
		self:_fly(dt)
	end
	self:_stands((at - Vector3.new(P.x, at.Y, P.z)).Magnitude < 800)
	local floats = if near
			or self.trip
			or self.held
		then self.ctx.Store:Get("global.Toon.floats") or {}
		else {}
	local mine = self.ctx.Player.UserId
	if self.trip then
		self:_over_head(mine, self.at, self.speed, self.carry.studs, self.trip.held)
	elseif self.held then
		self:_holds()
	end
	for user in self.flying do
		if user ~= mine and not floats["u" .. user] then
			self:_drop(user, 0)
		end
	end
	for name, one in floats do
		local user = tonumber(string.sub(name, 2)) :: number
		local seen = user ~= mine and self.Mount:Seen(user)
		if seen then
			self:_over_head(user, seen.at, seen.velocity, seen.tall, one.held or 1)
		end
	end
end

return Float
