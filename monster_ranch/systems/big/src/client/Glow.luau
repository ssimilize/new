--[[
	Glow: THE LIGHT in the world, as content/Light paints it. One maker for everybody, so that it looks the same wherever it is: around
	a rider, in the grass, out of a clash, in a bag, over a home.

		local glow = Glow.new(ctx)                      Big has one; others: ctx:Get("Big"):Glow(size, most?)
		local light = glow:Light(size, spare?) -> light | nil    nil: too many are out (MOST), it must do without; spare = so many
		                                                must stay free, for the lights of the one who plays here
		light:Put(at, size?)                            where it is; every frame it moves
		light:Show(share)                               0 gone .. 1 there
		light:Tail(on)                                  a ribbon of light behind it, for as long as it flies
		light:Stop()                                    back into the pool
		glow:Lamp(name, at | nil, reach?, bright?)      real light that falls on what is around: LAMPS of them, the first come;
		                                                by day a fifth of `bright` (Light.falls)
		glow:Step(dt)     glow:Count() -> lights that are out

	A light is a part that is not seen, with a picture that always looks at the eye: the glow, which turns, and the light before it. A
	part of Neon would be one flat yellow in the sun. It breathes; the sparks that rise from all of them come out of three emitters.
]]

local Light = require(game:GetService("ReplicatedStorage").Content.Light)

local V3 = Vector3.new
local max, min, sin, clamp = math.max, math.min, math.sin, math.clamp
local TAU = math.pi * 2

local MOST = { 30, 48, 64 } -- by quality
local LAMPS = 2
local SIDE = 128 -- pixels of each of the two pictures
local WIDE = Light.HALO_WIDE -- the whole picture, in diameters of the light
local INNER = 1 / (Light.ORB * WIDE)
local AWAY = CFrame.new(0, -4000, 0)
local CLOSE = 0.05 -- a light this large (diameter / way to it) breathes in every frame: each write lays its gui out again
local NEAR = 0.012 -- this large in every fourth, a smaller one now and then
local SPARK = { 0.8, 2.4, 1e9 } -- up to this size; one emitter each
local OFTEN = 0.55 -- seconds between two sparks of one light

local Glow = {}
Glow.__index = Glow
local One = {}
One.__index = One

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local made = Instance.new(class)
	for key, value in props do
		(made :: any)[key] = value
	end
	made.Parent = parent
	return made
end

local function numbers(list: { { number } }): NumberSequence
	local keys = {}
	for i, key in list do
		keys[i] = NumberSequenceKeypoint.new(key[1], key[2])
	end
	return NumberSequence.new(keys)
end

function Glow.new(ctx: any): any
	local folder = make("Folder", workspace, { Name = "Glow" })
	ctx.Bin:Add(folder)
	local self = setmetatable({
		ctx = ctx,
		folder = folder,
		idle = {},
		out = {},
		made = 0,
		clock = 0,
		turn = 0,
		parts = {},
		places = {},
		lamps = {},
		sparks = {},
	}, Glow)
	ctx.Bin:Add(task.spawn(function()
		self:_paint()
	end))
	return self
end

-- The two pictures, a little in every frame. Until they are there a built-in one stands in.
function Glow:_paint()
	local Picture = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Stage.Picture)
	local began = os.clock()
	local function between()
		if os.clock() - began > 0.002 then
			task.wait()
			began = os.clock()
		end
	end
	local orb = Picture.from(Light.draw(Light.orb, SIDE, between), SIDE)
	local halo = Picture.from(Light.draw(Light.glow, SIDE, between), SIDE)
	if orb and halo then
		self.pictures = { orb = orb, halo = halo }
		for _, list in { self.idle, self.out } do
			for _, one in list do
				self:_dress(one)
			end
		end
	end
end

function Glow:_dress(one: any)
	local pictures = self.pictures
	if pictures then
		one.halo.ImageContent, one.halo.ImageColor3 = pictures.halo, Color3.new(1, 1, 1)
		one.orb.ImageContent, one.orb.ImageColor3 = pictures.orb, Color3.new(1, 1, 1)
	else
		self.ctx.Stage.Fx:Sprite(one.halo, "glow")
		self.ctx.Stage.Fx:Sprite(one.orb, "coin")
		one.halo.ImageColor3, one.orb.ImageColor3 = Light.HALO, Light.GOLD
	end
	if one.tint then -- the painted glow is honey through and through: no colour makes it blue
		self.ctx.Stage.Fx:Sprite(one.halo, "glow")
		one.halo.ImageColor3 = one.tint
	end
end

function Glow:_make(): any
	self.made += 1
	local part = make("Part", nil, {
		Name = "Light",
		Size = Vector3.one * 0.2,
		Transparency = 1,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		CFrame = AWAY,
	})
	local gui = make("BillboardGui", part, {
		LightInfluence = 0,
		Brightness = 1.25, -- a little more than white: that is where the picture blooms
		Size = UDim2.fromScale(WIDE, WIDE),
		ResetOnSpawn = false,
	})
	local middle =
		{ AnchorPoint = Vector2.one / 2, Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }
	local halo, orb = make("ImageLabel", nil, middle), make("ImageLabel", nil, middle)
	halo.Name, halo.Size, halo.ZIndex, halo.Parent = "Halo", UDim2.fromScale(1, 1), 1, gui
	orb.Name, orb.Size, orb.ZIndex, orb.Parent = "Orb", UDim2.fromScale(INNER, INNER), 2, gui
	part.Parent = self.folder
	local one = setmetatable({
		glow = self,
		part = part,
		gui = gui,
		halo = halo,
		orb = orb,
		size = 0,
		seed = self.made * 0.618 % 1,
		at = V3(0, -4000, 0),
	}, One)
	self:_dress(one)
	return one
end

function Glow:Light(size: number, spare: number?): any
	if #self.out >= MOST[self.ctx.Prefs.Quality()] - (spare or 0) then
		return nil
	end
	local one = table.remove(self.idle) or self:_make()
	one.on, one.share, one.spark = true, 1, OFTEN * one.seed
	one.gui.Enabled = true
	one.orb.ImageTransparency, one.halo.ImageTransparency = 0, 0
	one:_size(size)
	table.insert(self.out, one)
	return one
end

function Glow:Count(): number
	return #self.out
end

function One:_size(size: number)
	if math.abs(size - self.size) > self.size * 0.03 then
		self.size = size
		local wide = size * WIDE
		self.gui.Size = UDim2.new(wide, 4, wide, 4) -- from far away it is still a dot
		self.gui.StudsOffset = V3(0, 0, size * 1.2) -- towards the eye: the grass it lies in does not cut the glow
		if self.tail then
			self:_ends()
		end
	end
end

function One:Put(at: Vector3, size: number?)
	self.at, self.moved = at, true
	if size then
		self:_size(size)
	end
end

function One:Show(share: number)
	if math.abs(share - self.share) > 0.02 or (share == 0 or share == 1) and share ~= self.share then
		self.share = share
		self.orb.ImageTransparency, self.halo.ImageTransparency = 1 - share, 1 - share
		self.gui.Enabled = share > 0
	end
end

-- The glow and the tail in another colour, the light itself stays golden: whose it is. nil = as they all are.
function One:Tint(colour: Color3?)
	if colour == self.tint then
		return
	end
	self.tint = colour
	self.glow:_dress(self)
	if self.tail then
		self:_dye()
	end
end

function One:_dye()
	local colour = self.tint
	self.tail.trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Light.HOT),
		ColorSequenceKeypoint.new(0.35, colour or Light.GOLD),
		ColorSequenceKeypoint.new(1, colour or Light.AMBER),
	})
end

function One:_ends()
	local tail = self.tail
	tail.a.Position, tail.b.Position = V3(0, self.size * 0.42, 0), V3(0, -self.size * 0.42, 0)
end

function One:Tail(on: boolean)
	local tail = self.tail
	if on and not tail then
		tail = {
			a = make("Attachment", self.part, {}),
			b = make("Attachment", self.part, {}),
		}
		tail.trail = make("Trail", nil, {
			FaceCamera = true,
			LightInfluence = 0,
			LightEmission = 0.55,
			Lifetime = 0.42,
			MinLength = 0.05,
			Transparency = numbers({ { 0, 0.15 }, { 0.5, 0.5 }, { 1, 1 } }),
			WidthScale = numbers({ { 0, 1 }, { 0.4, 0.55 }, { 1, 0 } }),
			Attachment0 = tail.a,
			Attachment1 = tail.b,
			Enabled = false,
		})
		tail.trail.Parent = self.part
		self.tail = tail
		self:_dye()
		self:_ends()
	end
	if tail and tail.on ~= on then
		tail.on = on
		if on then
			tail.fresh = 2 -- it is there first, then it draws: no line from where it lay in the pool
		else
			tail.trail.Enabled = false
		end
	end
end

function One:Stop()
	if not self.on then
		return
	end
	self.on = false
	self:Tail(false)
	self:Tint(nil)
	self.gui.Enabled = false
	self.moved = false
	local out = self.glow.out
	local index = table.find(out, self)
	if index then
		out[index] = out[#out]
		out[#out] = nil
	end
	table.insert(self.glow.idle, self)
end

-- ─── Sparks and lamps ────────────────────────────────────────────────────────────────

function Glow:_anchor(): any
	if not self.anchor then
		self.anchor = make("Part", self.folder, {
			Name = "Anchor",
			Size = Vector3.one,
			Transparency = 1,
			Anchored = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			CFrame = CFrame.identity,
		})
	end
	return self.anchor
end

function Glow:_emitter(class: number): any
	local one = self.sparks[class]
	if not one then
		local size = ({ 0.45, 1.5, 4 })[class]
		local host = make("Attachment", self:_anchor(), {})
		local emitter = make("ParticleEmitter", nil, {
			Enabled = false,
			LightEmission = 0.8,
			LightInfluence = 0,
			Color = ColorSequence.new(Light.CORE, Light.GOLD),
			Size = numbers({ { 0, 0 }, { 0.15, size * 0.55 }, { 0.6, size * 0.4 }, { 1, 0 } }),
			Transparency = numbers({ { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.8, 1.5),
			Speed = NumberRange.new(size * 1.2, size * 2.4),
			Acceleration = V3(0, size * 1.2, 0),
			Drag = 1.2,
			SpreadAngle = Vector2.new(38, 38),
			EmissionDirection = Enum.NormalId.Top,
			Rotation = NumberRange.new(-40, 40),
			RotSpeed = NumberRange.new(-90, 90),
		})
		self.ctx.Stage.Fx:Sprite(emitter, "spark")
		emitter.Parent = host
		one = { host = host, emitter = emitter }
		self.sparks[class] = one
	end
	return one
end

function Glow:Lamp(name: string, at: Vector3?, reach: number?, bright: number?)
	local lamp = self.lamps[name]
	if not at then
		if lamp and lamp.light.Enabled then
			lamp.light.Enabled = false
		end
		return
	end
	if not lamp then
		local count = 0
		for _ in self.lamps do
			count += 1
		end
		if count >= LAMPS then
			return
		end
		local host = make("Attachment", self:_anchor(), {})
		lamp = { host = host, light = make("PointLight", host, { Color = Light.GOLD, Shadows = false }) }
		self.lamps[name] = lamp
	end
	lamp.host.Position = at
	lamp.light.Enabled = true
	if reach and math.abs(reach - lamp.light.Range) > 0.5 then
		lamp.light.Range = min(reach, 60)
	end
	if bright then
		local now = self.ctx.Stage.Light.Now
		bright *= if now then Light.falls(now.bright) else 1
		if math.abs(bright - lamp.light.Brightness) > 0.02 then
			lamp.light.Brightness = bright
		end
	end
end

function Glow:Step(dt: number)
	self.clock += dt
	self.turn = (self.turn + Light.TURN * dt) % 360
	local eye = workspace.CurrentCamera
	local from = if eye then eye.CFrame.Position else Vector3.zero
	table.clear(self.parts)
	table.clear(self.places)
	local rising: { [number]: any } = {}
	local n = 0
	self.beat = (self.beat or 0) + 1
	for index, one in self.out do
		if one.moved then
			one.moved = false
			n += 1
			self.parts[n], self.places[n] = one.part, CFrame.new(one.at)
		end
		local tail = one.tail
		if tail and tail.fresh then
			tail.fresh -= 1
			if tail.fresh <= 0 then
				tail.fresh = nil
				tail.trail.Enabled = tail.on
			end
		end
		if one.share > 0 then
			local large = one.size / max((one.at - from).Magnitude, 1)
			if large > CLOSE or (index + self.beat) % (if large > NEAR then 4 else 9) == 0 then
				local breath = sin((self.clock / Light.BREATH + one.seed) * TAU)
				local halo = 0.9 + 0.1 * breath
				one.halo.Size = UDim2.fromScale(halo, halo)
				one.halo.Rotation = self.turn * (if one.seed > 0.5 then 1 else -1) + one.seed * 360
				local orb = INNER * (1 - 0.03 * breath) -- the glow goes out while the light itself draws in: a heart
				one.orb.Size = UDim2.fromScale(orb, orb)
			end
			if large > NEAR * 0.7 then
				one.spark -= dt
				if one.spark <= 0 then
					local class = if one.size < SPARK[1] then 1 elseif one.size < SPARK[2] then 2 else 3
					if not rising[class] then -- one a frame out of each emitter: it stands in one place at a time
						rising[class] = one
						one.spark = OFTEN * (0.6 + 0.8 * ((one.seed * 7 + self.clock * 3.7) % 1))
					end
				end
			end
		end
	end
	if n > 0 then
		workspace:BulkMoveTo(self.parts, self.places, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for class, one in rising do
		local spark = self:_emitter(class)
		local a = self.clock * 11 + one.seed * TAU
		local r = one.size * 0.45
		spark.host.Position = one.at + V3(math.cos(a) * r, clamp(sin(a * 1.7), -0.3, 1) * r, math.sin(a) * r)
		spark.emitter:Emit(1)
	end
end

return Glow
