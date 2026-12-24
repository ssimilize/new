--# selene: allow(mixed_table)
--[[
	Pillar: what one sees of a Hill from the other end of the Patchwork: light that stands above it as long as it holds its Big. The less it
	has, the thinner; near by there is none, one sees the Hill.

		Pillar.new(parent) -> pillar       pillar:Step(at, now, see)       pillar:Destroy()
]]

local Light = require(game:GetService("ReplicatedStorage").Content.Light)

local Pillar = {}
Pillar.__index = Pillar

local WIDE = { [0] = 3, 9, 22, 60 }
local HIGH = 1500

function Pillar.new(parent: any): any
	local list = {}
	for i = 1, 2 do
		local part = Instance.new("Part")
		part.Name = "HillLight"
		part.Shape = Enum.PartType.Cylinder
		part.Material = Enum.Material.Neon
		part.Color = Light.GOLD
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
			true, false, false, false, false
		part.Transparency = 1
		part.Parent = parent
		list[i] = part
	end
	return setmetatable({ parts = list, wide = 0 }, Pillar)
end

function Pillar:Step(at: Vector3, now: number, see: any)
	local far = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
	local seen = math.clamp((far - 260) / 300, 0, 1)
	local want = if see.mood == "feast" then 0 else WIDE[see.size]
	self.wide += (want - self.wide) * 0.06
	for i, part in self.parts do
		local wide = self.wide * (if i == 1 then 0.4 else 1) * (1 + 0.06 * math.sin(now * 2 + i))
		part.Transparency = 1 - seen * (if i == 1 then 0.5 else 0.22)
		part.Size = Vector3.new(HIGH, math.max(wide, 0.05), math.max(wide, 0.05))
		part.CFrame = CFrame.new(at.X, at.Y + HIGH / 2 + 20, at.Z) * CFrame.Angles(0, 0, math.pi / 2)
	end
end

function Pillar:Destroy()
	for _, part in self.parts do
		part:Destroy()
	end
end

return Pillar
