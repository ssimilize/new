--[[
	Fire: a camp of today. A fire whose smoke one sees from the road, a paper lantern over the trees, a tent, and around the fire somebody's own three. They look into
	the flames, sleep at night, and look up when I come. The jar beside the fire is what I can win, as long as I have not won it.

		local fire = Fire.new(ctx, row)      row = global.Folk.camps[land]      fire.Day, fire.Host
		fire:Row(row)                        somebody else sits there now
		fire:Jar(on)       is there still a jar for me      fire:Away(on)       they are in the ring just now
		fire:Count(n)      so many fires I have won in a row: a number over the flames
		fire:Nose(at)      a nose has touched the first of them
		fire:Reach(to)     to = fn() -> Vector3 | nil, the head of her monster: she lacks one single light for the hill (NUMBERS 22.8). The first of them gets
		                   up, stretches its neck towards it and waits, with that light before its nose. nil: it sits down again
		fire:Won(won)      fire:Step(dt, feet)     fire:At() -> Vector3     fire:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Camp = require(ReplicatedStorage.Systems.Folk.Camp)
local Config = require(ReplicatedStorage.Systems.Folk.Config)

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Fire = {}
Fire.__index = Fire

local SEES = 26
local STRETCH, RISE = 1.7, 0.42 -- studs forward, and how far it tips up (radians)
local STAYS = 1.6 -- seconds it leans against her after the noses have touched
local KNOT = Vector3.new(0.95, 8.5, -10.2) -- where the string of the lantern is tied: the end of a pole of the tent (Kit folk/camp)
local PACK, COMES = 1.6, 0.9 -- seconds: they wave and go, the next ones come
local sin = math.sin

function Fire.new(ctx: Any, row: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_camp"
	folder.Parent = workspace
	local place = CFrame.new(row.x, Me.floor(ctx, row.x, row.z), row.z)
		* CFrame.Angles(0, math.rad(row.turn), 0)
	local Kit = ctx.World.Kit
	Kit:Put("folk/camp", place, { parent = folder, shadow = true })
	local host = Instance.new("Part")
	host.Name = "Fire"
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch = true, false, false, false
	host.Transparency, host.Size = 1, Vector3.one
	host.CFrame = place * CFrame.new(0, 2.6, 0)
	host.Parent = folder
	local light = Instance.new("PointLight")
	-- Less green in it than fire has: on grass that made a pool of neon.
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 128, 82), 22, 0.9
	light.Parent = host
	local self = setmetatable({
		_ctx = ctx,
		_folder = folder,
		_place = place,
		_row = row,
		_light = light,
		_time = 0,
		_look = 0,
		_bodies = {},
		_seats = {},
		_n = 0,
		_flames = {},
		_away = false,
		_awake = nil,
		_glad = 0,
		_reach = 0, -- 0 sits, 1 stretches
		_stay = 0,
		Host = host,
		Day = row.day,
	}, Fire) :: Any
	for index = 1, 3 do
		self._flames[index] = Thing.new(Kit, "folk/camp_flame", folder)
	end
	-- Trees stand between a fire and the road: this one looks over them.
	self._moon = Thing.new(Kit, "folk/camp_moon", folder, { shadow = true })
	self._smoke = ctx.Stage.Fx:Loop("smoke", host, { size = 1.5, life = 2.6, count = 0.7 })
	self:Row(row)
	return self
end

local function same(a: Any, b: Any): boolean
	for index = 1, 3 do
		if
			a[index].line ~= b[index].line
			or a[index].stuff ~= b[index].stuff
			or a[index].coat ~= b[index].coat
		then
			return false
		end
	end
	return true
end

function Fire:Row(row: Any)
	self.Coat = row.coat
	if self._team and same(self._team, row.team) then
		return
	end
	-- They are glad, pack up and wave; the fire crackles, and the next ones hop out of the dark.
	if self._team and not self._away and (self._glad > 0 or self._goes) then
		self._new = row.team
		return
	end
	self._team = row.team
	self:_clear()
	self:_sit()
end

function Fire:Count(n: number)
	if n == self._n then
		return
	end
	self._n = n
	if self._bubble then
		self._bubble()
		self._bubble = nil
	end
	if n < 1 then
		return
	end
	local UI = self._ctx.UI
	self._bubble = UI.Mount(nil, function()
		return UI.Bubble({
			At = self.Host,
			Up = 4.6,
			Size = Vector2.new(74, 40),
			Children = {
				UI.Row({
					Gap = 4,
					Size = UDim2.fromScale(1, 1),
					Align = "center",
					Children = {
						UI.Icon("trophy", { Size = 22, LayoutOrder = 1 }),
						UI.Text({
							Text = tostring(n),
							Raw = true,
							Style = "head",
							Size = UDim2.fromOffset(26, 26),
							LayoutOrder = 2,
						}),
					},
				}),
			},
		})
	end)
end

-- One set of bodies hops away from the fire, the next one hops in.
function Fire:_change(dt: number)
	if self._new and self._glad <= 0 and not self._goes then
		self._goes = 0
		for _, critter in self._bodies do
			critter:Stop()
			critter:Do("wave")
		end
	end
	local t = self._goes
	if not t then
		return
	end
	local was = t
	t += dt
	self._goes = t
	if was < PACK and t >= PACK then
		self._team, self._new = self._new, nil
		self:_clear()
		self:_sit()
		self._light.Range = 34
		local Stage = self._ctx.Stage
		Stage.Fx:Burst("sparkle", self.Host, { size = 1.6 })
		Stage.Sound:Play("asks", { at = self.Host })
	end
	local far = if t < PACK then math.max(0, t - 0.5) / (PACK - 0.5) else math.max(0, 1 - (t - PACK) / COMES)
	local hop = math.abs(sin(t * 11)) * 1.1 * (if far > 0 then 1 else 0)
	for index, critter in self._bodies do
		local seat = self._seats[index]
		local out = (seat.Position - self.Host.Position) * Vector3.new(1, 0, 1)
		local at = seat.Position + out.Unit * far * 13 + Vector3.new(0, hop, 0)
		local look = if t < PACK and far > 0 then at + out else at - out
		critter:Place(CFrame.lookAt(at, Vector3.new(look.X, at.Y, look.Z)))
	end
	if t > PACK + COMES then
		self._goes, self._awake = nil, nil
		self._light.Range = 22
	end
end

function Fire:_clear()
	for _, critter in self._bodies do
		critter:Destroy()
	end
	self._bodies = {}
	self._awake = nil
end

function Fire:_sit()
	if self._away then
		return
	end
	local ctx = self._ctx
	for index, one in self._team do
		local x, z = Camp.seat(self._row, index)
		local spot = CFrame.new(x, self._place.Y + 0.36, z)
		local line = Lines.ById[one.line]
		local critter = ctx.Critters.New({
			line = one.line,
			form = 1,
			size = Config.CAMP.BODY * (if line and line.rarity == 4 then 1.15 else 1),
			coat = one.coat or nil,
			stuff = one.stuff,
			still = true,
		})
		local seat =
			CFrame.lookAt(spot.Position, Vector3.new(self.Host.Position.X, spot.Y, self.Host.Position.Z))
		critter:Place(seat)
		self._seats[index] = seat
		self._bodies[index] = critter
	end
	if self._to then
		self._bodies[1]:LookAt(self._to)
	end
end

function Fire:Jar(on: boolean)
	if on and self._jar and self._jarOf ~= self.Coat then
		self._jar:Destroy()
		self._jar = nil
	end
	if on and not self._jar then
		self._jarOf = self.Coat
		self._jar = Thing.new(self._ctx.World.Kit, "nest/jar_" .. self.Coat, self._folder, { shadow = true })
	elseif not on and self._jar then
		self._jar:Destroy()
		self._jar = nil
	end
end

function Fire:Away(on: boolean)
	if on ~= self._away then
		self._away = on
		if self._new then -- she was quicker than they
			self._team, self._new = self._new, nil
		end
		self._goes = nil
		self:_clear()
		self:_sit()
	end
end

-- They are glad about a good ring, whoever has won it.
function Fire:Won(won: boolean)
	self:Away(false)
	self._glad = 1.8
	self._awake = nil
	for _, critter in self._bodies do
		critter:Do(if won then "cheer" else "hop", { seconds = 2 })
	end
	self._ctx.Stage.Sound:Play("giggle", { at = self.Host })
end

-- Somebody's nose has touched the first of them (Mount.Nosed): it leans over and is glad.
function Fire:Nose(at: Vector3)
	local critter = self._bodies[1]
	if critter and not critter.gone and not self._goes then
		self._stay = STAYS
		critter:LookAt(at)
		critter:Squash(0.4)
		critter:Do("cheer", { seconds = 1.4 })
	end
end

function Fire:Reach(to: (() -> Vector3?)?)
	if (to ~= nil) == (self._to ~= nil) then
		return
	end
	self._to = to
	local critter = self._bodies[1]
	if critter and not critter.gone and (to or self._stay <= 0) then
		critter:Stop()
		critter:Mood(if to then "excited" else "calm")
		critter:LookAt(to or self.Host)
	end
	if not to and self._stay <= 0 then
		self._awake = nil
	end
end

function Fire:_stretch(dt: number)
	local critter, seat = self._bodies[1], self._seats[1]
	local to = self._to and not self._goes and not self._away and self._to()
	local Big = self._ctx:Get("Big")
	local Lights = Big and Big.Lights and Big:Lights()
	local was, stay = self._reach, self._stay
	self._stay = math.max(0, stay - dt)
	if stay > 0 and self._stay == 0 and not self._to then
		self._awake = nil -- now it sits down again
	end
	self._reach += ((if to or self._stay > 0 then 1 else 0) - was) * (1 - math.exp(-dt * 5))
	if not to and self._reach < 0.01 then
		self._reach = 0
	end
	local name = "camp_" .. math.round(self._row.x) .. "_" .. math.round(self._row.z)
	local shows = to and critter and self._reach > 0.6
	if Lights and shows ~= self._shows then
		self._shows = shows
		Lights:Lay(
			name,
			if shows
				then {
					at = function()
						return self._nose or self.Host.Position
					end,
					count = 1,
					size = 1.1,
				}
				else nil
		)
	end
	if not critter or critter.gone or self._goes or was == 0 and self._reach == 0 then
		return
	end
	local k, t = self._reach, self._time
	self._way = if to then (to - seat.Position) * Vector3.new(1, 0, 1) else self._way
	local way = if self._way and self._way.Magnitude > 0.1 then self._way.Unit else seat.LookVector
	local turned = CFrame.lookAlong(seat.Position, way)
	local sway = 0.05 * sin(t * 5.5) -- on its toes, one cannot stand quite still
	local up = CFrame.new(0, 0.25 * k * math.abs(sin(t * 3)), -STRETCH * k)
		* CFrame.Angles((RISE + sway) * k, 0, 0)
	local place = seat:Lerp(turned, k) * up
	critter:Place(place)
	self._nose = (place * CFrame.new(0, Config.CAMP.BODY * 0.75, -Config.CAMP.BODY * 0.62)).Position
end

function Fire:At(): Vector3
	return self.Host.Position
end

function Fire:_mood(feet: Vector3)
	local Land = self._ctx:Get("Land")
	local hour = if Land then Land:Hour() else 12
	local near = (feet - self.Host.Position).Magnitude < SEES
	local how = if near then "near" elseif hour >= 21 or hour < 6 then "night" else "day"
	if how == self._awake or self._glad > 0 or self._goes then
		return
	end
	self._awake = how
	for index, critter in self._bodies do
		if index == 1 and (self._to or self._stay > 0) then
			continue
		end
		critter:Stop()
		critter:Do(if how == "night" and index ~= 2 then "sleep" else "sit")
		critter:Mood(if how == "near" then "curious" elseif how == "night" then "sleepy" else "calm")
		critter:LookAt(if how == "near"
			then function()
				local place = Me.feet(self._ctx)
				return if place then place.Position + Vector3.new(0, 4, 0) else nil
			end
			else self.Host)
	end
end

function Fire:Step(dt: number, feet: Vector3)
	self._time += dt
	self._glad = math.max(0, self._glad - dt)
	self:_change(dt)
	self:_stretch(dt)
	local t = self._time
	for index, flame in self._flames do
		local a = index * 2.1
		local tall = 0.78 + 0.16 * sin(t * (7 + index) + a) + 0.08 * sin(t * 17 + a * 3)
		local at = self._place
			* CFrame.new(sin(a) * 0.55, 0.45, math.cos(a) * 0.55)
			* CFrame.Angles(0.1 * sin(t * 3 + a), a, 0.12 * sin(t * 4.1 + a))
		flame:At(at, if index == 1 then 1.15 else 0.8, Vector3.new(1, tall, 1))
	end
	self._moon:At(
		self._place
			* CFrame.new(KNOT)
			* CFrame.Angles(0.05 * sin(t * 0.7), 0.12 * sin(t * 0.4), 0.06 * sin(t * 0.9 + 1))
	)
	local dark = Me.dark(self._ctx)
	self._light.Range = 22 + 16 * dark
	self._light.Brightness = 0.72 + 0.7 * dark + 0.16 * sin(t * 9) + 0.08 * sin(t * 23)
	if self._jar then
		local up = 0.1 * math.abs(sin(t * 2.2))
		self._jar:At(self._place * CFrame.new(3.4, 0.1 + up, 3.2) * CFrame.Angles(0, t * 0.5, 0), 1.2)
	end
	self._look -= dt
	if self._look <= 0 then
		self._look = 0.5
		self:_mood(feet)
	end
end

function Fire:Destroy()
	self._to, self._reach = nil, 0
	self:_stretch(0)
	self:Count(0)
	self:_clear()
	self._smoke:Stop()
	for _, flame in self._flames do
		flame:Destroy()
	end
	self._moon:Destroy()
	self:Jar(false)
	self._folder:Destroy()
end

return Fire
