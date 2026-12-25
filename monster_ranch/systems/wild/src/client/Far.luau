--[[
	Far: wild monsters that are only a few pixels tall: three or four balls in the colours of their family, all moved with one call.
	They hop when they go, so that one sees from afar that something lives there.

		local far = Far.new(ctx)
		far:Show(row, x, y, z, r, act, speed, now)      this frame it stands here (asks for a shape when it has none)
		far:Hide(row)                                   it has a body now, or is gone
		far:Flush()                                     moves them all
		far:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Pool = require(ReplicatedStorage.Packages.Pool)
local Herd = require(ReplicatedStorage.Systems.Wild.Herd)

local MOST = 90
local GROW = 0.6 -- seconds from nothing to all of it: nothing pops up
local LOW = { sleep = 0.55, lie = 0.6, doze = 0.6, curl = 0.55, sit = 0.8 }

-- Shapes in body heights: place and size. Head and body, a light belly, and what one knows a family by from afar: its ears.
local PIECES = {
	{ at = Vector3.new(0, 0.33, 0.12), size = Vector3.new(0.62, 0.62, 0.8), shade = 0 },
	{ at = Vector3.new(0, 0.68, -0.2), size = Vector3.new(0.62, 0.56, 0.56), shade = 0.12 },
	{ at = Vector3.new(0, 0.62, -0.44), size = Vector3.new(0.3, 0.22, 0.14), shade = 0.6 },
	{ at = Vector3.new(0, 0.93, -0.14), size = Vector3.new(0.56, 0.24, 0.16), shade = -0.15 },
}

local Far = {}
Far.__index = Far

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

function Far.new(ctx): any
	local folder = Instance.new("Folder")
	folder.Name = "WildFar"
	folder.Parent = workspace
	local self = setmetatable({ folder = folder, parts = {}, frames = {}, count = 0 }, Far)
	self.pool = Pool.new({
		max = MOST,
		create = function()
			local shape = { parts = {}, line = nil, scale = 0 }
			for i in PIECES do
				local part = Instance.new("Part")
				part.Name = "far"
				part.Anchored = true
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
				part.CastShadow = false
				part.Material = Enum.Material.SmoothPlastic
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere
				mesh.Parent = part
				shape.parts[i] = part
			end
			return shape
		end,
		reset = function(shape)
			for _, part in shape.parts do
				part.Parent = nil
			end
		end,
		free = function(shape)
			for _, part in shape.parts do
				part:Destroy()
			end
		end,
	})
	ctx.Bin:Add(self)
	return self
end

-- Also from the back of a hill one sees who the gold has reached.
local function dress(shape, line: string, coat: string?)
	if shape.line ~= line or shape.coat ~= coat then
		shape.line, shape.coat = line, coat
		local colour = Lines.ById[line].colour
		if coat then
			colour = colour:Lerp(Coats.ById[coat].colour, 0.6)
		end
		for i, piece in PIECES do
			local shade = piece.shade
			shape.parts[i].Color = if shade >= 0
				then colour:Lerp(WHITE, shade)
				else colour:Lerp(BLACK, -shade)
		end
	end
end

function Far:Show(
	row,
	x: number,
	y: number,
	z: number,
	r: number,
	act: number,
	speed: number,
	now: number
): boolean
	local shape = row.shape
	if not shape then
		shape = self.pool:Acquire()
		if not shape then
			return false
		end
		row.shape = shape
		shape.scale, shape.from = 0, if row.seen then now - GROW else now
		shape.x = nil
		for _, part in shape.parts do
			part.Parent = self.folder
		end
	end
	dress(shape, row.line, row.coat or row.sky or nil)
	row.seen = true
	local grown = math.clamp((now - shape.from) / GROW, 0, 1)
	local want = row.studs * grown * (2 - grown)
	if shape.scale == 0 then
		shape.scale = math.max(want, 0.05)
		shape.sized = 0
	else
		shape.scale += (want - shape.scale) * 0.2
	end
	local s = shape.scale
	if math.abs(s - shape.sized) > 0.02 * s then
		shape.sized = s
		for i, piece in PIECES do
			shape.parts[i].Size = piece.size * s
		end
		shape.x = nil
	end
	local flat = LOW[Herd.ACTS[act].name] or 1
	local hop, lean = 0, 0
	if speed > 0.1 then
		local pace = 2.2 + speed / (2 * row.studs)
		hop = math.abs(math.sin((now + row.id * 0.7) * pace * math.pi * 0.5)) * 0.16 * s
		lean = -math.min(0.25, speed / row.studs * 0.05)
	elseif shape.x == x and shape.y == y and shape.z == z and shape.r == r and shape.flat == flat then
		return grown == 1 and math.abs(want - s) < 0.02 * s -- it stands: nothing to write; true = nothing will come either
	end
	shape.x, shape.y, shape.z, shape.r, shape.flat = x, y, z, r, flat
	local place = CFrame.new(x, y + hop, z) * CFrame.fromOrientation(lean, r, 0)
	local parts, frames, count = self.parts, self.frames, self.count
	for i, piece in PIECES do
		count += 1
		parts[count] = shape.parts[i]
		local at = piece.at
		frames[count] = place * CFrame.new(at.X * s, at.Y * s * flat, at.Z * s)
	end
	self.count = count
	return false
end

function Far:Hide(row)
	if row.shape then
		self.pool:Release(row.shape)
		row.shape = nil
	end
end

function Far:Flush()
	local parts, frames = self.parts, self.frames
	for i = #parts, self.count + 1, -1 do
		parts[i], frames[i] = nil, nil
	end
	if self.count > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	self.count = 0
end

function Far:Destroy()
	self.pool:Destroy()
	self.folder:Destroy()
end

return Far
