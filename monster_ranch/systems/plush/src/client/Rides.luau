--[[
	Rides: what the land does with me while it has me: the kick of the toe and seven rounds in the washing machine. It moves the bodies and films;
	the server says when it begins, and puts me down.

	  Rides.kick(ctx, size, from: Vector3, ground) -> ride        ground(x, z) -> height
	  Rides.wash(ctx, wash = { shuts }, ground) -> ride
	  ride:Step(dt, now) -> boolean                                false = over
	  ride:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Kick = require(Shared.Kick)
local Wash = require(Shared.Wash)

local Rides = {}
Rides.__index = Rides

local function carry(self: any, body: CFrame, pose: string)
	local pet = self.Mount:Body()
	self.carry.body, self.carry.pose = body, pose
	self.carry.hero = pet and pet:Local("back") or body
	self.Mount:Carry(self.carry)
end

local function new(ctx: any, why: string, size: number): any
	local Mount = ctx:Get("Mount")
	Mount:Take(why)
	return setmetatable({
		ctx = ctx,
		Mount = Mount,
		why = why,
		size = size,
		t = 0,
		round = 0,
		carry = { hero = nil, pose = "ride", body = nil, studs = Big.SIZES[size + 1].studs },
	}, Rides)
end

function Rides.kick(ctx: any, size: number, from: Vector3, ground: (number, number) -> number): any
	local self = new(ctx, "kick", size)
	local kick = Kick.of(size)
	self.kick, self.from = kick, from
	if kick.hug then
		ctx.Stage.Fx:Burst("hearts", from + Vector3.new(0, self.carry.studs, 0), { size = 4 })
		ctx.Stage.Sound:Play("squeak", { at = from, pitch = 0.5 })
	else
		local x, z = Config.at(kick.x, kick.z)
		self.goal = Vector3.new(x, ground(x, z), z)
		ctx.Stage.Fx:Burst("land", from, { size = 1 + size })
		ctx.Stage.Sound:Play("whoosh", { at = from })
	end
	carry(self, CFrame.new(from), "ride")
	self.film = ctx.Stage.Camera:Take({
		name = "PlushKick",
		priority = 6,
		blend = 0.35,
		step = function()
			local at = self.carry.body.Position
			local back = if self.goal
				then (self.from - self.goal) * Vector3.new(1, 0, 1)
				else Vector3.xAxis * 60
			local tall = self.carry.studs
			local eye = at + back.Unit * (18 + tall * 2.2) + Vector3.new(0, 7 + tall, 0)
			return ctx.Stage.Camera.look(eye, at + Vector3.new(0, tall * 0.5, 0)), 74, at
		end,
	})
	return self
end

function Rides.wash(ctx: any, wash: any, size: number, ground: (number, number) -> number): any
	local self = new(ctx, "wash", size)
	local x, z = Config.at(Config.WASH.at.x, Config.WASH.at.z)
	local mx, mz = Config.at(Config.WASH.mouth.x, Config.WASH.mouth.z)
	self.wash = wash
	self.middle = Vector3.new(x, ground(x, z) + 70, z)
	self.front = (Vector3.new(mx, 0, mz) - Vector3.new(x, 0, z)).Unit
	self.turned = 0
	carry(self, CFrame.new(self.middle), "ride")
	self.film = ctx.Stage.Camera:Take({
		name = "PlushWash",
		priority = 6,
		blend = 0.6,
		step = function()
			-- Through the glass of the door, everything else turns.
			local eye = self.middle + self.front * 128 + Vector3.new(0, 4, 0)
			return ctx.Stage.Camera.look(eye, self.middle), 62, self.middle
		end,
	})
	return self
end

function Rides:Step(dt: number, now: number): boolean
	self.t += dt
	if self.kick then
		if self.kick.hug then
			local squeeze = math.sin(math.min(self.t / self.kick.seconds, 1) * math.pi)
			carry(
				self,
				CFrame.new(self.from) * CFrame.Angles(0, 0, math.sin(self.t * 5) * 0.05 * squeeze),
				"ride"
			)
			return self.t < self.kick.seconds
		end
		local share = math.min(self.t / self.kick.seconds, 1)
		local from, goal = self.from, self.goal
		local x, y, z, turn =
			Kick.at(self.size, from.X - Config.LAND.x, from.Y, from.Z - Config.LAND.z, goal.Y, share)
		local wx, wz = Config.at(x, z)
		local way = CFrame.lookAt(Vector3.new(from.X, 0, from.Z), Vector3.new(goal.X, 0, goal.Z)).Rotation
		-- Round her own middle, not her feet; without motion she flies upright.
		local half = CFrame.new(0, self.carry.studs / 2, 0)
		local Prefs = self.ctx.Prefs
		local spin = if Prefs and not Prefs.Motion() then 0 else -turn
		carry(self, CFrame.new(wx, y, wz) * way * half * CFrame.Angles(spin, 0, 0) * half:Inverse(), "ride")
		if share >= 1 and not self.down then
			self.down = true
			self.ctx.Stage.Fx:Burst("poof", goal, { size = 1 + self.size })
			self.ctx.Stage.Sound:Play("bounce", { at = goal, pitch = 1.3 - self.size * 0.2 })
		end
		-- Down there she waits for the word of the server, not longer than a second.
		return self.t < self.kick.seconds + 1
	end
	local phase, round, share = Wash.phase(self.wash, now)
	if phase == "over" then
		return false
	end
	local tall, turn = self.carry.studs, 0
	if phase == "turns" then
		if round ~= self.round then
			self.round = round
			self.ctx.Stage.Sound:Play("splash", { at = self.middle, pitch = 0.8 + round * 0.06 })
			self.ctx.Stage.Fx:Burst("bubbles", self.middle, { size = 5 })
		end
		turn = Wash.spin(round, share)
	end
	-- A large one fills the drum and only sways; the smaller, the higher the wall takes her.
	local reach = math.max(54 - tall * 0.55, 0)
	local lift = if phase == "turns" then math.sin(turn) * (1.5 - self.size * 0.35) else 0
	local side = self.front:Cross(Vector3.yAxis)
	local at = self.middle + side * math.sin(lift) * reach - Vector3.new(0, math.cos(lift) * reach, 0)
	if self.size == 3 then
		at = self.middle - Vector3.new(0, tall * 0.62, 0)
	end
	carry(self, CFrame.lookAlong(at, self.front) * CFrame.Angles(0, 0, lift * 0.8), "ride")
	return true
end

function Rides:Destroy()
	self.film:Release(0.6)
	self.Mount:Carry(nil)
	self.Mount:Give(self.why)
end

return Rides
