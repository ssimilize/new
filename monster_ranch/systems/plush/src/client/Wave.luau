--[[
	Wave: the giggle as one sees it: a soft roll of quilt that runs along under the ground, in squares like the land itself. Terrain cannot move, so
	the roll is what lifts the feet (shared/Giggle has the same shape).

	  Wave.new(ctx) -> wave        wave:Step(began, now, at: Vector3, floor)      wave:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Giggle = require(Shared.Giggle)

local N, LONG, SINK = 9, 62, 1.02 -- pieces beside each other, studs along the crest
local COLOURS =
	{ Color3.fromRGB(246, 178, 190), Color3.fromRGB(255, 232, 200), Color3.fromRGB(176, 206, 240) }

local Wave = {}
Wave.__index = Wave

function Wave.new(ctx: any): any
	return setmetatable({ _ctx = ctx, _parts = {}, _began = nil }, Wave)
end

function Wave:_show()
	for i = 1, N do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.CastShadow = false
		part.Material = Enum.Material.Fabric
		part.Color = COLOURS[i % #COLOURS + 1]
		local round = Instance.new("SpecialMesh")
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = part
		part.Parent = workspace
		self._parts[i] = part
	end
end

function Wave:_hide()
	for _, part in self._parts do
		part:Destroy()
	end
	table.clear(self._parts)
end

function Wave:Step(began: number, now: number, at: Vector3, floor: (number, number) -> number)
	local crest = Giggle.crest(began, now)
	if not crest then
		if #self._parts > 0 then
			self:_hide()
		end
		return
	end
	if #self._parts == 0 then
		self:_show()
	end
	if self._began ~= began then
		self._began = began
		self._ctx.Stage.Sound:Play("giggle", { at = at, pitch = 0.55 })
	end
	-- The nearest squares of it; they keep their places in the land, so none slides sideways.
	local first = math.floor((at.Z - Config.LAND.z) / LONG + 0.5) - (N - 1) / 2
	for i, part in self._parts do
		local z = (first + i - 1) * LONG
		local high = Giggle.lift(began, now, crest, z)
		local wx, wz = Config.at(crest, z)
		part.Color = COLOURS[(first + i) % #COLOURS + 1]
		part.Size = Vector3.new(Config.GIGGLE.wide * 1.5, math.max(high * 2 * SINK, 0.1), LONG * 1.25)
		part.CFrame = CFrame.new(wx, floor(wx, wz) - (if high < 0.2 then 2 else 0), wz)
	end
end

function Wave:Destroy()
	self:_hide()
end

return Wave
