--[[
	Sky: hour and weather over the eye: the light of the land it is in (Stage.World), turned by the clock (shared/Air), and what falls
	from the sky around the camera; under a roof (Roof) one only hears it. Only while the player is on the ground of the Patchwork: a dream and a room have light of their own.

		local sky = Sky.new(ctx, hour, weather, front)       hour() -> 0..24, weather(land) -> coat | "clear", front(land) -> { x, z, at } | nil
	A weather comes with a front (shared/Front, Wall): the light turns when it goes over the eye, not before.
		sky:Step(dt, camera)      camera: CFrame      sky:Land() -> land     sky:Destroy()
		sky:Hour() -> 0..24      sky:Ice() -> 0..1, how much the water is frozen      sky:Asked() -> coat | nil      sky:Dark() -> 0..1, do lamps burn
		sky:Ask(hour?, coat?)  only this, from now on (pictures, films, specs); nothing: by the clock
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Air = require(ReplicatedStorage.Systems.Land.Air)
local Front = require(ReplicatedStorage.Systems.Land.Front)
local Rain = require(script.Parent.Rain)
local Roof = require(script.Parent.Roof)
local Signs = require(script.Parent.Signs)
local Wall = require(script.Parent.Wall)

local Sky = {}
Sky.__index = Sky

local OUTSIDE = 40 -- studs past the edge of the map where the sky of the Patchwork ends
local STAY = 12 -- studs into the next land before its light comes: whoever walks along a seam has one sky
local TURN = 5 -- seconds from one land's light to the next
local BLEND = 9 -- seconds from one weather to the next
local OVER = 1.4 -- and when its front goes over the eye
local NEAR = 2.5 -- and into or out of a small place with its own: one is through it in a few steps

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- What comes down (Stage/Effects), all around the camera.
local FALLS: { [string]: any } = {
	thunder = { fx = "rain", count = 18, colour = 0xCFE4FF, sound = "rain", rain = 1 }, -- rain: how much of a downpour (Rain), instead of fx
	frost = { fx = "snow", count = 13, size = 1.1, colour = 0xFFFFFF },
	rainbow = { fx = "rain", count = 2.4, colour = 0xD8F0FF, rain = 0.3 },
	golden = { fx = "fireflies", count = 6, colour = 0xFFD23F },
	shadow = { fx = "fireflies", count = 4, colour = 0xB78BFF },
	candy = { fx = "petals", count = 8, size = 1.1, colour = 0xFF8AC8 },
	comet = { fx = "fireflies", count = 5, colour = 0x7FE0FF },
	aurora = { fx = "fireflies", count = 5, colour = 0x6BFFC4 },
	ember = { fx = "embers", count = 6, size = 1.1, colour = 0xFF7A3C },
	prism = { fx = "petals", count = 6, colour = 0xB78BFF },
}
local FRONTS: { [string]: any } = {} -- what the wall of each looks like
for coat, row in FALLS do
	local sky = Air.SKIES[coat]
	FRONTS[coat] = {
		low = sky.low,
		high = sky.sky,
		fx = row.fx,
		count = row.count,
		size = row.size,
		colour = rgb(row.colour),
	}
end
local NIGHT = { fx = "fireflies", count = 9, size = 0.6, colour = 0xFFC04D }
local ROOM = Vector3.new(64, 26, 64)
local LOUD, DULL = 0.35, 0.14 -- the rain in the open and under a roof

-- over: the weather of the place she looks from, when it has one of its own
function Sky.new(
	ctx: any,
	hour: () -> number,
	weather: (string) -> string,
	front: ((string) -> any)?,
	over: ((number, number) -> string?)?
): any
	local host = Instance.new("Part")
	host.Name = "LandSky"
	host.Anchored = true
	host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow = false, false, false, false
	host.Transparency = 1
	host.Size = ROOM
	host.Parent = workspace
	local self = setmetatable({
		_ctx = ctx,
		_hour = hour,
		_weather = weather,
		_front = front or function()
			return nil
		end,
		_over = over or function(): string?
			return nil
		end,
		_wall = Wall.new(ctx),
		_rain = Rain.new(ctx),
		_signs = Signs.new(ctx),
		_host = host,
		_land = nil :: string?,
		_share = 0, -- of the weather that comes
		_coat = nil :: string?,
		_time = 0,
	}, Sky)
	self._light = function(base: any): any
		return Air.light(base, self:Hour(), self._coat, self._share)
	end
	return self
end

function Sky:Land(): string?
	return self._land
end

-- What the screen shows, also when somebody has asked for another one.
function Sky:Hour(): number
	return self._askHour or self._hour()
end

-- The weather that somebody has asked for (a picture), or nil.
function Sky:Asked(): string?
	return self._askCoat
end

function Sky:Ask(hour: number?, coat: string?)
	self._askHour, self._askCoat = hour, coat
	if coat then
		self:_turn(if FALLS[coat] then coat else nil)
		self._share = 1
	end
	if self._land then
		self._ctx.Stage.Light:Hours(self._light)
	end
end

function Sky:_fall(row: any?, inside: boolean?)
	if self._row == row and self._inside == inside then
		return
	end
	if self._row == row and self._noise then
		self._noise:Set(if inside then DULL else LOUD, if inside then 0.8 else 1)
	end
	local noise = self._row == row and self._noise or nil -- the same rain goes on
	self._row, self._inside = row, inside
	if self._fx then
		self._fx:Stop()
		self._fx = nil
	end
	if self._noise and not noise then
		self._noise:Stop(2)
		self._noise = nil
	end
	if not row then
		return
	end
	local Stage = self._ctx.Stage
	if not inside and not row.rain then
		self._fx = Stage.Fx:Loop(row.fx, self._host, {
			count = row.count * (if self._ctx.Prefs.Motion() then 1 else 0.4),
			size = row.size,
			colour = rgb(row.colour),
		})
	end
	if row.sound and not noise then
		self._noise = Stage.Sound:Loop(
			row.sound,
			{ volume = if inside then DULL else LOUD, pitch = if inside then 0.8 else 1 }
		)
	end
end

function Sky:_turn(coat: string?)
	self._coat = coat
	self._share = 0
	self._next = self._time + 6
end

-- The water of this screen; the server makes it as it is by day.
function Sky:_water(look: any)
	local ice = look and look.ice or 0
	if look and look.water and (look.water ~= self._wet or look.glass ~= self._glass or ice ~= self._ice) then
		self._wet, self._glass, self._ice = look.water, look.glass, ice
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.WaterColor, terrain.WaterReflectance = look.water, look.glass
			-- as server/Writer made it; frozen it lies still and one does not see through it
			terrain.WaterTransparency = 0.35 - 0.33 * ice
			terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.08 * (1 - ice), 8 * (1 - ice)
		end
	end
end

-- How much the water of this screen is frozen.
function Sky:Ice(): number
	return self._ice or 0
end

-- 0..1: do lamps burn now? By night, in the rain, and when the shadow has made a night of the day.
function Sky:Dark(): number
	return Air.gloom(self:Hour(), self._coat, self._share)
end

-- A law of the weather begins (content/Skies): she hears which one it is. One that only paints goes by like wind.
function Sky:_hail(coat: string)
	local sky = Skies.ByCoat[coat]
	if sky and sky.law then
		self._ctx.Stage.Sound:Play("law." .. coat)
	end
	return sky and sky.law ~= nil
end

function Sky:_leave()
	if self._land then
		self._land = nil
		self._ctx.Stage.Light:Hours(nil)
		self:_fall(nil)
	end
end

-- The nearest land whose weather is just coming in.
function Sky:_fronts(eye: Vector3, now: number)
	local best, most = nil, math.huge
	for _, land in Lands.List do
		local d = (land.x - eye.X) ^ 2 + (land.z - eye.Z) ^ 2
		if d < most and Front.runs(self._front(land.id), now) then
			best, most = land.id, d
		end
	end
	self._wall:Step(best, best and self._front(best), best and FRONTS[self._weather(best)], eye, now)
end

function Sky:Step(dt: number, camera: CFrame)
	local eye = camera.Position
	self._time += dt
	local now = self._ctx:Now()
	self:_fronts(eye, now)
	local edge = Lands.HALF + OUTSIDE
	if math.abs(eye.X) > edge or math.abs(eye.Z) > edge then
		self._rain:Step(dt, camera, 0)
		self._signs:Step(dt, eye, nil, 0)
		self:_leave()
		return
	end
	local Stage = self._ctx.Stage
	local here = Lands.at(eye.X, eye.Z)
	local was = self._land
	if was and here ~= was then
		local land = Lands.ById[was]
		if math.max(math.abs(eye.X - land.x), math.abs(eye.Z - land.z)) < Lands.SIDE / 2 + STAY then
			here = was
		end
	end
	if here ~= was then
		self._land = here
		Stage.World(here, if was then TURN else 0)
		if not was then
			Stage.Light:Hours(self._light)
		end
		for _, other in Lands.ById[here].neighbours do -- their skies are ready before anybody is there
			if Lands.open(other) then
				Stage.Ahead(other)
			end
		end
		if not was then
			Stage.Ahead("Night") -- and the first dusk is sharp too
		end
	end
	-- The weather goes before the next one comes.
	local over = self._over(eye.X, eye.Z)
	local wish: string? = self._askCoat or over or self._weather(here)
	if wish == "clear" then
		wish = nil
	end
	local front = if wish and not self._askCoat and not over then self._front(here) else nil
	local fast = false
	if front and now < front.at + Front.SECONDS + 2 then
		fast = Front.over(here, front, eye.X, eye.Z, now)
		if not fast then
			wish = nil -- it is still coming: what was before goes meanwhile
		elseif self._coat ~= wish then
			self:_turn(wish) -- here it is, all at once
			if not self:_hail(wish :: string) then
				Stage.Sound:Play("whoosh", { pitch = 0.8 })
			end
			Stage.Buzz("light")
		end
	end
	if over then
		self._small = true
	end
	local pace = if self._small then NEAR else BLEND
	if wish ~= self._coat then
		self._share -= dt / pace * 2
		if self._share <= 0 then
			self:_turn(wish)
			self._small = over ~= nil
			if wish and not self._askCoat then -- it was so already in the land she has come into
				self:_hail(wish)
			end
		end
	elseif self._coat then
		self._share = math.min(1, self._share + dt / (if fast then OVER else pace))
	end
	local hour = self:Hour()
	local row = if self._coat and self._share > 0.3
		then FALLS[self._coat]
		elseif Air.dark(hour) > 0.8 then NIGHT
		else nil
	local inside = Roof.inside(eye)
	self:_fall(row, inside)
	self._signs:Step(dt, eye, if inside then nil else self._coat, self._share)
	self._rain:Step(dt, camera, if row and row.rain and not inside then row.rain * self._share else 0)
	self._host.CFrame = CFrame.new(eye + Vector3.new(0, 6, 0))
	self:_water(Stage.Light.Now)
	if self._coat == "thunder" and self._share == 1 and self._time > self._next and not inside then
		-- Far away, and round: nobody is frightened.
		self._next = self._time + 11 + 7 * math.abs(math.sin(self._time * 5))
		if self._ctx.Prefs.Motion() then
			Stage.Light:Push("lightning", { exposure = 0.4 }, 0.02):Release(0.6)
		end
		Stage.Sound:Play("thunder", { volume = 0.35, pitch = 0.8 })
	end
end

function Sky:Destroy()
	self:_leave()
	self._wall:Destroy()
	self._rain:Destroy()
	self._signs:Destroy()
	self._host:Destroy()
end

return Sky
