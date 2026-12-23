--[[
	Doll: stands in for Flight:Flyer() when nobody flies here: a small figure with the same three functions we need.
	Place(feet, looks along -Z), Pose(name), Crew(lines), Middle(), Destroy().
]]

local SKIN, SHIRT, CAP, INK =
	Color3.fromRGB(255, 205, 160),
	Color3.fromRGB(63, 180, 255),
	Color3.fromRGB(255, 90, 95),
	Color3.fromRGB(27, 27, 47)

-- shape, size, colour, place from the feet, limb
local PARTS: { { any } } = {
	{ "Ball", Vector3.new(2.1, 2.1, 2.1), SKIN, Vector3.new(0, 3.9, 0) },
	{ "Ball", Vector3.new(2.25, 2.25, 2.25), CAP, Vector3.new(0, 4.12, 0.12) },
	{ "Block", Vector3.new(1.5, 1.7, 1), SHIRT, Vector3.new(0, 2.15, 0) },
	{ "Block", Vector3.new(0.55, 1.5, 0.55), SKIN, Vector3.new(-1.05, 2.2, 0), "arm" },
	{ "Block", Vector3.new(0.55, 1.5, 0.55), SKIN, Vector3.new(1.05, 2.2, 0), "arm" },
	{ "Block", Vector3.new(0.65, 1.4, 0.7), INK, Vector3.new(-0.4, 0.7, 0) },
	{ "Block", Vector3.new(0.65, 1.4, 0.7), INK, Vector3.new(0.4, 0.7, 0) },
	{ "Ball", Vector3.new(0.36, 0.36, 0.36), INK, Vector3.new(-0.38, 3.85, -0.96) },
	{ "Ball", Vector3.new(0.36, 0.36, 0.36), INK, Vector3.new(0.38, 3.85, -0.96) },
}

local ARMS = { stand = 0, ready = 0.9, brace = 1.4, hop = 2.6, fly = 2.9, cheer = 2.7, fall = 2.2 }

local Doll = {}
Doll.__index = Doll

function Doll.new()
	local self = setmetatable({ parts = {}, place = CFrame.identity, pose = "stand", arm = 0 }, Doll)
	self.model = Instance.new("Model")
	self.model.Name = "Doll"
	for index, row in PARTS do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Shape = (Enum.PartType :: any)[row[1]]
		part.Material = Enum.Material.SmoothPlastic
		part.Size, part.Color = row[2], row[3]
		part.Parent = self.model
		self.parts[index] = part
	end
	self.model.Parent = workspace
	return self
end

function Doll:Place(cframe: CFrame)
	self.place = cframe
	self.arm += ((ARMS[self.pose] or 0) - self.arm) * 0.35
	for index, row in PARTS do
		local at = CFrame.new(row[4])
		if row[5] then
			local side = math.sign(row[4].X)
			local shoulder = CFrame.new(row[4] + Vector3.new(0, 0.65, 0))
			at = shoulder * CFrame.Angles(0, 0, side * self.arm) * CFrame.new(0, -0.65, 0)
		end
		self.parts[index].CFrame = cframe * at
	end
end

function Doll:Pose(name: string)
	self.pose = name
end

function Doll:Crew() end

function Doll.Middle(self: any): CFrame
	return self.place * CFrame.new(0, 2.5, 0)
end

function Doll:Destroy()
	self.model:Destroy()
end

return Doll
