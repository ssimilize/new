--[[
	Arena: the ground with its four rows, things that everybody knows the size of, the spot where it will happen, and the
	ring of light that closes on it until the beat.

		Arena.new(ctx) -> arena
		arena:Rows()                        after Places.use: lays the rows and the things anew
		arena:Spot(where?, share, wide)     share 1 = the ring is wide open, 0 = now
		arena:Step(dt)                      arena:Destroy()
]]

local RS = game:GetService("ReplicatedStorage")
local Places = require(RS.Systems.RingLab.Places)

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local DASHES = 18
local HIDDEN = CFrame.new(0, -9000, 0)
-- The rows from front to back, and the meadow around them.
local PAINT = {
	Color3.fromRGB(255, 226, 158),
	Color3.fromRGB(246, 204, 128),
	Color3.fromRGB(255, 226, 158),
	Color3.fromRGB(246, 204, 128),
}
local GRASS = Color3.fromRGB(104, 190, 74)
local RIM = Color3.fromRGB(214, 122, 74)

local Arena = {}
Arena.__index = Arena

local function part(folder: Instance, shape: Enum.PartType, colour: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape, p.Color, p.Material = shape, colour, material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

function Arena.new(ctx)
	local folder = Instance.new("Folder")
	folder.Name = "Ring"
	folder.Parent = workspace
	local self =
		setmetatable({ ctx = ctx, folder = folder, things = {}, rows = {}, dashes = {}, t = 0 }, Arena) :: any
	local ground = workspace:FindFirstChild("Ground")
	if ground then
		ground.Color, ground.Material = GRASS, Enum.Material.SmoothPlastic
	end
	for i = 1, 5 do
		self.rows[i] = part(folder, Enum.PartType.Cylinder, if i == 5 then RIM else PAINT[i])
	end
	for i = 1, DASHES do
		self.dashes[i] = part(folder, Enum.PartType.Block, Color3.fromRGB(150, 96, 12), Enum.Material.Neon)
		self.dashes[i].CFrame = HIDDEN
	end
	self.mark = part(folder, Enum.PartType.Cylinder, Color3.fromRGB(255, 255, 250))
	self.dot = part(folder, Enum.PartType.Cylinder, Color3.fromRGB(255, 176, 32))
	self.mark.CFrame, self.dot.CFrame = HIDDEN, HIDDEN
	self:Rows()
	return self
end

function Arena:_put(name: string, x: number, away: number, turn: number, scale: number?)
	local kit = self.ctx.World.Kit
	table.insert(
		self.things,
		kit:Put(
			"toon/" .. name,
			C(x, 0, -away) * A(0, math.rad(turn), 0),
			{ parent = self.folder, scale = scale }
		)
	)
end

function Arena:Rows()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	table.clear(self.things)
	local row = Places.row
	local radius = {
		(row(1) + row(2)) / 2,
		(row(2) + row(3)) / 2,
		row(3) + (row(4) - row(3)) * 0.4,
		row(4) + Places.SIZES[4] * 0.45,
		0,
	}
	radius[5] = radius[4] + 3
	for i, disc in self.rows do
		disc.Size = V(0.2, radius[i] * 2, radius[i] * 2)
		-- The front row lies on top; each a finger higher than the one around it.
		disc.CFrame = C(0, -0.1 - 0.012 * i, 0) * A(0, 0, pi / 2)
	end
	-- Things of a known size, beside the ring and never between the two: flowers as high as a horse, a cottage like a
	-- house, hills behind.
	local far = radius[5]
	self:_put("snail", -10.5, 17, 60, 0.16)
	self:_put("flowers", -29, 30, 20, 0.7)
	self:_put("flowers", 24, 21, -30, 0.55)
	self:_put("cottage", -62, 58, 28)
	self:_put("grove", 86, 96, -20)
	self:_put("sunflower", -45, 44, 10, 0.6)
	self:_put("puffy", 62, 62, -20, 0.8)
	self:_put("downs_far", -170, far + 150, 0, 1.1)
	self:_put("downs_far", 150, far + 190, 12, 1.25)
	self:_put("mill", -118, far + 30, 25, 0.75)
end

function Arena:Spot(where: Vector3?, share: number, wide: number)
	if not where then
		self.mark.CFrame, self.dot.CFrame = HIDDEN, HIDDEN
		for _, dash in self.dashes do
			dash.CFrame = HIDDEN
		end
		return
	end
	local pulse = 1 + 0.08 * sin(self.t * 2 * pi / 0.6)
	self.mark.Size = V(0.06, wide * pulse, wide * pulse)
	self.mark.CFrame = C(where.X, 0.03, where.Z) * A(0, 0, pi / 2)
	self.dot.Size = V(0.08, wide * 0.55 * pulse, wide * 0.55 * pulse)
	self.dot.CFrame = C(where.X, 0.04, where.Z) * A(0, 0, pi / 2)
	local r = wide * (0.62 + 1.25 * share)
	for i, dash in self.dashes do
		local a = i / DASHES * 2 * pi + self.t * 0.6
		dash.Size = V(wide * 0.17, wide * 0.05, wide * 0.09)
		dash.CFrame = C(where.X + cos(a) * r, wide * 0.03, where.Z + sin(a) * r) * A(0, -a + pi / 2, 0)
	end
end

function Arena:Step(dt: number)
	self.t += dt
end

function Arena:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	self.folder:Destroy()
end

return Arena
