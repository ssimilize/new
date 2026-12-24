--[[
	Ears: what one sees of whoever is asleep in a cloud (WAYS 30): two ears of the cloud's own wool that fly after it and twitch, and under it on
	the meadow a shadow with a tail and four feet that trots along. Who it is stands nowhere here.

		local ears = Ears.new(ctx, puff, land)
		ears:Step(dt, see)      see = { eye, speed, way, ground = fn(x, z) -> y, held, waits, tickled = 0..1 }     after puff:Step
		ears:Destroy()
]]

local Puff = require(script.Parent.Puff)

local Ears = {}
Ears.__index = Ears

local UP = Vector3.new(0, 1, 0)
local BODY = { toon = "toon", plush = "plush", jelly = "jelly" }
local FAR = 800 -- studs from the camera: further off nobody looks at a shadow
local GREY = 0.42 -- how much of the meadow is seen through it
local HIPS = { { -14, 0 }, { -8, math.pi }, { 9, math.pi }, { 15, 0 } } -- along her, and when in the step: a trot goes crosswise
local HIP = -7.4

local sin, exp, clamp, max, abs = math.sin, math.exp, math.clamp, math.max, math.abs

function Ears.new(ctx: any, puff: any, land: string): any
	local body = BODY[land] or "toon"
	local self = setmetatable({
		ctx = ctx,
		puff = puff,
		ears = {},
		shade = {},
		t = 0,
		pace = 0,
		lean = Vector3.zero,
		side = 1, -- which long side of the shadow is up, as one sees it
		seen = nil,
		way = Vector3.xAxis,
		down = 0, -- 0 it trots, 1 it lies
	}, Ears)
	for n = 1, 2 do
		self.ears[n] = {
			wool = Puff.Thing(ctx, body .. "/sky_ear"),
			pink = Puff.Thing(ctx, "toon/sky_ear_in"),
		}
	end
	self.shade[1] = Puff.Thing(ctx, "toon/sky_shadow")
	for n = 1, 4 do
		self.shade[n + 1] = Puff.Thing(ctx, "toon/sky_foot")
	end
	return self
end

function Ears:_ears(dt: number, see: any)
	local puff, t = self.puff, self.t
	local frame, scale = puff.frame, puff.scale
	if not frame then
		return
	end
	-- They are wool, too: they come after.
	local want = if see.speed > 1 then -see.way * clamp(see.speed / 60, 0.25, 0.9) else Vector3.zero
	self.lean = self.lean:Lerp(want, 1 - exp(-6 * dt))
	local lean = frame:VectorToObjectSpace(self.lean)
	for n, ear in self.ears do
		local side = if n == 1 then -1 else 1
		-- Asleep: now and then one of them flicks twice, never both.
		local beat = (t / 3.2 + n * 0.5) % 1
		local flick = if beat < 0.09 then sin(beat / 0.09 * math.pi * 2) ^ 2 * 0.5 else 0
		local tickle = sin(t * 26 + n) * 0.22 * see.tickled
		local open = 0.26 + self.down * 0.5 + sin(t * 1.6 + n) * 0.04 - (if see.held then 0.16 else 0)
		local at = frame
			* CFrame.new(Vector3.new(side * 13, 16.5, 1) * scale)
			* CFrame.Angles(lean.Z + tickle, 0, -side * (open + flick) - lean.X)
		local tall = scale * Vector3.new(1, if see.held then 1.12 else 1, 1)
		Puff.Set(ear.wool, at, tall)
		Puff.Set(ear.pink, at, tall)
		if ear.wool.colour ~= puff.top then
			ear.wool.colour = puff.top
			for _, row in ear.wool.parts do
				row.part.Color = puff.top
			end
		end
	end
end

function Ears:_show(on: boolean)
	if self.seen == on then
		return
	end
	self.seen = on
	for _, one in self.shade do
		for _, row in one.parts do
			row.part.Transparency = if on then GREY else 1
		end
	end
end

function Ears:_shadow(dt: number, see: any)
	local at = self.puff.at
	local on = at ~= nil and (at - see.eye).Magnitude < FAR
	self:_show(on)
	if not on then
		return
	end
	local x, z = at.X, at.Z
	if see.way.Magnitude > 0.1 then
		self.way = self.way:Lerp(see.way, 1 - exp(-3 * dt))
	end
	local way = if self.way.Magnitude > 0.1 then self.way.Unit else Vector3.xAxis
	-- It lies on the slope that is there.
	local a, b, c, d =
		see.ground(x + 14, z), see.ground(x - 14, z), see.ground(x, z + 14), see.ground(x, z - 14)
	local normal = Vector3.new(b - a, 28, d - c).Unit
	local y = max(see.ground(x, z), (a + b) / 2, (c + d) / 2) + 0.7
	-- Its back is away from whoever looks, or it would stand on its head for her.
	local from = Vector3.new(x - see.eye.X, 0, z - see.eye.Z)
	local across = UP:Cross(way)
	local over = across:Dot(if from.Magnitude > 1 then from.Unit else across)
	if over * self.side < -0.25 then
		self.side = -self.side
	end
	local right = (way - normal * way:Dot(normal)).Unit
	local out = right:Cross(normal) * -self.side
	if out:Dot(across * self.side) < 0 then
		out = -out
	end
	self.down += ((if see.waits and not see.held then 1 else 0) - self.down) * (1 - exp(-3 * dt))
	local trot = 1 - self.down
	self.pace += dt * (if see.held then 17 elseif see.speed > 1 then 15 else 6.5)
	local bob = abs(sin(self.pace)) * 1.6 * trot
	local flat = CFrame.fromMatrix(Vector3.new(x, y, z), right, out, right:Cross(out))
	local breath = 1 + sin(self.t * 1.6) * 0.03 * self.down
	Puff.Set(self.shade[1], flat * CFrame.new(0, bob - 5 * self.down, 0), Vector3.new(1, breath, 1))
	for n, hip in HIPS do
		local swing = sin(self.pace + hip[2]) * 0.62 * trot + self.down * (if hip[1] < 0 then 1.25 else 1.35)
		Puff.Set(
			self.shade[n + 1],
			flat * CFrame.new(hip[1], HIP + bob - 5 * self.down, 0) * CFrame.Angles(0, 0, swing),
			Vector3.one
		)
	end
end

function Ears:Step(dt: number, see: any)
	self.t += dt
	self:_ears(dt, see)
	self:_shadow(dt, see)
end

function Ears:Destroy()
	for _, ear in self.ears do
		Puff.Drop(self.ctx, ear.wool)
		Puff.Drop(self.ctx, ear.pink)
	end
	for _, one in self.shade do
		Puff.Drop(self.ctx, one)
	end
end

return Ears
