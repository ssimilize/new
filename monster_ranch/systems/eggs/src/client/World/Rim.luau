--[[
	Rim: the paw prints on the cloth around the nest at home.

		local rim = Rim.new(ctx, cradle)            cradle = CFrame on the ground
		rim:Set(world, count)                       so many are there, at once
		rim:Stamp(world, index)                     a twin presses her paw: this one falls onto the cloth. The last one makes
		                                            all of them light up in a row
		rim:Give(egg)                               all of them light up and jump into the egg, within the second of light
		rim:Settle()                                whatever still moves is done at once
		rim:Busy() -> boolean                       something moves
		rim:Step(dt)     rim:Destroy()
		rim.World, rim.Count                        what is there, or will be when nothing moves any more

	A full nest keeps glowing, softly: its next egg is somebody new, or wears a new coat.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paws = require(ReplicatedStorage.Systems.Eggs.Paws)

local Puppet = require(script.Parent.Puppet)

type Any = any

local Rim = {}
Rim.__index = Rim

local FALL, SETTLE = 0.26, 0.34 -- seconds in the air, and until it lies still: 0.6 together
local LARGE = 2.6 -- times as big when it leaves her
local HIGH = 1.7 -- studs in front of the cloth
local HOLD = 0.14 -- seconds the last one lies there before the lights start
local NEAR = 60 -- studs: from further away nobody sees a full nest breathe
local ROW, FLASH = 0.065, 0.3 -- from light to light; how long one jumps
local LEAP = 0.36 -- from the cloth into the egg
local WARM = Color3.fromRGB(255, 232, 140)
local STEP = 2 ^ (2 / 12)

function Rim.new(ctx: Any, cradle: CFrame): Any
	local folder = Instance.new("Folder")
	folder.Name = "Prints"
	folder.Parent = workspace
	return setmetatable({
		_ctx = ctx,
		_at = cradle,
		_folder = folder,
		_puppet = Puppet.new(ctx, folder),
		_time = 0,
		_shown = {}, -- [layer] = the parts that were drawn: others came from the Kit since
		World = nil :: string?,
		Count = 0,
	}, Rim)
end

local function lit(world: string): Color3
	return Paws.colour(world):Lerp(WARM, 0.3)
end

function Rim:_put(index: number, light: boolean)
	local world = self.World
	local layer = self._puppet:Set(
		"print" .. index,
		if light then "toon/egg_paw_lit" else world .. "/egg_paw",
		{ scale = Paws.SCALE, rigid = true, colour = if light then lit(world) else nil }
	)
	layer.offset = Paws.slot(index)
	layer.lit = light
	return layer
end

function Rim:Set(world: string, count: number)
	count = math.clamp(count, 0, Paws.FULL)
	if self.World == world and self.Count == count and not self._stamp and not self._give then
		return
	end
	self._stamp, self._give, self._row = nil, nil, nil
	self.World, self.Count = world, count
	for index = 1, Paws.FULL do
		if index <= count then
			self:_put(index, count == Paws.FULL)
		else
			self._puppet:Set("print" .. index, nil)
		end
	end
	self._draw = true
end

function Rim:Stamp(world: string, index: number)
	if self._stamp or self.World ~= world or self.Count ~= index - 1 then
		self:Set(world, index - 1)
	end
	self.Count = index
	self:_put(index, false)
	self._stamp = { index = index, time = 0 }
	self:_pose()
end

function Rim:_land(index: number)
	local ctx = self._ctx
	local at = (self._at * Paws.slot(index)).Position
	ctx.Stage.Sound:Play("press", { at = at, pitch = 0.62, volume = 1.1 })
	ctx.Stage.Sound:Play("splat", { at = at, pitch = 0.9 + 0.03 * index, volume = 0.7 })
	ctx.Stage.Fx:Burst("splat", at, { colour = Paws.colour(self.World), size = 0.3 })
	ctx.Stage.Buzz("light")
end

function Rim:_light(index: number)
	self:_put(index, true)
	local ctx = self._ctx
	local at = (self._at * Paws.slot(index)).Position
	ctx.Stage.Sound:Play("star", { at = at, pitch = 0.8 * STEP ^ (index - 1), volume = 0.8 })
	ctx.Stage.Fx:Burst("sparkle", at, { colour = lit(self.World), size = 0.35, count = 0.5 })
end

function Rim:Give(egg: Any)
	if self.Count == 0 then
		return
	end
	self._stamp, self._row = nil, nil
	self._give = { egg = egg, time = 0, count = self.Count, gone = 0 }
	self.Count = 0
end

function Rim:Busy(): boolean
	return (self._stamp or self._row or self._give) ~= nil
end

function Rim:Settle()
	if self._stamp or self._give or self._row then
		local world, count = self.World, self.Count
		self._give = self._give or {} -- so that Set does not think that all is well
		self:Set(world, count)
	end
end

-- Where every print is right now.
function Rim:_pose()
	local layers = self._puppet.layers
	local stamp, give = self._stamp, self._give
	for index = 1, Paws.FULL do
		local layer = layers["print" .. index]
		if not layer then
			continue
		end
		local grown, offset = 1, Paws.slot(index)
		if stamp and stamp.index == index then
			local u = stamp.time / FALL
			if u < 1 then
				-- Out of the shell, turning, faster and faster.
				local fall = u * u
				grown = LARGE + (1 - LARGE) * fall
				offset *= CFrame.new(0, 0.9 * (1 - fall), HIGH * (1 - fall)) * CFrame.Angles(
					0,
					0,
					0.9 * (1 - fall)
				)
			else
				local v = math.min(1, (stamp.time - FALL) / SETTLE)
				grown = 1 + 0.42 * math.cos(v * 9.4) * (1 - v) ^ 2
			end
		end
		if self._row then
			local v = (self._row - (index - 1) * ROW) / FLASH
			if v > 0 and v < 1 then
				grown *= 1 + 0.5 * math.sin(v * math.pi)
				offset *= CFrame.new(0, 0, 0.35 * math.sin(v * math.pi))
			end
		elseif give then
			local v = math.clamp((give.time - (index - 1) * ROW) / LEAP, 0, 1)
			if v > 0 then
				local egg = give.egg
				local host = egg.Host
				local to = if host and host.Parent
					then self._at:PointToObjectSpace(host.Position)
					else Vector3.new(0, 2, 0)
				local from = offset.Position
				local pull = v * v * (3 - 2 * v)
				local over = Vector3.new(0, 1.6 * math.sin(v * math.pi), 0)
				offset = CFrame.new(from:Lerp(to, pull) + over) * offset.Rotation * CFrame.Angles(0, 0, 5 * v)
				grown = 1 + 0.6 * math.sin(v * math.pi) - 0.5 * v
			end
		elseif layer.lit then
			grown = 1 + 0.07 * math.sin(self._time * 3.4 - index * 0.7)
		end
		layer.offset, layer.grown = offset, grown
	end
	self._puppet:Draw(self._at, 1, 1)
end

function Rim:Step(dt: number)
	local layers = self._puppet.layers
	self._time += dt
	local stamp, give = self._stamp, self._give
	if stamp then
		local before = stamp.time
		stamp.time += dt
		if before < FALL and stamp.time >= FALL then
			self:_land(stamp.index)
		end
		if self.Count == Paws.FULL and stamp.time >= FALL + HOLD then
			self._stamp, self._row = nil, 0
			self:_light(1)
		elseif stamp.time >= FALL + SETTLE then
			self._stamp = nil
			self._draw = true
		end
	elseif self._row then
		local before = self._row
		self._row += dt
		for index = 2, Paws.FULL do
			local from = (index - 1) * ROW
			if before < from and self._row >= from then
				self:_light(index)
			end
		end
		if self._row >= Paws.FULL * ROW + FLASH then
			self._row = nil
		end
	elseif give then
		give.time += dt
		for index = give.gone + 1, give.count do
			if give.time < (index - 1) * ROW + LEAP then
				break
			end
			give.gone = index
			self._puppet:Set("print" .. index, nil)
			if give.egg.Host and give.egg.Host.Parent then
				give.egg:Kick(0.25)
				self._ctx.Stage.Sound:Play(
					"star",
					{ at = give.egg.Host, pitch = 0.8 * STEP ^ (index - 1), volume = 0.7 }
				)
			end
		end
		if give.gone >= give.count then
			self._give = nil
		end
	end
	local busy = self._draw or self._stamp or self._row or self._give
	self._look = (self._look or 0) - dt
	if self._look <= 0 then
		self._look = 0.5
		local camera = workspace.CurrentCamera
		self._near = camera ~= nil and (camera.CFrame.Position - self._at.Position).Magnitude < NEAR
	end
	for id, layer in layers do
		if layer.lit and self._near then
			busy = true
		end
		if self._shown[id] ~= layer.parts then
			self._shown[id] = layer.parts
			busy = true
		end
	end
	if busy then
		self._draw = nil
		self:_pose()
	end
end

function Rim:Destroy()
	self._puppet:Destroy()
	self._folder:Destroy()
end

return Rim
