--[[
	Lawn: one lawn as one sees and plays it: the ground, cushions and lamps, the light that runs round, the folk (Cast), the numbers over the
	heads (Marks), the camera (Eye), the picture at the end (Photo). What is played is a module of Games/ and gets this view.

	For a game: view.ctx, .at, .row, .my (key of me), .Mount, .cast, .eye;
	  view:Body(key) -> { at = cframe of the feet, tall, critter, mine } | nil      view:Floor(x, z) -> y
	  view:Near() -> am I near enough to hear it      view:Pop(text, key, options)  a word over somebody
	A game is new(view) -> { Sign(dt, now, row, at cframe, scale)  the thing in the middle;  Step(dt, now, row) while it is played;
	  Points(key, now, row) -> n;  Look(key, now, row) -> what Eye wants;  Photo(dt, now, row, cframe, high)  under the best;  Rest();  Clear();
	  Marks(now, row) -> rows of Marks | nil  instead of the points over the heads;  Told(more)  what the server's Tell sends;
	  Pause(dt, now, row)  between two rounds, instead of Sign;
	  Ground(x, z) -> y | nil  its own floor;  Drift(x, z) -> x, z  what she stands on carries her (asked once a step);
	  QUIET = "game": the ladder stays on the screen }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Cast = require(script.Parent.Cast)
local Eye = require(script.Parent.Eye)
local Marks = require(script.Parent.Marks)
local Photo = require(script.Parent.Photo)
local Statue = require(script.Parent.Statue)
local Thing = require(script.Parent.Thing)
local Games: { [string]: any } = {
	hot = require(script.Parent.Games.Hot),
	sock = require(script.Parent.Games.Sock),
	soup = require(script.Parent.Games.Soup),
	relay = require(script.Parent.Games.Relay),
}

local LAMPS = 12
local STUFF = { plush = "@plush", jelly = "@jelly" } -- in what each land is made

local Lawn = {}
Lawn.__index = Lawn

function Lawn.new(ctx: any, at: any): any
	local self = setmetatable({
		ctx = ctx,
		at = at,
		my = "u" .. ctx.Player.UserId,
		Mount = ctx:Get("Mount"),
		things = {},
		lamps = {},
		cushions = {},
		squash = {},
		lit = -1,
		games = {},
		phase = "",
	}, Lawn)
	local Kit = ctx.World.Kit
	local stuff = STUFF[at.land] or ""
	local base = CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, at.turn, 0)
	self.base = base
	table.insert(self.things, Kit:Put("plays/lawn" .. stuff, base, { shadow = false }))
	for n = 1, Config.CUSHIONS do
		local x, z = Rules.cushion(at, n)
		local thing = Thing.new(ctx, "plays/cushion" .. stuff)
		self.cushions[n] = {
			thing = thing,
			at = CFrame.new(x, math.max(at.y - 0.8, Ground.Height(x, z) - 0.4), z),
			flat = 0,
			speed = 0,
		}
		thing:Put(self.cushions[n].at, 1)
	end
	for n = 1, LAMPS do
		local a = at.turn + n / LAMPS * 2 * math.pi
		local where = CFrame.new(at.x + math.sin(a) * 64.5, at.y - 0.4, at.z + math.cos(a) * 64.5)
		table.insert(self.things, Kit:Put("plays/lamp" .. stuff, where, {}))
		self.lamps[n] = { light = Thing.new(ctx, "plays/lamp_on"), at = where, on = false }
	end
	self.cast = Cast.new(ctx)
	self.marks = Marks.new(ctx)
	self.statue = Statue.new(ctx, base * CFrame.new(0, 0, -Config.RIM), stuff)
	self.eye = Eye.new(ctx, at, function(x: number, z: number): number
		return self:Floor(x, z)
	end, function(x: number, z: number): (number, number)
		local game = self.row and self.games[self.row.game]
		if game and game.Drift then
			return game:Drift(x, z)
		end
		return x, z
	end)
	ctx:Get("Land"):Round("plays_" .. at.land, { x = at.x, z = at.z, r = Config.EDGE }) -- grass and mushrooms go under
	self.Mount:Floor("plays_" .. at.land, function(x: number, z: number): number?
		if math.abs(x - at.x) < 75 and math.abs(z - at.z) < 75 then
			return Rules.floor(at, x, z)
		end
		return nil
	end)
	return self
end

function Lawn:Floor(x: number, z: number): number
	local game = self.row and self.games[self.row.game]
	return game and game.Ground and game:Ground(x, z) or Rules.floor(self.at, x, z) or Ground.Height(x, z)
end

function Lawn:Body(key: string): any
	local who = self.row and self.row.who[key]
	if not who then
		return nil
	elseif who.user then
		local critter = self.Mount:Body(who.user)
		if not critter or not critter.place then
			return nil
		end
		return { at = critter.place, tall = critter.height, critter = critter, mine = key == self.my }
	end
	local one = self.cast:Body(key)
	return one and one.at and { at = one.at, tall = one.critter.height, critter = one.critter, mine = false }
end

function Lawn:Near(): boolean
	return (workspace.CurrentCamera.CFrame.Position - self.base.Position).Magnitude < 260
end

function Lawn:Pop(text: string, key: string, options: any)
	local body = self:Body(key)
	if body and self:Near() then
		self.ctx.Stage.Fx:Pop(
			text,
			body.at.Position + Vector3.new(0, body.tall + (options.up or 5), 0),
			options
		)
	end
end

function Lawn:Cushion(n: number, power: number)
	local one = self.cushions[n]
	if one then
		one.speed += power
	end
end

function Lawn:_game(id: string): any
	local made = self.games[id]
	if not made then
		made = Games[id].new(self)
		self.games[id] = made
	end
	return made
end

-- ─── The clock one sees ──────────────────────────────────────────────────────────────

-- All lamps burn when it begins, and go out one after the other; before that a light runs round.
function Lawn:_lamps(row: any, now: number)
	local on
	if row.phase == "run" then
		local head = (1 - (row.till - now) / Config.RUN) * LAMPS
		on = function(n)
			return n <= head + 1
		end
		local n = math.clamp(math.floor(head) + 1, 1, LAMPS)
		if n ~= self.lit then
			self.lit = n
			if self:Near() then
				self.ctx.Stage.Sound:Play("ding", { at = self.lamps[n].at.Position, pitch = 0.8 + n * 0.05 })
				self.ctx.Stage.Fx:Burst(
					"sparkle",
					self.lamps[n].at.Position + Vector3.new(0, 4, 0),
					{ size = 2 }
				)
			end
		end
	elseif row.phase == "play" then
		local long = self:_game(row.game).LONG
		local left = 1 - (now - row.at) / long
		on = function(n)
			return n / LAMPS <= left + 0.02 or left <= 0.02 and math.floor(now * 5 + n) % 2 == 0 -- it may be over any moment
		end
	elseif row.phase == "call" then
		on = function(n)
			return (n + math.floor(now * 4)) % 4 == 0
		end
	elseif row.phase == "idle" then
		on = function()
			return false
		end
	else
		on = function(n)
			return (n + math.floor(now * 6)) % 2 == 0
		end
	end
	for n, lamp in self.lamps do
		local want = on(n) == true
		if want ~= lamp.on then
			lamp.on = want
			if want then
				lamp.light:Put(lamp.at, 1)
			else
				lamp.light:Hide()
			end
		end
	end
end

function Lawn:_soft(dt: number)
	dt = math.min(dt, 0.05)
	for _, one in self.cushions do
		if math.abs(one.flat) > 0.002 or math.abs(one.speed) > 0.01 then
			one.speed += (-one.flat * 160 - one.speed * 7) * dt
			one.flat = math.clamp(one.flat + one.speed * dt, -0.3, 0.6)
			-- Kit things keep their shape: it dips and swells as a whole
			one.thing:Put(one.at * CFrame.new(0, -one.flat * 2.6, 0), 1 + one.flat * 0.22)
		end
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Lawn:Told(more: any)
	local game = self.row and self.games[self.row.game]
	if game and game.Told then
		game:Told(more)
	end
end

function Lawn:Paid(told: any)
	self.paid = told
end

function Lawn:_enter(row: any, now: number)
	local was = self.phase
	self.phase = row.phase
	local Stage = self.ctx.Stage
	if self.photo and row.phase ~= "feast" then
		self.photo:Close()
		self.photo = nil
	end
	if row.phase == "feast" then
		self:_game(row.game):Rest()
		self.photo = Photo.new(self, row)
	elseif row.phase == "rest" then
		self:_game(row.game):Rest()
		if self:Near() then
			Stage.Sound:Play("cheer", { at = self.base.Position, volume = 0.7 })
		end
	elseif row.phase == "call" and was ~= "" and self:Near() then
		Stage.Sound:Play("honk", { at = self.base.Position, pitch = 1.3 })
	elseif row.phase == "play" and self:Near() then
		Stage.Sound:Play("fanfare", { at = self.base.Position, volume = 0.7, pitch = 1 + row.round * 0.06 })
	end
	local _ = now
end

function Lawn:Step(dt: number, row: any, now: number)
	if not row then
		return
	end
	self.row = row
	if row.phase ~= self.phase then
		self:_enter(row, now)
	end
	local game = self:_game(row.game)
	for id, other in self.games do
		if id ~= row.game then
			other:Clear()
			self.games[id] = nil
		end
	end
	self.cast:Step(dt, row, now, function(x, z)
		return self:Floor(x, z)
	end)
	self:_lamps(row, now)
	self:_soft(dt)
	self.statue:Step(row, now)
	local playing = row.phase == "play" or row.phase == "rest"
	if row.phase == "play" then
		game:Step(dt, now, row)
	elseif row.phase == "feast" then
		self.photo:Step(dt, now, row)
		game:Photo(dt, now, row, self.base, Photo.HIGH)
	elseif row.phase == "rest" and game.Pause then
		game:Pause(dt, now, row)
	else
		-- in the middle, as large as a house; for the last minute it hops and calls
		local up, scale = 0, 1
		if row.phase == "call" then
			local beat = now * 1.7 % 1
			up = math.sin(beat * math.pi) * 9
			if beat < (self.beat or 0) and self:Near() then
				self.ctx.Stage.Sound:Play("thud", { at = self.base.Position, pitch = 1.3, volume = 0.5 })
				self.ctx.Stage.Fx:Burst("land", self.base.Position, { size = 7 })
				self.landed = true
			end
			self.beat = beat
		elseif row.phase == "run" then
			scale = 1 + 0.06 * math.sin(now * 9)
		end
		game:Sign(dt, now, row, self.base + Vector3.new(0, up, 0), scale, self.landed == true)
		self.landed = false
	end
	-- me
	local mine = row.who[self.my]
	local body = mine and self:Body(self.my)
	if body then
		local look = game:Look(self.my, now, row)
		look.at, look.tall = body.at.Position, body.tall
		look.bodies = {}
		for key in row.who do
			local other = key ~= self.my and self:Body(key)
			if other then
				table.insert(look.bodies, { at = other.at.Position, tall = other.tall })
			end
		end
		look.free = not playing or look.free
		look.quiet = game.QUIET or "plays"
		self.eye:Step(dt, true, look)
	else
		self.eye:Step(dt, false, nil)
	end
	-- the numbers
	local list = game.Marks and game:Marks(now, row) or {}
	if not game.Marks and (playing or row.phase == "feast") then
		local most, first = 0, nil
		for key in row.who do
			local n = game:Points(key, now, row)
			local one = self:Body(key)
			if one then
				local over = game:Over(key, now, row, one)
				table.insert(list, {
					key = key,
					n = n,
					mine = key == self.my,
					at = one.at.Position + Vector3.new(0, one.tall + over + 1.6 + one.tall * 0.1, 0),
					crown = one.at.Position + Vector3.new(0, one.tall * 1.02 + over, 0),
					wide = 1.1 + one.tall * 0.12,
				})
				if n > most then
					most, first = n, list[#list]
				end
			end
		end
		if first then
			first.first = true
		end
	end
	self.marks:Step(dt, list)
end

function Lawn:Destroy()
	if self.photo then
		self.photo:Close()
	end
	for _, game in self.games do
		game:Clear()
	end
	self.eye:Destroy()
	self.marks:Destroy()
	self.statue:Destroy()
	self.cast:Destroy()
	self.Mount:Floor("plays_" .. self.at.land, nil)
	self.ctx:Get("Land"):Round("plays_" .. self.at.land, nil)
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	for _, one in self.cushions do
		one.thing:Destroy()
	end
	for _, lamp in self.lamps do
		lamp.light:Destroy()
	end
end

return Lawn
