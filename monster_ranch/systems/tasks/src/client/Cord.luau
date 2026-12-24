--[[
	Cord, client: a rope that hangs between two points.
		local cord = Cord.new(pieces, colour)    cord:Hang(a, b, sag, thick)    cord:Destroy()
]]
local V, TURN = Vector3.new, CFrame.Angles

local Cord = {}
Cord.__index = Cord

function Cord.new(pieces: number, colour: Color3): any
	local self = setmetatable({ parts = {} }, Cord)
	for n = 1, pieces do
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Material = "TaskRope", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic
		part.Color, part.Anchored, part.CastShadow = colour, true, false
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Parent = workspace
		self.parts[n] = part
	end
	return self
end

function Cord:Hang(a: Vector3, b: Vector3, sag: number, thick: number)
	local last = a
	for n, part in self.parts do
		local t = n / #self.parts
		local at = a:Lerp(b, t) - V(0, 4 * sag * t * (1 - t), 0)
		part.Size = V((at - last).Magnitude + thick * 0.5, thick, thick)
		part.CFrame = CFrame.lookAt((at + last) / 2, at) * TURN(0, math.pi / 2, 0)
		last = at
	end
end

function Cord:Destroy()
	for _, part in self.parts do
		part:Destroy()
	end
end

return Cord
