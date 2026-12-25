--[[
	Grow: twelve seconds. She trembles, looks at her own paws, is a horse, a house, and then there is no roof over her any more but the stars. And the
	way back: a yawn, and everybody comes down on a star of his own.

		local grow = Grow.new(ctx, place)
		grow:Kitten(how, see, now, t)       what she does, into the table for Kitten:Pose
		grow:Step(see, now, dt)             whoever is carried (global.Warm.rides), the eye, the sounds
		grow:Destroy()

	The eye: whoever goes with her sees her face, as large as it gets, and behind her ears the land fall away; at the end he looks where she looks. Whoever stands
	on the ground looks up.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Systems.Warm.Config)
local Ride = require(ReplicatedStorage.Systems.Warm.Ride) :: any
local Sizes = require(ReplicatedStorage.Content.Big)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, clamp, exp, atan2 = math.sin, math.cos, math.clamp, math.exp, math.atan2
local soft = Ride.soft
local FLAT = V(1, 0, 1)
local GOLD = Color3.fromRGB(255, 214, 120)
-- When she gets larger again (Ride.GROW): how hard the ground feels it, how high it sounds.
local SURGES = { { 1.7, 0.18, 0 }, { 3.6, 0.3, 4 }, { 5.8, 0.45, 7 }, { 8.6, 0.6, 12 } }
local WATCH = 950 -- studs from which one looks up by himself

local Grow = {}
Grow.__index = Grow

function Grow.new(ctx: any, place: any): any
	return setmetatable({ ctx = ctx, place = place, surge = 0, told = {} }, Grow)
end

function Grow:Kitten(how: any, see: any, now: number, t: number)
	local phase = see.phase
	local size = how.studs
	how.shiver, how.look, how.reach = 0, nil, nil
	how.head = Ride.head(see, now, self.place:Ground())
	how.glued = 1
	if phase == "rise" then
		how.mood = if t < 9.6 then "wonder" else "glad"
		-- "Are these mine?" First the left, then the right one.
		how.paws = clamp((t - 0.35) / 0.5, 0, 1) * (1 - clamp((t - 5.3) / 0.9, 0, 1))
		how.glued = soft((t - 6) / 2)
		if how.paws > 0 and t > 1.4 then
			how.eyes = "eyes_big" -- she does not blink now
		end
		-- each time she stretches first
		local pull = 0
		for _, one in SURGES do
			pull += exp(-((t - one[1] - 0.25) / 0.3) ^ 2)
		end
		how.pop = self.place.pop + 0.05 * pull
		-- the blanket slides off her back and flies away
		local u = clamp((t - 1.5) / 2.4, 0, 1)
		how.blanket = if u < 1 then 1 else 0
		local at = C(see.x, how.foot.Y, see.z) * A(0, see.r + math.pi, 0)
		how.cloth = at * C(9 * u, 14 * sin(u * math.pi * 0.75), -10 * u) * A(u * 5, u * 3, u * 2)
		how.clothStuds = Config.SMALL * (1 - u * u * 0.9)
		if u == 0 then
			how.cloth = nil
		end
	elseif phase == "up" then
		how.blanket = 0
		how.mood = if t % 60 < 3 and t > 3 then "glad" else "calm"
	else
		how.blanket = if size < 7 then 1 else 0
		how.mood = if t < 3.6 then "yawn" elseif size > 12 then "calm" else "glad"
		how.glued = clamp((size - 14) / 40, 0, 1)
	end
end

function Grow:_sounds(see: any, t: number)
	local Stage, place = self.ctx.Stage, self.place
	local foot = place.foot.Position
	if see.phase == "rise" then
		if not self.told.begin then
			self.told.begin = true
			Stage.Sound:Play("light", { at = foot })
			Stage.Camera:Shake(0.16, foot)
		end
		while self.surge < #SURGES and t >= SURGES[self.surge + 1][1] do
			self.surge += 1
			local one = SURGES[self.surge]
			local size = place.size
			Stage.Sound:Play("grow", { at = foot, pitch = 1.3 - 0.2 * self.surge })
			Stage.Sound:Play(
				"hill.rise",
				{ at = foot, volume = 0.4 + 0.2 * self.surge, pitch = 1.2 - 0.1 * self.surge }
			)
			Stage.Sound:Note(one[3], { volume = 1 })
			Stage.Camera:Shake(one[2], foot)
			Stage.Ground:Jolt(foot, one[2] * 2)
			Stage.Fx:Wave(foot + V(0, 0.6, 0), { size = 0.8 + size * 0.05, colour = GOLD })
			for i = 1, 6 do
				local a = i / 6 * 6.283
				local r = 4 + size * 0.42
				Stage.Fx:Burst(
					"sparkle",
					foot + V(cos(a) * r, 1 + size * 0.05, sin(a) * r),
					{ size = 2 + size * 0.04, colour = GOLD, ground = foot.Y }
				)
			end
		end
		if t > 7 and not self.told.clouds then -- through them
			self.told.clouds = true
			Stage.Sound:Play("whoosh", { pitch = 0.6 })
			for i = 1, 7 do
				local a = i / 7 * 6.283
				Stage.Fx:Burst("poof", foot + V(cos(a) * 60, 130, sin(a) * 60), { size = 22 })
			end
		end
		if t > 11.6 and not self.told.top then
			self.told.top = true
			Stage.Sound:Play("fanfare")
			Stage.Sound:Play("purr", { pitch = 0.5 })
			Stage.Fx:Burst(
				"stars",
				place.kitten and place.kitten.head * V(0, 40 * Ride.S, 0) or foot,
				{ size = 26 }
			)
		end
	elseif see.phase == "down" and not self.told.yawn then
		self.told.yawn = true
		Stage.Sound:Play("yawn", { pitch = 0.6 })
	elseif see.phase == "down" and t > 4 and not self.told.small then
		self.told.small = true
		Stage.Sound:Play("deflate", { pitch = 0.7 })
	end
end

-- ─── The eye ────────────────────────────────────────────────────────────────────────

function Grow:_film(step: any, subject: any, blend: number)
	if not self.eye then
		self.eye = self.ctx.Stage.Camera:Take({
			name = "Warm",
			priority = 14,
			blend = blend,
			step = step,
			subject = subject,
			through = function()
				return true
			end,
		})
	end
end

function Grow:_unfilm(blend: number)
	if self.eye then
		self.eye:Release(blend)
		self.eye, self.heading = nil, nil
	end
end

-- Behind whoever is carried: he looks at her face, then where she looks.
function Grow:_with(row: any): (CFrame, number)
	local at, head = self.at, self.place.kitten and self.place.kitten.head or C()
	local t = self.now - row.at
	local tall = self.place:_tall()
	local want, pitch, back, fov
	if row.kind == "rise" then
		local size = self.place.size
		local over = soft((t - 9.2) / 2.4)
		local to = (head.Position - at.Position) * FLAT
		local face = atan2(-to.X, -to.Z)
		local ahead = head:VectorToWorldSpace(Vector3.zAxis)
		want = if over < 0.45 then face else atan2(-ahead.X, -ahead.Z)
		local eyes = head * V(0, size * 0.03, size * 0.2) - at.Position
		local up = atan2(eyes.Y, (eyes * FLAT).Magnitude)
		pitch = (up + 0.05) * (1 - over) + -0.2 * over
		back = tall * 2.2 + 6 + 5 * over
		fov = 72 + 12 * soft((t - 5) / 4) - 8 * over
	else
		local way = at.LookVector
		want = atan2(-way.X, -way.Z)
		pitch = if row.kind == "down" then -0.42 + 0.2 * soft((t - 8) / 4) else 0.15
		back = tall * 2.2 + 10
		fov = 76
	end
	self.heading = self.heading or want
	local turn = (want - self.heading + math.pi) % (2 * math.pi) - math.pi
	self.heading += turn * (1 - exp(-2.6 * self.dt))
	self.pitch = (self.pitch or pitch) + (pitch - (self.pitch or pitch)) * (1 - exp(-4 * self.dt))
	local look = A(0, self.heading, 0) * A(self.pitch, 0, 0)
	local eye = at.Position + V(0, tall * 0.75, 0) - look.LookVector * back + V(0, tall * 0.5 + 2.6, 0)
	return C(eye) * look, fov
end

function Grow:_below(): (CFrame, number)
	local mine = self.ctx:Get("Mount"):Place().Position
	local head = self.place.kitten and self.place.kitten.head.Position or self.place.chest
	local tall = self.place:_tall()
	local away = (mine - head) * FLAT
	local out = if away.Magnitude > 1 then away.Unit else V(0, 0, 1)
	local eye = mine + out * (tall * 1.6 + 6) + V(0, tall * 0.7 + 1.4, 0)
	local rise = head - eye
	local up = clamp(atan2(rise.Y, (rise * FLAT).Magnitude), -0.1, 1)
	-- she and whoever looks at her are both in it: his head low in the picture
	local flat = atan2(-rise.X, -rise.Z)
	return C(eye) * A(0, flat, 0) * A(up * 0.72 + 0.04, 0, 0), 74 + 16 * clamp(up, 0, 1)
end

-- ─── Who is carried ─────────────────────────────────────────────────────────────────

function Grow:_choose(row: any, see: any)
	-- Where I look: the ray of my eye on the ground of the land, as far as she reaches.
	if self.chosen or self.now - row.at > 1.6 or self.now - row.at < 0.15 then
		return
	end
	self.chosen = true
	local look = self.look or Workspace.CurrentCamera.CFrame
	local from = V(row.x, row.y, row.z)
	local way = look.LookVector
	local down = math.min(way.Y, -0.32) -- the horizon is too far
	local far = clamp((from.Y - self.place.foot.Y) / -down, 60, 560)
	local flat = way * FLAT
	local to = from + (if flat.Magnitude > 0.01 then flat.Unit else V(0, 0, 1)) * far
	local off = (to - V(see.x, to.Y, see.z)) * FLAT
	if off.Magnitude > Config.WIDE - 20 then
		to = V(see.x, to.Y, see.z) + off.Unit * (Config.WIDE - 20)
	end
	local ctx = self.ctx
	task.spawn(function()
		ctx.Net:Request("Down", { x = to.X, z = to.Z })
	end)
end

function Grow:Step(see: any, now: number, dt: number)
	local ctx, place = self.ctx, self.place
	local Mount = ctx:Get("Mount")
	local t = now - see.since
	self.now, self.dt = now, dt
	self:_sounds(see, t)
	local row = ctx.Store:Get("global.Warm.rides.u" .. ctx.Player.UserId)
	if row and Mount:Take("warm") then
		local ground = place:Ground()
		if self.kind ~= row.kind then
			self:_unfilm(0.5)
			self.kind, self.chosen, self.pitch = row.kind, false, nil
		end
		local at = Ride.path(see, row, now, ground)
		if row.kind == "down" then
			self:_choose(row, see)
			-- the star he comes down on
			if not self.star and ctx.World.Kit:Expect({ "warm/fish" }) then
				self.star =
					ctx.World.Kit:Put("warm/fish", at, { scale = 1.6 + place:_tall() * 0.4, shadow = false })
			end
			if self.star then
				self.star:PivotTo(at * C(0, -0.4, 0) * A(math.pi / 2, 0, 0))
			end
		end
		self.at = at
		local body = Mount:Body()
		local studs = Sizes.SIZES[Mount:Size() + 1].studs
		if body then
			Mount:Carry({ body = at, hero = at * body:Local("back"), pose = "ride", studs = studs })
		else
			Mount:Carry({ hero = at, pose = "stand" })
		end
		self:_film(function()
			return self:_with(row)
		end, function()
			return self.at.Position, place:_tall()
		end, if row.kind == "down" then 1.2 else 0.9)
	elseif self.kind then
		self.kind = nil
		self:_unfilm(1.2)
		if self.star then
			ctx.World.Kit:Drop(self.star)
			self.star = nil
		end
		Mount:Give("warm")
	elseif see.phase == "rise" and not Mount:Busy() and Mount:Place() then
		local far = ((Mount:Place().Position - place.foot.Position) * FLAT).Magnitude
		if far < WATCH and t > 0.2 then
			self:_film(function()
				return self:_below()
			end, function()
				return Mount:Place().Position, place:_tall()
			end, 0.9)
		end
	elseif self.eye then
		self:_unfilm(1.4)
	end
	self.look = Workspace.CurrentCamera.CFrame
end

function Grow:Destroy()
	self:_unfilm(1)
	if self.star then
		self.ctx.World.Kit:Drop(self.star)
	end
	if self.kind then
		self.ctx:Get("Mount"):Give("warm")
	end
end

return Grow
