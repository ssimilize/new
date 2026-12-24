--[[
	Spot: the mark on the ground where the two will meet, and the ring of chalk that closes on it until the beat. It is the only
	clock of a fight. White: gold is Big and nothing else.

		Spot.new(stand, folder) -> spot       spot:Show(where, wide, share)     share 1 = wide open, 0 = now
		spot:Hide()                           spot:Step(dt)                     spot:Destroy()
]]

local C, A = CFrame.new, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local DASHES = 14
local AWAY = CFrame.new(0, -9000, 0)
local CHALK = Color3.fromRGB(255, 250, 236)

local Spot = {}
Spot.__index = Spot

function Spot.new(stand, folder)
	local self = setmetatable({ stand = stand, dashes = {}, t = 0, on = false, fade = 0 }, Spot) :: any
	for i = 1, DASHES do
		local dash = Instance.new("Part")
		dash.Name, dash.Material, dash.Color = "Chalk", Enum.Material.Neon, CHALK
		dash.Anchored, dash.CanCollide, dash.CanQuery, dash.CanTouch, dash.CastShadow =
			true, false, false, false, false
		dash.CFrame = AWAY
		dash.Parent = folder
		self.dashes[i] = dash
	end
	return self
end

function Spot:Show(where: Vector3, wide: number, share: number)
	self.on = true
	local r = wide * (0.5 + 1.5 * share)
	for i, dash in self.dashes do
		local a = i / DASHES * 2 * pi + self.t * 0.5
		dash.Size = Vector3.new(r * 0.26, wide * 0.05, wide * (0.1 + 0.05 * (1 - share)))
		dash.Transparency = 0.15 + 0.45 * share
		dash.CFrame = self.stand:Frame(
			C(where.X + cos(a) * r, wide * 0.04, where.Z + sin(a) * r) * A(0, -a + pi / 2, 0)
		)
	end
end

function Spot:Hide()
	if self.on then
		self.on = false
		for _, dash in self.dashes do
			dash.CFrame = AWAY
		end
	end
end

function Spot:Step(dt: number)
	self.t += dt
end

function Spot:Destroy()
	for _, dash in self.dashes do
		dash:Destroy()
	end
	table.clear(self.dashes)
end

return Spot
