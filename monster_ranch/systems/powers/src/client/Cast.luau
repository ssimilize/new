--!native
--[[
	Cast: one cast while it is to be seen: the `s` that Shows.luau draws with. Shows says what each field is.

		local cast = Cast.new(world, told, old)       world = { hand, stage, height = fn(x, z) -> studs, spot = fn(key) -> x, z, high | nil,
		                                              eye = fn() -> Vector3, gaze = fn() -> Vector3, hills = fn(land) -> { Vector3 } }
		cast:Step(dt) -> boolean                      false = over
		cast:Adopt(told)                              the server's word to a cast that was shown before it answered
		cast:Stop()
	told = the topic Cast; told.ago = seconds it hangs already (who comes late sees only what still hangs).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local PowerRules = require(ReplicatedStorage.Systems.Powers.Rules)
local Shows = require(script.Parent.Shows)
local Wonders = require(script.Parent.Wonders)

local V, clamp, floor = Vector3.new, math.clamp, math.floor
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local Cast = {}
Cast.__index = Cast

local serial = 0

function Cast.new(world: any, told: any): any
	serial += 1
	local self = setmetatable({
		world = world,
		hand = world.hand,
		key = "c" .. serial .. "_",
		t = told.ago or 0,
		was = told.ago or -0.001,
		_pushes = {},
		_calm = (told.ago or 0) > 0,
	}, Cast)
	self:_read(told)
	return self
end

function Cast:_read(told: any)
	local world = self.world
	self.told, self.power, self.size, self.id = told, told.power, told.size, told.id
	self.last = told.last or PowerRules.hang(told.size, told.stuff)
	self.left = self.last - self.t
	self.reach = told.reach
	self.high = told.high or Big.SIZES[told.size + 1].studs
	self.from = V(told.x, world.height(told.x, told.z), told.z)
	self.to = V(told.tx, world.height(told.tx, told.tz), told.tz)
	local flat = V(told.tx - told.x, 0, told.tz - told.z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
	self.flat, self.aside = flat, V(-flat.Z, 0, flat.X)
	self.facing = CFrame.lookAlong(Vector3.zero, flat)
	self.mouth = self.from + flat * self.high * 0.55 + V(0, self.high * 0.62, 0)
	local colour = Shows.COLOURS[told.power]
	self.colour = colour
	self.light, self.deep = colour:Lerp(WHITE, 0.55), colour:Lerp(BLACK, 0.4)
	self.glow = told.glow or colour:Lerp(WHITE, 0.3)
	self.hits = {}
	for _, key in told.keys do
		local x, z, high = world.spot(key)
		if x then
			local share = PowerRules.share(told, x, z, told.land)
			-- Jelly's bounce lies outside the place; it comes last.
			table.insert(
				self.hits,
				{ key = key, at = V(x, world.height(x, z), z), high = high, share = share or 1 }
			)
		end
	end
	self.hills = world.hills(told.land)
end

function Cast:Adopt(told: any)
	local t = self.t
	self:_read(told)
	self.t, self.left = t, self.last - t
end

function Cast:On(x: number, z: number, up: number?): Vector3
	return V(x, self.world.height(x, z) + (up or 0), z)
end

function Cast:Along(studs: number, aside: number?, up: number?): Vector3
	local at = self.from + self.flat * studs + self.aside * (aside or 0)
	return self:On(at.X, at.Z, up)
end

function Cast:Ramp(a: number, b: number): number
	return clamp((self.t - a) / (b - a), 0, 1)
end

function Cast:Past(second: number): boolean
	return self.t >= second and self.was < second
end

function Cast:Every(seconds: number): boolean
	return floor(self.t / seconds) ~= floor(self.was / seconds)
end

function Cast:Burst(effect: string, at: Vector3, size: number?, colour: Color3?)
	self.world.stage.Fx:Burst(effect, at, { size = size or 1, colour = colour or self.colour })
end

function Cast:Shake(power: number)
	if not self.told.quiet then
		self.world.stage.Camera:Shake(power, self.from)
	end
end

function Cast:Jolt(power: number)
	if not self.told.quiet then
		self.world.stage.Ground:Jolt(self.from, power)
	end
end

function Cast:Flash(strength: number, colour: Color3?)
	-- Only for whoever stands in it.
	if (self.world.eye() - self.from).Magnitude < self.reach + 120 then
		self.world.stage.Fx:Flash(colour or self.light, 0.25, strength)
	end
end

-- The light of the land from `from` until `to` seconds: called every frame, it holds one push and lets it go.
function Cast:Sky(look: any, from: number, to: number)
	local name = if type(look) == "string" then look else "power." .. self.power
	local push = self._pushes[name]
	if not push then
		push = {}
		self._pushes[name] = push
	end
	if self.t >= from and self.t < to - 0.6 and not push.handle and not push.done then
		push.handle = self.world.stage.Light:Push(name, if type(look) == "string" then nil else look, 0.6)
	elseif self.t >= to - 0.6 and push.handle then
		push.handle:Release(1)
		push.handle, push.done = nil, true
	end
end

function Cast:Step(dt: number): boolean
	self.was, self.t = self.t, self.t + dt
	if self._calm then
		self._calm, self.was = false, self.t -- nothing that has passed bursts now
	end
	self.left = self.last - self.t
	if self.left <= 0 then
		self:Stop()
		return false
	end
	self.eye, self.gaze = self.world.eye(), self.world.gaze()
	-- Most wonders are all there is to be seen: a sun in a bubble beside the comet it came from would be two suns.
	local meet = self.told.meet
	if meet then
		Wonders.Draw(self, meet)
	end
	if not meet or Wonders.WITH[meet] then
		Shows[self.power](self)
	end
	if not meet then
		Shows.Linger(self)
	end
	return true
end

function Cast:Stop()
	for _, push in self._pushes do
		if push.handle then
			push.handle:Release(1)
			push.handle, push.done = nil, true
		end
	end
end

return Cast
