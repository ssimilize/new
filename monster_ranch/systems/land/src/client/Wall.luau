--[[
	Wall: the front of a weather as one sees it coming (shared/Front): a ring of coloured air, as high as three Hills, that runs over the
	land and stops at its seams. What it has passed one sees through it, in its colour: half the meadow is golden and half is not yet.
	Its foot sweeps along what falls in this weather. Only for the seconds it runs; its parts are kept for the next one.

		local wall = Wall.new(ctx)
		wall:Step(land, front | nil, look, eye, now)      look = { low, high, fx, count, size, colour }, see Sky
		wall:Clear()      wall:Destroy()
		wall.shown -> number of parts that are seen
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Glow = require(ReplicatedStorage.Packages.Craft.Glow)
local Front = require(ReplicatedStorage.Systems.Land.Front)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local Wall = {}
Wall.__index = Wall

local SIDES = 36
-- from, to (studs over the water), how clear: thick below, gone above
local BANDS = { { -40, 46, 0.42 }, { 46, 112, 0.6 }, { 112, 196, 0.76 }, { 196, 300, 0.89 } }
local FEW = { BANDS[1], { 46, 190, 0.74 } } -- on a weak phone
local BEHIND = 0.4 -- so much of what is still see-through goes once one is inside of it
local SEEN = 2600
local SWEEP = Vector3.new(150, 40, 10)
local LOUD = 0.5
local NEAR = 24

local function flat(at: Vector3, x: number, z: number): number
	return math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
end

function Wall.new(ctx: any): any
	return setmetatable({ _ctx = ctx, _parts = {}, shown = 0 }, Wall)
end

local function pane(): Part
	local part = Instance.new("Part")
	part.Name = "Front"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Material = Enum.Material.Neon
	part.Transparency = 1
	part.Parent = workspace
	return part
end

function Wall:_begin(look: any)
	local Stage = self._ctx.Stage
	self._look = look
	self._bands = if self._ctx.Prefs.Quality() <= 1 then FEW else BANDS
	local foot = Instance.new("Part")
	foot.Name = "FrontFoot"
	foot.Anchored, foot.CanCollide, foot.CanQuery, foot.CanTouch, foot.CastShadow =
		true, false, false, false, false
	foot.Transparency, foot.Size = 1, SWEEP
	foot.Parent = workspace
	self._foot = foot
	self._fx = Stage.Fx:Loop(look.fx, foot, {
		count = look.count * (if self._ctx.Prefs.Motion() then 2.5 else 0.6),
		size = (look.size or 1) * 1.6,
		colour = look.colour,
	})
	self._noise = Stage.Sound:Loop("wind", { volume = 0.01, pitch = 0.9 })
	for i, band in self._bands do
		local share = (i - 1) / (#self._bands - 1)
		local colour = Glow.colour(look.low:Lerp(look.high, share))
		for k = 1, SIDES do
			local n = (i - 1) * SIDES + k
			local part = self._parts[n] or pane()
			part.Color, part.Transparency = colour, 1
			self._parts[n] = part
			part:SetAttribute("Clear", band[3])
		end
	end
end

function Wall:Clear()
	if not self._look then
		return
	end
	self._look = nil
	self.shown = 0
	self._fx:Stop()
	self._noise:Stop(1.2)
	self._foot:Destroy()
	for _, part in self._parts do
		part.Transparency = 1
	end
end

function Wall:Step(land: string?, front: any, look: any, eye: Vector3, now: number)
	if not (land and front and look and Front.runs(front, now)) then
		self:Clear()
		return
	end
	local row = Lands.ById[land]
	if flat(eye, row.x, row.z) > SEEN then
		self:Clear()
		return
	end
	if self._look ~= look then
		self:Clear()
		self:_begin(look)
	end
	local r = Front.radius(land, front, now)
	local eyes = flat(eye, front.x, front.z)
	local inside = eyes < r
	-- It is born out of nothing and thins out at the far seam.
	local t = (now - front.at) / Front.SECONDS
	local born = math.min(1, t * 8, (1 - t) * 6)
	local wide = 2 * r * math.tan(math.pi / SIDES) + 1
	local half = Lands.SIDE / 2 + wide * 0.35
	local shown = 0
	for k = 1, SIDES do
		local a = k / SIDES * 2 * math.pi
		local x, z = front.x + math.sin(a) * r, front.z + math.cos(a) * r
		local here = math.abs(x - row.x) < half and math.abs(z - row.z) < half
		for i, band in self._bands do
			local part = self._parts[(i - 1) * SIDES + k]
			if here then
				local clear = band[3]
				if inside then
					clear += (1 - clear) * BEHIND
				end
				part.Size = Vector3.new(wide, band[2] - band[1], 2)
				-- its upper edge leans forward, like a wave
				part.CFrame = CFrame.new(x, (band[1] + band[2]) / 2, z)
					* CFrame.Angles(0, a, 0)
					* CFrame.new(0, 0, i * i * 2.2)
				part.Transparency = 1 - (1 - clear) * born
				shown += 1
			elseif part.Transparency < 1 then
				part.Transparency = 1
			end
		end
	end
	self.shown = shown
	-- Its foot where it is nearest to the eye.
	local way = math.atan2(eye.X - front.x, eye.Z - front.z)
	local fx, fz = front.x + math.sin(way) * r, front.z + math.cos(way) * r
	self._foot.CFrame = CFrame.new(fx, Ground.Height(fx, fz) + SWEEP.Y / 2, fz) * CFrame.Angles(0, way, 0)
	self._fx:Set(if math.abs(eyes - r) < NEAR then 0 else 1) -- nothing right before the lens
	self._noise:Set(LOUD * math.clamp(1 - math.abs(eyes - r) / 420, 0.02, 1), 0.9)
end

function Wall:Destroy()
	self:Clear()
	for _, part in self._parts do
		part:Destroy()
	end
	table.clear(self._parts)
end

return Wall
