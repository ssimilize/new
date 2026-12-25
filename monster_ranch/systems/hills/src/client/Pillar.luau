--# selene: allow(mixed_table)
--[[
	Pillar: what one sees of a Hill from the other end of the Patchwork: light that stands above it as long as it holds its Big. The less it
	has, the thinner; near by there is none, one sees the Hill. It has the colour of the weather this Hill will wring out over its land (content/Skies):
	so one knows from afar what a gong is good for. Her first gong is gold.

		Pillar.new(parent, coat?) -> pillar       coat = nil: gold       pillar:Step(at, now, see)       pillar:Destroy()
]]

local Content = game:GetService("ReplicatedStorage").Content
local Light = require(Content.Light)
local Skies = require(Content.Skies)

local Pillar = {}
Pillar.__index = Pillar

local WIDE = { [0] = 3, 9, 22, 60 }
local HIGH = 1500

local WHITE = Color3.new(1, 1, 1)

-- Neon burns a pale colour to white: the light of a pillar is always a full one.
local function full(dye: Color3): Color3
	local h, s, v = dye:ToHSV()
	return Color3.fromHSV(h, math.max(s, 0.72), math.min(v, 0.95))
end

-- The dye of a weather that says it best: neither its dark nor its pale one.
local function vivid(coat: string?): { Color3 }
	local sky = coat and Skies.ByCoat[coat]
	if not sky then
		return { Light.GOLD }
	elseif coat == "rainbow" or coat == "prism" then
		local all = {}
		for i, dye in sky.dye do
			all[i] = full(dye)
		end
		return all -- one after the other
	end
	local best, most = sky.dye[1], -1
	for _, dye in sky.dye do
		local _, s, v = dye:ToHSV()
		if s * v > most then
			best, most = dye, s * v
		end
	end
	return { full(best) }
end

function Pillar.new(parent: any, coat: string?): any
	local list = {}
	for i = 1, 2 do
		local part = Instance.new("Part")
		part.Name = "HillLight"
		part.Shape = Enum.PartType.Cylinder
		part.Material = Enum.Material.Neon
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
			true, false, false, false, false
		part.Transparency = 1
		part.Parent = parent
		list[i] = part
	end
	return setmetatable({ parts = list, wide = 0, dye = vivid(coat) }, Pillar)
end

function Pillar:Step(at: Vector3, now: number, see: any)
	local far = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
	local seen = math.clamp((far - 260) / 300, 0, 1)
	local want = if see.mood == "feast" then 0 else WIDE[see.size]
	self.wide += (want - self.wide) * 0.06
	local dye = self.dye
	local n = now / 2.5 % #dye
	local tone = dye[n // 1 + 1]:Lerp(dye[(n // 1 + 1) % #dye + 1], math.clamp((n % 1 - 0.5) * 2, 0, 1))
	for i, part in self.parts do
		part.Color = if i == 1 then tone:Lerp(WHITE, 0.12) else tone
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
