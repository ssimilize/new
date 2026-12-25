--[[
	Fx: plays the recipes of Effects.luau from pools: particle emitters, debris, pillars of light, lamps, trails. What is
	on the screen instead of in the world (Fly, Pop, Flash, Lines, Edge, Confetti) stands in Screen.luau and is part of Stage.Fx
	as well.

		fx:Burst("land", where, { colour, size, count, glow, normal, ground, craft })
		                         where: Vector3, CFrame (its up is the plane of flat things), part or attachment
		                         size: 1 is the player, 6 a big pet; ground: height on which debris bounces
		                         craft: colours, dust and debris of that world instead of the one the player is in
		                         ride: a part that moves: the particles go with it; stream: Vector3, a wind that bends them away
		fx:Wave(where, options)  the ring that goes over the ground
		fx:Loop("comet", part or attachment, options) -> { Set(self, strength 0..1), Stream(self, wind), Stop(self) }
		                         life: times as long as written; count: times as many
		fx:Trail(part, { colour, width, life, glow, solid, at, a, b }) -> { Stop(self) }
		                         at: aside; a, b: ends of the ribbon in the part; solid: paint instead of light
		fx:Sprite(emitter, name) one of the little pictures for an emitter of your own
						fx.Throw = fn(place, element) -> boolean, place? | nil      whoever has a picture of its own (ring) is asked for each element of a
		                         burst first: true = done, or left out; else a place that suits it better (keep the given one as it is)

		fx:World(id)             colours, dust and debris of this world
		fx:Craft(id?) -> id      what this world (nil: the one here) is made of; a dream (content/Dreams) names one of the nine
		fx:Clear()               everything gone now
		fx:Bright("impact", options) -> boolean     whether that burst lights up a wide disc (WIDE studs or more) now

	Who wants it calm (Prefs.Motion off) sees no flash: a burst leaves its wide bright disc out, the rest of it plays.

	Everything runs on the time of the stage. Counts follow the quality and fall with distance; when the pools are
	used up small effects are left out before big ones. Eight seconds after the last one the pools are emptied.
]]

local Packages = game:GetService("ReplicatedStorage").Packages
local Rng = require(Packages.Rng)
local Worlds = require(game:GetService("ReplicatedStorage").Content.Worlds)

local Curves = require(script.Parent.Curves)
local Effects = require(script.Parent.Effects)
local Fevers = require(script.Parent.Fevers)
local Where = require(script.Parent.Where)

local EMITTERS = { 14, 26, 40 } -- by quality
local CHUNKS = { 10, 24, 48 }
local COUNT = { 0.4, 0.75, 1 }
local LAMPS, PILLARS = 3, 3
local TRAILS = { 6, 10, 14 }
local BIG = 5 -- a recipe with this many elements may use the last quarter of a pool
local IDLE = 8
local WIDE = 12 -- studs: a bright disc of this size is a flash
local NEAR = 8 -- a clod so many times its size from the lens is an eighth of the picture high: nearer it is not shown
local COVERS = 0.28 -- one puff of dust is at most this share of the picture high, however big the one is who threw it up

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local GOLD, ROSE = Color3.fromRGB(255, 207, 56), Color3.fromRGB(255, 92, 138)

local Fx = {}
Fx.__index = Fx

-- What dust and debris are made of. No Fabric: it is far too dark for bright colours (engine-facts.md section 8).
Fx.CRAFT = {
	toon = { puff = "puff", material = "SmoothPlastic", shape = "Block" },
	jelly = { puff = "bubble", material = "SmoothPlastic", shape = "Ball", clear = 0.3 },
	clay = { puff = "smoke", material = "Plaster", shape = "Block" },
	plush = { puff = "wool", material = "Snow", shape = "Ball" },
	foil = { puff = "smoke", material = "Foil", shape = "Wedge" },
	painted = { puff = "brush", material = "SmoothPlastic", shape = "Ball" },
	film = { puff = "puff", material = "SmoothPlastic", shape = "Block" },
	fluff = { puff = "wool", material = "Snow", shape = "Ball" },
	moon = { puff = "smoke", material = "Limestone", shape = "Wedge" },
}

Fx.FEVER = Fevers.EDGE -- the rim of the picture while it lasts, by craft

function Fx.new(steps: any, speed: () -> number, sprites: any)
	local folder = Instance.new("Folder")
	folder.Name = "StageFx"
	folder.Parent = workspace
	local self = setmetatable({
		_steps = steps,
		_speed = speed,
		_sprites = sprites,
		_folder = folder,
		_rng = Rng.new(),
		_time = 0,
		_quiet = 0,
		_level = 2,
		_later = {}, -- elements that wait: { at, element, place }
		_emitters = {}, -- { emitter, host, ends, loop? }
		_chunks = {},
		_pillars = {},
		_lamps = {},
		_trails = {},
		Calm = function(): boolean -- the stage puts Prefs.Motion here
			return false
		end,
		Sent = 0, -- particles sent by bursts since the start, for the cost table
	}, Fx)
	self:World("toon")
	return self
end

function Fx:Quality(level: number)
	self._level = level
end

local DUST: { [string]: Color3 } = { toon = Color3.fromRGB(255, 241, 214) } -- cream; dust of the grass was green smoke

function Fx:World(id: string)
	local world = Worlds.ById[id]
	if world then
		self._world = world
		self._craft = Fx.CRAFT[self:Craft()]
		-- Dust is what the ground is made of, well lighter than the ground, or darker where the ground is white.
		local base = world.colours.base
		local _, s, v = base:ToHSV()
		self._dust = if DUST[world.id]
			then DUST[world.id]
			elseif s < 0.1 and v > 0.9 then world.colours.second
			else base:Lerp(world.colours.third, 0.25):Lerp(WHITE, 0.55)
	end
end

function Fx:Craft(id: string?): string
	local world: any = if id then Worlds.ById[id] else self._world
	return world and world.craft or id or world.id
end

-- The colours of one effect.
function Fx:_palette(colour: Color3?, craft: string?): { [string]: Color3 }
	local own = (if craft then Worlds.ById[craft] else self._world).colours
	local main = colour or own.accent
	return {
		main = main,
		light = main:Lerp(WHITE, 0.55),
		dark = main:Lerp(BLACK, 0.35),
		deep = main:Lerp(own.ink, 0.6),
		dust = self._dust,
		white = WHITE,
		ink = own.ink,
		gold = GOLD,
		rose = colour or ROSE,
		base = own.base,
		second = if colour then main:Lerp(own.second, 0.6) else own.second,
		third = own.third,
		accent = own.accent,
	}
end

function Fx:_wake()
	self._quiet = 0
	if not self._job then
		self._job = self._steps:Add(function(dt)
			self:_step(dt * self._speed(), dt)
		end, { name = "Stage.Fx" })
	end
end

-- ─── Particles ──────────────────────────────────────────────────────────────────────

local function sequence(curve: any, by: number): NumberSequence
	if type(curve) == "number" then
		return NumberSequence.new(curve * by)
	end
	local keys = {}
	for index, key in curve do
		keys[index] = NumberSequenceKeypoint.new(key[1], key[2] * by)
	end
	return NumberSequence.new(keys)
end

local LAST_THIRD = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.67, 0),
	NumberSequenceKeypoint.new(1, 1),
})
local FLUTTER = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.2, 1.6),
	NumberSequenceKeypoint.new(0.4, -0.6),
	NumberSequenceKeypoint.new(0.6, 1.8),
	NumberSequenceKeypoint.new(0.8, -0.4),
	NumberSequenceKeypoint.new(1, 1.4),
})
local FLAT = NumberSequence.new(0)

local function opacity(curve: any): NumberSequence
	if not curve then
		return LAST_THIRD
	end
	local keys = {}
	for index, key in curve do
		keys[index] = NumberSequenceKeypoint.new(key[1], 1 - key[2])
	end
	return NumberSequence.new(keys)
end

local function colours(palette: any, wanted: any): ColorSequence
	if type(wanted) == "table" then
		return ColorSequence.new(palette[wanted[1]], palette[wanted[2]])
	elseif typeof(wanted) == "Color3" then
		return ColorSequence.new(wanted)
	end
	return ColorSequence.new(palette[wanted or "main"])
end

-- A free emitter, or a new one, or nil when `most` run.
function Fx:_emitter(most: number): any
	local free
	for index = #self._emitters, 1, -1 do
		local entry = self._emitters[index]
		if entry.gone then
			table.remove(self._emitters, index)
		elseif not entry.loop and entry.ends <= self._time then
			free = entry
		end
	end
	if free then
		return if self:_running() < most then free else nil
	elseif #self._emitters >= most then
		return nil
	end
	local host = Instance.new("Part")
	host.Name = "Fx"
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch = true, false, false, false
	host.CastShadow = false
	host.Transparency = 1
	host.Parent = self._folder
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Parent = host
	local entry = { emitter = emitter, host = host, ends = 0 }
	table.insert(self._emitters, entry)
	return entry
end

function Fx:_running(): number
	local count = 0
	for _, entry in self._emitters do
		count += if entry.loop or entry.ends > self._time then 1 else 0
	end
	return count
end

local SPHERE, CYLINDER, BOX =
	Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShape.Box

local function biggest(curve: any): number
	if type(curve) == "number" then
		return curve
	end
	local most = 0
	for _, key in curve do
		most = math.max(most, key[2])
	end
	return most
end

-- How large the pictures of an element are. Dust stands between the lens and what it is about: seen from near a giant's puff
-- would hide the whole fight, so it grows with whoever throws it up only until it would cover too much.
function Fx:_wide(element: any, place: any): number
	local camera = workspace.CurrentCamera
	if element.colour ~= "dust" or element.lie or place.ride or not camera then
		return place.size
	end
	local away = (camera.CFrame.Position - place.cframe.Position).Magnitude
	local high = 2 * away * math.tan(math.rad(camera.FieldOfView) / 2)
	return math.min(place.size, COVERS * high / biggest(element.size or 1))
end

function Fx:_dress(emitter: any, element: any, place: any)
	local s, palette = place.size, place.palette
	local slow = s ^ 0.4 -- big things take their time
	local fast = s ^ 0.6
	local sprite = if element.sprite == "puff" then (place.craft or self._craft).puff else element.sprite
	self._sprites:Put(emitter, sprite)
	emitter.Color = colours(palette, element.colour)
	emitter.Size = sequence(element.size or 1, if place.cframe then self:_wide(element, place) else s)
	emitter.Transparency = opacity(element.see)
	emitter.Squash = if element.squash then FLUTTER else FLAT
	emitter.Lifetime = NumberRange.new(element.life[1] * slow, element.life[2] * slow)
	local glow = math.clamp((element.glow or 0) + (place.glow or 0), 0, 1)
	emitter.LightEmission = glow
	emitter.LightInfluence = 0.6 * (1 - glow)
	emitter.Brightness = 1 + glow * 0.6
	emitter.Drag = (element.drag or 0) / slow
	emitter.Acceleration = Vector3.new(0, -(element.gravity or 0) * s ^ 0.3, 0)
		+ (place.stream or Vector3.zero)
	emitter.LockedToPart = place.ride ~= nil
	local turn = element.turn or 0
	emitter.RotSpeed = NumberRange.new(-turn / slow, turn / slow)
	local level = element.aim or (turn < 30 and not element.lie)
	emitter.Rotation = if element.aim
		then NumberRange.new(0)
		elseif level then NumberRange.new(-14, 14)
		else NumberRange.new(0, 360)
	emitter.Orientation = if element.lie
		then Enum.ParticleOrientation.VelocityPerpendicular
		elseif element.aim then Enum.ParticleOrientation.VelocityParallel
		else Enum.ParticleOrientation.FacingCamera
	-- One big picture facing the camera stands in front of what it comes from; rays shine from behind it.
	emitter.ZOffset = if element.lie
		then 0.4
		elseif element.behind then -3 * s
		elseif (element.n or 9) <= 2 then math.min(biggest(element.size) * s * 0.5, 30)
		else 0

	local from = element.from or "point"
	local shape, spread = BOX, 0
	local inout, style = Enum.ParticleEmitterShapeInOut.Outward, Enum.ParticleEmitterShapeStyle.Volume
	if from == "ball" then
		shape = SPHERE
	elseif from == "ring" then
		shape, style = CYLINDER, Enum.ParticleEmitterShapeStyle.Surface
	elseif from == "in" then
		shape, style = SPHERE, Enum.ParticleEmitterShapeStyle.Surface
		inout = Enum.ParticleEmitterShapeInOut.Inward
	elseif from == "up" or from == "down" then
		spread = element.spread or 30
	elseif from == "box" then
		spread = 180
	end
	emitter.Shape, emitter.ShapeStyle, emitter.ShapeInOut = shape, style, inout
	emitter.EmissionDirection = if from == "down" then Enum.NormalId.Bottom else Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.new(spread, spread)
	local pace = element.speed
	emitter.Speed = if element.lie or not pace
		then NumberRange.new(if element.lie then 0.02 else 0)
		else NumberRange.new(pace[1] * fast, pace[2] * fast)
	return slow
end

local function room(element: any, s: number): Vector3
	local wide = math.max((element.room or 0.1) * 2 * s, 0.05)
	return if element.from == "ring" then Vector3.new(wide, 0.1, wide) else Vector3.one * wide
end

function Fx:_puff(element: any, place: any)
	local most = EMITTERS[self._level]
	local entry = self:_emitter(if place.big then most else most * 3 // 4)
	if not entry then
		return
	end
	local n = element.n
	if n > 2 then
		n = math.max(2, math.round(n * COUNT[self._level] * place.count))
	end
	local slow = self:_dress(entry.emitter, element, place)
	entry.host.Size = room(element, place.size)
	entry.host.CFrame = place.cframe
	entry.emitter.TimeScale = self._speed()
	entry.emitter:Emit(n)
	self.Sent += n
	entry.ends = self._time + element.life[2] * slow + 0.1
	entry.ride = place.ride
end

-- ─── Debris, pillars, lamps ─────────────────────────────────────────────────────────

local SHAPES = { "Block", "Wedge", "Ball" }

function Fx:_debris(element: any, place: any)
	local rng, s = self._rng, place.size
	local n = math.max(2, math.round(element.n * COUNT[self._level] * place.count))
	local craft = place.craft
	local tones = element.colour or "main"
	for _ = 1, n do
		local chunk
		for _, other in self._chunks do
			if other.ends <= self._time then
				chunk = other
				break
			end
		end
		if not chunk then
			if #self._chunks >= CHUNKS[self._level] then
				return
			end
			local part = Instance.new("Part")
			part.Name = "Debris"
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.CastShadow = false
			part.Parent = self._folder
			chunk = { part = part }
			table.insert(self._chunks, chunk)
		end
		local part = chunk.part
		local big = element.size * s * rng:Float(0.55, 1.4)
		chunk.size = Vector3.new(big, big * (element.flat or rng:Float(0.5, 1)), big * rng:Float(0.7, 1.1))
		part.Shape = (Enum :: any).PartType[element.shape or if rng:Chance(0.65)
			then craft.shape
			else rng:Pick(SHAPES)]
		if part.Shape == Enum.PartType.Ball then
			chunk.size = Vector3.one * big * 0.8
		elseif part.Shape == Enum.PartType.Cylinder then
			chunk.size = Vector3.new(big * (element.flat or 0.3), big, big)
		end
		part.Material = (Enum :: any).Material[craft.material]
		part.Transparency = craft.clear or 0
		local tone = if type(tones) == "table" then rng:Pick(tones) else tones
		part.Color = (place.palette[tone] :: Color3):Lerp(
			if rng:Chance(0.5) then WHITE else BLACK,
			rng:Float(0, 0.18)
		)
		local angle = rng:Float(0, 2 * math.pi)
		local pace = rng:Float(element.speed[1], element.speed[2]) * s ^ 0.6
		local steep = rng:Float(0.7, 1.25)
		chunk.velocity = place.cframe:VectorToWorldSpace(
			Vector3.new(math.cos(angle) * math.cos(steep), math.sin(steep), math.sin(angle) * math.cos(steep))
		) * pace
		chunk.at = place.cframe.Position + Vector3.new(math.cos(angle), 0.3, math.sin(angle)) * s
		chunk.turn = CFrame.Angles(angle, steep, 0)
		chunk.spin = Vector3.new(rng:Float(-1, 1), rng:Float(-1, 1), rng:Float(-1, 1)) * 14 / s ^ 0.4
		chunk.ground = (place.ground or place.cframe.Position.Y) + chunk.size.Y / 2
		chunk.life = rng:Float(element.life[1], element.life[2]) * s ^ 0.4
		chunk.ends = self._time + chunk.life
		chunk.pull = 60 * s ^ 0.3 * (element.float or 1)
		chunk.shown = true
		part.Size = chunk.size
	end
end

function Fx:_moveDebris(dt: number)
	local parts, cframes = {}, {}
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else nil
	for _, chunk in self._chunks do
		local left = chunk.ends - self._time
		-- A clod that flies at the lens would cover the picture: it is gone before.
		if left > 0 and eye and (chunk.at - eye).Magnitude < NEAR * chunk.size.X then
			chunk.ends, left = self._time, 0
		end
		if left > 0 then
			chunk.velocity -= Vector3.new(0, chunk.pull * dt, 0)
			local at = chunk.at + chunk.velocity * dt
			if at.Y < chunk.ground and chunk.velocity.Y < 0 then
				at = Vector3.new(at.X, chunk.ground, at.Z)
				local v = chunk.velocity
				chunk.velocity = Vector3.new(v.X * 0.6, if v.Y < -6 then -v.Y * 0.42 else 0, v.Z * 0.6)
				chunk.spin *= 0.55
			end
			chunk.at = at
			chunk.turn *= CFrame.Angles(chunk.spin.X * dt, chunk.spin.Y * dt, chunk.spin.Z * dt)
			if left < chunk.life * 0.25 then
				chunk.part.Size = chunk.size * math.max(left / (chunk.life * 0.25), 0.05)
			end
			table.insert(parts, chunk.part)
			table.insert(cframes, CFrame.new(at) * chunk.turn)
		elseif chunk.shown then
			chunk.shown = false
			table.insert(parts, chunk.part)
			table.insert(cframes, CFrame.new(0, -5000, 0)) -- moving a part is cheaper than taking it out
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Fx:_free(list: { any }, max: number, build: () -> any): any
	for _, entry in list do
		if entry.ends <= self._time then
			return entry
		end
	end
	if #list >= max then
		return nil
	end
	local entry = build()
	table.insert(list, entry)
	return entry
end

function Fx:_anchor(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.one * 0.05
	part.Parent = self._folder
	return part
end

function Fx:_pillar(element: any, place: any)
	local entry = self:_free(self._pillars, PILLARS, function()
		local host = self:_anchor("Pillar")
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = host, host
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a, b
		beam.FaceCamera = true
		beam.LightEmission, beam.LightInfluence = 1, 0
		beam.Segments = 1
		beam.TextureMode = Enum.TextureMode.Stretch
		beam.TextureLength = 1
		beam.Transparency = NumberSequence.new(0.1)
		beam.Parent = host
		return { host = host, a = a, b = b, beam = beam, ends = 0 }
	end)
	if not entry then
		return
	end
	self._sprites:Put(entry.beam, "glow")
	local s = place.size ^ 0.5
	entry.host.CFrame = CFrame.new(place.cframe.Position)
	-- The light is strongest in its middle, so half of it stands under the ground.
	entry.a.Position = Vector3.new(0, -element.tall * s, 0)
	entry.b.Position = Vector3.new(0, element.tall * s, 0)
	entry.beam.Color = ColorSequence.new(place.palette[element.colour])
	entry.beam.Brightness = 2
	entry.beam.Enabled = true
	entry.wide, entry.life = element.wide * s, element.life[2]
	entry.ends = self._time + entry.life
end

function Fx:_lamp(element: any, place: any)
	if self._level == 1 then
		return
	end
	local entry = self:_free(self._lamps, LAMPS, function()
		local host = self:_anchor("Lamp")
		local light = Instance.new("PointLight")
		light.Shadows = false
		light.Parent = host
		return { host = host, light = light, ends = 0 }
	end)
	if not entry then
		return
	end
	entry.host.CFrame = place.cframe + Vector3.yAxis * 2 * place.size
	entry.light.Color = place.palette[element.colour]
	entry.light.Range = math.min(60, element.range * place.size ^ 0.5)
	entry.light.Enabled = true
	entry.strength, entry.life = element.strength, element.life[2]
	entry.ends = self._time + entry.life
end

-- ─── What the game calls ────────────────────────────────────────────────────────────

function Fx:_play(element: any, place: any)
	if self.Throw then
		local done, better = self.Throw(place, element)
		if done then
			return
		end
		place = better or place
	end

	if element.chunk then
		self:_debris(element, place)
	elseif element.pillar then
		self:_pillar(element, place)
	elseif element.lamp then
		self:_lamp(element, place)
	else
		self:_puff(element, place)
	end
end

function Fx:_place(recipe: any, where: any, options: any): any
	local cframe
	if options.normal or typeof(where) ~= "CFrame" then
		local position = Where.position(where)
		local up = options.normal or Vector3.yAxis
		local side = if math.abs(up.X) < 0.9 then Vector3.xAxis else Vector3.zAxis
		cframe = CFrame.fromMatrix(position, up:Cross(side).Unit, up)
	else
		cframe = where
	end
	local size = options.size or 1
	local away = Where.distance(cframe) / math.max(size, 1)
	return {
		cframe = cframe,
		size = size,
		glow = options.glow,
		ground = options.ground,
		ride = options.ride,
		stream = options.stream,
		count = (options.count or 1) * (if away > 250 then 0.35 elseif away > 100 then 0.6 else 1),
		palette = self:_palette(options.colour, options.craft),
		craft = Fx.CRAFT[options.craft and self:Craft(options.craft)] or self._craft,
		big = #recipe >= BIG,
		far = away > 500,
	}
end

local function flashes(element: any, size: number): boolean
	return element.see == Curves.FLASH and not element.rate and biggest(element.size) * size >= WIDE
end

function Fx:Bright(name: string, options: any?): boolean
	if self.Calm() then
		return false
	end
	for _, element in Effects[name] or {} do
		if flashes(element, options and options.size or 1) then
			return true
		end
	end
	return false
end

function Fx:Burst(name: string, where: any, options: any?)
	local recipe = Effects[name]
	assert(recipe, "Fx: there is no effect called " .. tostring(name))
	local place = self:_place(recipe, where, options or {})
	self:_wake()
	local drawn, calm = 0, self.Calm()
	for _, element in recipe do
		if element.rate or (place.far and drawn >= 1) or (calm and flashes(element, place.size)) then
			continue
		end
		drawn += 1
		if element.delay then
			table.insert(self._later, { at = self._time + element.delay, element = element, place = place })
		else
			self:_play(element, place)
		end
	end
end

function Fx:Wave(where: any, options: any?)
	self:Burst("wave", where, options)
end

function Fx:Loop(name: string, parent: Instance, options: any?): any
	local recipe = Effects[name]
	assert(recipe, "Fx: there is no effect called " .. tostring(name))
	local given = options or {}
	local place = {
		size = given.size or 1,
		glow = given.glow,
		palette = self:_palette(given.colour),
		ride = if given.ride then parent else nil,
		stream = given.stream,
	}
	local running = {}
	self:_wake()
	for _, element in recipe do
		if element.rate then
			local entry = self:_emitter(EMITTERS[self._level])
			if entry then
				self:_dress(entry.emitter, element, place)
				local life = given.life or 1
				if life ~= 1 then
					local whole = entry.emitter.Lifetime
					entry.emitter.Lifetime = NumberRange.new(whole.Min * life, whole.Max * life)
				end
				entry.loop = true
				entry.fall = entry.emitter.Acceleration - (place.stream or Vector3.zero)
				entry.rate = element.rate * COUNT[self._level] * (given.count or 1)
				entry.life = element.life[2] * place.size ^ 0.4 * life
				entry.emitter.Rate = entry.rate
				entry.emitter.TimeScale = self._speed()
				entry.emitter.Parent = parent
				entry.emitter.Enabled = true
				table.insert(running, entry)
			end
		end
	end
	local handle, stopped = {}, false
	function handle.Set(_, strength: number)
		for _, entry in running do
			entry.emitter.Rate = entry.rate * strength
			entry.emitter.Enabled = strength > 0 and not stopped
		end
	end
	function handle.Stream(_, wind: Vector3) -- another wind, for a thing that turns
		for _, entry in running do
			entry.emitter.Acceleration = entry.fall + wind
		end
	end
	function handle.Stop()
		if stopped then
			return
		end
		stopped = true
		for _, entry in running do
			entry.emitter.Enabled = false
			entry.loop = nil
			entry.away = true -- comes back to its host when the last particle is gone
			entry.ends = self._time + entry.life
		end
		self:_wake()
	end
	handle.Destroy = handle.Stop
	return handle
end

-- One of the little pictures on somebody else's emitter, beam or label (the hero's auras keep their own particles).
function Fx:Sprite(instance: Instance, name: string)
	self._sprites:Put(instance, name)
end

function Fx:Trail(part: Instance, options: any?): any
	local given = options or {}
	local palette = self:_palette(given.colour)
	local count = 0
	for _, entry in self._trails do
		count += if entry.on then 1 else 0
	end
	local handle: any = {}
	if count >= TRAILS[self._level] then
		function handle.Stop() end
		handle.Destroy = handle.Stop
		return handle
	end
	local wide = given.width or 1.2
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	local across = given.at or 0
	a.Position = given.a or Vector3.new(0, across + wide / 2, 0)
	b.Position = given.b or Vector3.new(0, across - wide / 2, 0)
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a, b
	local solid = given.solid
	trail.Color = if solid
		then ColorSequence.new(palette.main)
		else ColorSequence.new(palette.light, palette.main)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if solid then 0.05 else 0.3),
		NumberSequenceKeypoint.new(if solid then 0.7 else 0.4, if solid then 0.25 else 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new(1, if solid then 0.5 else 0.1)
	trail.Lifetime = given.life or 0.5
	trail.FaceCamera = given.a == nil
	trail.LightEmission = given.glow or 0.5
	trail.LightInfluence = 0
	trail.MinLength = 0.2
	a.Parent, b.Parent, trail.Parent = part, part, part
	local entry = { on = true, ends = math.huge, things = { trail, a, b } }
	table.insert(self._trails, entry)
	self:_wake()
	function handle.Stop()
		if entry.on then
			entry.on = false
			trail.Enabled = false
			entry.ends = self._time + trail.Lifetime
			self:_wake()
		end
	end
	handle.Destroy = handle.Stop
	return handle
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Fx:_step(dt: number, real: number)
	self._time += dt
	local now, speed = self._time, self._speed()
	local busy = #self._later > 0
	for index = #self._later, 1, -1 do
		local item = self._later[index]
		if item.at <= now then
			table.remove(self._later, index)
			self:_play(item.element, item.place)
		end
	end

	local paced = speed ~= self._paced
	self._paced = speed
	for index = #self._emitters, 1, -1 do
		local entry = self._emitters[index]
		if (entry.loop or entry.away) and not entry.emitter:IsDescendantOf(workspace) then
			-- What it was fixed to is gone, and the emitter with it.
			entry.gone = true
			entry.host:Destroy()
			entry.emitter:Destroy()
			table.remove(self._emitters, index)
		elseif entry.loop or entry.ends > now then
			busy = true
			if entry.ride and not entry.loop then
				entry.host.CFrame = CFrame.new(entry.ride.Position) * entry.host.CFrame.Rotation
			end
			if paced then
				entry.emitter.TimeScale = speed
			end
		elseif entry.away then
			entry.away = nil
			entry.emitter.Parent = entry.host
		end
	end
	self:_moveDebris(dt)
	for _, chunk in self._chunks do
		busy = busy or chunk.shown
	end
	for _, entry in self._pillars do
		local u = 1 - (entry.ends - now) / entry.life
		if u < 1 then
			busy = true
			local wide = entry.wide
				* (
					if u < 0.08 then u / 0.08 * 1.6 elseif u < 0.2 then 1.6 - (u - 0.08) * 5 else (1 - u) / 0.8
				)
			entry.beam.Width0, entry.beam.Width1 = wide, wide * 0.7
		elseif entry.beam.Enabled then
			entry.beam.Enabled = false
		end
	end
	for _, entry in self._lamps do
		local u = 1 - (entry.ends - now) / entry.life
		if u < 1 then
			busy = true
			entry.light.Brightness = entry.strength * (if u < 0.05 then u / 0.05 else (1 - u) ^ 1.5)
		elseif entry.light.Enabled then
			entry.light.Enabled = false
		end
	end
	for index = #self._trails, 1, -1 do
		local entry = self._trails[index]
		if entry.ends <= now or not entry.things[1]:IsDescendantOf(workspace) then
			for _, thing in entry.things do
				thing:Destroy()
			end
			table.remove(self._trails, index)
		else
			busy = true
		end
	end

	self._quiet = if busy then 0 else self._quiet + real
	if self._quiet > IDLE then
		self:Clear()
	end
end

function Fx:Clear()
	for _, entry in self._emitters do
		entry.emitter:Destroy()
		entry.host:Destroy()
	end
	for _, entry in self._trails do
		for _, thing in entry.things do
			thing:Destroy()
		end
	end
	self._folder:ClearAllChildren()
	for _, list in { "_later", "_emitters", "_chunks", "_pillars", "_lamps", "_trails" } do
		table.clear(self[list])
	end
	if self._job then
		self._job:Disconnect()
		self._job = nil
	end
end

return Fx
