--[[
	Float: the balloon post. Four baskets tug at their ropes; whoever hops into one goes where the wind blows, once round the land. How high
	is how light she is: pour yourself small and you go up to the clouds, turn large and it groans, sinks and bursts.

	  Float.new(ctx, stick) -> float      stick() -> x, z of the thumb      float:Offer(at) -> offer | nil
	  float:Go()      float:Press()  she lets go      float:Step(dt, at, near)      float.trip    mine, or nil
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

local Float = {}
Float.__index = Float

function Float.new(ctx: any, stick: () -> (number, number)): any
	return setmetatable({
		ctx = ctx,
		stick = stick,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		stands = {}, -- [n] = the balloon that waits there
		flying = {}, -- [user] = the balloon over somebody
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
	if self.trip or self.asks or self.Mount:Busy() or self.Mount:Size() > P.most then
		return nil
	end
	for n in P.baskets do
		local place = self:_basket(n)
		local dx, dz = place.X - at.X, place.Z - at.Z
		if dx * dx + dz * dz < P.reach * P.reach and self:_there(n) then
			return {
				what = "balloon" .. n,
				icon = "jump",
				x = place.X,
				z = place.Z,
				y = place.Y + 6,
				up = 4,
				reach = P.reach + 10,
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
		return
	end
	local at = self.Mount:Place()
	self.trip = Balloon.new()
	self.at, self.speed, self.yaw = at.Position, Vector3.zero, select(2, at:ToOrientation())
	self.groans = 0
	self.Mount:Take("balloon")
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
			local eye = self.at + out * 74 + Vector3.new(0, 34, 0)
			return Camera.look(eye, self.at + Vector3.new(0, 12, 0)), 68, self.at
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
	local top = self.at + Vector3.new(0, HANGS, 0)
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
	local mine = self.flying[self.ctx.Player.UserId]
	if mine then
		self.ctx.World.Kit:Drop(mine)
		self.flying[self.ctx.Player.UserId] = nil
	end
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
	if over then
		self:_over(over)
	end
end

-- Over whoever hangs under it, wherever that is; it leans back against the way it goes.
function Float:_over_head(user: number, at: Vector3, speed: Vector3)
	local Kit = self.ctx.World.Kit
	local thing = self.flying[user]
	if not thing then
		thing = Kit:Put(
			"toon/balloon",
			CFrame.new(at + Vector3.new(0, HANGS, 0)),
			{ scale = P.scale, shadow = true }
		)
		self.flying[user] = thing
	end
	local lean = Vector3.new(speed.X, 0, speed.Z) * 0.004
	thing:PivotTo(
		CFrame.new(at + Vector3.new(0, HANGS + 0.8 * math.sin(self.time * 1.3 + user), 0))
			* CFrame.Angles(lean.Z, 0, -lean.X)
			* CFrame.Angles(0, self.time * 0.12 + user, 0)
	)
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
	local floats = if near or self.trip then self.ctx.Store:Get("global.Toon.floats") or {} else {}
	local mine = self.ctx.Player.UserId
	if self.trip then
		self:_over_head(mine, self.at, self.speed)
	end
	for user in self.flying do
		if user ~= mine and not floats["u" .. user] then
			self.ctx.World.Kit:Drop(self.flying[user])
			self.flying[user] = nil
		end
	end
	for name in floats do
		local user = tonumber(string.sub(name, 2)) :: number
		local seen = user ~= mine and self.Mount:Seen(user)
		if seen then
			self:_over_head(user, seen.at, seen.velocity)
		end
	end
end

return Float
