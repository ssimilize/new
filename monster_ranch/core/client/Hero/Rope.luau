--!native
--[[
	Rope: the light between her hands and a thing, and the light she holds. A few beams and a ball, made when they are needed for
	the first time, unseen when nobody pulls.

		local rope = Rope.new(folder)
		rope:Set(points | nil, strength, ball | nil, radius, k, dt)     every step; points in the world, the thing first
		rope:Destroy()
]]

local Rope = {}
Rope.__index = Rope

local GOLD, HOT = Color3.fromRGB(255, 196, 46), Color3.fromRGB(255, 244, 196)
local MOST = 4 -- points
local AWAY = CFrame.new(0, -4000, 0)

function Rope.new(folder: Instance): any
	return setmetatable({ folder = folder, strength = 0, on = false }, Rope)
end

local function beam(
	self: any,
	a: Attachment,
	b: Attachment,
	colour: Color3,
	clear: number,
	order: number
): Beam
	local one = Instance.new("Beam")
	one.Attachment0, one.Attachment1 = a, b
	one.FaceCamera = true
	one.Color = ColorSequence.new(colour)
	one.Transparency = NumberSequence.new(clear)
	one.LightEmission, one.LightInfluence = 1, 0
	one.Segments = 8
	one.ZOffset = order
	one.Enabled = false
	one.Parent = self.part
	return one
end

function Rope:_make()
	local part = Instance.new("Part")
	part.Name = "RopeOfLight"
	part.Size = Vector3.one * 0.05
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	self.part = part
	self.ends, self.beams = {}, {}
	for i = 1, MOST do
		local at = Instance.new("Attachment")
		at.Parent = part
		self.ends[i] = at
	end
	for i = 1, MOST - 1 do
		local a, b = self.ends[i], self.ends[i + 1]
		self.beams[i] = { beam(self, a, b, GOLD, 0.62, 0), beam(self, a, b, HOT, 0.05, 0.1) }
	end
	local ball = Instance.new("Part")
	ball.Name = "LightInHand"
	ball.Shape = Enum.PartType.Ball
	ball.Material = Enum.Material.Neon
	ball.Color = GOLD
	ball.Size = Vector3.one * 0.05
	ball.CFrame = AWAY
	ball.Anchored = true
	ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.CastShadow = false, false, false, false
	local shine = Instance.new("PointLight")
	shine.Color = GOLD
	shine.Brightness, shine.Range = 0, 6
	shine.Shadows = false
	shine.Parent = ball
	self.ball, self.shine = ball, shine
	part.Parent, ball.Parent = self.folder, self.folder
end

function Rope:Set(
	points: { Vector3 }?,
	strength: number,
	ball: Vector3?,
	radius: number,
	k: number,
	dt: number
)
	local goal = if points then strength else 0
	self.strength += (goal - self.strength) * (1 - math.exp(-dt * (if goal > 0 then 24 else 16)))
	local much = self.strength
	local on = much > 0.03
	local held = ball ~= nil and radius > 0.02 * k
	if not on and not held and not self.on then
		return
	elseif not self.part then
		self:_make()
	end
	self.on = on or held
	if points then
		self.count = math.min(#points, MOST)
		for i = 1, self.count do
			self.ends[i].WorldPosition = points[i]
		end
	end
	for i, pair in self.beams do
		local seen = on and i < (self.count or 0)
		for n, one in pair do
			one.Enabled = seen
			if seen then
				-- thin where it comes out of the thing, thick in her hands, and it ends in nothing
				local wide = (if n == 1 then 0.42 else 0.13) * k * math.sqrt(much)
				one.Width0 = if i == 1 then wide * 0.7 else wide
				one.Width1 = if i == self.count - 1 and i > 1 then 0 else wide
			end
		end
	end
	if held then
		self.ball.CFrame = CFrame.new(ball :: Vector3)
		self.ball.Size = Vector3.one * (radius * 2)
		self.shine.Range, self.shine.Brightness = math.min(60, 9 * k + radius * 6), 1.6
		self.balls = true
	elseif self.balls then
		self.balls = false
		self.ball.CFrame = AWAY
		self.shine.Brightness = 0
	end
end

function Rope:Destroy()
	if self.part then
		self.part:Destroy()
		self.ball:Destroy()
		self.part = nil
		self.on = false
	end
end

return Rope
