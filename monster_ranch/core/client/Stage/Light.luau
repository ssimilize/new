--[[
	Light: the light, the air and the sky of a place, one look at a time (Looks.luau), always blended.

		light:Look("moon", 2)            this look, in 2 seconds; also a table of Light.deep
		light.deep("moon", 3)            the same place in zone 3 of the Deep Sky
		light:Which() -> look            the one it has now or is on its way to: whoever borrows the sky gives it back with it
		light:Push("fever", nil, 0.6) -> handle       lays Looks.Changes.fever over it (storm, birth, morning, dark), or
		light:Push("mine", { exposure = -1 }, 0.6)    your own numbers; handle:Release(seconds)
		handle:To(0.3, 1)                only so much of it lies over the look, 0 to 1 (a shade one walks into); seconds for all of it
		light:Push("burn", { exposure = 1 }, 0.02):Release(0.5)      a flash: all of it at once, gone in half a second
		light:Hours(function(look) -> look)     the hour and the weather of a wide land (systems/land/src/shared/Air): asked twice a
		                                 second, under all pushes, instead of the slow day of a look. nil: the look itself again. A look may
		                                 name another painted sky with over = "Night" (Looks.Night)
		light.Now                        the look on the screen, mixed: read it, never write it
		light.Sky                        the painted sky and its sun (Sky/): :Ahead(look) :Cheer(seconds)

	Quality 1 has no real shadows, depth of field or sunbeams. The day of a look with `drift` runs from morning to late
	afternoon and back in 16 minutes: it is never night at home.
]]

local Lighting = game:GetService("Lighting")

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)

local Looks = require(script.Parent.Looks)
local Measure = require(script.Parent.Measure)
local Sky = require(script.Parent.Sky)

local DAY = 16 * 60 -- seconds from morning to morning
local MORNING, EVENING = 9.3, 16.7
local FLASH = 20 -- a push this quick (a twentieth of a second) counts as a flash

local Light = {}
Light.__index = Light
Light.deep = Looks.Deep

local function mix(a: any, b: any, u: number): any
	return if typeof(a) == "Color3" then a:Lerp(b, u) else a + (b - a) * u
end

local function make(class: string, parent: Instance, props: { [string]: any }?): any
	local instance = parent:FindFirstChildOfClass(class) :: any
	if not instance then
		instance = Instance.new(class :: any)
		for key, value in props or {} do
			instance[key] = value
		end
		instance.Parent = parent
	end
	return instance
end

-- screen: Screen.luau, for grain and vignette
function Light.new(steps: any, prefs: any, screen: any, beat: any)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	local self = setmetatable({
		Now = nil :: any,
		_steps = steps,
		_prefs = prefs,
		_screen = screen,
		_from = nil :: any,
		_to = nil :: any,
		_time = 0,
		_length = 0,
		_pushes = {}, -- in order: { name, change, share, goal, speed }
		_written = {}, -- [instance] = { [property] = value }
		_clock = DAY * 0.3,
		_air = make("Atmosphere", Lighting, { Haze = 0, Glare = 0 }),
		_bloom = make("BloomEffect", Lighting),
		_grade = make("ColorCorrectionEffect", Lighting),
		_depth = make("DepthOfFieldEffect", Lighting, { Enabled = false }), -- both are on by themselves otherwise
		_clouds = terrain and make("Clouds", terrain),
		Sky = Sky.new(steps, beat),
	}, Light)
	return self
end

function Light:Look(look: any, seconds: number?)
	local wanted = if type(look) == "string" then Looks[look] else look
	if type(wanted) ~= "table" or not wanted.id then
		warn("[Stage] there is no look " .. tostring(look))
		return
	end
	if wanted == self._to then
		return
	end
	-- From where the last blend is now, without what is laid over it.
	self._from = if self._to and seconds ~= 0 then self:_base() else wanted
	self._to = wanted
	self._time, self._length = 0, if self.Now then seconds or 1.5 else 0
	self.Sky:Show(wanted, self._length)
	self:_wake()
	if self._length == 0 then
		self:_draw(0)
	end
end

function Light:Hours(turn: ((any) -> any)?)
	self._hours = turn
	self:_wake()
end

function Light:Which(): any
	return self._to
end

function Light:Push(name: string, change: any?, seconds: number?): any
	local what = change or Looks.Changes[name]
	assert(what, "Light:Push: there is no change " .. name)
	local share = 0
	for index, other in self._pushes do
		if other.name == name then
			share = other.share
			table.remove(self._pushes, index)
			break
		end
	end
	local push =
		{ name = name, change = what, share = share, goal = 1, speed = 1 / math.max(seconds or 0.6, 0.01) }
	table.insert(self._pushes, push)
	self:_wake()
	local handle = {}
	function handle.Release(_, out: number?)
		if not push.seen and push.speed >= FLASH then
			push.share = 1 -- let go in the frame it came in: without this nobody would ever see it
		end
		push.goal, push.speed = 0, 1 / math.max(out or 0.6, 0.01)
		self:_wake()
	end
	function handle.To(_, share: number, all: number?)
		if push.goal ~= share then
			push.goal, push.speed = share, 1 / math.max(all or 0.6, 0.01)
			self:_wake()
		end
	end
	handle.Destroy = handle.Release
	return handle
end

function Light:Quality(level: number)
	self._level = level
	self.Sky:Quality(level)
	if self._to then
		self:_draw(0)
	end
end

function Light:_base(): any
	local from, to = self._from, self._to
	local u = if self._length > 0 then Ease.inOutSine(self._time / self._length) else 1
	if u >= 1 or from == to then
		return to
	end
	local now = {}
	for key, value in to do
		if key ~= "id" and key ~= "paint" and key ~= "rule" then
			now[key] = if from[key] == nil then value else mix(from[key], value, u)
		end
	end
	return now
end

function Light:_wake()
	if self._slow then
		self._slow:Disconnect()
		self._slow = nil
	end
	if not self._job then
		self._job = self._steps:Add(function(dt)
			self:_draw(dt)
		end, { name = "Stage.Light" })
	end
end

-- Writes only what has changed.
function Light:_write(instance: any, props: { [string]: any })
	if not instance then
		return
	end
	local written = self._written[instance]
	if not written then
		written = {}
		self._written[instance] = written
	end
	for key, value in props do
		if written[key] ~= value then
			written[key] = value
			instance[key] = value
		end
	end
end

function Light:_draw(dt: number)
	if not self._to then
		return
	end
	self._time += dt
	self._clock += dt
	local base = self:_base()
	local busy = self._time < self._length
	local now = base
	for index = #self._pushes, 1, -1 do
		local push = self._pushes[index]
		push.share += math.clamp(push.goal - push.share, -push.speed * dt, push.speed * dt)
		push.seen = true
		busy = busy or push.share ~= push.goal
		if push.share == 0 and push.goal == 0 then
			table.remove(self._pushes, index)
		end
	end
	if self._hours then
		now = self._hours(base)
	elseif base.drift > 0 then
		now = table.clone(now)
		local day = (1 - math.cos(self._clock / DAY * 2 * math.pi)) / 2
		now.clock = mix(base.clock, mix(MORNING, EVENING, day), base.drift)
		local gold = math.abs(day - 0.5) ^ 2 * 4 * base.drift -- warmer towards both ends of the day
		now.shift = base.shift:Lerp(Color3.new(1, 0.78, 0.5), gold * 0.6)
		now.tint = base.tint:Lerp(Color3.new(1, 0.96, 0.89), gold)
		now.low = base.low:Lerp(Color3.new(1, 0.88, 0.72), gold * 0.7)
		now.wash = gold * 0.35
	end
	if #self._pushes > 0 then
		if now == base then
			now = table.clone(now)
		end
		for _, push in self._pushes do
			local share = Ease.inOutSine(push.share)
			for key, value in push.change do
				if now[key] ~= nil then -- a number no look has any more changes nothing (the sunbeams, until 24 Dec 2026)
					now[key] = mix(now[key], value, share)
				end
			end
		end
	end
	self.Now = now
	self:_apply(now)

	if not busy and self._job then
		self._job:Disconnect()
		self._job = nil
		if base.drift > 0 or self._hours then -- the day goes on, twice a second
			self._slow = self._steps:Add(function(step)
				self:_draw(step)
			end, { name = "Stage.Day", hz = 2 })
		end
	end
end

function Light:_apply(look: any)
	local level = self._level or 2
	local rich = level > 1
	local seen = Measure.of(look)
	self:_write(Lighting, {
		GlobalShadows = rich,
		ShadowSoftness = look.soft,
		ClockTime = seen.clock,
		GeographicLatitude = seen.latitude,
		Brightness = seen.bright,
		ExposureCompensation = look.exposure,
		Ambient = seen.indoor,
		OutdoorAmbient = seen.shade,
		ColorShift_Top = look.shift:Lerp(Color3.new(), 0.75),
		EnvironmentDiffuseScale = 0.25,
		EnvironmentSpecularScale = seen.mirror,
	})
	self:_write(self._air, {
		Color = look.air,
		Density = seen.dense,
		Offset = seen.offset,
	})
	if self._clearFails == nil then
		self._clearFails = not pcall(function()
			self._air.StartDistance = look.clear
		end)
	elseif not self._clearFails then
		self:_write(self._air, { StartDistance = look.clear })
	end
	self:_write(self._bloom, {
		Intensity = seen.bloom,
		Size = look.bloomSize,
		Threshold = seen.bloomFrom,
	})
	self:_write(self._grade, {
		Brightness = look.light,
		Contrast = seen.contrast,
		Saturation = seen.colour,
		TintColor = look.tint,
	})
	self:_write(self._depth, {
		Enabled = level == 3 and (look.blurFar > 0.02 or look.blurNear > 0.02),
		FarIntensity = look.blurFar,
		NearIntensity = look.blurNear,
		FocusDistance = look.focus,
		InFocusRadius = look.sharp,
	})
	self:_write(self._clouds, {
		Enabled = look.clouds > 0.01,
		Cover = look.clouds,
		Color = look.cloudColour,
	})
	self.Sky:Over(if look.over then Looks[look.over] else nil)
	self._screen:Grain(look.grain)
	self._screen:Vignette(look.vignette)
	self.Sky:Draw(look)
end

return Light
