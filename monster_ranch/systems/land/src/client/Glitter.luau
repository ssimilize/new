--[[
	Glitter: the way of light on the water, from the eye to the moon, and to the sun when it stands low: small drawn strokes that come and go,
	narrow at one's feet and broad far out. They lie at the height of the water, so on land the ground hides them; where there is no
	water in that direction nothing is made at all.

		local glitter = Glitter.new(ctx)
		glitter:Step(eye, dark, golden, open?)      a few times a second; dark = Air.dark(hour), golden 0..1 = Air.golden(hour);
		                                            open = how much of the water is not frozen
		glitter:Destroy()
]]

local Lighting = game:GetService("Lighting")
local Ground = require(game:GetService("ReplicatedStorage").Systems.Land.Ground)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local MOON, SUN, NOON = rgb(0xFFF1CE), rgb(0xFFD58A), rgb(0xFFFFFF)

-- from, to: studs from the eye; wide: across; size: of a stroke; rate: strokes a second at the best quality
local PARTS = {
	{ from = 8, to = 46, wide = 9, size = 1.3, rate = 16 },
	{ from = 46, to = 150, wide = 26, size = 3.4, rate = 22 },
	{ from = 150, to = 420, wide = 66, size = 8.5, rate = 26 },
	{ from = 420, to = 1000, wide = 150, size = 20, rate = 20 },
}
local LOOKS = 5 -- places along a piece where water is looked for
local MANY = { 0.35, 0.7, 1 } -- by quality
local DAY = 0.3 -- strokes by day, as a share

local Glitter = {}
Glitter.__index = Glitter

function Glitter.new(ctx: any): any
	local self = setmetatable({ _ctx = ctx, _pieces = {} }, Glitter)
	for i, row in PARTS do
		local part = Instance.new("Part")
		part.Name = "Glitter"
		part.Anchored, part.Transparency = true, 1
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Size = Vector3.new(row.wide, 0.05, row.to - row.from)
		local fx = Instance.new("ParticleEmitter")
		fx.Name = "Strokes"
		ctx.Stage.Fx:Sprite(fx, "glint")
		fx.Shape, fx.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		fx.Speed, fx.Rate = NumberRange.new(0), 0
		fx.Lifetime = NumberRange.new(0.7, 1.5)
		fx.LightEmission, fx.LightInfluence = 0.35, 0
		fx.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.4, row.size, row.size * 0.45),
			NumberSequenceKeypoint.new(1, 0),
		})
		fx.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.08),
			NumberSequenceKeypoint.new(0.7, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		fx.ZOffset = 0.2 + i * 0.1
		fx.Parent = part
		part.Parent = workspace
		self._pieces[i] = { part = part, fx = fx, row = row, rate = 0 }
	end
	return self
end

local function wet(eye: Vector3, way: Vector3, row: any): number
	local count = 0
	for i = 1, LOOKS do
		local far = row.from + (row.to - row.from) * (i - 0.5) / LOOKS
		if Ground.Height(eye.X + way.X * far, eye.Z + way.Z * far) < -0.5 then
			count += 1
		end
	end
	return count / LOOKS
end

function Glitter:Step(eye: Vector3, dark: number, golden: number, open: number?)
	local way = Lighting:GetSunDirection()
	-- At night the sun of Roblox stands where the painted moon is (core/client/Stage/Sky).
	local moon = dark > 0.5
	if way.Y < 0 then
		way = Lighting:GetMoonDirection()
	end
	local flat = Vector3.new(way.X, 0, way.Z)
	-- High over one's head there is no way, only a spot under one's feet.
	local low = math.clamp((0.86 - way.Y) / 0.3, 0, 1)
	local strong = low
		* (if moon then dark else (DAY + (1 - DAY) * golden) * (open or 1))
		* MANY[self._ctx.Prefs.Quality()]
	if flat.Magnitude < 0.05 or eye.Y > 400 then
		strong = 0
	end
	local colour = if moon then MOON else NOON:Lerp(SUN, golden)
	if colour ~= self._colour then
		self._colour = colour
		for _, piece in self._pieces do
			piece.fx.Color = ColorSequence.new(colour)
		end
	end
	flat = if flat.Magnitude > 0 then flat.Unit else Vector3.zAxis
	for _, piece in self._pieces do
		local row = piece.row
		local rate = if strong > 0.02 then math.floor(row.rate * strong * wet(eye, flat, row) * 2) / 2 else 0
		if rate ~= piece.rate then
			piece.rate = rate
			piece.fx.Rate = rate
		end
		if rate > 0 then
			local middle = Vector3.new(eye.X, 0.12, eye.Z) + flat * (row.from + row.to) / 2
			piece.part.CFrame = CFrame.lookAlong(middle, flat)
		end
	end
end

function Glitter:Destroy()
	for _, piece in self._pieces do
		piece.part:Destroy()
	end
end

return Glitter
