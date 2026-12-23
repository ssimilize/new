--[[
	Rain: coloured jelly drops fall on the ranch, burst flat, hop once and melt. What the player brought home from the Lagoon.

		local rain = Rain.new(ctx, plot, seconds)     rain:Step(dt) -> still raining?     rain:Destroy()
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local COUNT, CALM = 44, 14 -- drops at once; with reduced motion
local HIGH, FALL = 64, 58 -- studs above the grass; studs a second squared
local WIDE = 34 -- studs around the player
local COLOURS = { 0xFF7EB6, 0x7CE7FF, 0xB6F36B, 0xFFD45E, 0xC79BFF }

local Rain = {}
Rain.__index = Rain

function Rain.new(ctx: any, plot: CFrame, seconds: number)
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		left = seconds,
		drops = {},
		heard = 0,
		rng = Rng.new(os.clock() * 1000 // 1),
	}, Rain) :: any
	local folder = Instance.new("Folder")
	folder.Name = "JellyRain"
	self.folder = folder
	local count = if ctx.Prefs.Motion() then COUNT else CALM
	for index = 1, count do
		local part = Instance.new("Part")
		part.Name = "Drop"
		local round = Instance.new("SpecialMesh") -- a part of the shape Ball stays round whatever its size
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = part
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromHex(string.format("%06X", COLOURS[index % #COLOURS + 1]))
		part.Transparency, part.Reflectance = 1, 0.08
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
			true, false, false, false, false
		part.Parent = folder
		self.drops[index] = { part = part, wait = index / count * 1.6 }
	end
	folder.Parent = workspace
	return self
end

function Rain:_begin(drop: any)
	local rng = self.rng
	local root = self.ctx.Player.Character and self.ctx.Player.Character.PrimaryPart
	local at = if root then self.plot:PointToObjectSpace(root.Position) else Vector3.zero
	local angle, far = rng:Float(0, 2 * math.pi), WIDE * math.sqrt(rng:Float(0.02, 1))
	drop.x = math.clamp(at.X + math.cos(angle) * far, -56, 56)
	drop.z = math.clamp(at.Z + math.sin(angle) * far, -56, 56)
	drop.size = rng:Float(1.3, 3.4)
	drop.y, drop.v, drop.hop, drop.flat = HIGH * rng:Float(0.8, 1.2), 0, 0, nil
end

function Rain:_land(drop: any)
	drop.flat = 0
	drop.hop += 1
	local at = self.plot * Vector3.new(drop.x, 0.1, drop.z)
	if drop.hop == 1 and self.heard <= 0 then
		self.heard = 0.09
		self.ctx.Stage.Sound:Play("splat", { at = at, pitch = self.rng:Float(1.1, 1.7), volume = 0.35 })
		self.ctx.Stage.Fx:Burst("splash", at, { size = 0.5, count = 4, colour = drop.part.Color })
	end
end

function Rain:Step(dt: number): boolean
	self.left -= dt
	self.heard -= dt
	local busy = false
	for _, drop in self.drops do
		if drop.wait then
			drop.wait -= dt
			if drop.wait <= 0 and self.left > 0 then
				drop.wait = nil
				self:_begin(drop)
			end
			busy = busy or self.left > 0
			continue
		end
		busy = true
		local wide, high, clear = 1, 1, 0.12
		if drop.flat then
			drop.flat += dt
			local u = drop.flat / 0.22
			if u < 1 then
				local press = math.sin(u * math.pi)
				wide, high = 1 + 0.7 * press, 1 - 0.65 * press
			elseif drop.hop == 1 then
				drop.flat, drop.v = nil, -15
			else
				local melt = math.min(1, drop.flat / 0.9)
				wide, high, clear = 1 + melt, 1 - 0.95 * melt, 0.12 + 0.88 * melt
				if melt >= 1 then
					drop.wait = 0.05 + self.rng:Float(0, 0.5)
				end
			end
		else
			drop.v += FALL * dt
			drop.y -= drop.v * dt
			-- It stretches with its speed, as everything soft does.
			high = 1 + math.min(0.6, math.abs(drop.v) / 90)
			wide = 1 / math.sqrt(high)
			if drop.y <= 0 and drop.v > 0 then
				drop.y = 0
				self:_land(drop)
			end
		end
		local part, size = drop.part, drop.size
		part.Size = Vector3.new(size * wide, size * high, size * wide)
		part.CFrame = self.plot * CFrame.new(drop.x, drop.y + size * high / 2, drop.z)
		part.Transparency = clear
	end
	return busy
end

function Rain:Destroy()
	self.folder:Destroy()
	table.clear(self.drops)
end

return Rain
