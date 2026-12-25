--[[
	Copy, client: way 16. Somebody rides about in my clothes, on a monster like mine, with a tail that hangs out behind and no name over the head.
	It walks backwards when it follows. Whoever looks sees his own clothes on it, so nothing about anybody has to be sent.

	Store     global.Odd.copies        Told   waves, tangled (src/server/Copy.luau)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local COPY = Config.COPY
local V3, UP = Vector3.new, Vector3.yAxis
local SEEN = 330 -- studs
local PATIENT = 9 -- seconds near it without a pop; then a finger taps three sizes, one after the other
local TAPS = 0.95

local Copy = {}
Copy.__index = Copy

function Copy.new(shelf: any): any
	local self = setmetatable(
		{ shelf = shelf, rows = {}, seen = {}, shows = {}, time = 0, idle = 0, laugh = 4 },
		Copy
	) :: any
	shelf.ctx.Store:Watch("global.Odd.copies", function(now)
		self.rows = now or {}
	end)
	shelf.ctx.Cue:Subscribe("Big.Sized", function(key)
		if key == shelf.Mount():Lead() then
			self.idle = 0
		end
	end)
	return self
end

local function clothes(ctx: any): any
	local studio = ctx:Get("HeroStudio")
	if studio then
		return studio:Look()
	end
	local Look = require(ReplicatedStorage.Systems.HeroStudio.Look) :: any
	return Look.dress(Look.first(ctx.Player.UserId % 3 + 1))
end

-- ─── The body ────────────────────────────────────────────────────────────────────────

function Copy:_make(row: any): any
	local shelf = self.shelf
	local ctx, mine = shelf.ctx, shelf.Mount():Body()
	if not mine then
		return nil
	end
	local studs = Big.SIZES[row.size + 1].studs
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: any
	local one: any = {
		size = row.size,
		x = row.x,
		z = row.z,
		speed = 0,
		turn = 0,
		wave = 1.5,
		guest = shelf.Guest({
			line = mine.line,
			stuff = mine.stuff,
			coat = mine.coat,
			tall = studs,
			form = row.size + 1,
		}),
		hero = Hero.New({ look = clothes(ctx), detail = "far", parent = workspace }),
		tail = shelf.Thing("odd/tail"),
	}
	return one
end

local function gone(one: any)
	one.guest:Destroy()
	one.tail:Destroy()
	one.hero:Destroy()
end

local function toward(turn: number, want: number, share: number): number
	local d = (want - turn + math.pi) % (2 * math.pi) - math.pi
	return turn + d * share
end

function Copy:_ride(one: any, row: any, dt: number)
	local shelf = self.shelf
	local rule = Big.SIZES[row.size + 1]
	if one.size ~= row.size then
		shelf.Sound("pop", one.guest.place.Position, { pitch = if row.size > one.size then 0.8 else 1.25 })
		shelf.ctx.Stage.Fx:Burst("dust", one.guest.place.Position, { size = 0.5 + rule.studs * 0.1 })
		one.size = row.size
		one.guest:Tall(rule.studs, 0.22)
		one.guest.critter:Squash(-0.25)
	end
	local share = 1 - math.exp(-dt * 5)
	local x, z = one.x + (row.x - one.x) * share, one.z + (row.z - one.z) * share
	local speed = math.sqrt((x - one.x) ^ 2 + (z - one.z) ^ 2) / math.max(dt, 1e-3)
	one.speed += (speed - one.speed) * math.min(1, dt * 8)
	one.x, one.z = x, z
	local me = shelf.Mount():Place().Position
	local goes = one.speed > 2
	-- It looks at me; when it follows it does so with its back first, for it has only ever seen that from behind.
	local want = math.atan2(-(me.X - x), -(me.Z - z)) + if goes then math.pi else 0
	one.turn = toward(one.turn, want, 1 - math.exp(-dt * 7))
	local y = math.max(shelf.Land():Floor(x, z), 0)
	local waddle = if goes then 0.13 * math.sin(self.time * 11) else 0.03 * math.sin(self.time * 1.9)
	local at = CFrame.new(x, y, z) * CFrame.Angles(0, one.turn, waddle)
	one.guest.critter:Drive(-one.speed, 0)
	one.guest:Place(at)
	one.hero:Size(rule.hero)
	one.hero:Rides({
		critter = one.guest.critter,
		size = row.size,
		speed = one.speed,
		full = rule.speed,
	}, dt)
	one.hero:LookAt(me + UP * 2)
	one.hero:Step(dt)
	local hips = one.hero:At("root")
	one.tail:At(
		hips
			* CFrame.new(0, 0.1 * rule.hero, 0.34 * rule.hero)
			* CFrame.Angles(0.15 * math.sin(self.time * 3), math.pi + 0.5 * math.sin(self.time * 5.3), 0),
		1.25 * rule.hero
	)
	one.wave -= dt
	if one.wave <= 0 and not goes then
		one.wave = 5
		one.hero:Do("wave")
	end
end

-- ─── All of them ─────────────────────────────────────────────────────────────────────

function Copy:_finger(size: number?)
	local Hud = self.shelf.Hud()
	if self.finger and self.finger.size ~= size then
		self.finger.stop()
		self.finger = nil
	end
	if size and not self.finger and Hud then
		self.finger = { size = size, stop = Hud:Finger("tap", size, 0) }
	end
end

function Copy:_hint(near: boolean, dt: number)
	self.idle = if near then self.idle + dt else 0
	if self.idle < PATIENT then
		self:_finger(nil)
		return
	end
	-- Three sizes in a row, as fast as it has to be.
	local most = 0
	local BigNow = self.shelf.ctx:Get("Big")
	for size = 1, 3 do
		if BigNow and Big.cost(size) <= BigNow:Pool() then
			most = size
		end
	end
	self:_finger((self.idle - PATIENT) // TAPS % (math.min(most, 2) + 1))
end

function Copy:Step(dt: number)
	if not next(self.rows) and not next(self.seen) and #self.shows == 0 then
		return
	end
	self.time += dt
	local shelf = self.shelf
	local me = shelf.Mount():Place().Position
	local close = false
	for key, one in self.seen do
		if not self.rows[key] then
			self.seen[key] = nil
			gone(one)
		end
	end
	for key, row in self.rows do
		local far = V3(row.x - me.X, 0, row.z - me.Z).Magnitude
		local one = self.seen[key]
		if self.over == key then
			continue
		elseif far > SEEN then
			if one then
				self.seen[key] = nil
				gone(one)
			end
			continue
		end
		if not one then
			one = self:_make(row)
			self.seen[key] = one
		end
		if one then
			self:_ride(one, row, dt)
			close = close or far < COPY.near
		end
	end
	self:_hint(close, dt)
	self.laugh -= dt
	if close and self.laugh <= 0 then
		self.laugh = 9
		local _, one = next(self.seen)
		if one then
			shelf.Sound("giggle", one.guest.place.Position, { pitch = 1.35, volume = 0.5 })
		end
	end
	for n = #self.shows, 1, -1 do
		if not self:_falls(self.shows[n], dt) then
			local show = self.shows[n]
			if show.one then
				gone(show.one)
			end
			if show.guest then
				show.guest:Destroy()
			end
			if show.mine then
				show.mine:LookAt(nil)
			end
			table.remove(self.shows, n)
			self.over = nil
		end
	end
end

function Copy:Told(news: any)
	local one = self.seen[news.key]
	if news.what == "waves" and one then
		one.hero:Do("wave")
		one.guest:Do("hop")
		self.shelf.Sound("cheer", one.guest.place.Position, { pitch = 1.4, volume = 0.6 })
	elseif news.what == "tangled" then
		self.seen[news.key] = nil
		self.over = news.key
		self:_finger(nil)
		table.insert(self.shows, { one = one, news = news, t = 0, n = 0 })
	end
end

-- Every size at once, around itself, over, a cloud; and there sits who it was, in much too much hat, and laughs.
local SPINS, FALLS, LEAPS = 0.95, 0.5, 0.7
local MIXED = { 1, 0, 2, 0, 1, 2, 0, 1 }

-- One leap to her side, where neither of the two hides the other, and its face to the eye.
function Copy:_beside(show: any, at: Vector3, dt: number)
	local shelf = self.shelf
	local mine, me = shelf.Mount():Body(), shelf.Mount():Place().Position
	local eye = workspace.CurrentCamera.CFrame
	local tall = if mine then mine.height else 5
	if not show.leaps then
		show.leaps = 0
		show.guest:Tall(math.clamp(tall * 0.5, 5, 40), 0.3)
		local right = eye.RightVector
		show.side = if (at - me):Dot(right) < -1 then -1 else 1
	end
	show.leaps = math.min(1, show.leaps + dt / LEAPS)
	local u = math.clamp(show.leaps * 1.35 - 0.35, 0, 1) -- first it sits there
	local right = V3(eye.RightVector.X, 0, eye.RightVector.Z).Unit
	local to = me + right * show.side * (tall * 0.62 + 3)
	local spot = V3(at.X, 0, at.Z):Lerp(V3(to.X, 0, to.Z), u)
	local y = math.max(shelf.Land():Floor(spot.X, spot.Z), 0) + 4 * u * (1 - u) * (3 + tall * 0.3)
	local face = math.atan2(-(eye.Position.X - spot.X), -(eye.Position.Z - spot.Z))
	show.guest:Place(CFrame.new(spot.X, y, spot.Z) * CFrame.Angles(0, face, 0))
	if u >= 1 and not show.there then
		show.there = true
		show.guest.critter:Squash(0.4)
		show.guest:Do("dance")
		shelf.ctx.Stage.Fx:Burst("land", V3(to.X, y, to.Z), { size = 0.8 })
		shelf.Sound("giggle", to, { pitch = 1.5 })
		if mine then
			mine:LookAt(show.guest.critter)
			show.mine = mine
		end
	end
end

function Copy:_falls(show: any, dt: number): boolean
	local shelf, news = self.shelf, show.news
	local one = show.one
	local before = show.t
	show.t += dt
	local t = show.t
	local y = math.max(shelf.Land():Floor(news.x, news.z), 0)
	local at = V3(news.x, y, news.z)
	if one and t < SPINS + FALLS then
		local n = math.min(#MIXED, 1 + t // (SPINS / #MIXED))
		if t < SPINS and n ~= show.n then
			show.n = n
			local rule = Big.SIZES[MIXED[n] + 1]
			one.guest:Tall(rule.studs, 0.08)
			one.hero:Size(rule.hero)
			shelf.Sound("pop", at, { pitch = 0.8 + 0.12 * n })
		end
		local u = math.clamp((t - SPINS) / FALLS, 0, 1)
		local place = CFrame.new(at)
			* CFrame.Angles(0, one.turn + t * t * 16, 0)
			* CFrame.Angles(0, 0, u * u * 1.45)
		one.guest:Place(place)
		local back = one.guest.critter.place * one.guest.critter:Local("back")
		one.hero:Pose("tuck")
		one.hero:Place(CFrame.new(back.Position) * place.Rotation)
		one.hero:Step(dt)
		one.tail:At(one.hero:At("root") * CFrame.Angles(0, math.pi + 3 * t, 0), 1.25)
	end
	if before < SPINS + FALLS and t >= SPINS + FALLS then
		if one then
			gone(one)
			show.one = nil
		end
		shelf.ctx.Stage.Fx:Burst("poof", at + UP * 3, { size = 3 })
		shelf.ctx.Stage.Fx:Burst("confetti", at + UP * 5, { size = 1.4 })
		shelf.Sound("poof", at)
		show.guest = shelf.Guest({ line = news.line, stuff = news.stuff, tall = 5, own = true })
		show.guest:Do("roll", { seconds = 0.5 })
		shelf.Sound("giggle", at, { pitch = 1.4 })
	end
	if show.guest then
		self:_beside(show, at, dt)
	end
	return t < COPY.falls + 0.1
end

function Copy:Destroy()
	for _, one in self.seen do
		gone(one)
	end
	table.clear(self.seen)
	for _, show in self.shows do
		if show.one then
			gone(show.one)
		end
		if show.guest then
			show.guest:Destroy()
		end
		if show.mine then
			show.mine:LookAt(nil)
		end
	end
	table.clear(self.shows)
	self:_finger(nil)
end

return Copy
