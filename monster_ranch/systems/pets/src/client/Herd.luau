--[[
	Herd: the bodies of the player's own pets and what they do all day. Each lives at a spot of her own (Spots), strolls,
	sits, sleeps, plays with another, watches the stars, comes to the player; the smallest climb on a giant's head.

		local herd = Herd.new(ctx, plot, model)
			model.pets() -> { [line] = pet }     model.kg(line)     model.team()     what the player should see now
			model.poses(line)                    her card is open: she stands model for it
			model.weigh(entry, form)             her weight says another form than her body: show the change
			model.touch(entry) -> options        what a finger on her does (UI.Touch)
		herd:Sync()                  the save or the team changed: bodies come, go, move, dress
		herd:Step(dt)                every frame; one pet has a thought in it at most
		herd:Hold(line, who) -> entry?   she is somebody else's until herd:Free(line, who); nil: not here or taken
		herd:Watch(entry, from, seconds)  the others make way for a camera at `from`, and look at her
		herd:Visit(line)             she runs to the player and shows off
		herd:Near(line, at?)         she lives at this place for now instead of at her own spot; nil: at her spot again
		herd:Kept(line) -> boolean   does she live at such a place now?
		herd:Welcome()               the player is home: the small ones come running
		herd:Hatch(shell)            the egg opened in the cradle
		herd.Entries[line] = { line, body, home, held, act, hidden }

	A thought costs little: it picks an act and says when the next one is due. Nothing here runs per pet and frame but
	the few that sit on a head.
]]

local replicated = game:GetService("ReplicatedStorage")
local Bin = require(replicated.Packages.Bin)
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Ranch = require(replicated.Content.Ranch)
local Rng = require(replicated.Packages.Rng)

local Look = require(script.Parent.Look)
local Spots = require(script.Parent.Spots)

local Herd = {}
Herd.__index = Herd

local SMALL = 7 -- studs: up to here she comes to the player and plays
local TINY = 4.5 -- up to here she climbs on heads
local PATIENCE = 15 -- seconds a new pet waits for her egg to open
local RIDERS = 2

function Herd.new(ctx: any, plot: CFrame, model: any)
	local self = setmetatable({
		Entries = {},
		_ctx = ctx,
		_plot = plot,
		_model = model,
		_rng = Rng.new(Rng.seed("pets")),
		_spots = {},
		_near = {}, -- [line] = where she lives for now
		_time = 0,
		_order = {}, -- lines, for whose turn it is to think
		_turn = 0,
		_waiting = {}, -- [line] = seconds until she comes out without her egg
		_met = {}, -- lines whose egg has opened
		_guests = {}, -- twins on their way to a sister
	}, Herd)
	ctx.Bin:Add(function()
		for line in table.clone(self.Entries) do
			self:_remove(line)
		end
		for guest in self._guests do
			guest:Destroy()
		end
	end)
	return self
end

local function random(self: any, low: number, high: number): number
	return low + (high - low) * self._rng:Next()
end

function Herd:_world(spot: Vector3): Vector3
	return (self._plot * CFrame.new(spot)).Position
end

function Herd:_lives(line: string): Vector3
	return self._near[line] or self:_world(self._spots[line])
end

function Herd:_player(): Vector3?
	local character = self._ctx.Player.Character
	local root = character and character.PrimaryPart
	if not root then
		return nil
	end
	-- Only on the own ranch: nobody runs to the plaza.
	local at = self._plot:PointToObjectSpace(root.Position)
	if math.abs(at.X) > 60 or math.abs(at.Z) > 62 or at.Y > 40 then
		return nil
	end
	return Vector3.new(root.Position.X, self._plot.Y, root.Position.Z)
end

-- ─── Who is here ─────────────────────────────────────────────────────────────────────

-- An egg that is not open yet hides who is in it.
function Herd:_inEgg(line: string): boolean
	local shell = self._ctx.Store:Get("profile.Eggs.shell")
	if type(shell) ~= "table" or shell.line ~= line or not shell.new or self._met[line] then
		return false
	end
	if not self._waiting[line] then
		self._waiting[line] = self._time + PATIENCE
	end
	return self._time < self._waiting[line]
end

function Herd:_flies(line: string): boolean
	return table.find(self._model.team().fly, line) ~= nil
end

local function facing(self: any, at: Vector3): CFrame
	-- Everybody stands turned towards the middle of the grass, a little different each.
	local middle = self:_world(Vector3.new(random(self, -25, 25), 0, random(self, -40, 0)))
	local way = middle - at
	return CFrame.lookAt(at, at + Vector3.new(way.X, 0, way.Z + 0.01))
end

function Herd:_add(line: string, pet: any): any
	local kg = self._model.kg(line)
	local entry: any = {
		line = line,
		bin = Bin.new(),
		home = self:_lives(line),
		next = self._time + random(self, 0.3, 7),
		worn = pet.worn or nil,
		rank = pet.rank,
		gift = pet.gift,
		flies = self:_flies(line),
	}
	entry.body = self._ctx.Critters.New({
		line = line,
		kg = kg,
		coat = pet.worn or nil,
		rank = pet.rank,
		outfit = Look.outfit(line, pet.gift, entry.flies),
		own = true,
	})
	entry.body:Place(facing(self, entry.home))
	self.Entries[line] = entry
	table.insert(self._order, line)
	entry.bin:Add(self._ctx.UI.Touch(self._model.touch(entry)))
	return entry
end

function Herd:_remove(line: string)
	local entry = self.Entries[line]
	self.Entries[line] = nil
	table.remove(self._order, table.find(self._order, line) :: number)
	self:_drop(entry)
	entry.bin:Destroy()
	entry.body:Destroy()
end

-- What she has on. A coat from an egg shows only when the egg has opened.
function Herd:_dress(entry: any, pet: any)
	local line = entry.line
	local flies = self:_flies(line)
	if entry.gift ~= pet.gift or entry.flies ~= flies then
		entry.gift, entry.flies = pet.gift, flies
		entry.body:Dress(Look.outfit(line, pet.gift, flies))
	end
	local shell = self._ctx.Store:Get("profile.Eggs.shell")
	local secret = type(shell) == "table"
		and shell.line == line
		and shell.newCoat
		and not self._met[line .. "+"]
	local worn = pet.worn or nil
	if entry.worn ~= worn and not (secret and worn == shell.coat) then
		entry.worn = worn
		entry.body:Coat(worn)
	end
	if entry.rank ~= pet.rank then
		entry.rank = pet.rank
		entry.body:Rank(pet.rank)
	end
end

function Herd:_weigh(entry: any)
	local kg = self._model.kg(entry.line)
	local body = entry.body
	if (entry.held and entry.held ~= "card") or body.show or math.abs(body.kg - kg) <= kg * 1e-9 then
		return
	end
	local form = Laws.form(kg)
	if form ~= body.form then
		self._model.weigh(entry, form)
	else
		body:Grow(kg, 0.7)
	end
end

function Herd:_arrange()
	local team = self._model.team()
	local list = {}
	for line in self._model.pets() do
		if Lines.ById[line] then
			table.insert(list, {
				line = line,
				studs = Laws.bodyStuds(self._model.kg(line)),
				place = if table.find(team.jump, line)
					then "jump"
					elseif table.find(team.fly, line) then "fly"
					else nil,
			})
		end
	end
	self._spots = Spots.arrange(list, self._spots)
end

function Herd:Sync()
	self:_arrange()
	local pets = self._model.pets()
	for line, pet in pets do
		if Lines.ById[line] and not self.Entries[line] and not self:_inEgg(line) then
			self:_add(line, pet)
		end
	end
	for line, entry in table.clone(self.Entries) do
		local pet = pets[line]
		if not pet then
			self:_remove(line)
			continue
		end
		self:_dress(entry, pet)
		self:_weigh(entry)
		local home = self:_lives(line)
		if (home - entry.home).Magnitude > 0.5 then
			entry.home = home
			if not entry.held then
				entry.next = math.min(entry.next, self._time + random(self, 0, 0.6))
				entry.away = true
			end
		end
	end
end

-- ─── Lending ─────────────────────────────────────────────────────────────────────────

-- Ends what she is doing, softly.
function Herd:_drop(entry: any)
	local act = entry.act
	entry.act = nil
	if act then
		if act.ends then
			act.ends()
		end
		if act.with and act.with.act == act then
			act.with.act = nil
			act.with.next = self._time + random(self, 1, 3)
		end
	end
	entry.body:LookAt(nil)
end

-- She slides off the head she sat on; whoever sits on her gets off too.
function Herd:_off(entry: any)
	for _, other in self.Entries do
		if other.ride and (other == entry or other.ride == entry) then
			other.ride = nil
			local at = other.body.place.Position
			local down = Vector3.new(at.X, self._plot.Y, at.Z)
				+ (entry.home - at) * Vector3.new(1, 0, 1) * 0.1
			if other == entry then
				other.body:Place(CFrame.new(down) * other.body.place.Rotation)
			else
				other.body:Do("jump", { to = down, height = 1.5 })
				other.next = self._time + 2
			end
		end
	end
end

-- who = "card" is only a pose: feeding takes her from there. Everybody else keeps her until Free.
function Herd:Hold(line: string, who: string): any
	local entry = self.Entries[line]
	if not entry or (entry.held and entry.held ~= "card") then
		return nil
	end
	self:_drop(entry)
	self:_off(entry)
	entry.held = who
	entry.body.still = true
	entry.body:Stop()
	return entry
end

-- next: who has her afterwards (the card she was fed from); nil: she goes home.
function Herd:Free(line: string, who: string, next: string?)
	local entry = self.Entries[line]
	if not entry or entry.held ~= who then
		return
	end
	entry.held = nil
	local body = entry.body
	body.still = false
	body:LookAt(nil)
	body:Mood("calm")
	entry.away = true
	entry.next = self._time + 0.4
	local pet = self._model.pets()[line]
	if pet then
		self:_dress(entry, pet)
		self:_weigh(entry)
	end
	if next and self._model.poses(line) then
		self:Hold(line, next)
	end
end

function Herd:_goHome(entry: any)
	entry.away = false
	local body = entry.body
	local at = body.place.Position
	local far = Vector3.new(at.X - entry.home.X, 0, at.Z - entry.home.Z).Magnitude
	if far < 1 then
		return
	end
	if at.Y > self._plot.Y + 1 or far > 260 then -- left in the air, or half the map away
		body:Place(CFrame.new(at.X, self._plot.Y, at.Z) * body.place.Rotation)
		if far > 260 then
			body:Place(facing(self, entry.home))
			return
		end
	end
	body:WalkTo(entry.home, { speed = if far > 14 then "run" else nil })
	entry.next = self._time + far / math.max(4, 5 * math.sqrt(body.height)) + random(self, 1, 4)
end

-- ─── What she does all day ───────────────────────────────────────────────────────────

local function begin(self: any, entry: any, seconds: number, act: any?): any
	act = act or {}
	entry.act = act
	entry.next = self._time + seconds
	return act
end

local Ideas: { [string]: (any, any) -> boolean } = {}

function Ideas.stroll(self, entry)
	local body = entry.body
	local reach = 3 + 0.9 * body.height
	local a = random(self, 0, 2 * math.pi)
	local to = entry.home + Vector3.new(math.cos(a), 0, math.sin(a)) * reach * math.sqrt(self._rng:Next())
	body:WalkTo(to)
	begin(self, entry, random(self, 4, 8))
	return true
end

function Ideas.rest(self, entry)
	local body = entry.body
	local how = self._rng:Pick(
		if body.height > SMALL then { "lie", "sleep", "lie", "sit" } else { "sit", "sleep", "lie", "sit" }
	)
	body:Do(how)
	begin(self, entry, random(self, 7, 16), {
		ends = function()
			body:Stop()
		end,
	})
	return true
end

-- Something moves up there: she stops and watches, and maybe jumps for it.
function Ideas.star(self, entry)
	local body = entry.body
	local a = random(self, 0, 2 * math.pi)
	local from = body.place.Position
	local clock = self._time
	body:LookAt(function()
		local t = self._time - clock
		return from
			+ Vector3.new(math.cos(a + t * 0.35), 0, math.sin(a + t * 0.35)) * body.height * 5
			+ Vector3.new(0, body.height * 4, 0)
	end)
	if body.height < SMALL and self._rng:Chance(0.5) then
		body:Do("hop")
	end
	begin(self, entry, random(self, 3, 5), {})
	return true
end

function Ideas.play(self, entry)
	local body = entry.body
	if body.height > SMALL then
		return false
	end
	local best, near = nil, 34
	for _, other in self.Entries do
		if
			other ~= entry
			and not other.held
			and not other.ride
			and not other.act
			and other.body.height <= SMALL
		then
			local far = (other.body.place.Position - body.place.Position).Magnitude
			if far < near then
				best, near = other, far
			end
		end
	end
	if not best then
		return false
	end
	local friend = best.body
	local act = begin(self, entry, near / 8 + 5, { with = best })
	best.act = act
	best.next = entry.next + 0.5
	friend:LookAt(body)
	local way = body.place.Position - friend.place.Position
	local flat = Vector3.new(way.X, 0, way.Z + 0.01).Unit
	local beside = friend.place.Position + flat * (0.75 * (friend.height + body.height))
	local dance = self._rng:Chance(0.4)
	body:WalkTo(beside, { speed = "run", face = friend.place.Position }):Then(function(handle)
		if handle.Cut or entry.act ~= act or best.act ~= act then
			return
		end
		friend:LookAt(nil)
		if dance then
			friend:Face(body)
			friend:Do("dance")
			body:Do("dance")
			self:_say(best, "giggle")
			act.ends = function()
				body:Stop()
				friend:Stop()
			end
		else
			body:Do("bump")
			task.delay(0.15, function()
				if best.act == act and not friend.gone then
					friend:Do(if self._rng:Chance(0.5) then "tumble" else "hop")
				end
			end)
		end
	end)
	return true
end

function Ideas.greet(self, entry)
	local body = entry.body
	local player = self:_player()
	if not player then
		return false
	end
	local way = body.place.Position - player
	if body.height > 9 then -- the big ones stay where they are and look down
		if way.Magnitude > 70 then
			return false
		end
		body:Face(player)
		body:LookAt(function()
			return self:_player() or player
		end)
		if self._rng:Chance(0.4) then
			body:Do("wave")
			self:_say(entry, "asks")
		end
		begin(self, entry, random(self, 4, 7), {})
		return true
	end
	if way.Magnitude > 55 then
		return false
	end
	self:Visit(entry.line)
	return true
end

-- A giant sneezes, and whoever is small rolls over the grass.
function Ideas.sneeze(self, entry)
	local body = entry.body
	if body.height < 12 then
		return false
	end
	body:Do("sneeze")
	begin(self, entry, 5, {})
	task.delay(1.5 * 0.56 / body.pace ^ 0.8, function()
		if body.gone or entry.held then
			return
		end
		self:Blow(entry, 85)
		self._ctx.Stage.Fx:Burst(
			"dust",
			body.place * CFrame.new(0, body.height * 0.4, -body.height),
			{ size = body.height / 4 }
		)
	end)
	return true
end

-- Up on a giant's head, the best seat of the ranch.
function Ideas.climb(self, entry)
	local body = entry.body
	if body.height > TINY then
		return false
	end
	local riders, host = 0, nil
	for _, other in self.Entries do
		if other.ride then
			riders += 1
		end
		if
			other ~= entry
			and not other.held
			and not other.act
			and not other.ride
			and other.body.height > 4 * body.height
			and (other.body.place.Position - body.place.Position).Magnitude < 60
			and not self:_ridden(other)
		then
			host = other
		end
	end
	if not host or riders >= RIDERS then
		return false
	end
	local big = host.body
	local act = begin(self, entry, 14, { with = host })
	host.act = act
	host.next = entry.next + 1
	big:LookAt(body)
	local way = body.place.Position - big.place.Position
	local flat = Vector3.new(way.X, 0, way.Z + 0.01).Unit
	body
		:WalkTo(
			big.place.Position + flat * (0.55 * big.height + 2),
			{ speed = "run", face = big.place.Position }
		)
		:Then(function(handle)
			if handle.Cut or entry.act ~= act or host.act ~= act then
				return
			end
			big:LookAt(nil)
			local head = (big.place * big:Local("head")).Position
			body:Do("jump", { to = head, height = 0.35 * big.height, seconds = 1.1 }):Then(function(jump)
				if jump.Cut or entry.act ~= act or big.gone then
					return
				end
				big:Squash(0.03)
				entry.ride = host
				entry.seat = random(self, -0.5, 0.5)
				body:Do("sit")
				entry.next = self._time + random(self, 14, 26)
				host.next = entry.next + 0.4
			end)
		end)
	return true
end

function Herd:_ridden(host: any): boolean
	for _, other in self.Entries do
		if other.ride == host then
			return true
		end
	end
	return false
end

-- What is likely, by size: { idea, weight }.
local CHILD = { { "stroll", 5 }, { "rest", 3 }, { "play", 4 }, { "star", 2 }, { "greet", 3 }, { "climb", 2 } }
local GROWN = { { "stroll", 4 }, { "rest", 4 }, { "star", 1 }, { "greet", 3 } }
local GIANT = { { "stroll", 2 }, { "rest", 4 }, { "greet", 4 }, { "sneeze", 1 } }
local AWAY = { play = true, climb = true } -- they lead to somebody else: not while she is kept near somebody

function Herd:_think(entry: any)
	local body = entry.body
	self:_drop(entry)
	if entry.ride then
		self:_off(entry)
		local host = body.place.Position
		body:Do("jump", {
			to = Vector3.new(entry.home.X, self._plot.Y, entry.home.Z):Lerp(host, 0.6) * Vector3.new(1, 0, 1)
				+ Vector3.new(0, self._plot.Y, 0),
		})
		entry.away = true
		entry.next = self._time + 1.6
		return
	end
	if entry.away then
		self:_goHome(entry)
		return
	end
	local list = if body.height <= SMALL then CHILD elseif body.height < Ranch.GIANT then GROWN else GIANT
	local sum = 0
	for _, row in list do
		sum += row[2]
	end
	for _ = 1, 3 do
		local roll = self._rng:Next() * sum
		for _, row in list do
			roll -= row[2]
			if roll <= 0 then
				if not (self:Kept(entry.line) and AWAY[row[1]]) and Ideas[row[1]](self, entry) then
					return
				end
				break
			end
		end
	end
	entry.next = self._time + random(self, 2, 5) -- she just stands there and looks around
end

function Herd:Near(line: string, at: Vector3?)
	self._near[line] = at and Vector3.new(at.X, self._plot.Y, at.Z) or nil
	self:Sync()
end

function Herd:Kept(line: string): boolean
	return self._near[line] ~= nil
end

function Herd:Visit(line: string)
	local entry = self.Entries[line]
	if not entry or entry.held then
		return
	end
	local body = entry.body
	local player = self:_player()
	self:_drop(entry)
	self:_off(entry)
	if not player then
		body:Do("cheer")
		entry.next = self._time + 3
		return
	end
	local way = body.place.Position - player
	local flat = Vector3.new(way.X, 0, way.Z + 0.01)
	local room = 2.5 + 0.7 * body.height
	local to = player + flat.Unit * room
	-- A giant does not leave her meadow through the fence.
	if body.height >= Ranch.GIANT then
		to = body.place.Position
	end
	local act = begin(self, entry, flat.Magnitude / math.max(8, 8 * math.sqrt(body.height)) + 5, {})
	body:LookAt(function()
		return self:_player() or player
	end)
	entry.away = true -- afterwards home again
	body:WalkTo(to, { speed = "run", face = player }):Then(function(handle)
		if handle.Cut or entry.act ~= act then
			return
		end
		body:Do(
			self._rng:Pick(
				if body.height < SMALL then { "cheer", "hop", "roll", "wave" } else { "wave", "proud" }
			)
		)
		self:_say(entry, "happy")
		self._ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = math.max(0.6, body.height / 6) })
	end)
end

-- In her own voice, from her head. No more than a few talk at once: Stage.Sound sees to that.
function Herd:_say(entry: any, what: string)
	local kg = self._model.kg(entry.line)
	self._ctx.Stage.Sound:Voice(entry.line, what, { kg = kg, at = entry.body:Anchor("head") })
end

function Herd:Welcome()
	local list = {}
	for _, entry in self.Entries do
		if not entry.held and entry.body.height <= SMALL then
			table.insert(list, entry)
		end
	end
	table.sort(list, function(a, b)
		return a.body.height < b.body.height
	end)
	for index = 1, math.min(5, #list) do
		local entry = list[index]
		self:_drop(entry)
		entry.act = {}
		entry.next = math.huge
		task.delay(0.12 * index, function()
			if self.Entries[entry.line] == entry and not entry.held then
				self:Visit(entry.line)
			end
		end)
	end
	for _, entry in self.Entries do
		if not entry.held and not entry.act then
			entry.body:Do(if entry.body.height > 9 then "wave" else "cheer")
			entry.next = math.max(entry.next, self._time + 3)
		end
	end
end

-- Whoever is small and near rolls away from her.
function Herd:Blow(entry: any, far: number)
	local from = entry.body.place.Position
	for _, other in self.Entries do
		local small = other.body
		if
			other ~= entry
			and not other.held
			and small.height < SMALL
			and small.height < 0.6 * entry.body.height
			and (small.place.Position - from).Magnitude < far
		then
			self:_drop(other)
			self:_off(other)
			small:Do("tumble")
			other.next = self._time + random(self, 3, 5)
		end
	end
end

-- She looks into the empty jar herself.
function Herd:Peek(line: string, at: Vector3)
	local entry = self.Entries[line]
	if entry and not entry.held then
		self:_drop(entry)
		self:_off(entry)
		entry.body:Face(at)
		entry.body:LookAt(at)
		entry.body:Do("peek")
		begin(self, entry, 2.4, {
			ends = function()
				entry.body:Stop()
			end,
		})
	end
end

-- Something is happening with her: whoever stands between her and `from` steps aside, the small ones near sit down and
-- watch until `seconds` have passed.
function Herd:Watch(star: any, from: Vector3, seconds: number)
	local at = star.body.place.Position
	local way = (from - at) * Vector3.new(1, 0, 1)
	local long = way.Magnitude
	local dir = way.Unit
	local across = Vector3.new(-dir.Z, 0, dir.X)
	for _, entry in self.Entries do
		local body = entry.body
		if entry == star or entry.held or entry.ride then
			continue
		end
		local off = (body.place.Position - at) * Vector3.new(1, 0, 1)
		local along, side = off:Dot(dir), off:Dot(across)
		local room = 0.7 * body.height + 0.55 * star.body.height + 0.35 * math.max(0, along)
		local blocks = along > -0.3 * star.body.height
			and along < long + body.height
			and math.abs(side) < room
		if blocks then
			self:_drop(entry)
			local act = begin(self, entry, seconds, {})
			entry.away = true
			body
				:WalkTo(
					at + dir * math.min(along, long * 0.4) + across * (if side < 0 then -room else room) * 1.1,
					{
						speed = "run",
						face = at,
					}
				)
				:Then(function(handle)
					if not handle.Cut and entry.act == act then
						body:LookAt(star.body)
					end
				end)
		elseif off.Magnitude < 30 + 2 * star.body.height and body.height < 2 * star.body.height + 5 then
			self:_drop(entry)
			begin(self, entry, seconds + random(self, 0, 1.5), {})
			body:Stop()
			body:Face(at)
			body:LookAt(star.body)
		end
	end
end

-- She stays where she is for a while: somebody strokes her.
function Herd:Still(entry: any, seconds: number)
	if not entry.held then
		self:_drop(entry)
		entry.act = {}
		entry.next = self._time + seconds
	end
end

function Herd:Time(): number
	return self._time
end

-- ─── Out of the egg ──────────────────────────────────────────────────────────────────

-- The first minute of her life: up out of the shell, a sneeze, over on her back, up again - and there is somebody.
function Herd:Hatch(shell: any)
	local line = shell.line
	local cradle = self:_world(Ranch.CRADLE)
	self._met[line] = true
	self._met[line .. "+"] = true
	local Stage = self._ctx.Stage
	if shell.new then
		self:Sync()
		local entry = self.Entries[line]
		if not entry or entry.held then
			return
		end
		local body = entry.body
		self:_drop(entry)
		local out = self:_world(Ranch.CRADLE + Vector3.new(-2.5, 0, -5))
		body:Place(CFrame.lookAt(cradle + Vector3.new(0, 1, 0), out + Vector3.new(0, 1, 0)))
		local act = begin(self, entry, 9, {})
		entry.away = true
		local function still(): boolean
			return entry.act == act and not body.gone
		end
		body:Do("jump", { to = out, height = 3, seconds = 0.9 }):Then(function()
			if not still() then
				return
			end
			body:Do("sneeze"):Then(function()
				if not still() then
					return
				end
				body:Do("tumble"):Then(function()
					if still() then
						body:LookAt(function()
							return self:_player() or out
						end)
						body:Do("cheer")
						Stage.Fx:Burst("hearts", body:Anchor("head"), { size = 0.8 })
					end
				end)
			end)
		end)
		return
	end
	local entry = self.Entries[line]
	if not entry then
		return
	end
	local pet = self._model.pets()[line]
	if pet then
		self:_dress(entry, pet)
	end
	self:_twin(entry, shell, cradle)
end

-- A twin runs into her sister, and both shine as one.
function Herd:_twin(entry: any, shell: any, from: Vector3)
	local ctx = self._ctx
	local Stage = ctx.Stage
	local body = entry.body
	local twin = ctx.Critters.New({
		line = entry.line,
		kg = Laws.NEWBORN_KG,
		coat = shell.coat or nil,
		own = true,
		still = true,
	})
	self._guests[twin] = true
	twin:Place(CFrame.lookAt(from, body.place.Position * Vector3.new(1, 0, 1) + Vector3.new(0, from.Y, 0.01)))
	if not entry.held then
		self:_drop(entry)
		begin(self, entry, 7, {})
		body:Stop()
		body:Face(twin)
		body:LookAt(twin)
	end
	local over = false
	local function meet()
		if over then
			return
		end
		over = true
		self._guests[twin] = nil
		if body.gone then
			twin:Destroy()
			return
		end
		local middle = body.place * CFrame.new(0, body.height * 0.5, 0)
		local options = { size = math.max(1, body.height / 4), colour = body.row.glow }
		Stage.Fx:Burst(if shell.up then "rare" else "stars", middle, options)
		Stage.Sound:Play("duet", { at = middle.Position })
		body:Squash(0.12)
		if not entry.held then
			body:LookAt(nil)
			body:Do(if shell.up then "proud" else "cheer")
		end
		twin:Destroy()
	end
	twin:LookAt(body)
	local flat = (body.place.Position - from) * Vector3.new(1, 0, 1)
	local to = from + flat.Unit * math.max(0, flat.Magnitude - 0.4 * body.height)
	twin:WalkTo(to, { speed = math.max(16, flat.Magnitude / 2.2) }):Then(meet)
	task.delay(6, meet)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Herd:Step(dt: number)
	self._time += dt
	local time = self._time
	for line, till in self._waiting do
		if time >= till then
			self._waiting[line] = nil
			self._met[line] = true
			self:Sync()
		end
	end
	local count = #self._order
	if count == 0 then
		return
	end
	-- One at a time, the next in line whose turn it is.
	for _ = 1, count do
		self._turn = self._turn % count + 1
		local entry = self.Entries[self._order[self._turn]]
		if entry.next <= time and not entry.held then
			self:_think(entry)
			break
		end
	end
	for _, line in self._order do
		local entry = self.Entries[line]
		local host = entry.ride
		if host then
			local big = host.body
			local seat = big.place * big:Local("head")
			local _, yaw = big.place:ToOrientation()
			entry.body:Place(CFrame.new(seat.Position) * CFrame.Angles(0, yaw + entry.seat, 0))
		end
	end
end

return Herd
