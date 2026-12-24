--[[
	Rain: what makes rain is not the drops but the ground: rings where they land, dark spots that dry, puddles that fill and shrink again.
	The drops themselves are few and thin and fall ahead of the lens, never nearer than NEAR: one right before it is as long as a
	quarter of the picture (24 Dec 2026). Whoever is as high as a hill sees the same rain, larger and further away.

		local rain = Rain.new(ctx)
		rain:Step(dt, camera, share)       every frame; camera: CFrame; share 0..1 of a downpour, 0: it has stopped (or one is under a roof)
		rain:Wet() -> 0..1                 how wet the ground is: full after FILLS seconds, dry after DRIES
		rain:Puddle(x, z) -> boolean       does one stand in a puddle?
		rain:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Roof = require(script.Parent.Roof)

local floor, max, min = math.floor, math.max, math.min

local NEAR = 12
local BOX = Vector3.new(74, 26, 40)
-- by quality: drops a second (they live half a second: a phone has about 40 in the air), pads for rings, puddles
local DROPS, PADS, PUDDLES = { 85, 210, 360 }, { 5, 9, 14 }, { 4, 8, 12 }
local PAD = 9 -- studs across; a pad rains for STAY seconds in one place
local STAY = { 1.6, 3.2 }
local FILLS, DRIES = 16, 45
local CELL = 27 -- one puddle at most in each square of the land
local FLAT = 0.35 -- studs the ground may differ under a puddle
local HIGH = 26 -- the eye so high over the ground: everything twice as large and as far

local Rain = {}
Rain.__index = Rain

local function key(points: { { number } }): NumberSequence
	local list = {}
	for i, p in points do
		list[i] = NumberSequenceKeypoint.new(p[1], p[2])
	end
	return NumberSequence.new(list)
end

local function ghost(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Transparency, part.Size = 1, size
	return part
end

local function emitter(ctx: any, sprite: string, parent: Instance): ParticleEmitter
	local fx = Instance.new("ParticleEmitter")
	ctx.Stage.Fx:Sprite(fx, sprite)
	fx.Shape, fx.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	fx.SpreadAngle = Vector2.zero
	fx.Rate = 0
	fx.Parent = parent
	return fx
end

function Rain.new(ctx: any): any
	return setmetatable({
		_ctx = ctx,
		_wet = 0,
		_time = 0,
		_pads = {},
		_puddles = {},
		_big = 0,
		_look = 0,
		_dice = Rng.new(7),
	}, Rain)
end

function Rain:_make(quality: number)
	local ctx = self._ctx
	self._quality = quality
	local sky = ghost("Rain", BOX)
	local drops = emitter(ctx, "streak", sky)
	drops.EmissionDirection = Enum.NormalId.Bottom
	drops.Orientation = Enum.ParticleOrientation.VelocityParallel
	drops.Squash = NumberSequence.new(0.9)
	drops.Color = ColorSequence.new(Color3.fromRGB(226, 240, 255))
	drops.Transparency = key({ { 0, 1 }, { 0.15, 0.3 }, { 0.85, 0.4 }, { 1, 1 } })
	drops.LightEmission, drops.LightInfluence = 0.2, 0.4
	drops.Lifetime = NumberRange.new(0.42, 0.52)
	self._sky, self._drops = sky, drops
	sky.Parent = workspace
	for i = 1, PADS[quality] do
		local part = ghost("RainPad", Vector3.new(PAD, 0.05, PAD))
		local rings = emitter(ctx, "hoop", part)
		rings.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		rings.Speed = NumberRange.new(0.02)
		rings.Lifetime = NumberRange.new(0.4, 0.6)
		rings.Transparency = key({ { 0, 0.15 }, { 0.5, 0.45 }, { 1, 1 } })
		rings.LightEmission, rings.LightInfluence, rings.ZOffset = 0.1, 0.5, 0.35
		local spots = emitter(ctx, "splat", part)
		spots.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		spots.Speed = NumberRange.new(0.02)
		spots.Lifetime = NumberRange.new(1.4, 2.4)
		spots.Rotation = NumberRange.new(0, 360)
		spots.Color = ColorSequence.new(Color3.fromRGB(38, 52, 74))
		spots.Transparency = key({ { 0, 0.62 }, { 0.5, 0.74 }, { 1, 1 } })
		spots.LightEmission, spots.LightInfluence, spots.ZOffset = 0, 1, 0.2
		part.Parent = workspace
		self._pads[i] = { part = part, rings = rings, spots = spots, till = 0 }
	end
end

function Rain:_unmake()
	if self._sky then
		self._sky:Destroy()
		self._sky = nil
		for _, pad in self._pads do
			pad.part:Destroy()
		end
		table.clear(self._pads)
	end
	self._big = 0
end

-- How large everything is seen from here: 1 on the ground, 6 from the back of a hill.
function Rain:_size(big: number)
	self._big = big
	self._sky.Size = BOX * big
	local drops = self._drops
	drops.Size = key({ { 0, 1.15 * big }, { 1, 1 * big } })
	drops.Speed = NumberRange.new(46 * big, 56 * big)
	for _, pad in self._pads do
		pad.part.Size = Vector3.new(PAD * big, 0.05, PAD * big)
		pad.rings.Size = key({ { 0, 0.15 * big }, { 0.6, 1.5 * big }, { 1, 1.9 * big } })
		pad.spots.Size = key({ { 0, 0.5 * big }, { 0.15, 1.1 * big }, { 1, 1.2 * big } })
	end
end

function Rain:_move(pad: any, camera: CFrame, way: Vector3, share: number)
	local dice, big = self._dice, self._big
	pad.till = self._time + STAY[1] + (STAY[2] - STAY[1]) * dice:Next()
	local far = (7 + 46 * dice:Next() ^ 1.4) * big
	local side = (dice:Next() - 0.5) * 1.5 * far
	local eye = camera.Position
	local x, z = eye.X + way.X * far - way.Z * side, eye.Z + way.Z * far + way.X * side
	local h = Ground.Height(x, z)
	local water = h < 0
	if Roof.floor(x, z) then
		pad.rings.Rate, pad.spots.Rate = 0, 0
		return
	end
	local r = PAD * big / 2
	local up = if water
		then Vector3.yAxis
		else Vector3.new(
			Ground.Height(x - r, z) - Ground.Height(x + r, z),
			2 * r,
			Ground.Height(x, z - r) - Ground.Height(x, z + r)
		).Unit
	pad.part.CFrame = CFrame.new(Vector3.new(x, max(h, 0), z) + up * 0.12)
		* CFrame.fromMatrix(Vector3.zero, up:Cross(Vector3.zAxis).Unit, up)
	pad.rings.Rate = (if water then 15 else 8) * share
	pad.spots.Rate = if water then 0 else 9 * share
end

-- Where the puddle of a square lies, and how large it gets; nil: the ground is not flat there.
local function hollow(gx: number, gz: number): any
	local n = Rng.seed("puddle", gx, gz)
	if n % 100 >= 62 then
		return nil
	end
	local x, z =
		(gx + 0.2 + 0.6 * (n // 100 % 97 / 97)) * CELL, (gz + 0.2 + 0.6 * (n // 9700 % 89 / 89)) * CELL
	local size = 0.55 + 0.75 * (n // 13 % 83 / 83)
	local low, high = math.huge, -math.huge
	for i = 0, 7 do
		local a, r = i * math.pi / 4, 3.6 * size * (1 + i % 2 * 0.3)
		local h = Ground.Height(x + math.cos(a) * r, z + math.sin(a) * r)
		low, high = min(low, h), max(high, h)
	end
	local h = Ground.Height(x, z)
	low, high = min(low, h), max(high, h)
	if low < 1 or high - low > FLAT or Ground.Top(x, z) or Roof.floor(x, z) then
		return nil
	end
	return {
		x = x,
		y = high + 0.03,
		z = z,
		size = size,
		turn = n % 628 / 100,
		kind = n // 7 % 3 + 1,
		soon = n // 11 % 40 / 100,
	}
end

function Rain:_pools(eye: Vector3)
	local Kit = self._ctx.World.Kit
	local wet, reach = self._wet, if self._big > 2 then 0 else 74
	local seen: { [string]: boolean } = {}
	if wet > 0.05 and reach > 0 then
		local list = {}
		for gx = floor((eye.X - reach) / CELL), floor((eye.X + reach) / CELL) do
			for gz = floor((eye.Z - reach) / CELL), floor((eye.Z + reach) / CELL) do
				local id = gx .. "," .. gz
				local row = self._puddles[id]
				if row == nil then
					row = hollow(gx, gz) or false
					self._puddles[id] = row
				end
				if row then
					row.id, row.far = id, (row.x - eye.X) ^ 2 + (row.z - eye.Z) ^ 2
					table.insert(list, row)
				end
			end
		end
		table.sort(list, function(a, b)
			return a.far < b.far
		end)
		for i = 1, min(#list, PUDDLES[self._ctx.Prefs.Quality()] or 8) do
			seen[list[i].id] = true
		end
	end
	for id, row in self._puddles do
		if row then
			local full = if seen[id] then math.clamp((wet - row.soon) / (1 - row.soon), 0, 1) ^ 0.5 else 0
			full = floor(full * 24 + 0.5) / 24
			if full ~= (row.full or 0) then
				row.full = full
				if row.thing then
					Kit:Drop(row.thing)
					row.thing = nil
				end
				if full > 0 then
					row.thing = Kit:Put(
						"toon/rain_puddle_" .. row.kind,
						CFrame.new(row.x, row.y, row.z) * CFrame.Angles(0, row.turn, 0),
						{ scale = row.size * full, shadow = false }
					)
				end
			end
		end
		if not seen[id] and (not row or row.far and row.far > (3 * reach) ^ 2 or wet <= 0) then
			self._puddles[id] = nil
		end
	end
end

function Rain:Step(dt: number, camera: CFrame, share: number)
	self._time += dt
	self._wet =
		math.clamp(self._wet + (if share > 0.05 then dt / FILLS * min(1, share * 1.6) else -dt / DRIES), 0, 1)
	if self._time > self._look then
		self._look = self._time + 0.35
		if self._wet > 0 or next(self._puddles) then
			self:_pools(camera.Position)
		end
	end
	local quality = self._ctx.Prefs.Quality()
	if share <= 0.02 or self._sky and self._quality ~= quality then
		self:_unmake()
	end
	if share <= 0.02 then
		return
	end
	if not self._sky then
		self:_make(quality)
	end
	local eye = camera.Position
	local big = math.clamp((eye.Y - max(0, Ground.Height(eye.X, eye.Z))) / HIGH, 1, 6)
	if math.abs(big - self._big) > 0.25 * self._big then
		self:_size(big)
	end
	big = self._big
	local look = camera.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local way = if flat.Magnitude > 0.05
		then flat.Unit
		else Vector3.new(camera.UpVector.X, 0, camera.UpVector.Z).Unit
	self._sky.CFrame = CFrame.lookAt(Vector3.zero, way)
		+ eye
		+ way * (NEAR + BOX.Z / 2) * big
		+ Vector3.new(0, 11 * big, 0)
	self._drops.Rate = DROPS[quality] * share * (if self._ctx.Prefs.Motion() then 1 else 0.4)
	for _, pad in self._pads do
		if self._time > pad.till then
			self:_move(pad, camera, way, share)
		end
	end
end

function Rain:Wet(): number
	return self._wet
end

function Rain:Puddle(x: number, z: number): boolean
	local row = self._puddles[floor(x / CELL) .. "," .. floor(z / CELL)]
	return row and (row.full or 0) > 0 and (row.x - x) ^ 2 + (row.z - z) ^ 2 < (3.6 * row.size * row.full) ^ 2
		or false
end

function Rain:Destroy()
	self:_unmake()
	for _, row in self._puddles do
		if row and row.thing then
			self._ctx.World.Kit:Drop(row.thing)
		end
	end
	table.clear(self._puddles)
end

return Rain
