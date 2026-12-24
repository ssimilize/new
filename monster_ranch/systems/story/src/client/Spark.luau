--[[
	Spark: the small gold light on her shoulder. It has been there since the first minute and nobody says what it is. When she
	stands about and nothing happens it gets up, flies ahead a little towards the next thing worth seeing, waits there, and comes
	back. No arrow, no word: one can follow it, or not.

		local spark = Spark.new(ctx, parent)
		spark:Lead(x, z, y?) -> boolean      off it goes, y = up there and not over the ground; false = it is out already
		spark:Glow()                     it flares: somebody has seen it
		spark:Out() -> boolean           spark:At() -> Vector3
		spark:Step(dt, feet, tall)       spark:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local V = Vector3.new
local GOLD = Color3.fromRGB(255, 214, 92)
local UP, AWAY, WAITS, HOME = 0.7, 1.7, 1.5, 0.9 -- seconds: once around her, there, dancing on the spot, back
local FAR = 34 -- studs ahead of somebody on a horse; more for a larger body
local TAU = 2 * math.pi

local Spark = {}
Spark.__index = Spark

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Spark.new(ctx: any, parent: Instance): any
	local part = Instance.new("Part")
	part.Name = "Shoulder"
	part.Shape = Enum.PartType.Ball
	part.Material, part.Color = Enum.Material.Neon, GOLD
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow = false
	part.Size = Vector3.one * 0.2
	part.Parent = parent
	return setmetatable(
		{ ctx = ctx, part = part, flare = 0, time = 0, sits = Vector3.zero, clear = 0 },
		Spark
	)
end

-- It is THE LIGHT, as Big draws it everywhere; the ball of the part is seen only where Big has none to spare.
function Spark:_shine()
	local part = self.part
	local Big = self.ctx:Get("Big")
	if not self.light and self.clear < 1 and Big and Big.Glow then
		self.light = Big:Glow(part.Size.X)
	end
	local light = self.light
	if light then
		light:Put(part.Position, part.Size.X)
		light:Show(1 - self.clear)
	end
	part.Transparency = if light then 1 else self.clear
end

function Spark:At(): Vector3
	return self.part.Position
end

function Spark:Out(): boolean
	return self.way ~= nil
end

function Spark:Glow()
	self.flare = 1
	self.ctx.Stage.Fx:Burst("sparkle", self.part.Position, { size = 1 })
end

function Spark:Lead(x: number, z: number, y: number?): boolean
	if self.way or not self.there then
		return false
	end
	local Stage = self.ctx.Stage
	self.way = { x = x, z = z, y = y, t = 0 }
	self.tail =
		Stage.Fx:Trail(self.part, { width = 0.5 + self.tall * 0.05, life = 0.8, colour = GOLD, glow = 1 })
	Stage.Sound:Play("ready", { at = self.part.Position, pitch = 1.2, volume = 0.6 })
	return true
end

function Spark:_back()
	self.way = nil
	if self.tail then
		self.tail:Stop()
		self.tail = nil
	end
end

function Spark:_fly(dt: number, feet: Vector3)
	local way, tall = self.way, self.tall
	local was = way.t
	way.t += dt
	local t = way.t
	local dx, dz = way.x - feet.X, way.z - feet.Z
	local off = math.max(1, math.sqrt(dx * dx + dz * dz))
	local far = math.min(off, FAR + tall * 1.4)
	local x, z = feet.X + dx / off * far, feet.Z + dz / off * far
	local high = 5 + tall * 0.35
	local goal = V(x, way.y or math.max(Ground.Floor(x, z), 0) + high, z)
	-- Once around her head, so that one sees it get up; then ahead in a bow; there it dances; and home.
	local k = smooth(t / UP)
	local turn = t * TAU / (UP + 0.5)
	local ring = self.sits
		+ V(math.cos(turn) * (1.5 + tall * 0.12), 1 + tall * 0.06, math.sin(turn) * (1.5 + tall * 0.12))
	local out = smooth((t - UP) / AWAY)
	local at = self.sits:Lerp(ring, k):Lerp(goal, out) + V(0, math.sin(out * math.pi) * (4 + tall * 0.2), 0)
	local dance = smooth((t - UP - AWAY) / 0.3)
	at += V(0, math.abs(math.sin(t * 7)) * (1 + tall * 0.05) * dance, 0)
	at = at:Lerp(self.sits, smooth((t - UP - AWAY - WAITS) / HOME))
	self.part.Position = at
	self.clear = 0
	self.part.Size = Vector3.one * (0.6 + tall * 0.035) * (0.4 + 0.6 * k) * (1 + 0.15 * math.sin(t * 13))
	if was < UP + AWAY and t >= UP + AWAY then
		self.ctx.Stage.Fx:Burst("sparkle", at, { size = 1 + tall * 0.05 })
		self.ctx.Stage.Sound:Play("light", { at = at, count = 9 })
	end
	if t >= UP + AWAY + WAITS + HOME then
		self:_back()
	end
end

function Spark:Step(dt: number, feet: Vector3?, tall: number)
	self.time += dt
	self.tall = tall
	self.flare = math.max(0, self.flare - dt / 3.4)
	local character = self.ctx.Player.Character
	local shoulder = character
		and (
			character:FindFirstChild("RightUpperArm")
			or character:FindFirstChild("Right Arm")
			or character:FindFirstChild("HumanoidRootPart")
		)
	self.there = shoulder ~= nil and feet ~= nil
	if not self.there then
		self:_back()
		self.clear = 1
		self:_shine()
		return
	end
	local high = shoulder.Size.Y / 2 + 0.16 + 0.03 * math.sin(self.time * 2)
	self.sits = (shoulder.CFrame * CFrame.new(-shoulder.Size.X * 0.1, high, 0)).Position
	if self.way then
		self:_fly(dt, feet)
		self:_shine()
		return
	end
	self.part.Position = self.sits
	self.clear = 0
	self.part.Size = Vector3.one * (0.2 + 0.03 * math.sin(self.time * 1.4) + 0.6 * self.flare)
	self:_shine()
end

function Spark:Destroy()
	self:_back()
	if self.light then
		self.light:Stop()
		self.light = nil
	end
	self.part:Destroy()
end

return Spark
