--!strict
--[[
	Lawn: one lawn on the server: its clock, who stands on it, equal lights, folk, the end, what it pays. What is played there is a module of
	Games/, and knows nothing of all this.

	The row everybody sees (global.Plays.lawns[land]) = {
	  game     what stands in the middle, or is being played          n       which game of this lawn it is (a number that only grows)
	  phase    "idle"   till = when it calls next                      "call"  it hops and calls; till = when the light runs
	           "run"    the light runs round the rim; till = it is round: whoever stands here is in
	           "play"   round, rounds, at                              "rest"  between two rounds; till
	           "feast"  the picture at the end; best = { [key] = true }; till
	  last = { line, stuff, hat, till } | false     who was the best of the match before: he stands on the rim in gold until sunrise
	  who      { [key] = { user = id | false, points, line, stuff, hat } }        key = u<id> or f_<name>
	  now      what the game says (shared/Games) }

	A game is { FOLK = with folk at least so many, ROUNDS, LIGHTS, LADDER = everybody chooses her size herself, new(lawn) -> play,
	  Look(lawn, player, key) -> for Big, what of it may change its size } and play is
	  play:Begin(round, seed, now)      play:Step(dt, now) -> true when the round is over      play:Left(key)       play:Close()
	  play:Idle(dt, now)  between two rounds      play.over = true: no further round      play:Tell() -> list | nil  goes with the folk in Go
	and uses of the lawn: lawn.bodies[key] = { key, user, player, folk, x, z, vx, vz, yaw, size, flies }, lawn.at (Rules.Lawn), lawn.row,
	  lawn:Say()  the row has changed      lawn:Points(key, n)      lawn:Size(body, size)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(ReplicatedStorage.Systems.Plays.Config)
local Rules = require(ReplicatedStorage.Systems.Plays.Rules)
local Folk = require(script.Parent.Folk)
local Games: { [string]: any } = {
	hot = require(script.Parent.Games.Hot),
	sock = require(script.Parent.Games.Sock),
	soup = require(script.Parent.Games.Soup),
	relay = require(script.Parent.Games.Relay),
}

type Any = any

local Lawn = {}
Lawn.__index = Lawn

-- env = { ctx, Big, Mount, Bag, in = { [player] = lawn }, ribbon = fn(player, game) }
function Lawn.new(env: Any, at: any): any
	local now = env.ctx:Exact()
	local call, n = Rules.call(at.index, now)
	return setmetatable({
		env = env,
		at = at,
		bodies = {},
		stands = {}, -- [player] = seconds on the grass, or minus seconds beside it
		news = 0,
		row = {
			game = Rules.game(at.index, n),
			n = n,
			phase = "idle",
			at = now,
			till = call,
			round = 0,
			rounds = 0,
			who = {},
			now = false,
			best = false,
			last = false,
		},
	}, Lawn) :: any
end

function Lawn:Say()
	self.env.ctx:DirtyGlobal("lawns", self.at.land)
end

function Lawn:Points(key: string, n: number)
	local one = self.row.who[key]
	if one and n ~= 0 then
		one.points = math.max(0, one.points + n)
		self:Say()
	end
end

function Lawn:_phase(phase: string, seconds: number?)
	local row, now = self.row, self.env.ctx:Exact()
	row.phase, row.at, row.till = phase, now, if seconds then now + seconds else false
	self:Say()
end

-- ─── Who stands here ─────────────────────────────────────────────────────────────────

-- on the grass, at its rim or away
function Lawn:_on(player: Any): (boolean, boolean)
	local env = self.env
	local at = env.Mount:Where(player)
	local busy = env.Mount:Busy(player)
	if not at or busy or env.Mount:Behind(player) or not env.Mount:Lead(player) then
		return false, false
	end
	local dx, dz = at.x - self.at.x, at.z - self.at.z
	local r = math.sqrt(dx * dx + dz * dz)
	local up = (at.y or self.at.y) - self.at.y
	return r < Config.EDGE and up < 14 and up > -6, r < Config.EDGE + Config.OFF
end

function Lawn:_stood(player: Any): boolean
	return (self.stands[player] or 0) >= Config.IN
end

-- Somebody else has fetched her: a dream, a Hill, a fight. Neither her sizes nor her lights are ours then.
function Lawn:_fetched(player: Any): boolean
	local busy = self.env.Mount:Busy(player)
	return busy ~= nil and busy ~= "plays"
end

function Lawn:_look(dt: number): number
	local env, count = self.env, 0
	for _, player in env.ctx:Players() do
		if self.bodies["u" .. player.UserId] and self:_fetched(player) then
			self:Out(player) -- at once, before anything here touches her size
		end
		local on, near = self:_on(player)
		local been = self.stands[player] or 0
		local other = env.inside[player]
		if on and (not other or other == self) then
			self.stands[player] = math.max(been, 0) + dt
		elseif not (near and been > 0) then -- on the rim nothing changes
			self.stands[player] = if been > 0 then 0 else been - dt
			local body = self.bodies["u" .. player.UserId]
			if body and (body.flies or body.flown and env.ctx:Exact() < body.flown) then
				-- in the air she is still one of us, and until she has come back from the cushion, which lies outside: also on a slow phone
				self.stands[player] = Config.IN
			elseif body and self.stands[player] < -Config.OUT then
				self:Out(player)
			end
		end
		if self:_stood(player) then
			count += 1
		end
	end
	return count
end

function Lawn:_in(player: Any): boolean
	local env, key = self.env, "u" .. player.UserId
	if self.bodies[key] or self:_count() >= Config.MOST then
		return false
	elseif env.inside[player] or not env.Big:Givers(player) or not env.Mount:Lead(player) then
		return false -- she is in a round somewhere already
	end
	local at = env.Mount:Where(player)
	env.inside[player] = self
	self.bodies[key] = {
		key = key,
		user = player.UserId,
		player = player,
		x = at.x,
		z = at.z,
		vx = 0,
		vz = 0,
		yaw = at.r or 0,
		size = 0,
		ran = 0, -- studs on her own feet in this round
		played = 0, -- rounds in which she did something, of those she has
		seen = 0,
		since = env.ctx:Exact(),
		t = env.ctx:Exact(),
	}
	self.row.who[key] = { user = player.UserId, points = 0, line = false, stuff = false, hat = false }
	env.Mount:Foot(player, false)
	env.Big:Play(player, self.game.LIGHTS, "plays")
	self:Size(self.bodies[key], 0)
	env.ctx.Bus:Publish("Began", player, { land = self.at.land, game = self.row.game })
	self:Say()
	return true
end

-- Every way out goes through here: she walks off, falls asleep, is taken, leaves the game.
function Lawn:Out(player: Any)
	local env, key = self.env, "u" .. player.UserId
	if not self.bodies[key] then
		return
	end
	if self.play then
		self.play:Left(key)
	end
	self.bodies[key], self.row.who[key], self.stands[player] = nil, nil, nil
	env.inside[player] = nil
	if self:_fetched(player) then
		env.owed[player] = true -- the round she is in now may be somebody else's: ours ends when she is free again (init)
	else
		env.Big:Play(player, nil, "plays")
	end
	self:Say()
end

function Lawn:_count(folk: boolean?): number
	local n = 0
	for _, body in self.bodies do
		if folk == nil or (body.folk ~= nil) == folk then
			n += 1
		end
	end
	return n
end

-- So many folk that there are enough; the last who came goes first.
function Lawn:_fill()
	local want = math.max(self.game.FOLK - self:_count(false), if self:_count(false) >= 6 then 0 else 1)
	local rng = Rng.new(self.row.n * 13 + self.at.index)
	for i, row in Folk.CAST do
		local here = self.bodies[row.key]
		if here and i > want then
			if self.play then
				self.play:Left(row.key)
			end
			self.bodies[row.key], self.row.who[row.key] = nil, nil
		elseif not here and i <= want then
			local a = self.at.turn + i * 2.1 + rng:Next()
			local x, z =
				self.at.x + math.sin(a) * (Config.PLAY - 6), self.at.z + math.cos(a) * (Config.PLAY - 6)
			local body = Folk.new(row, x, z, self.row.n * 101 + i * 17)
			body.yaw = a
			self.bodies[row.key] = body
			self.row.who[row.key] =
				{ user = false, points = 0, line = row.line, stuff = row.stuff, hat = row.hat, x = x, z = z }
		end
	end
	self:Say()
end

function Lawn:Size(body: Any, size: number)
	body.size = size
	local one = self.row.who[body.key]
	if one and body.folk and one.size ~= size then
		one.size = size
		self:Say()
	end
	if body.player then
		local env = self.env
		local lead = env.Mount:Lead(body.player)
		if lead and env.Big:Size(lead) ~= size then
			env.Big:SetSize(body.player, lead, size)
		end
	end
end

-- Where everybody is; how fast is worked out here, for whoever sees them coming.
function Lawn:_bodies(now: number)
	for _, body in self.bodies do
		if body.player and not body.flies then
			local at = self.env.Mount:Where(body.player)
			if at and (at.x ~= body.x or at.z ~= body.z) then
				local dt = math.max(now - body.t, 0.05)
				local dx, dz = at.x - body.x, at.z - body.z
				body.vx = body.vx * 0.4 + math.clamp(dx / dt, -70, 70) * 0.6
				body.vz = body.vz * 0.4 + math.clamp(dz / dt, -70, 70) * 0.6
				-- what a sneeze, a bubble or a drifting slice does with her is not running
				local far = math.sqrt(dx * dx + dz * dz)
				if far / dt > Config.WALKS and not (body.flown and now < body.flown) then
					body.ran += math.min(far, 8)
				end
				body.x, body.z, body.yaw, body.t = at.x, at.z, at.r or body.yaw, now
			elseif now - body.t > 0.45 then
				body.vx, body.vz = 0, 0
			end
			if self.game.LADDER then
				body.size = self.env.Big:Size(self.env.Mount:Lead(body.player) or "")
			else
				self:Size(body, body.size) -- another monster may have come under her
			end
		end
	end
end

function Lawn:_tell(now: number)
	if now < self.news then
		return
	end
	self.news = now + Config.GO
	local flat, n = {}, 0
	for i, row in Folk.CAST do
		local body = self.bodies[row.key]
		if body then
			n += 1
			table.insert(flat, {
				i,
				math.floor(body.x * 10 + 0.5) / 10,
				math.floor(body.z * 10 + 0.5) / 10,
				math.floor(body.vx * 10 + 0.5) / 10,
				math.floor(body.vz * 10 + 0.5) / 10,
				body.mind.act or false,
			})
		end
	end
	local more = self.play and self.play.Tell and self.play:Tell() or nil
	if n > 0 or more then
		for _, player in self.env.Mount:Within(self.at.x, self.at.z, Config.NEWS) do
			self.env.ctx.Net:Fire(player, "Go", { land = self.at.land, all = flat, more = more })
		end
	end
end

-- ─── The clock ───────────────────────────────────────────────────────────────────────

function Lawn:_next(now: number)
	local call, n = Rules.call(self.at.index, now + 1)
	self.row.n = math.max(self.row.n + 1, n)
	self.row.game = Rules.game(self.at.index, self.row.n)
	return call
end

function Lawn:_stop()
	if self.play then
		self.play:Close()
		self.play = nil
	end
	for _, body in table.clone(self.bodies) do
		if body.player then
			self:Out(body.player)
		else
			self.bodies[body.key], self.row.who[body.key] = nil, nil
		end
	end
	self.row.now = false
end

function Lawn:_begin(now: number)
	local row = self.row
	self.game = Games[row.game]
	row.round, row.rounds, row.best, row.now, row.who = 0, self.game.ROUNDS, false, false, {}
	for player in table.clone(self.stands) do
		if self:_stood(player) then
			self:_in(player)
		end
	end
	if self:_count(false) == 0 then
		return false
	end
	self:_fill()
	self.play = self.game.new(self)
	self.began = now
	self:_round(now)
	return true
end

function Lawn:_round(now: number)
	local row = self.row
	row.round += 1
	self:_phase("play")
	self.play:Begin(row.round, Rng.new(row.n * 1009 + row.round * 37 + self.at.index):Int(1, 2 ^ 30), now)
	self:Say()
end

-- What stays: the best of them stands on the rim in gold until the sun rises again. A player before one of the folk.
function Lawn:_statue(best: { [string]: boolean }, now: number)
	local env, chosen = self.env, nil
	for key in best do
		local body = self.bodies[key]
		if
			body
			and (
				not chosen
				or (body.player and not chosen.player)
				or (body.player ~= nil) == (chosen.player ~= nil) and key < chosen.key
			)
		then
			chosen = body
		end
	end
	if not chosen then
		return
	end
	local last = { line = false, stuff = false, hat = false, till = Rules.sunrise(now) } :: any
	if chosen.player then
		local id = env.Friends:Lead(chosen.player)
		local pet = id and env.Friends:Get(chosen.player, id)
		if not pet then
			return
		end
		last.line, last.stuff, last.hat = pet.line, pet.stuff or false, pet.hat or false
	else
		local who = self.row.who[chosen.key]
		last.line, last.stuff, last.hat = who.line, who.stuff, who.hat
	end
	self.row.last = last
end

function Lawn:_counts()
	for _, body in self.bodies do
		if body.player then
			body.seen += 1
			body.played += if body.ran >= Config.STEPS then 1 else 0
			body.ran = 0
		end
	end
end

-- She is thrown: `seconds` from now until she has come down, and some more until she is back on the grass.
function Lawn:Flown(body: Any, seconds: number)
	body.flown = self.env.ctx:Exact() + seconds + Config.BACK
end

-- The full pay once a day of the land, however many matches it takes; after that a small share.
function Lawn:_stars(save: Any, body: Any, now: number): number
	local day, land = now // Lands.DAY, self.at.land
	local whole = math.floor(Rules.pay(now - body.since) * body.played / math.max(body.seen, 1))
	local had = save.paid[land]
	local today = if type(had) == "table" and had.day == day then had.n else 0
	local full = math.min(whole, Config.PAYS - today)
	if full > 0 then
		save.paid[land] = { day = day, n = today + full } -- before the bag, so that it can never be paid twice
		self.env.ctx:Dirty(body.player, "paid")
	end
	return full + math.floor((whole - full) * Config.AFTER)
end

function Lawn:_feast(now: number)
	local row, env = self.row, self.env
	local most = 1
	for _, one in row.who do
		most = math.max(most, one.points)
	end
	local best, order = {}, {}
	for key, one in row.who do
		best[key] = if one.points == most then true else nil
		table.insert(order, one.points)
	end
	table.sort(order, function(a, b)
		return a > b
	end)
	row.best = best
	self:_statue(best, now)
	self.play:Close()
	self.play, row.now = nil, false
	self:_phase("feast", Config.FEAST)
	for key, body in self.bodies do
		self:Size(body, 0)
		if not body.player then
			continue
		end
		local save = env.ctx:Section(body.player)
		-- Who only stood there has not played, and rounds in which she did are paid.
		local ran = body.played > 0
		local stars = if save and ran then self:_stars(save, body, now) else 0
		if stars > 0 then
			stars = env.Bag:Add(body.player, "star", "all", stars, "plays")
		end
		local ribbon = body.played * 2 > body.seen and best[key] == true
		if ribbon then
			env.ribbon(body.player, row.game)
		end
		env.ctx.Net:Fire(body.player, "Paid", {
			land = self.at.land,
			game = row.game,
			stars = stars,
			best = best[key] == true,
			ribbon = ribbon,
		})
		if ran then
			env.ctx.Bus:Publish("Done", body.player, {
				land = self.at.land,
				game = row.game,
				place = table.find(order, row.who[key].points),
				of = #order,
				paid = stars > 0,
			})
		end
	end
	self:Say()
end

-- true: something goes on here, look again soon
function Lawn:Step(dt: number, now: number): boolean
	local row = self.row
	local standing = self:_look(dt)
	if row.phase == "idle" then
		if now >= row.till - Config.CALL then
			self:_phase("call", math.max(row.till - now, Config.SOON))
		elseif standing > 0 then
			self:_phase("call", Config.SOON)
		end
	elseif row.phase == "call" then
		if standing > 0 and row.till - now > Config.SOON then
			row.till = now + Config.SOON -- nobody waits longer
			self:Say()
		elseif now >= row.till then
			if standing > 0 then
				self:_phase("run", Config.RUN)
			else
				row.till = self:_next(now)
				row.phase, row.at = "idle", now
				self:Say()
			end
		end
	elseif row.phase == "run" then
		if now >= row.till and not self:_begin(now) then
			self:_phase("idle")
			row.till = self:_next(now)
			self:Say()
		end
	else
		self:_bodies(now)
		if self:_count(false) == 0 then -- nobody left to play with
			self:_stop()
			row.till = self:_next(now)
			row.phase, row.at, row.best = "idle", now, false
			self:Say()
			return true
		end
		if row.phase == "play" then
			if self.play:Step(dt, now) then
				self:_counts()
				if row.round >= row.rounds or self.play.over then
					self:_feast(now)
				else
					self:_phase("rest", Config.REST)
				end
			end
		elseif row.phase == "rest" then
			self.play:Idle(dt, now)
			if now >= row.till then
				for player in table.clone(self.stands) do
					if self:_stood(player) then
						self:_in(player)
					end
				end
				self:_fill()
				self:_round(now)
			end
		elseif row.phase == "feast" and now >= row.till then
			self:_stop()
			self:_next(now)
			self:_phase("call", Config.AGAIN)
			row.best = false
		end
		self:_tell(now)
	end
	return row.phase ~= "idle"
end

return Lawn
