--[[
	Egg: one egg in every state. It is always alive: it kicks, hiccups, leans, looks for the touch of a finger.

		local egg = Egg.new(ctx, "toon", 4)     world, size 1 to 4 (Rules.size)
		egg:Place(cframe)       its middle; draws it at once, so it may be called every frame
		egg:Step(dt)            its own life; the client calls it once a frame for all eggs
		egg:Odds(odds)          four bands of light around it, as wide as the chances (percent)
		egg:Charge(coat)        the weather runs over the shell and leaves its pattern for good
		egg:Crack(level)        1 to 3: light leaks out; 0 takes the cracks away
		egg:Light(colour)       the light in the cracks
		egg:Shake(strength)     0 quiet, 1 just before it opens
		egg:Kick(strength, side?)   egg:Hop(strength)   egg:Hiccup()   egg:Touch(from: Vector3)
		egg:Destroy()
		Egg.expect(ctx, "toon", coat?)     it opens soon: cracks, halves, paws and the coat it may get are asked for
		egg.Studs egg.Scale egg.World egg.Size egg.Coat egg.Tint egg.Host (a part in its middle, for effects and fingers)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Shell = require(ReplicatedStorage.Systems.Eggs.Shell)

local Puppet = require(script.Parent.Puppet)

type Any = any

local Egg = {}
Egg.__index = Egg

local WHITE = Color3.new(1, 1, 1)
local WARM = Color3.fromRGB(255, 244, 194)
Egg.SCALES = { 0.48, 0.66, 0.84, 1.02 } -- the giant one is as tall as the player's shoulders
-- Marks lie on the plain egg; these stand out more.
local ROOM = { clay = 1.06, fluff = 1.09, painted = 1.05 }
local STEPS = { clay = 12, film = 12 } -- drawings a second
local EXTRAS = {
	jelly = { "jelly/egg_fish", 1.25 },
	foil = { "foil/egg_key", 1 },
	moon = { "moon/egg_ring", 1 },
}
local LOOPS = {
	thunder = "sparks",
	frost = "snow",
	rainbow = "bubbles",
	golden = "sparks",
	shadow = "smoke",
	candy = "petals",
	comet = "comet",
	aurora = "bubbles",
	ember = "embers",
	prism = "sparks",
}
local BANDS = { from = -1.42, tall = 0.74, least = 0.035, flare = 0.55 }

local rng = Rng.new()

local OPENS = {
	"toon/egg_crack1",
	"toon/egg_crack2",
	"toon/egg_crack3",
	"toon/egg_rays",
	"toon/egg_eye",
	"toon/egg_paw_lit",
}
local LONG = 90 -- seconds: down from the sky, into the cradle and three taps
function Egg.expect(ctx: Any, world: string, coat: string?)
	local names = table.clone(OPENS)
	for _, part in { "/egg_top", "/egg_cup", "/egg_paw" } do
		table.insert(names, world .. part)
	end
	if coat then
		table.insert(names, "toon/egg_" .. coat)
	end
	ctx.World.Kit:Expect(names, LONG)
end

function Egg.new(ctx: Any, world: string, size: number)
	local scale = Egg.SCALES[size]
	local folder = Instance.new("Folder")
	folder.Name = "Egg"
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow =
		true, false, false, false, false
	host.Transparency = 1
	host.Size = Vector3.one * 2.6 * scale
	host.Parent = folder
	local self: Any = setmetatable({
		_ctx = ctx,
		_folder = folder,
		_puppet = Puppet.new(ctx, folder),
		_base = CFrame.new(0, -500, 0),
		_time = rng:Next() * 20,
		_next = 0.4 + rng:Next() * 1.4,
		_held = 0, -- seconds since somebody carried it
		-- springs: value, speed
		_leanX = { 0, 0 },
		_leanZ = { 0, 0 },
		_up = { 0, 0 },
		_squash = { 0, 0 },
		_shake = 0,
		_flare = 0,
		_whirl = 0,
		_pose = -1,
		_film = 1,
		Studs = Shell.TALL * scale,
		Scale = scale,
		World = world,
		Size = size,
		Host = host,
		Level = 0,
	}, Egg)
	self._puppet:Set("shell", world .. "/egg", { scale = scale })
	local extra = EXTRAS[world]
	if extra then
		self._puppet:Set("extra", extra[1], { scale = scale * extra[2], rigid = true })
	end
	return self
end

local function spring(it: { number }, dt: number, speed: number, damping: number)
	local w = speed * 2 * math.pi
	it[2] += (-w * w * it[1] - 2 * damping * w * it[2]) * dt
	it[1] += it[2] * dt
end

-- ─── What it does ───────────────────────────────────────────────────────────────────

function Egg:Kick(strength: number, side: number?)
	local angle = side or rng:Next() * 2 * math.pi
	self._leanX[2] += math.sin(angle) * 3.4 * strength
	self._leanZ[2] += math.cos(angle) * 3.4 * strength
	self._squash[2] += 0.7 * strength
end

function Egg:Hop(strength: number)
	self._up[2] += 9 * strength * self.Scale
	self._squash[2] += 2 * strength
end

function Egg:Hiccup()
	self:Hop(0.7)
	self._ctx.Stage.Sound:Play("pop", { at = self.Host, pitch = 1.7 - 0.2 * self.Size, volume = 0.5 })
	self._ctx.Stage.Fx:Burst("bubbles", self.Host.Position + Vector3.new(0, self.Studs * 0.5, 0), {
		size = 0.35 * self.Scale,
		count = 0.5,
	})
end

function Egg:Squash(speed: number)
	self._squash[2] += speed
end

function Egg:Shake(strength: number)
	self._shake = strength
end

-- Somebody pokes it: it leans away, then back towards the finger.
function Egg:Touch(from: Vector3)
	local way = self._base:PointToObjectSpace(from) * Vector3.new(1, 0, 1)
	if way.Magnitude > 0.01 then
		way = way.Unit
	end
	self._leanX[2] -= way.Z * 4
	self._leanZ[2] += way.X * 4
	self._squash[2] -= 2.4
	self._next = 0.5
	self._ctx.Stage.Sound:Play("squeak", { at = self.Host, pitch = 1.5 - 0.15 * self.Size, volume = 0.7 })
	self._ctx.Stage.Buzz("light")
end

-- What it feels like doing by itself.
function Egg:_whim()
	local which = rng:Next()
	if which < 0.45 then
		self:Kick(0.6 + rng:Next() * 0.6)
		self._ctx.Stage.Sound:Play(
			"wobble",
			{ at = self.Host, pitch = 1.35 - 0.12 * self.Size, volume = 0.4 }
		)
	elseif which < 0.62 then
		self:Hiccup()
	elseif which < 0.85 then
		-- Two kicks from the same side: somebody wants out.
		local side = rng:Next() * 2 * math.pi
		self:Kick(0.8, side)
		self._again = { 0.22, side }
	else
		self._ctx.Stage.Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.35 })
		self._leanZ[2] += 1.6
	end
end

-- ─── What it shows ──────────────────────────────────────────────────────────────────

function Egg:Odds(odds: { number })
	local ctx = self._ctx
	if not self._bands then
		self._bands = {}
		for index, row in Lines.Rarities do
			local part = Instance.new("Part")
			part.Name = "Odds" .. index
			part.Shape = Enum.PartType.Cylinder
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
				true, false, false, false, false
			-- Common does not shine. The others are painted darker than their colour: neon makes them bright again.
			part.Material = if index == 1 then Enum.Material.SmoothPlastic else Enum.Material.Neon
			part.Color = row.colour:Lerp(Color3.new(0, 0, 0), if index == 1 then 0.1 else 0.42)
			part.Parent = self._folder
			self._bands[index] = { part = part, share = 0, to = 0 }
		end
	else
		self._flare = 1
		ctx.Stage.Fx:Burst("ring", self.Host, { size = 0.5 * self.Scale, colour = Lines.Rarities[3].colour })
	end
	-- A small chance is still a band one can see; no chance is none.
	local function wide(index: number): number
		return if odds[index] > 0 then math.max(odds[index], BANDS.least * 100) else 0
	end
	local whole = 0
	for index in self._bands do
		whole += wide(index)
	end
	for index, band in self._bands do
		band.to = wide(index) / whole
		band.part.Transparency = if odds[index] > 0 then 0 else 1
	end
end

function Egg:_clearBands()
	for _, band in self._bands or {} do
		band.part:Destroy()
	end
	self._bands = nil
end

function Egg:Charge(coat: string, quiet: boolean?)
	local row = Coats.ById[coat]
	if not row or self.Coat == coat then
		return
	end
	self.Coat = coat
	self.Tint = WHITE:Lerp(row.colour, 0.32)
	local puppet = self._puppet
	puppet:Set("shell", self.World .. "/egg", { scale = self.Scale, colour = self.Tint })
	puppet:Set("coat", "toon/egg_" .. coat, { scale = self.Scale * (ROOM[self.World] or 1.01) })
	if self._loop then
		self._loop:Stop()
	end
	self._loop =
		self._ctx.Stage.Fx:Loop(LOOPS[coat], self.Host, { colour = row.glow, size = 0.6 * self.Scale })
	self._loop:Set(0.35)
	if not quiet then
		self._whirl = 1
		self:Hop(0.5)
		local Stage = self._ctx.Stage
		Stage.Sound:Play("charge", { at = self.Host })
		Stage.Fx:Burst("shatter", self.Host, { colour = row.colour, size = self.Scale })
		Stage.Fx:Burst("stars", self.Host, { colour = row.glow, size = 1.2 * self.Scale })
	end
	self:_draw()
end

function Egg:Light(colour: Color3)
	self._light = colour
	self._puppet:Paint("crack", colour)
	self._puppet:Paint("rays", colour)
end

function Egg:Crack(level: number)
	self.Level = level
	local puppet = self._puppet
	local light = self._light or WARM
	if level <= 0 then
		puppet:Set("crack", nil)
		puppet:Set("rays", nil)
		return
	end
	self:_clearBands()
	puppet:Set("crack", "toon/egg_crack" .. level, {
		scale = self.Scale * (ROOM[self.World] or 1.01) * 1.005,
		light = light,
	})
	puppet:Set(
		"rays",
		if level == 3 then "toon/egg_rays" else nil,
		{ scale = self.Scale, light = light, rigid = true }
	)
	self:Kick(1.1)
	self._squash[2] -= 2.2
	self:_draw()
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Egg:_draw()
	local time = self._time
	local steps = STEPS[self.World]
	if steps then
		-- Drawn by hand or pushed on by hand: twelve pictures a second.
		time = time * steps // 1 / steps
	end
	local shake = self._shake
	local still = if self._ctx.Prefs.Motion() then 1 else 0.35
	local x = self._leanX[1] + 0.035 * math.sin(time * 1.3)
	local z = self._leanZ[1] + 0.05 * math.sin(time * 1.9 + 1)
	if shake > 0 then
		x += shake * 0.07 * math.sin(time * 41) * still
		z += shake * 0.09 * math.sin(time * 47 + 2) * still
	end
	local breath = if self.World == "fluff"
		then 0.035 * math.sin(time * 2.2)
		else 0.012 * math.sin(time * 2.6)
	local squash = math.clamp(self._squash[1] * still, -0.24, 0.24)
	local tall, wide =
		1 + squash + breath, 1 - squash * 0.55 + breath * (if self.World == "fluff" then 1 else -0.5)
	-- It rolls on its round foot: the foot stays where it is.
	local foot = self.Studs / 2
	local at = self._base
		* CFrame.new(0, math.max(self._up[1], 0) - foot, 0)
		* CFrame.Angles(math.clamp(x, -0.5, 0.5) * still, 0, math.clamp(z, -0.5, 0.5) * still)
		* CFrame.new(0, foot * tall, 0)
	local layers = self._puppet.layers
	local extra = layers.extra
	if extra then
		local s = self.Scale
		if self.World == "jelly" then
			local a = time * 1.5
			extra.offset = CFrame.new(
				math.cos(a) * 0.6 * s,
				(0.25 * math.sin(time * 2.3) - 0.1) * s,
				math.sin(a) * 0.6 * s
			) * CFrame.Angles(0, -a, 0.25 * math.sin(time * 9))
		elseif self.World == "foil" then
			extra.offset = CFrame.new(1.32 * s, 0.35 * s, 0) * CFrame.Angles(time * (1.8 + 9 * shake), 0, 0)
		else
			extra.offset = CFrame.Angles(0.34, 0, 0.2) * CFrame.Angles(0, time * 0.7, 0)
		end
	end
	if layers.coat then
		local whirl = self._whirl
		layers.coat.grown = 1 + 0.35 * whirl
		layers.coat.offset = CFrame.Angles(0, whirl * whirl * 14, 0)
	end
	if layers.rays then
		layers.rays.offset = CFrame.Angles(0, time * 0.8, 0)
		layers.rays.grown = 1 + 0.12 * math.sin(time * 9)
	end
	self._puppet:Draw(at, wide, tall)
	self.Host.CFrame = at
	if self._bands then
		local s = self.Scale
		local y = BANDS.from
		local grow = 1 + BANDS.flare * self._flare
		for _, band in self._bands do
			local thick = band.share * BANDS.tall
			local r = math.max(Shell.at(y), (Shell.at(y + thick))) + 0.09
			band.part.Size = Vector3.new(
				math.max(thick, 0.02) * s * tall,
				2 * r * s * wide * grow,
				2 * r * s * wide * grow
			)
			band.part.CFrame = at
				* CFrame.new(0, (y + thick / 2) * s * tall, 0)
				* CFrame.Angles(0, 0, math.pi / 2)
			y += thick
		end
	end
end

function Egg:Place(cframe: CFrame)
	self._base = cframe
	self._held = 0
	self:_draw()
end

function Egg:Step(dt: number)
	if dt <= 0 then
		return
	end
	dt = math.min(dt, 1 / 15)
	self._time += dt
	self._held += 1
	self._next -= dt
	if self._next <= 0 then
		self._next = 1.1 + rng:Next() * 2.6
		if self.Level == 0 and self._whirl == 0 then
			self:_whim()
		end
	end
	local again = self._again
	if again then
		again[1] -= dt
		if again[1] <= 0 then
			self._again = nil
			self:Kick(1, again[2])
		end
	end
	spring(self._leanX, dt, 1.7, 0.16)
	spring(self._leanZ, dt, 1.5, 0.16)
	spring(self._squash, dt, 3, 0.22)
	-- Up and down again, one little bounce at the end.
	local up = self._up
	up[2] -= 46 * self.Scale * dt
	up[1] += up[2] * dt
	if up[1] <= 0 then
		if up[2] < -3 * self.Scale then
			self._squash[2] += up[2] * 0.22 / self.Scale
			up[2] *= -0.3
		else
			up[2] = 0
		end
		up[1] = 0
	end
	self._flare = math.max(0, self._flare - dt * 2.4)
	self._whirl = math.max(0, self._whirl - dt * 1.3)
	for _, band in self._bands or {} do
		band.share += (band.to - band.share) * math.min(1, dt * 7)
	end
	if self.World == "film" then
		-- An old projector: the light trembles.
		local picture = self._time * 12 // 1
		if picture ~= self._pose then
			self._pose = picture
			self._puppet:Shade(
				"shell",
				if picture % 17 == 0 then 0.55 else 0.86 + 0.14 * math.abs(math.sin(picture * 2.7))
			)
		end
	end
	-- Whoever carries it draws it; two frames without that and it lies by itself.
	if self._held > 1 then
		self:_draw()
	end
end

function Egg:Destroy()
	if self._gone then
		return
	end
	self._gone = true
	if self._loop then
		self._loop:Stop()
	end
	self:_clearBands()
	self._puppet:Destroy()
	self._folder:Destroy()
	if self.Gone then
		self.Gone(self)
	end
end

return Egg
