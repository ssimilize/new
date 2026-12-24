--[[
	Walls: what mount cannot walk through, in something a task has built (mount asks the engine: any part that collides). Nobody sees them.
		local walls = Walls.new(frame, { { x0, x1, y0, y1, z0, z1 } })      in the frame; walls.parts[n]      walls:Destroy()
]]
local Walls = {}
Walls.__index = Walls

function Walls.new(frame: CFrame, boxes: { { number } })
	local self = setmetatable({ parts = {}, folder = Instance.new("Folder") }, Walls) :: any
	self.folder.Name = "TaskWalls"
	for n, b in boxes do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanTouch, part.Transparency = true, true, false, 1
		part.CastShadow = false
		part.Size = Vector3.new(b[2] - b[1], b[4] - b[3], b[6] - b[5])
		part.CFrame = frame * CFrame.new((b[1] + b[2]) / 2, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2)
		part.Parent = self.folder
		self.parts[n] = part
	end
	self.folder.Parent = workspace
	return self
end

function Walls:Destroy()
	self.folder:Destroy()
end

return Walls
