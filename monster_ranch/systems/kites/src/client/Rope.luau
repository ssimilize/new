--!strict
--[[
	Rope: one line in the air: it hangs through when nothing pulls and is straight when something does. Three beams in one part: the rope, a lighter
	strand in it, and a dark edge, so that one sees it before every sky.

	  Rope.new(folder, colour, wide?) -> rope      rope:Set(a, b, slack, strain?)     slack: studs its middle hangs; strain 0..1: red and trembling
	  rope:Show(on)      rope:Destroy()
]]
local INK, HOT, LIGHT = Color3.fromRGB(74, 43, 60), Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 255, 255)
local Rope = {}
Rope.__index = Rope

local function beam(part: Instance, a: Attachment, b: Attachment, colour: Color3, order: number): Beam
	local one = Instance.new("Beam")
	one.Attachment0, one.Attachment1 = a, b
	one.FaceCamera, one.Segments = true, 14
	one.LightInfluence, one.LightEmission = 0.25, 0
	one.Color = ColorSequence.new(colour)
	one.Transparency = NumberSequence.new(0)
	one.ZOffset = order
	one.Parent = part
	return one
end

function Rope.new(folder: Instance, colour: Color3, wide: number?, plain: boolean?): any
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Rope", Vector3.one * 0.05, 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.CFrame = CFrame.identity
	part.Parent = folder
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = part, part
	return setmetatable({
		part = part,
		a = a,
		b = b,
		wide = wide or 0.2,
		colour = colour,
		edge = beam(part, a, b, INK, -0.05),
		core = beam(part, a, b, colour, 0),
		light = if plain then nil else beam(part, a, b, colour:Lerp(LIGHT, 0.6), 0.05),
		time = 0,
	}, Rope) :: any
end

-- X of an end of a beam is the way it leaves there.
local function along(at: Vector3, way: Vector3): CFrame
	if way.Magnitude < 1e-3 then
		return CFrame.new(at)
	end
	return CFrame.lookAlong(at, way) * CFrame.Angles(0, math.pi / 2, 0)
end

function Rope:Set(from: Vector3, to: Vector3, slack: number, strain: number?)
	local pull = strain or 0
	local span = to - from
	local far = span.Magnitude
	local sag = Vector3.new(0, -slack * 4 / 3, 0)
	local first, last = span / 3 + sag, span / 3 - sag
	self.a.CFrame, self.b.CFrame = along(from, first), along(to, last)
	local eye = workspace.CurrentCamera.CFrame.Position
	local near, there = math.max(0.35, (eye - from).Magnitude / 60), math.max(0.35, (eye - to).Magnitude / 60)
	for _, one in { self.edge, self.core, self.light } do
		one.CurveSize0, one.CurveSize1 = first.Magnitude, last.Magnitude
		local k = if one == self.edge then 1.75 elseif one == self.core then 1 else 0.36
		one.Width0, one.Width1 = self.wide * k * near ^ 0.6, self.wide * k * there ^ 0.6
	end
	if pull ~= self.pull then
		self.pull = pull
		self.core.Color = ColorSequence.new(self.colour:Lerp(HOT, pull))
	end
	return far
end

function Rope:Show(on: boolean)
	for _, one in { self.edge, self.core, self.light } do
		one.Enabled = on
	end
end

function Rope:Destroy()
	self.part:Destroy()
end

return Rope
