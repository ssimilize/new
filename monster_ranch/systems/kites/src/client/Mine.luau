--[[
	Mine: what is only there for the one who holds the rope: her thumb, the camera behind her, what flies past for her, what she hears.
	The size ladder is the whole control; left and right walks along the hill, back or over the edge lets go.

	What touches hangs on in the same frame; the server says so a moment later (Caught), and what it has not seen falls off again after WAITS.

	  Mine.new(world, kite) -> mine      mine:Step(dt, now)      mine:Caught(id, kind)      mine:Sheep(gently)      mine:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Kites.Config)
local Flight = require(ReplicatedStorage.Systems.Kites.Flight)
local Wind = require(ReplicatedStorage.Systems.Kites.Wind)

local Mine = {}
Mine.__index = Mine

local V3, UP = Vector3.new, Vector3.yAxis
local sin, exp, clamp, max, atan2, deg = math.sin, math.exp, math.clamp, math.max, math.atan2, math.deg
local WHY = "kites"
local WAITS = 1.3 -- seconds until the server must have seen it, too
local PACE = 11 -- studs a second along the hill
local LETS = 0.7 -- seconds she pulls away before she lets go
local OUTS = { 32, 33, 26 } -- how far ahead each lane flies: where the size of that height is
local LARGE = 1.7

function Mine.new(world: any, kite: any): any
	local ctx = world.ctx
	local self = setmetatable({
		world = world,
		ctx = ctx,
		kite = kite,
		items = Wind.stream(world.wind.seed, kite.n, world.gusts, world.wind.till - world.wind.from),
		flying = {}, -- [id] = thing
		got = {}, -- [id] = { one, t, sure }
		first = 1,
		x = kite.row.x,
		told = kite.row.x,
		wait = 0,
		away = 0,
		row = 0, -- how many without a tear: the notes climb
		time = 0,
		eye = nil,
		fov = 62,
	}, Mine) :: any
	ctx:Get("Mount"):Take(WHY)
	local Hud = ctx:Get("Hud")
	if Hud then
		self.door = Hud:Door(function()
			self:Leave()
		end)
	end
	-- While somebody has her the ladder does nothing by itself. Here it is everything.
	ctx:Get("Big"):OnTap(WHY, function(size)
		local lead = ctx:Get("Mount"):Lead()
		if lead then
			ctx:Get("Big"):Wish(lead, size)
		end
		return true
	end)
	self.film = ctx.Stage.Camera:Take({
		name = "Kites",
		priority = 6,
		blend = 0.9,
		step = function(dt)
			return self:_film(dt)
		end,
		subject = function()
			return kite.at or world.air:Feet(kite.n, 0).Position, kite.studs
		end,
	})
	self.wind = ctx.Stage.Sound:Loop("wind", { volume = 0.25, pitch = 0.9 })
	ctx.Stage.Sound:Play("whoosh", { at = world.air:Feet(kite.n, 0).Position, pitch = 1.25 })
	return self
end

function Mine:Leave()
	if not self.left then
		self.left = true
		task.spawn(function()
			self.ctx.Net:Request("Stand", { x = 0, off = true })
		end)
	end
end

-- Behind her and low, a step to the side, so that the rope runs up through the picture. Both are always in it: the monster in the sky and she.
function Mine:_film(dt: number): any
	local kite, air = self.kite, self.world.air
	local her = air:Feet(kite.n, kite.x, kite.drag * 0.8).Position
	local at, half = kite.at or her + air.way * 20 + UP * 12, kite.studs * 0.55
	if kite.size == 3 then
		half = 30
	end
	local back = if kite.size == 3 then 20 else 15.5 -- the washing line hangs 24 behind her
	local eye = her - air.way * back + air.right * 4.5 + UP * (7.4 + 0.05 * max(0, at.Y - her.Y))
	self.eye = if self.eye then self.eye:Lerp(eye, 1 - exp(-dt * 7)) else eye
	eye = self.eye
	local function up(point: Vector3): number
		local d = point - eye
		return atan2(d.Y, V3(d.X, 0, d.Z).Magnitude)
	end
	local low = up(her - UP * 0.6)
	local high = max(up(at + UP * half), up(her + UP * 9))
	if kite.lift and kite.lift > 0.1 then
		high = max(high, up(kite.hero.Position + UP * 8))
	end
	local fov = clamp(deg(high - low) * 1.16, 48, 78)
	self.fov += (fov - self.fov) * (1 - exp(-dt * 5))
	local mid = (low + high) / 2
	self.tip = (self.tip or mid) + (mid - (self.tip or mid)) * (1 - exp(-dt * 6))
	-- Sideways it follows the kite half way: one sees it sail.
	local to = her:Lerp(at, 0.55) - eye
	local flat = V3(to.X, 0, to.Z).Unit
	self.flat = if self.flat then self.flat:Lerp(flat, 1 - exp(-dt * 4)).Unit else flat
	local look = self.flat * math.cos(self.tip) + UP * sin(self.tip)
	return CFrame.lookAt(eye, eye + look), self.fov, her + UP * 4
end

-- ─── The thumb ───────────────────────────────────────────────────────────────────────

function Mine:_thumb(dt: number)
	local character = self.ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection or Vector3.zero
	local air = self.world.air
	local side, ahead = way:Dot(air.right), way:Dot(air.way)
	local want = self.x + side * PACE * dt
	local over = math.abs(want) > Config.FAR and math.abs(side) > 0.6
	self.x = clamp(want, -Config.FAR, Config.FAR)
	self.away = if over or ahead < -0.75 then self.away + dt else 0
	if self.away > LETS then
		self:Leave()
	end
	self.wait -= dt
	if self.wait <= 0 and math.abs(self.x - self.told) >= 0.5 then
		self.wait, self.told = 0.16, self.x
		local x = self.x
		task.spawn(function()
			self.ctx.Net:Request("Stand", { x = x })
		end)
	end
end

-- ─── What flies past ─────────────────────────────────────────────────────────────────

function Mine:_catch(item: any, from: Vector3, sure: boolean)
	local kite, Stage = self.kite, self.ctx.Stage
	local one = kite:Hang(item.kind, from)
	self.got[item.id] = { one = one, t = 0, sure = sure }
	self.row += 1
	kite.flight.tail += 1
	if item.kind == "sheep" then
		kite.flight.sheep, kite.flight.fell = true, 0
		self.sheep = one
		Stage.Sound:Play("squeak", { at = from, pitch = 0.7 })
		kite.flight.tail -= 1
	end
	Stage.Sound:Play("pop", { at = from, pitch = 1.1 })
	Stage.Sound:Note(self.row, {})
	Stage.Fx:Burst("sparkle", from, { size = 2.2 })
	Stage.Buzz("light")
	if self.row % 10 == 0 then
		Stage.Fx:Burst("confetti", kite.at, { size = 5 })
		Stage.Sound:Play("cheer", { at = kite.at, line = kite.row.line })
	end
	local critter = self.ctx:Get("Mount"):Body()
	if critter then
		critter:Squash(-0.18)
	end
end

function Mine:_stream(t: number, dt: number)
	local kite, air, items = self.kite, self.world.air, self.items
	local reach = Config.SEEN / Config.SPEED
	while items[self.first] and items[self.first].at < t - reach do
		local id = items[self.first].id
		if self.flying[id] then
			self.flying[id]:Destroy()
			self.flying[id] = nil
		end
		self.first += 1
	end
	for n = self.first, #items do
		local item = items[n]
		if item.at > t + reach then
			break
		end
		local x, y = Wind.item(item, t)
		if x and not self.got[item.id] then
			local at = air:At(kite.n, x, y, OUTS[item.lane])
			local thing = self.flying[item.id]
			if not thing then
				thing = kite:_thing(item.kind)
				self.flying[item.id] = thing
			end
			local edge = clamp((Config.SEEN - math.abs(x)) / 5, 0.05, 1)
			local s = sin(t * 3.4 + item.phase)
			local size = LARGE * edge * (if item.kind == "sheep" then 1.15 else 1)
			-- It hangs from its origin: its middle is on the lane.
			at += UP * (if item.kind == "sheep" then 0 else 1.5 * size)
			thing:At(
				CFrame.lookAt(at, at + air.way)
					* CFrame.Angles(
						0.3 * sin(t * 2.6 + item.phase),
						0.55 * s,
						0.35 * item.side + 0.3 * sin(t * 4.3 + item.phase)
					),
				size,
				V3(1 + 0.06 * s, 1 - 0.06 * s, 1)
			)
			if
				Flight.touches(kite.flight, kite.size, x, y)
				and not (item.kind == "sheep" and (kite.flight.sheep or self.sheep))
			then
				thing:Destroy()
				self.flying[item.id] = nil
				self:_catch(item, at, false)
			end
		end
	end
	for id, got in self.got do
		got.t += dt
		if not got.sure and got.t > WAITS then
			-- Nobody else has seen it: it slips off.
			kite:Drop(got.one)
			if self.sheep == got.one then
				self.sheep, kite.flight.sheep = nil, kite.row.sheep
			end
			self.got[id] = nil
		elseif got.t > 12 then
			self.got[id] = nil
		end
	end
end

function Mine:Caught(id: number, kind: string)
	local got = self.got[id]
	if got then
		got.sure = true
		return
	end
	local item = self.items[id]
	if item then
		if self.flying[id] then
			self.flying[id]:Destroy()
			self.flying[id] = nil
		end
		self:_catch({ id = id, kind = kind }, self.kite.at, true)
	end
end

function Mine:Sheep(gently: boolean)
	local one, kite = self.sheep, self.kite
	self.sheep, kite.flight.sheep = nil, false
	if one then
		local at = one.at or kite.at
		kite:Drop(one)
		self.world.hill:Sheep(at, gently)
	end
end

-- ─── ───────────────────────────────────────────────────────────────────────────────

function Mine:Step(dt: number, now: number)
	local kite, Stage, t = self.kite, self.ctx.Stage, now - self.world.wind.from
	self.time += dt
	self:_thumb(dt)
	kite:Step(dt, now, self.ctx:Get("Mount"):Size(), self.x)
	self:_stream(t, dt)
	if kite.torn then
		kite.torn = nil
		self.row = 0
		if self.sheep then
			kite:Drop(self.sheep)
			self.sheep = nil
		end
		Stage.Sound:Play("rip", { at = kite.hand, pitch = 1.5 })
		Stage.Sound:Play("whoosh", { at = kite.at, pitch = 0.8 })
		Stage.Sound:Play("giggle", { at = kite.at, line = kite.row.line, delay = 0.35 })
		Stage.Camera:Shake(0.25)
		self.dives = true
	end
	if self.dives and t - kite.flight.since > Config.SNAPS.sails then
		self.dives = nil
		self.world.hill:Dive(kite)
	end
	-- The rope complains before it tears.
	if kite.strain > 0.05 and Flight.flies(kite.flight) then
		self.creak = (self.creak or 0) - dt
		if self.creak <= 0 then
			self.creak = 0.13
			Stage.Sound:Play("creak", { at = kite.hand, pitch = 1.2 + kite.strain, volume = 0.8 })
			Stage.Buzz("light")
		end
	end
	if kite.size ~= self.was then
		if self.was then
			Stage.Sound:Play("whoosh", { at = kite.at, pitch = 1.7 - 0.35 * kite.size, volume = 0.6 })
		end
		self.was = kite.size
	end
	-- A house over the grass: her heels plough.
	if kite.size == 2 and Flight.flies(kite.flight) and (kite.drags > 2 or kite.flight.y < 12) then
		self.dust = (self.dust or 0) - dt
		if self.dust <= 0 then
			self.dust = 0.16
			Stage.Fx:Burst("dust", kite.hero.Position, { size = 1.2, ground = kite.hero.Position.Y })
		end
	end
	self.wind:Set(clamp(0.12 + 0.3 * (kite.force - 0.8), 0.1, 0.8), 0.8 + 0.25 * kite.force)
end

function Mine:Destroy()
	for _, thing in self.flying do
		thing:Destroy()
	end
	if self.door then
		self.door()
	end
	self.ctx:Get("Big"):OnTap(WHY, nil)
	self.wind:Stop(0.8)
	self.film:Release(1)
	local kite, Mount = self.kite, self.ctx:Get("Mount")
	-- Back to her. Mount goes on from where it saw her body last, and that is up in the sky: so one more moment beside the reel, then she is free.
	local feet = self.world.air:Feet(kite.n, clamp(kite.x, -4, 4), -3)
	if Mount:Busy() == WHY then -- or a fight has her by now, and she is where that says
		Mount:Carry({ hero = feet, pose = "stand", body = feet, studs = kite.studs })
	end
	task.delay(0.06, function()
		Mount:Give(WHY)
	end)
end

return Mine
