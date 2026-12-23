--[[
	Horizon: the golden ring of a Full Beat. It runs once around the whole sky, closes, and rises after the flyer.
	Horizon.play(centre) -> step(dt) -> done.  Nothing of it is left afterwards.
]]

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)

local PIECES = 28
local RADIUS = 170
local RUN, SHINE, LENGTH = 0.55, 0.35, 1.7 -- seconds: once around, all of it, until it is gone
local GOLD, WHITE = Color3.fromRGB(255, 196, 40), Color3.fromRGB(255, 250, 220)

local Horizon = {}

function Horizon.play(centre: Vector3): (number) -> boolean
	local folder = Instance.new("Folder")
	folder.Name = "Horizon"
	local parts, places = {}, {}
	local long = 2 * math.pi * RADIUS / PIECES * 1.03
	for index = 1, PIECES do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Material = Enum.Material.Neon
		part.Color = WHITE
		part.Transparency = 1
		part.Size = Vector3.new(long, 3, 3)
		part.Parent = folder
		parts[index] = part
		places[index] = (index - 0.5) / PIECES * 2 * math.pi - math.pi / 2
	end
	folder.Parent = workspace
	local t = 0
	return function(dt: number): boolean
		t += dt
		if t >= LENGTH then
			folder:Destroy()
			return true
		end
		local rise = 14 + 130 * Ease.inQuad((t - RUN) / (LENGTH - RUN))
		local close = Ease.clamp01((t - RUN - SHINE) / (LENGTH - RUN - SHINE))
		for index, part in parts do
			local since = t - RUN * (index - 1) / PIECES -- its head runs around
			local lit = math.clamp(since / 0.05, 0, 1)
			local a = places[index]
			local fresh = math.clamp(1 - since / 0.25, 0, 1)
			local thick = (4.5 + 7 * fresh) * (1 - 0.7 * close)
			part.Size = Vector3.new(long, thick, thick)
			part.CFrame = CFrame.new(centre) * CFrame.Angles(0, -a, 0) * CFrame.new(0, rise, -RADIUS)
			part.Color = GOLD:Lerp(WHITE, fresh)
			part.Transparency = 1 - lit * (1 - close)
		end
		return false
	end
end

return Horizon
