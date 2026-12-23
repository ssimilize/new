--[[
	Aim: when is it now? For every leap a shadow that runs ahead over the ground, and around the place of the landing a
	ring that closes: when it meets the still one, she lands. Both are read with the eyes alone, before anything is heard.

		local aim = Aim.new(ctx, count, hand)       hand: a finger comes down with the ring, for who has not tapped yet
		aim:Start(index, { from, to, studs, seconds, colour })
		aim:Step(index, share, body)      share of the way 0 to 1, body = where she is; the shadow is under her or ahead
		aim:Mark(index, colour)           the tap: the ring bursts in the colour of the word
		aim:Stop(index)   aim:Tick(dt)   aim:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)

local WHITE, NOW = Color3.new(1, 1, 1), Color3.fromRGB(255, 214, 64)
local FAR = 3.4 -- how many times bigger the closing ring begins
local ON = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder lies along x

local Aim = {}
Aim.__index = Aim

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function circle(parent: Instance, name: string, order: number): any
	local frame = make("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = order,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	local stroke = make("UIStroke", { Color = WHITE, Thickness = 3 }, frame)
	return { frame = frame, stroke = stroke }
end

function Aim.new(ctx: any, count: number, hand: boolean?)
	local self = setmetatable({ ctx = ctx, rows = {}, tall = 0, stops = {} }, Aim)
	self.tall = workspace.CurrentCamera.ViewportSize.Y
	self.folder = make("Folder", { Name = "Aim" }, workspace)
	for index = 1, count do
		local shade = make("Part", {
			Name = "Shade",
			Shape = Enum.PartType.Cylinder,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(24, 26, 60),
			Transparency = 1,
			Size = Vector3.new(0.06, 1, 1),
		}, self.folder)
		local anchor = make("Part", {
			Name = "Target",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = Vector3.one * 0.05,
		}, self.folder)
		local gui = make("BillboardGui", {
			Name = "Rings",
			Adornee = anchor,
			AlwaysOnTop = true,
			LightInfluence = 0,
			Enabled = false,
			Size = UDim2.fromOffset(self.tall * 0.72, self.tall * 0.72),
		}, anchor)
		self.rows[index] = {
			shade = shade,
			anchor = anchor,
			gui = gui,
			back = circle(gui, "Back", 1),
			still = circle(gui, "Still", 2),
			near = circle(gui, "Near", 3),
			burst = 0,
		}
		if hand then
			local place = make("Frame", {
				Name = "Hand",
				AnchorPoint = Vector2.new(0.3, 0),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(self.tall * 0.13, self.tall * 0.13),
				ZIndex = 4,
			}, gui)
			self.rows[index].hand = place
			table.insert(
				self.stops,
				ctx.UI.Mount(place, function()
					return ctx.UI.Icon("hand", { Size = self.tall * 0.13 })
				end)
			)
		end
	end
	return self
end

function Aim:Destroy()
	for _, stop in self.stops do
		stop()
	end
	self.folder:Destroy()
end

local function round(ring: any, size: number, thick: number, colour: Color3, see: number)
	ring.frame.Size = UDim2.fromOffset(size, size)
	ring.stroke.Thickness = thick
	ring.stroke.Color = colour
	ring.stroke.Transparency = 1 - see
end

function Aim:Start(index: number, leap: any)
	local row = self.rows[index]
	row.leap = leap
	row.anchor.CFrame = CFrame.new(leap.to + Vector3.yAxis * leap.studs * 0.35)
	row.gui.Enabled = true
	row.burst = 0
	-- Big ones aim wide: their ring is easier to see, never easier to hit.
	row.size = self.tall * math.clamp(0.15 + 0.0016 * leap.studs, 0.15, 0.2)
end

function Aim:Step(index: number, share: number, ground: Vector3)
	local row = self.rows[index]
	local leap = row.leap
	if not leap then
		return
	end
	local u = math.clamp(share, 0, 1)
	-- The shadow: far ahead of her, wide and pale first, small and dark at the end.
	local ahead = Ease.outCubic(math.min(1, u * 1.25))
	local flat = leap.from:Lerp(leap.to, ahead)
	local y = Ease.lerp(ground.Y, leap.to.Y, math.clamp((ahead - 0.82) / 0.18, 0, 1))
	local wide = leap.studs * Ease.lerp(1.5, 0.75, u)
	row.shade.Size = Vector3.new(0.06, wide, wide)
	row.shade.CFrame = CFrame.new(flat.X, y + 0.08, flat.Z) * ON
	row.shade.Transparency = Ease.lerp(0.78, 0.35, u)
	if row.burst > 0 then
		return
	end
	local size, thick = row.size, self.tall * 0.012
	local close = 1 - u -- even speed: that is what makes it readable
	local hot = math.clamp((u - 0.72) / 0.28, 0, 1)
	-- The one before her lands while she is up: hers becomes clear only then.
	local seen = math.clamp((u - leap.wait) * 7, 0, 1)
	if row.hand then
		-- The finger waits beside the ring and comes down in the last moment.
		local up = size * (0.75 - 0.65 * Ease.inQuad(math.clamp((u - 0.55) / 0.45, 0, 1)))
		row.hand.Visible = seen > 0.5
		row.hand.Position = UDim2.new(0.5, up * 0.6, 0.5, up)
	end
	round(row.back, size, thick * 1.9, Color3.fromRGB(27, 27, 47), 0.75 * seen)
	round(row.still, size, thick, WHITE, seen)
	round(
		row.near,
		size * (1 + (FAR - 1) * close),
		thick * (0.8 + 0.7 * hot),
		WHITE:Lerp(NOW, hot),
		0.25 * math.min(1, u * 6) + 0.75 * seen
	)
end

function Aim:Mark(index: number, colour: Color3)
	local row = self.rows[index]
	if row.leap then
		row.burst = 1e-3
		if row.hand then
			row.hand.Visible = false
		end
		row.colour = colour
	end
end

function Aim:Stop(index: number)
	local row = self.rows[index]
	row.leap = nil
	row.shade.Transparency = 1
	if row.burst == 0 then
		row.gui.Enabled = false
	end
end

function Aim:Tick(dt: number)
	for _, row in self.rows do
		if row.burst > 0 then
			row.burst += dt / 0.28
			local u = Ease.outCubic(math.min(1, row.burst))
			if row.burst >= 1 then
				row.gui.Enabled = false
				row.burst = 0
			else
				local see = 1 - u
				round(row.back, 0, 0, row.colour, 0)
				round(row.still, row.size * (1 + 1.1 * u), self.tall * 0.03 * see, row.colour, see)
				round(row.near, row.size * (1 + 0.5 * u), self.tall * 0.012 * see, WHITE, see)
			end
		end
	end
end

return Aim
