--[[
	Egg: one egg that is alive. It looks out through a hole, kicks, hums, hiccups, and the land it hears climbs up its shell.

		local egg = Egg.new(ctx, { line, coat = false | id, sling = true?, boots = true? })
		egg:Place(cframe, k)          its middle and its size (1 = 4 studs tall); every frame by whoever carries it
		egg:Look(land | false, stage) 0 plain, 1 it has a hole and looks out, 2 the lower half is made of the land, 3 all of it
		egg:Cap(on)                   a knitted cap
		egg:Ready(on)                 light in the cracks: it can be opened here
		egg:Knock(way?, near)         three kicks from inside, towards `way` (a direction in the world); near 0 to 1 = how loud
		egg:Call(count)               it is warm and wants out: once, twice, impatiently (1 to 3)
		egg:Gaze(place?)              where its eye goes; nil: to whoever looks at it
		egg:Crack(level)              1 to 3; egg:Light(colour); egg:Shake(0..1)
		egg:Kick(strength, side?)  egg:Hop(strength)  egg:Squash(speed)  egg:Touch(from)
		egg:Walk(speed)               its boots go; studs a second
		egg:Feel(way)                 -1 it is cold: blue, and shivers; 1 too warm: pink, and puffs; 0 as it should be
		egg:Step(dt)  egg:Destroy()
		egg.Host = a part in its middle      egg.Quiet = true: no ideas of its own      egg.Line egg.Land egg.Stage
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Shell = require(ReplicatedStorage.Systems.Eggs.Shell)

local Puppet = require(script.Parent.Puppet)

type Any = any

local Egg = {}
Egg.__index = Egg

local WHITE = Color3.new(1, 1, 1)
local STEP = 2 ^ (2 / 12)
local HOLE = { y = 0.34, lift = 0.02 } -- on the face of the shell, above the cloth
local MARK = 1.012 -- marks lie on the plain egg, the shell of a land lies over it
local CLIMB = 1.05
local COATED = { clay = 1.1, fluff = 1.13, painted = 1.09 }

local COLD, WARM = Color3.fromRGB(140, 200, 255), Color3.fromRGB(255, 150, 190)

local rng = Rng.new()

local function gold(colour: Color3): boolean
	local hue, full = colour:ToHSV()
	return full > 0.25 and hue > 0.09 and hue < 0.18
end

-- The colour of a land for light and rings. Gold belongs to Big: what is close to it gives another one.
function Egg.glow(land: string?): Color3
	local row = land and Worlds.ById[land]
	if not row then
		return Color3.fromRGB(255, 176, 208)
	end
	local colours: Any = row.colours
	for _, name in { "accent", "second", "base" } do
		local colour = colours[name]
		if typeof(colour) == "Color3" then
			local _, full = colour:ToHSV()
			if full > 0.25 and not gold(colour) then
				return colour:Lerp(WHITE, 0.25)
			end
		end
	end
	return Color3.fromRGB(190, 214, 255)
end

-- Of the family that is in it.
local function familyColour(line: string): Color3
	local row = Lines.ById[line]
	return if gold(row.colour) then row.glow else row.colour
end
Egg.familyColour = familyColour

function Egg.new(ctx: Any, what: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "NestEgg"
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow =
		true, false, false, false, false
	host.Transparency = 1
	host.Size = Vector3.one
	host.Parent = folder
	local self: Any = setmetatable({
		_ctx = ctx,
		_folder = folder,
		_puppet = Puppet.new(ctx, folder),
		_base = CFrame.new(0, -500, 0),
		_k = 1,
		_time = rng:Next() * 20,
		_next = 0.6 + rng:Next() * 2,
		_leanX = { 0, 0 },
		_leanZ = { 0, 0 },
		_up = { 0, 0 },
		_squash = { 0, 0 },
		_shake = 0,
		_blink = rng:Next() * 3,
		_long = 3,
		_look = Vector2.zero,
		_queue = {}, -- kicks that are still to come: { seconds, strength, side, pitch, loud }
		_stride = 0,
		_speed = 0,
		_pop = 0,
		Line = what.line,
		Land = false,
		Stage = 0,
		Level = 0,
		Host = host,
	}, Egg)
	local puppet = self._puppet
	puppet:Set("shell", "nest/egg", {})
	puppet:Set("marks", "nest/marks", { colour = familyColour(what.line) })
	puppet.layers.marks.grown = MARK
	if what.sling then
		puppet:Set("sling", "nest/sling", {})
		puppet.layers.sling.grown = 1.02
	end
	if what.boots then
		puppet:Set("left", "nest/boot", { rigid = true })
		puppet:Set("right", "nest/boot", { rigid = true })
	end
	self:Coat(what.coat)
	return self
end

local function spring(it: { number }, dt: number, speed: number, damping: number)
	local w = speed * 2 * math.pi
	it[2] += (-w * w * it[1] - 2 * damping * w * it[2]) * dt
	it[1] += it[2] * dt
end

-- ─── What it shows ──────────────────────────────────────────────────────────────────

function Egg:Coat(coat: any)
	if not coat or not Coats.ById[coat] or coat == self._coat then
		return
	end
	self._coat = coat
	self._puppet:Set("coat", "toon/egg_" .. coat, {})
	self._puppet.layers.coat.grown = if self.Stage == 3 then CLIMB * (COATED[self.Land] or 1.01) else MARK
	if self._seen then
		-- The sky has got into it, or a jar.
		local row = Coats.ById[coat]
		self._pop = 1
		self:Hop(0.8)
		self._ctx.Stage.Sound:Play("weather", { at = self.Host, pitch = 1.1 })
		self._ctx.Stage.Fx:Burst("ring", self.Host, { colour = row.glow, size = 1.1 * self._k })
		self._ctx.Stage.Fx:Burst("dust", self.Host, { colour = row.colour, size = 0.8 * self._k })
	end
end

function Egg:Cap(on: any)
	if (on or false) == (self._capped or false) then
		return
	end
	self._capped = on
	self._puppet:Set("cap", if on then "nest/cap" else nil, {})
	if on then
		self._puppet.layers.cap.grown = if self.Stage == 3 then CLIMB * (COATED[self.Land] or 1.01) else 1
		if self._seen then
			-- Over its eyes, and up again: it is proud of it.
			self._pop = 1
			self:Hop(0.9)
			self._ctx.Stage.Sound:Play("squeak", { at = self.Host, pitch = 1.5, volume = 0.6 })
			self._ctx.Stage.Fx:Burst("hearts", self.Host, { size = 0.6 * self._k })
		end
	end
end

local function hole(self: Any)
	self._puppet:Set("hole", "nest/hole", { rigid = true })
	self._puppet:Set("pupil", "nest/pupil", { rigid = true })
end

function Egg:Look(land: any, stage: number)
	if land == self.Land and stage == self.Stage then
		return
	end
	local before = self.Stage
	self.Land, self.Stage = land, stage
	local puppet = self._puppet
	if (stage >= 1) ~= (puppet.layers.hole ~= nil) then
		if stage >= 1 then
			hole(self)
		else
			puppet:Set("hole", nil)
			puppet:Set("pupil", nil)
		end
	end
	local climb = if land and stage == 2
		then land .. "/egg_cup"
		elseif land and stage == 3 then land .. "/egg"
		else nil
	local was = puppet.layers.land
	if (was and was.name) ~= climb then
		puppet:Set("land", climb, {})
		if climb then
			puppet.layers.land.grown = CLIMB
		end
	end
	if self._coat then
		puppet.layers.coat.grown = if stage == 3 then CLIMB * (COATED[land] or 1.01) else MARK
	end
	if self._capped then
		puppet.layers.cap.grown = if stage == 3 then CLIMB * (COATED[land] or 1.01) else 1
	end
	if stage > before and self._seen then
		-- It has changed under one's eyes: a small pop, and the dust of that land.
		self._pop = 1
		self:Hop(0.5)
		self._ctx.Stage.Sound:Play("pop", { at = self.Host, pitch = 0.9 + 0.15 * stage })
		self._ctx.Stage.Fx:Burst(
			"dust",
			self.Host,
			{ craft = land or nil, size = 0.7 * self._k, count = 0.8 }
		)
		self._ctx.Stage.Fx:Burst("ring", self.Host, { colour = Egg.glow(land), size = 0.7 * self._k })
	end
end

function Egg:Light(colour: Color3)
	self._light = colour
	self._puppet:Paint("crack", colour)
	self._puppet:Paint("rays", colour)
end

function Egg:Crack(level: number)
	if level == self.Level then
		return
	end
	local up = level > self.Level
	self.Level = level
	local puppet = self._puppet
	local light = self._light or Egg.glow(self.Land or nil)
	puppet:Set("crack", if level > 0 then "toon/egg_crack" .. level else nil, { light = light })
	puppet:Set("rays", if level == 3 then "toon/egg_rays" else nil, { light = light, rigid = true })
	if level > 0 then
		puppet.layers.crack.grown = (if self.Stage >= 2 then CLIMB * (COATED[self.Land] or 1.01) else MARK)
			* 1.006
		if up then
			self:Kick(1.1)
			self._squash[2] -= 2.2
		end
	end
end

function Egg:Ready(on: boolean)
	if on == (self._ready == true) then
		return
	end
	self._ready = on
	if on then
		self:Light(Egg.glow(self.Land or nil))
	end
	self:Crack(if on then 1 else 0)
end

-- ─── What it does ───────────────────────────────────────────────────────────────────

function Egg:Kick(strength: number, side: number?)
	local angle = side or rng:Next() * 2 * math.pi
	self._leanX[2] += math.sin(angle) * 3 * strength
	self._leanZ[2] += math.cos(angle) * 3 * strength
	self._squash[2] += 0.7 * strength
end

function Egg:Hop(strength: number)
	self._up[2] += 9 * strength
	self._squash[2] += 2 * strength
end

function Egg:Squash(speed: number)
	self._squash[2] += speed
end

function Egg:Shake(strength: number)
	self._shake = strength
end

function Egg:Gaze(place: Vector3?)
	self._gaze = place
end

function Egg:Feel(way: number)
	self._feels = way
end

function Egg:Walk(speed: number)
	self._speed = speed
end

function Egg:Knock(way: Vector3?, near: number?)
	local loud = near or 0.6
	local side
	if way and way.Magnitude > 0.01 then
		local own = self._base:VectorToObjectSpace(way.Unit)
		side = math.atan2(own.Z, -own.X) -- it leans to there
	end
	for index = 1, 3 do
		table.insert(self._queue, {
			seconds = (index - 1) * (0.2 - 0.06 * loud),
			strength = 0.6 + 0.8 * loud,
			side = side,
			pitch = 1.25 * STEP ^ (index - 1 + 2 * loud),
			loud = 0.35 + 0.5 * loud,
		})
	end
end

-- The kicks fall on the taps of the sound egg.knock (Stage/Days).
local CALLS = { { 0, 0.16 }, { 0, 0.15, 0.42 }, { 0, 0.11, 0.22, 0.42, 0.53 } }

function Egg:Call(count: number)
	local taps = CALLS[count]
	self._queue = {}
	for index, seconds in taps do
		table.insert(self._queue, {
			seconds = seconds,
			strength = 0.9 + 0.25 * count,
			side = if index % 2 == 0 then math.pi / 2 else -math.pi / 2, -- to and fro, so that one sees it from behind
			loud = 0.5 + 0.15 * count,
			mute = true,
			hop = index == #taps and 0.5 + 0.35 * count or nil,
		})
	end
	self._ctx.Stage.Sound:Play("egg.knock", { count = count, at = self.Host })
	if count == 3 then
		self._ctx.Stage.Buzz("light")
	end
end

function Egg:Touch(from: Vector3)
	local way = self._base:PointToObjectSpace(from) * Vector3.new(1, 0, 1)
	if way.Magnitude > 0.01 then
		way = way.Unit
	end
	self._leanX[2] -= way.Z * 4
	self._leanZ[2] += way.X * 4
	self._squash[2] -= 2.4
	self._next = 0.7
	self._blink = 0
	self._ctx.Stage.Sound:Play("squeak", { at = self.Host, pitch = 1.35, volume = 0.7 })
	self._ctx.Stage.Buzz("light")
	if rng:Next() < 0.34 then
		self._ctx.Stage.Sound:Play("giggle", { at = self.Host, pitch = 1.4, volume = 0.5 })
		self._ctx.Stage.Fx:Burst("hearts", self.Host, { size = 0.4 * self._k, count = 0.4 })
	end
end

-- What it feels like doing by itself.
function Egg:_whim()
	local which = rng:Next()
	local Sound = self._ctx.Stage.Sound
	if which < 0.4 then
		self:Kick(0.5 + rng:Next() * 0.5)
		Sound:Play("wobble", { at = self.Host, pitch = 1.3, volume = 0.3 })
	elseif which < 0.55 then
		self:Hop(0.55)
		Sound:Play("pop", { at = self.Host, pitch = 1.6, volume = 0.4 })
		self._ctx.Stage.Fx:Burst(
			"bubbles",
			self._base * Vector3.new(0, 2 * self._k, 0),
			{ size = 0.3 * self._k, count = 0.4 }
		)
	elseif which < 0.8 and self.Stage >= 1 then
		-- It looks to one side, then to the other.
		self._peek = { 1.3, if rng:Next() < 0.5 then -1 else 1 }
	else
		Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.3 })
		self._leanZ[2] += 1.4
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Egg:_draw()
	local time, k = self._time, self._k
	local still = if self._ctx.Prefs.Motion() then 1 else 0.35
	local shake = self._shake
	local x = self._leanX[1] + 0.03 * math.sin(time * 1.3)
	local z = self._leanZ[1] + 0.045 * math.sin(time * 1.9 + 1)
	if shake > 0 then
		x += shake * 0.07 * math.sin(time * 41) * still
		z += shake * 0.09 * math.sin(time * 47 + 2) * still
	end
	local squash = math.clamp(self._squash[1] * still, -0.24, 0.24)
	local breath = 0.014 * math.sin(time * 2.6)
	local pop = 1 + 0.16 * self._pop * math.sin(self._pop * math.pi) * still
	local tall, wide = (1 + squash + breath) * pop, (1 - squash * 0.55 - breath * 0.5) * pop
	local step = math.sin(self._stride)
	local waddle = if self._speed > 0.5 then 0.13 * step else 0
	local foot = 2 * k
	local at = self._base
		* CFrame.new(0, math.max(self._up[1], 0) * k - foot, 0)
		* CFrame.Angles(math.clamp(x, -0.5, 0.5) * still, 0, (math.clamp(z, -0.5, 0.5) + waddle) * still)
		* CFrame.new(0, foot * tall, 0)
	local layers = self._puppet.layers
	if layers.hole then
		local r, out, up = Shell.at(HOLE.y)
		local grown = if self.Stage >= 3 then CLIMB else 1
		local skin = CFrame.new(0, HOLE.y * tall, (r + out * HOLE.lift) * wide * grown)
			* CFrame.Angles(-math.asin(up), 0, 0)
		layers.hole.offset = skin
		local look = self._look
		layers.pupil.offset = skin * CFrame.new(look.X * 0.15, look.Y * 0.14, 0.13)
		-- A lid that falls: the eye is flat for a moment.
		local shut = if self._blink < 0.12 then 0.15 else 1
		layers.pupil.long = shut
	end
	for index, name in { "left", "right" } do
		local boot = layers[name]
		if boot then
			local side = if index == 1 then -1 else 1
			local swing = if self._speed > 0.5 then step * side else 0
			boot.offset = CFrame.new(side * 0.62, -2.05 + math.max(0, swing) * 0.4, 0.1 + swing * 0.45)
				* CFrame.Angles(-swing * 0.5, side * 0.12, 0)
		end
	end
	if layers.rays then
		layers.rays.offset = CFrame.Angles(0, time * 0.8, 0)
		layers.rays.grown = 1 + 0.12 * math.sin(time * 9)
	end
	self._puppet:Draw(at, wide, tall, k)
	self.Host.CFrame = at
end

function Egg:Place(cframe: CFrame, k: number?)
	self._base = cframe
	if k and k ~= self._k then
		self._k = k
		self.Host.Size = Vector3.one * math.max(0.4, 2.6 * k)
	end
	self._seen = true
	self:_draw()
end

function Egg:Step(dt: number)
	if dt <= 0 then
		return
	end
	dt = math.min(dt, 1 / 15)
	self._time += dt
	self._stride += dt * math.clamp(self._speed * 1.1 / math.max(self._k, 0.2), 0, 22)
	self._pop = math.max(0, self._pop - dt * 2.2)
	self._blink += dt
	if self._blink > self._long then
		self._blink = 0
		self._long = 2.2 + rng:Next() * 2.6
	end
	self._next -= dt
	if self._next <= 0 then
		self._next = 1.8 + rng:Next() * 3.4
		if not self.Quiet and self.Level < 2 and #self._queue == 0 then
			self:_whim()
		end
	end
	for index = #self._queue, 1, -1 do
		local one = self._queue[index]
		one.seconds -= dt
		if one.seconds <= 0 then
			table.remove(self._queue, index)
			self:Kick(one.strength, one.side)
			if one.hop then
				self:Hop(one.hop)
			end
			if not one.mute then
				self._ctx.Stage.Sound:Play("wood", { at = self.Host, pitch = one.pitch, volume = one.loud })
			end
			self._ctx.Stage.Fx:Burst("ring", self.Host, {
				colour = WHITE,
				size = (0.3 + 0.4 * one.loud) * self._k,
				count = 0.6,
			})
		end
	end
	-- Its eye: where it was told to look, to one side for a moment, or at whoever looks at it.
	local goal = Vector2.zero
	local peek = self._peek
	if peek then
		peek[1] -= dt
		goal = Vector2.new(if peek[1] > 0.65 then peek[2] else -peek[2], 0.1)
		if peek[1] <= 0 then
			self._peek = nil
		end
	else
		local camera = workspace.CurrentCamera
		local place = self._gaze or (camera and camera.CFrame.Position)
		if place then
			local way = self._base:PointToObjectSpace(place)
			if way.Magnitude > 0.1 then
				way = way.Unit
				goal = Vector2.new(math.clamp(way.X * 1.4, -1, 1), math.clamp(way.Y * 1.4, -0.8, 0.9))
			end
		end
	end
	self._look = self._look:Lerp(goal, 1 - math.exp(-dt * 9))
	local feels, felt = self._feels or 0, self._felt or 0
	if feels ~= felt then
		local now = if math.abs(feels - felt) < 0.02
			then feels
			else felt + (feels - felt) * math.min(1, dt * 5)
		self._felt = now
		local tint = WHITE:Lerp(if now < 0 then COLD else WARM, math.abs(now))
		for _, id in { "shell", "coat", "land" } do
			self._puppet:Tint(id, tint)
		end
	end
	if feels ~= 0 then
		self._chill = (self._chill or 0) - dt
		if self._chill <= 0 then
			self._chill = 1.1
			if feels < 0 then
				self:Kick(0.35)
				self._ctx.Stage.Fx:Burst("snow", self.Host, { size = 0.4 * self._k, count = 0.5 })
			else
				self:Squash(-1.6)
				self._ctx.Stage.Fx:Burst(
					"smoke",
					self.Host,
					{ colour = WARM, size = 0.4 * self._k, count = 0.5 }
				)
			end
		end
	end
	spring(self._leanX, dt, 1.7, 0.16)
	spring(self._leanZ, dt, 1.5, 0.16)
	spring(self._squash, dt, 3, 0.22)
	local up = self._up
	up[2] -= 46 * dt
	up[1] += up[2] * dt
	if up[1] <= 0 then
		if up[2] < -3 then
			self._squash[2] += up[2] * 0.22
			up[2] *= -0.3
		else
			up[2] = 0
		end
		up[1] = 0
	end
end

function Egg:Destroy()
	if self._gone then
		return
	end
	self._gone = true
	self._puppet:Destroy()
	self._folder:Destroy()
end

return Egg
