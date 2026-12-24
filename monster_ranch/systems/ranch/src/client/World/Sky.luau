--[[
	Sky: weather and time of day over the own ranch.

	Weather   the forecast of Eggs for the first world: whoever finds a storm over an egg finds it at home too. Rain fills the
	          footprints (Small.wet), wind turns the socks (Plot.gust), snow, petals, sparks or sugar come down.
	Day       every CYCLE seconds one evening, one night, one dawn, for everybody on the server at the same time. A small pet
	          walks to each lantern and switches it on with a hop; a finger may do it at any time.

		local sky = Sky.new(ctx, plot, slices, tools)      sky:Step(dt, me)      sky:Destroy()
		sky:Weather("frost" or false)    sky:Hour("night")     only this, from now on (scenes and specs); nil: by the clock

	Whoever flies takes neither along: the sky up there belongs to the worlds.
]]

local replicated = game:GetService("ReplicatedStorage")

local Sky = {}
Sky.__index = Sky

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local CYCLE = 780
local SHIFT = 240 -- so that the clock of specs and scenes begins with a day
local HOURS = { { "evening", 560 }, { "night", 625 }, { "dawn", 735 } } -- seconds of the cycle; before the first it is day

local LIGHT: { [string]: any } = {
	evening = {
		-- Gold where the sun is, violet where it is not. The sun stays high enough that the meadow does not mirror it as a
		-- white sheet, and the light is only half orange: green under full orange is army green.
		clock = 15.2,
		bright = 2,
		exposure = 0.06,
		tint = rgb(0xFFF4EE),
		shift = rgb(0xFFD2B4),
		shade = rgb(0xB9A2E0),
		mirror = 0.2,
		bloom = 0.2,
		colour = 0.14,
		top = rgb(0x5A6FC8),
		high = rgb(0xF08FA8),
		low = rgb(0xFFC27A),
		ground = rgb(0xE0A08C),
		air = rgb(0xFFC9A0),
		wash = 0.86,
		sunGlow = 0.8,
	},
	-- A night to play in: blue, not black.
	night = {
		exposure = -0.2,
		bright = 1.05,
		contrast = 0.14, -- the lawn is pale: without it the night is a grey wash
		colour = 0.24,
		tint = rgb(0xCBD3FF),
		shade = rgb(0x6E78C8),
		top = rgb(0x111A4E),
		high = rgb(0x2C3788),
		low = rgb(0x6D62BE),
		ground = rgb(0x33366E),
		air = rgb(0x3C4596),
		wash = 0.93,
		stars = 1,
		bloom = 0.9,
		bloomFrom = 1,
		sunGlow = 0,
		sunSize = 0,
	},
}
LIGHT.dawn = {
	clock = 8.6, -- as in the evening: not so low that the meadow turns into a mirror
	tint = rgb(0xFFF4EC),
	shift = rgb(0xFFDCC0),
	shade = rgb(0xC0B4E8),
	top = rgb(0x7FA8F0),
	high = rgb(0xFFB9C8),
	low = rgb(0xFFE0A8),
	ground = rgb(0xE8B8B0),
	air = rgb(0xFFDCC0),
	wash = 0.8,
	sunGlow = 0.8,
}

-- fall: an effect all around the player    wind: how far the socks turn    wet: how fast footprints fill
local WEATHER: { [string]: any } = {
	thunder = {
		fall = "rain",
		count = 7,
		tint = 0xCFE4FF,
		wind = 0.9,
		wet = 1,
		sound = "rain",
		flash = true,
		light = {
			exposure = -0.08,
			bright = 1.5,
			colour = -0.12,
			top = rgb(0x55679A),
			high = rgb(0x7C8FBC),
			low = rgb(0xB4C2DC),
			ground = rgb(0x8E9CBC),
			air = rgb(0xA3B2D2),
			wash = 0.85,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	frost = {
		fall = "snow",
		count = 13,
		size = 1.1,
		tint = 0xFFFFFF,
		wind = 0.3,
		wet = 0,
		light = {
			tint = rgb(0xEAF4FF),
			top = rgb(0x8FB6E8),
			high = rgb(0xC4DCF5),
			low = rgb(0xF2F8FF),
			ground = rgb(0xD5E4F4),
			air = rgb(0xE6F1FC),
			wash = 0.8,
		},
	},
	rainbow = { fall = "rain", count = 3, tint = 0xD8F0FF, wind = 0.15, wet = 0.5, bow = true },
	golden = {
		fall = "fireflies",
		count = 6,
		tint = 0xFFD23F,
		wind = 0.15,
		light = {
			tint = rgb(0xFFEBC2),
			low = rgb(0xFFDA8A),
			high = rgb(0xFFD0A0),
			air = rgb(0xFFE0A8),
			wash = 0.6,
			bloom = 0.8,
		},
	},
	shadow = {
		fall = "fireflies",
		count = 4,
		tint = 0xB78BFF,
		wind = 0.1,
		light = LIGHT.night,
	},
	candy = {
		fall = "petals",
		count = 8,
		size = 1.1,
		tint = 0xFF8AC8,
		wind = 0.4,
		light = {
			tint = rgb(0xFFEAF6),
			low = rgb(0xFFD6EC),
			high = rgb(0xFFC2E2),
			air = rgb(0xFFDDF0),
			wash = 0.6,
		},
	},
	comet = { fall = "fireflies", count = 5, tint = 0x7FE0FF, wind = 0.2, shoot = true, light = LIGHT.night },
	aurora = {
		fall = "fireflies",
		count = 5,
		tint = 0x6BFFC4,
		wind = 0.1,
		light = {
			exposure = -0.1,
			bright = 1.2,
			tint = rgb(0xD2FFF0),
			top = rgb(0x12235E),
			high = rgb(0x2FA88F),
			low = rgb(0x8CF0C0),
			ground = rgb(0x2E5F78),
			air = rgb(0x58B8A8),
			wash = 0.9,
			stars = 1,
			sunGlow = 0,
			sunSize = 0,
		},
	},
	ember = {
		fall = "embers",
		count = 6,
		size = 1.1,
		tint = 0xFF7A3C,
		wind = 0.8,
		light = {
			tint = rgb(0xFFE0CC),
			low = rgb(0xFFB27A),
			high = rgb(0xE89A8A),
			air = rgb(0xF0B89C),
			wash = 0.7,
		},
	},
	prism = {
		fall = "petals",
		count = 6,
		tint = 0xB78BFF,
		wind = 0.2,
		bow = true,
		light = {
			tint = rgb(0xFFEEFF),
			low = rgb(0xFFE0F0),
			high = rgb(0xD0D8FF),
			air = rgb(0xF4E4FF),
			wash = 0.6,
			bloom = 0.8,
		},
	},
}

local LAMPS = {
	Vector3.new(28, 0, 10),
	Vector3.new(24, 0, -21),
	Vector3.new(-9, 0, -8),
	Vector3.new(5, 0, 27),
	Vector3.new(9, 0, -51),
}
local BULB = Vector3.new(1.7, 5.4, 0) -- where the light hangs on its stalk
local ON, OFF = rgb(0xFFE08A), rgb(0xE4DDF2)
local WARM = rgb(0xFFA63D) -- the light in the air: as yellow as the bulb it would turn white over the blue of the night
-- What a lamp does to the night around it: a soft ball of light at the glass, a warm round spot on the grass below. Both
-- are one slow particle at a time, so they breathe a little and cost nothing. clear: at night; dusk: before it, when the
-- meadow is still bright and a full glow on it would be a white patch.
local SHINE = {
	{ sprite = "glow", at = BULB, size = 7, clear = 0.3, dusk = 0.5, life = 2.4 },
	{
		sprite = "glow",
		at = Vector3.new(1.7, 0.3, 0),
		size = 22,
		clear = 0.2,
		dusk = 0.68,
		life = 3,
		lie = true,
	},
}
local ROOM = Vector3.new(56, 24, 56)

function Sky.new(ctx: any, plot: CFrame, slices: any, tools: any)
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		tools = tools,
		lamps = {},
		stops = {},
		look = 0,
		gust = 0,
		time = 0,
		hour = "day",
	}, Sky)
	local function room(name: string, size: Vector3): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Transparency = 1
		part.Size = size
		part.CFrame = plot * CFrame.new(0, 12, 0)
		part.Parent = tools.folder
		return part
	end
	self.host = room("Weather", ROOM) -- moves with the player
	self.fixed = room("Lamps", Vector3.one)
	for index, spot in LAMPS do
		slices:Add(tools.own, function()
			self:_lamp(index, spot)
		end)
	end
	return self
end

-- ─── Lanterns ────────────────────────────────────────────────────────────────────────

function Sky:_lamp(index: number, spot: Vector3)
	if not self.ctx.World.Kit:Has("toon/lantern") then
		return
	end
	local at = CFrame.new(spot) * CFrame.Angles(0, index * 1.9, 0)
	self.tools.put("toon/lantern", at)
	local lamp: any = { at = at, spot = spot, on = false }
	self.lamps[index] = lamp
	-- Whoever comes home in the evening finds it burning: somebody was here before.
	self:_shine(lamp, self.hour == "evening" or self.hour == "night")
	table.insert(
		self.stops,
		self.ctx.UI.Touch({
			Name = "Lantern_" .. index,
			At = (self.plot * at * CFrame.new(BULB - Vector3.yAxis)).Position,
			Size = 3.6,
			Far = 45,
			Near = 9,
			Icon = "star",
			Order = 2.5,
			Do = function()
				self:Switch(index, not lamp.on)
			end,
		})
	)
end

function Sky:_shine(lamp: any, on: boolean)
	if lamp.glass then
		self.tools.drop(lamp.glass)
	end
	lamp.on = on
	-- Dark it is glass with a shade side; only what burns is of light.
	lamp.glass = self.tools.put(
		if on then "toon/lantern_light" else "toon/lantern_glass",
		lamp.at * CFrame.new(BULB),
		{ colour = if on then ON else OFF, shadow = false }
	)
	if on and not lamp.light then
		lamp.light = {}
		for index, row in SHINE do
			local place = Instance.new("Attachment")
			place.Name = "Shine"
			place.Parent = self.fixed
			place.WorldCFrame = self.plot * lamp.at * CFrame.new(row.at)
			table.insert(lamp.light, place)
			self:_shimmer(place, row)
			if index == 1 and self.ctx.Prefs.Quality() > 1 then
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness, light.Shadows = WARM, 26, 2.6, false
				light.Parent = place
			end
		end
	elseif not on and lamp.light then
		for _, place in lamp.light do
			place:Destroy()
		end
		lamp.light = nil
	end
end

local function breath(clear: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, clear),
		NumberSequenceKeypoint.new(1, 1),
	})
end

function Sky:_shimmer(place: Attachment, row: any)
	local emitter = Instance.new("ParticleEmitter")
	self.ctx.Stage.Fx:Sprite(emitter, row.sprite)
	emitter.Color = ColorSequence.new(WARM)
	emitter.LightEmission, emitter.LightInfluence = 0.45, 0
	emitter.Size = NumberSequence.new(row.size)
	emitter.Transparency = breath(if self.hour == "night" then row.clear else row.dusk)
	emitter.Lifetime = NumberRange.new(row.life)
	emitter.Rate = 2 / row.life
	emitter.Speed = NumberRange.new(if row.lie then 0.01 else 0)
	emitter.SpreadAngle = Vector2.zero
	emitter.EmissionDirection = Enum.NormalId.Top
	if row.lie then
		emitter.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	end
	emitter.Parent = place
	emitter:Emit(1)
end

function Sky:Switch(index: number, on: boolean)
	local lamp = self.lamps[index]
	if not lamp or lamp.on == on then
		return
	end
	self:_shine(lamp, on)
	local at = (self.plot * lamp.at * CFrame.new(BULB)).Position
	local Stage = self.ctx.Stage
	Stage.Sound:Play(if on then "ding" else "clink", { at = at, pitch = 0.9 + 0.08 * index, volume = 0.6 })
	if on then
		Stage.Fx:Burst("sparks", at, { size = 0.8, colour = ON })
	end
end

-- Somebody small goes and does it; when nobody has time it happens by itself.
function Sky:_call(index: number)
	local lamp = self.lamps[index]
	if not lamp then
		return
	end
	lamp.due = self.time + 7
	local friends = self.tools.friends
	local there = (self.plot * lamp.at * CFrame.new(1.7, 0, 1.6)).Position
	local line = friends:Near(there, 60, 1, 9)[1]
	local guest = line and friends:Take(line, 9)
	if guest then
		guest.body:WalkTo(there, { speed = "run", face = (self.plot * lamp.at).Position }):Then(function(walk)
			if walk.Cut or guest.gone then
				return
			end
			guest.body:Do("hop"):Then(function()
				if self.hour ~= "day" then
					self:Switch(index, true)
				end
				if not guest.gone then
					guest.body:Do("cheer")
				end
			end)
		end)
	end
end

-- ─── The hour ────────────────────────────────────────────────────────────────────────

function Sky:_now(): string
	if self.asked then
		return self.asked
	end
	-- Whoever has never flown sees the ranch by daylight first.
	if (self.ctx.Store:Get("profile.Worlds.best") or 0) <= 0 then
		return "day"
	end
	local second = (self.ctx:Now() + SHIFT) % CYCLE
	local hour = "day"
	for _, row in HOURS do
		if second >= row[2] then
			hour = row[1]
		end
	end
	return hour
end

function Sky:Hour(name: string?)
	self.asked = name
	self.look = 0
end

function Sky:_turn(hour: string, away: boolean)
	if self.hour ~= hour then
		self.hour = hour
		for index, lamp in self.lamps do
			for which, place in lamp.light or {} do
				local row = SHINE[which]
				place:FindFirstChildOfClass("ParticleEmitter").Transparency =
					breath(if hour == "night" then row.clear else row.dusk)
			end
			lamp.due = nil
			if hour == "evening" or hour == "night" then
				if not lamp.on then
					lamp.call = self.time + 1.2 + 1.4 * index
				end
			elseif lamp.on then
				lamp.off = self.time + 0.7 * index
			end
		end
	end
	local want = if away or hour == "day" then nil else hour
	if self.lit ~= want then
		self.lit = want
		if self.light then
			self.light:Release(if self.asked then 0 elseif away then 1.5 else 8)
			self.light = nil
		end
		if want then
			self.light = self.ctx.Stage.Light:Push("Ranch." .. want, LIGHT[want], if self.asked then 0 else 8)
		end
	end
	local flies = want == "night"
	if flies ~= (self.flies ~= nil) then
		if flies then
			self.flies = self.ctx.Stage.Fx:Loop(
				"fireflies",
				self.host,
				{ count = 6, size = 0.4, colour = rgb(0xFFC04D) }
			)
		else
			self.flies:Stop()
			self.flies = nil
		end
	end
end

-- ─── The weather ─────────────────────────────────────────────────────────────────────

function Sky:_coat(): string?
	if self.wished ~= nil then
		return self.wished or nil
	end
	local eggs = replicated.Systems:FindFirstChild("Eggs")
	if not eggs then
		return nil
	end
	local Store = self.ctx.Store
	return require(eggs.Weather).over(1, self.ctx:Now(), {
		open = Store:Get("profile.Worlds.open") or 1,
		hatched = Store:Get("profile.Eggs.hatched") or 0,
		coats = require(eggs.Rules).book(Store:Get("profile.Pets.pets") or {}).coats,
	})
end

function Sky:Weather(coat: any)
	self.wished = coat
	self.look = 0
end

function Sky:_blow(coat: string?)
	if self.coat == coat then
		return
	end
	self.coat = coat
	if self.fall then
		self.fall:Stop()
		self.fall = nil
	end
	if self.sky then
		self.sky:Release(if self.wished == false then 0.5 else 4)
		self.sky = nil
	end
	if self.noise then
		self.noise:Stop(2)
		self.noise = nil
	end
	if self.bow then
		self.tools.drop(self.bow)
		self.bow = nil
	end
	local row = coat and WEATHER[coat]
	self.row = row
	if not row then
		return
	end
	local Stage = self.ctx.Stage
	local much = if self.ctx.Prefs.Motion() then 1 else 0.4
	self.fall = Stage.Fx:Loop(row.fall, self.host, {
		count = row.count * much,
		size = row.size,
		colour = rgb(row.tint),
	})
	if row.light then
		self.sky = Stage.Light:Push("Ranch.weather", row.light, if self.wished then 0 else 4)
	end
	if row.sound then
		self.noise = Stage.Sound:Loop(row.sound, { volume = 0.35 })
	end
	if row.bow and self.ctx.World.Kit:Has("toon/rainbow") then
		self.bow =
			self.tools.put("toon/rainbow", CFrame.new(-92, -6, -44) * CFrame.Angles(0, 1.1, 0), { scale = 3 })
	end
	self.next = self.time + 5
end

function Sky:_strike()
	local row = self.row
	if not row or self.time < self.next then
		return
	end
	local Stage = self.ctx.Stage
	if row.flash then
		-- Far away, and round: nobody is frightened.
		self.next = self.time + 13
		Stage.Sound:Play("thunder", { volume = 0.35, pitch = 0.8 })
	elseif row.shoot then
		self.next = self.time + 2.4
		local x = 70 * math.sin(self.time * 7)
		self.tools.toss:Throw(
			"toon/jar_star",
			self.plot * CFrame.new(x, 74, -90),
			self.plot:VectorToWorldSpace(Vector3.new(-46, -14, 8)),
			{ gravity = 3, seconds = 1.7, scale = 1.6, trail = "stars", spin = Vector3.new(0, 0, 5) }
		)
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Sky:Step(dt: number, me: Vector3?)
	self.time += dt
	self.look -= dt
	if self.look <= 0 or (me == nil) ~= self.away then
		self.look = 1
		self.away = me == nil
		self:_blow(if me then self:_coat() else nil)
		self:_turn(self:_now(), me == nil)
	end
	local row = self.row
	local small = self.tools.small()
	if small then
		small.wet = row and row.wet or 0
	end
	self.gust += ((row and row.wind or 0) - self.gust) * math.min(1, dt)
	self.tools.own.gust = self.gust * (1 + 0.4 * math.sin(self.time * 1.3))
	if me then
		-- Before the eyes, not around the feet.
		local camera = workspace.CurrentCamera
		local eye = camera and self.plot:PointToObjectSpace((camera.CFrame * CFrame.new(0, 0, -26)).Position)
			or me
		self.host.CFrame = self.plot * CFrame.new(eye.X, 11 + math.max(0, me.Y - 3), eye.Z)
		if row then
			self:_strike()
		end
	end
	for index, lamp in self.lamps do
		if lamp.call and self.time > lamp.call then
			lamp.call = nil
			self:_call(index)
		elseif lamp.due and self.time > lamp.due then
			lamp.due = nil
			self:Switch(index, true)
		elseif lamp.off and self.time > lamp.off then
			lamp.off = nil
			self:Switch(index, false)
		end
	end
end

function Sky:Destroy()
	self:_blow(nil)
	self:_turn("day", true)
	for _, stop in self.stops do
		stop()
	end
end

return Sky
