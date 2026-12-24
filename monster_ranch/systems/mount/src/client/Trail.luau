--[[
	Trail: the paint that a painted monster leaves, and on which it slides. Everybody's is drawn; under the own feet only the own counts.

		local trail = Trail.new(ctx, height(x, z), seconds)
		trail:Walk(user, x, z, size, colour)      a painted one is here now, on the ground
		trail:On(user, x, z, size) -> boolean     is that her own paint? The newest bit does not count: one cannot slide on what one paints
		trail:Step()                              dries what is old
]]

local MOST = 90 -- blots at once, for everybody
local OLD = 1.2 -- seconds until one's own paint carries
local CELL = 32
local AWAY = CFrame.new(0, -4000, 0)

local Trail = {}
Trail.__index = Trail

function Trail.new(ctx: any, height: any, seconds: number): any
	local folder = Instance.new("Folder")
	folder.Name = "Paint"
	folder.Parent = workspace
	ctx.Bin:Add(folder)
	return setmetatable({
		folder = folder,
		height = height,
		seconds = seconds,
		blots = {},
		idle = {},
		last = {},
		cells = {},
		made = 0,
	}, Trail)
end

local function cell(x: number, z: number): number
	return (x // CELL) * 65536 + z // CELL
end

function Trail:_dry(index: number)
	local blot = table.remove(self.blots, index)
	local list = self.cells[blot.cell]
	local at = list and table.find(list, blot)
	if at then
		table.remove(list, at)
		if #list == 0 then
			self.cells[blot.cell] = nil
		end
	end
	blot.part.CFrame = AWAY
	table.insert(self.idle, blot.part)
end

function Trail:Walk(user: number, x: number, z: number, size: number, colour: Color3)
	local wide = ({ 2.2, 7, 20, 60 })[size + 1]
	local last = self.last[user]
	if last and (last.x - x) ^ 2 + (last.z - z) ^ 2 < (wide * 0.45) ^ 2 then
		return
	end
	local way = if last then math.atan2(last.x - x, last.z - z) else 0
	self.last[user] = { x = x, z = z }
	local part = table.remove(self.idle)
	if not part then
		if self.made >= MOST then
			self:_dry(1)
			part = table.remove(self.idle)
		else
			self.made += 1
			part = Instance.new("Part")
			part.Name = "Blot"
			part.Shape = Enum.PartType.Cylinder
			part.Material = Enum.Material.SmoothPlastic
			part.Anchored = true
			part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
			part.Parent = self.folder
		end
	end
	local turn = (self.made * 0.618 + x * 0.31) % 1
	part.Color = colour
	part.Size = Vector3.new(0.12 + wide * 0.012, wide * (0.95 + 0.25 * turn), wide * (1.15 - 0.2 * turn))
	-- flat on the slope under it
	local h = self.height(x, z)
	local ax = self.height(x + 1, z) - h
	local az = self.height(x, z + 1) - h
	local up = Vector3.new(-ax, 1, -az).Unit
	local ahead = Vector3.new(math.sin(way), 0, math.cos(way))
	part.CFrame = CFrame.lookAlong(Vector3.new(x, h + 0.03 + turn * 0.03, z), ahead - up * ahead:Dot(up), up)
		* CFrame.Angles(0, 0, math.pi / 2)
	local blot =
		{ user = user, x = x, z = z, r = wide * 0.62, t = os.clock(), part = part, cell = cell(x, z) }
	table.insert(self.blots, blot)
	local list = self.cells[blot.cell]
	if not list then
		list = {}
		self.cells[blot.cell] = list
	end
	table.insert(list, blot)
end

function Trail:On(user: number, x: number, z: number, _: number): boolean
	local now = os.clock()
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, blot in self.cells[cell(x + dx * CELL, z + dz * CELL)] or {} do
				if
					blot.user == user
					and now - blot.t > OLD
					and (blot.x - x) ^ 2 + (blot.z - z) ^ 2 < blot.r * blot.r
				then
					return true
				end
			end
		end
	end
	return false
end

function Trail:Step()
	local now = os.clock()
	while self.blots[1] and now - self.blots[1].t > self.seconds do
		self:_dry(1)
	end
end

return Trail
