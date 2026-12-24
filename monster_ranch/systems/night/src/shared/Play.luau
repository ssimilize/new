--[[
	Play: one night, step by step: who comes, what laughs at what, who sucks what out, what the machine asks. Pure: no clock, no body, no player. The
	server steps it ten times a second, a spec plays forty nights with it in a moment. All light is moved by the book (Light), never here.

	  Play.new({ plan = Waves.of(...), yard = Yard.new(...), book = Light.new(...), acts = { [id] = act }, places = { [id] = { x, z } }, seed?, start? = seconds until the first wave }) -> play
	  play.riders[user] = { x, z }                    the server writes where they are; the light of a burst sack goes to the nearest
	  play:Step(dt) -> news                           news = { { what, ... } }, only of this step:
	        come { who, kind, size, way } | laugh { who, thing, act, double } | dull { thing } (the crowd knows that one) | roll { who, thing?, user, lights, kind }
	        suck { who, thing, lights, size } | grab { who, user } | home { who, lights } | land { thing, size } | call { n } comes now | wave { n, moved = { [user] = true } } is past
	        ask { sizes } | met | take { thing, lights } | tip { user, lights } | full | over { won, kept }
	        hot { thing } | bowl { way } | polish { who, thing } | trip { who } | poke { user } | umbrella { who } | pillow { who, thing } | sheet { who } | parcel { user }
	  play:Draw(user, from, to, size) -> flight | nil, why        play:Shrink(user, id) -> boolean
	  play:Poke(user, size) -> boolean                            she tickles the machine herself: one wish for a kitten, if she is one
	  play:Bump(user, who, size?) -> "laugh" | "stop" | nil       she rides into one of them, as large as that (else a kitten)
	  play.crowd[who] = { who, kind, born, size, x, z, way, d, need, hold, slow, out, thing }        play.t = seconds since the first bell
	  play.ready[id] = second from which a thing can do something again          play.over = false | { won, kept }

	From night.py, played there: a joke is not funny twice running to the same one, the fourth telling in a row makes nobody laugh, a thing is out of
	breath after its joke but its light is not. Here the yard is a yard, so "near" is studs and no longer "on the same way".
	From the browser (labs/webnight/make/parts/rules.js): beside itself, bowling, he comes close before the joke, polishing, no waiting for an empty yard.
	The first night nobody loses: whoever carries a light falls over the last step and it rolls home, and the machine only asks again.
	Not from there: who finds nothing at the bell goes to what still shines (there he turned round: here he can cross the grass).
	Powers as posts are not in it yet.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Acts = require(script.Parent.Acts)
local Rules = require(script.Parent.Rules)
local Yard = require(script.Parent.Yard)
local Rng = require(ReplicatedStorage.Packages.Rng)

local Play = {}
Play.__index = Play

local START = 4 -- seconds until the first wave
local FIRST_GAP = 20 -- the first night is short
local AT, SIDE = 4, 13 -- a hose reaches so far along the way and beside it
local BELL = 2
local LEAVES = 1.2 -- he goes home a little faster

function Play.new(options: any): any
	local plan = options.plan
	local first = 5 * (plan.night - 1) + 1
	local self: any = setmetatable({
		plan = plan,
		yard = options.yard,
		book = options.book,
		acts = options.acts,
		places = options.places,
		rng = Rng.new(Rng.seed("play", options.seed or plan.night)),
		fast = plan.rule.pace * (1 + math.min(Rules.RUSH, first / 900)),
		crowd = {},
		count = 0,
		queue = {},
		ready = {},
		told = {}, -- [act] = how fresh the crowd still has it in mind
		riders = {},
		bumps = {},
		moved = {},
		last = nil, -- who moved a light last: the machine tips its cart out to her
		t = 0,
		wave = 0,
		next = options.start or START,
		asks = nil,
		asked = 0,
		grabs = 0,
		near = {},
		hot = {}, -- [id] = true: beside itself
		balls = {},
		quiet = 0,
		news = {},
		over = false,
	}, Play)
	for id, place in self.places do
		self.ready[id] = 0
		self.near[id] = {}
		for n, way in self.yard do
			local small, off = Yard.near(way.small, place.x, place.z)
			local large, wide = Yard.near(way.large, place.x, place.z)
			self.near[id][n] =
				{ small = if off < SIDE then small else nil, large = if wide < SIDE + 5 then large else nil }
		end
	end
	return self
end

local function form(size: number): string
	return if size >= 2 then "large" else "small"
end

function Play:_way(one: any): any
	return self.yard[one.way][form(one.size)]
end

function Play:_tell(what: string, news: any?)
	news = news or {}
	news.what = what
	table.insert(self.news, news)
end

-- Another size walks another way: from where one stands, on the nearest place of the new one.
function Play:_resize(one: any, size: number)
	local was = form(one.size)
	one.size = size
	if form(size) ~= was then
		one.d = Yard.near(self:_way(one), one.x, one.z)
	end
end

function Play:_nearest(x: number, z: number): any
	local best, far = self.last, math.huge
	for user, at in self.riders do
		local d = (at.x - x) ^ 2 + (at.z - z) ^ 2
		if d < far and self.book.hands[user] then
			best, far = user, d
		end
	end
	if best == nil or not self.book.hands[best] then
		best = next(self.book.hands)
	end
	return best
end

function Play:_roll(one: any, thing: any, bowls: boolean?)
	if not self.crowd[one.who] then
		return -- the other one on the rope has pulled him along already
	end
	local user = self:_nearest(one.x, one.z)
	if bowls then
		table.insert(self.balls, {
			way = one.way,
			d = one.d,
			size = one.size,
			at = self.t + Rules.BOWL.after,
			v = Rules.BOWL.from,
		})
		self:_tell("bowl", { way = one.way, who = one.who })
	end
	if one.trick == "parcel" then
		self:_tell("parcel", { user = user })
	end
	local lights = self.book:Burst(one.who, user)
	self.crowd[one.who] = nil
	self:_tell(
		"roll",
		{ who = one.who, thing = thing, user = user, lights = lights, kind = one.kind.id, trick = one.trick }
	)
	if one.trick == "rope" then
		for _, other in self.crowd do
			if other.trick == "rope" and other.wave == one.wave then
				self:_roll(other, thing)
				break
			end
		end
	end
	-- He was three on each other's shoulders.
	if one.kind.three and not self.plan.rule.size then
		for i = 1, 2 do
			self:_enter(
				{ kind = one.kind.three, size = 0, way = one.way },
				{ d = one.d + 3 + 3 * i, hold = self.t + 0.7 }
			)
		end
	end
end

-- He rolls down his way and takes along who is no larger than he.
function Play:_bowl(dt: number)
	for i = #self.balls, 1, -1 do
		local ball = self.balls[i]
		if ball.at <= self.t then
			ball.v = math.min(Rules.BOWL.most, ball.v + Rules.BOWL.gain * dt)
			local from, long = ball.d, 0
			ball.d += ball.v * dt
			for _, one in table.clone(self.crowd) do
				if one.way == ball.way and not one.to then
					long = self:_way(one).long
					if
						one.size <= ball.size
						and one.d > from - 1.5
						and one.d <= ball.d + 1.5
						and one.d < long - 1
					then
						self:_roll(one, nil)
					end
				end
			end
			if ball.d > 120 then
				table.remove(self.balls, i)
			end
		end
	end
end

-- ─── Who comes ───────────────────────────────────────────────────────────────────────

function Play:_over(n: number)
	if n > 0 then
		self:_tell("wave", { n = n, moved = self.moved })
	end
	self.moved = {}
end

function Play:_come()
	local waves = self.plan.waves
	-- The next wave does not wait for an empty yard.
	local empty = self.wave > 0 and next(self.crowd) == nil and #self.queue == 0
	self.quiet = if empty then self.quiet else self.t
	if self.wave < #waves and (self.t >= self.next or empty and self.t - self.quiet >= Rules.PAUSE) then
		self:_over(self.wave)
		self.wave += 1
		self:_tell("call", { n = self.wave })
		self.next = self.t + (if self.plan.night == 1 then FIRST_GAP else Rules.GAP)
		for _, row in waves[self.wave].list do
			table.insert(self.queue, { at = self.t + row.at, row = row })
		end
		if self.wave == #waves then
			self.asks = table.clone(self.plan.machine.asks)
			self:_ask(Rules.WISH)
		end
	end
	for i = #self.queue, 1, -1 do
		local one = self.queue[i]
		if one.at <= self.t and self.count < Rules.MOST_AT_ONCE then
			table.remove(self.queue, i)
			self:_enter(one.row)
		end
	end
end

-- at = { d, hold }: not from the gate, but from there, and after a moment.
function Play:_enter(row: any, at: any?)
	self.names = (self.names or 0) + 1
	local kind = Rules.KindById[row.kind]
	local one = {
		who = self.names,
		kind = kind,
		born = row.size,
		size = row.size,
		way = (row.way - 1) % #self.yard + 1,
		d = 0,
		need = Rules.LAUGHS[row.size + 1] + self.plan.rule.tough,
		hold = 0,
		slow = 0,
		sucks = 0,
		out = false,
		trick = row.trick,
		wave = self.wave,
		pace = 1,
		met = {},
		knows = {},
	}
	one.d = self:_way(one).long
	local trick = Rules.TrickById[row.trick]
	if trick then
		one.pace = trick.pace or 1
		if trick.waits then -- a chair with a sheet over it, halfway up the hill. Was that there before?
			one.d *= trick.at
			one.hold = self.t + trick.waits
			one.sheet = one.hold
		end
	end
	if at then
		one.d, one.hold = math.min(one.d - 4, at.d), at.hold
	end
	one.x, one.z = Yard.at(self:_way(one), one.d)
	self.crowd[one.who] = one
	self:_tell(
		"come",
		{
			who = one.who,
			kind = row.kind,
			size = row.size,
			way = one.way,
			trick = row.trick,
			x = one.x,
			z = one.z,
		}
	)
end

-- ─── What the yard does by itself ────────────────────────────────────────────────────

function Play:_laugh(one: any, points: number, act: string, hot: boolean?): boolean
	if one.last == act or points <= 0 then
		return false
	elseif one.trick == "umbrella" and not one.wet then
		one.wet = true -- it runs off, and there it flies
		self:_tell("umbrella", { who = one.who })
		return false
	elseif one.trick == "baron" and not hot then
		return false
	end
	one.last = act
	one.need -= points
	return one.need <= 0
end

-- What stands beside his way is as far off as the studs he still has to walk to it; from anything else straight over the grass.
function Play:_far(id: any, one: any): number
	local place = self.places[id]
	local straight = math.sqrt((one.x - place.x) ^ 2 + (one.z - place.z) ^ 2)
	local d = not one.to and self.near[id][one.way][form(one.size)]
	return if d then math.min(straight, math.abs(d - one.d)) else straight
end

function Play:_jokes()
	local rule = self.plan.rule
	for id in self.places do
		local thing = self.book.things[id]
		if not thing.awake or self.ready[id] > self.t then
			continue
		end
		local name = self.acts[id]
		local act, size, hot = Acts.ById[name], thing.size, self.hot[id] == true
		local reach = (Rules.REACH[size + 1] + act.reach) * rule.reach * (if hot then Rules.HOT.far else 1)
		-- It lets them come close: a joke is funny within a body's width. What is beside itself cannot wait, nor can a hill.
		local front = if hot or size == 3 then reach else math.max(Rules.CLOSEST, reach * Rules.CLOSE)
		local near = {}
		for _, one in self.crowd do
			if
				one.last ~= name
				and not one.knows[name]
				and one.kind.never ~= name
				and (hot or one.trick ~= "baron") -- he walks past every joke that is not beside itself
				and one.hold <= self.t + 3
				and Rules.beats(size, one.size)
			then
				local place = self.near[id][one.way][form(one.size)]
				local comes = not one.out and not one.to and place and one.d > place
				if not one.sheet and self:_far(id, one) <= (if comes then front else reach) then
					table.insert(near, one)
				end
			end
		end
		if #near == 0 then
			continue
		end
		table.sort(near, function(a, b)
			return if a.d ~= b.d then a.d < b.d else a.who < b.who
		end)
		local told = self.told[name] or 0
		local stale = told >= Rules.STALE and not hot
		if stale then
			self:_tell("dull", { thing = id })
		end
		for i = 1, math.min(
			#near,
			math.max(
				1,
				Rules.MOST[size + 1]
					+ (if size > 0 then act.more else 0)
					+ (if hot then Rules.HOT.more else 0)
			)
		) do
			local one = near[i]
			if not one.to then
				one.d = math.min(self:_way(one).long - 2, one.d + act.push)
			end
			one.hold = math.max(one.hold, self.t + act.hold)
			one.slow = math.max(one.slow, self.t + act.slow)
			if act.dull or stale then
				one.knows[name] = true -- what he did not laugh at stops him once; else two old jokes hold the last one there for ever
				continue
			end
			local double = one.kind.loves == name
			local rolls =
				self:_laugh(one, if double then 2 else 1 + (if hot then Rules.HOT.joy else 0), name, hot)
			self:_tell("laugh", { who = one.who, thing = id, act = name, double = double, hot = hot })
			if rolls then
				self:_roll(one, id, hot)
			end
		end
		self.told[name] = told + 1
		self.ready[id] = self.t + Rules.BREATH[size + 1] * rule.breath * (if hot then Rules.HOT.breath else 1)
		self.hot[id] = nil
	end
end

-- ─── What they do ────────────────────────────────────────────────────────────────────

function Play:_goal(one: any): any
	if one.trick == "parcel" then
		return nil
	end
	if one.to then
		local thing = self.book.things[one.to]
		local place = self.places[one.to]
		return if thing.lights > 0 and (one.x - place.x) ^ 2 + (one.z - place.z) ^ 2 < AT * AT * 4
			then one.to
			else nil
	end
	local best, far = nil, AT
	for id, thing in self.book.things do
		if thing.lights > 0 then
			local d = self.near[id][one.way][form(one.size)]
			if d and math.abs(d - one.d) <= far then
				best, far = id, math.abs(d - one.d)
			end
		end
	end
	return best
end

function Play:_leave(one: any)
	one.out, one.thing, one.to = true, nil, nil
	one.d = Yard.near(self:_way(one), one.x, one.z)
end

function Play:_suck(one: any, id: any, dt: number)
	one.thing = id
	if one.trick == "pillow" and not one.wet then
		one.wet = true
		self.ready[id] = math.max(self.ready[id], self.t + Rules.TrickById.pillow.sleep)
		self:_tell("pillow", { who = one.who, thing = id })
	end
	if self.book.things[id].size == one.size and not one.met[id] then
		one.met[id] = true
		one.hold = math.max(one.hold, self.t + Rules.POLISH)
		self:_tell("polish", { who = one.who, thing = id })
		return
	end
	one.sucks += dt
	if one.sucks < Rules.SUCK then
		return
	end
	one.sucks = 0
	local lights = self.book:Suck(id, one.who)
	local thing = self.book.things[id]
	local sack = self.book.sacks[one.who] or 0
	-- What he has in his sack makes him large.
	local size = one.born
	for s = 3, one.born + 1, -1 do
		if Big.cost(one.born) + sack >= Big.cost(s) then
			size = s
			break
		end
	end
	self:_resize(one, size)
	if self.plan.night > 1 then
		one.need = math.max(one.need, Rules.LAUGHS[size + 1])
	end
	self:_tell("suck", { who = one.who, thing = id, lights = lights, size = thing.size })
	if sack >= (if one.born == 0 then 1 else 2) or thing.lights == 0 then
		self:_leave(one)
	end
end

-- At the bell: out of the fullest hand, else what still shines somewhere, else home with nothing.
function Play:_bell(one: any)
	if one.trick == "parcel" then
		self:_leave(one)
		return
	end
	local best, most = nil, 0
	for user, lights in self.book.hands do
		if lights > most then
			best, most = user, lights
		end
	end
	if best then
		self.book:Grab(best, one.who)
		self:_tell("grab", { who = one.who, user = best })
		self:_leave(one)
		return
	end
	local to, far = nil, math.huge
	for id, thing in self.book.things do
		if thing.lights > 0 then
			local place = self.places[id]
			local d = (place.x - one.x) ^ 2 + (place.z - one.z) ^ 2
			if d < far then
				to, far = id, d
			end
		end
	end
	if to then
		one.to = to
	else
		self:_leave(one)
	end
end

function Play:_walk(dt: number)
	local haste = 1
	for _, one in self.crowd do
		haste = if one.trick == "baron" then Rules.TrickById.baron.haste else haste
	end
	for who, one in table.clone(self.crowd) do
		one.thing = nil
		if one.sheet and one.sheet <= self.t then
			one.sheet = nil
			self:_tell("sheet", { who = who })
		end
		if one.hold > self.t then
			continue
		end
		local pace = Rules.PACE[one.size + 1]
			* one.kind.pace
			* self.fast
			* one.pace
			* haste
			* (if one.slow > self.t then 0.5 else 1)
			* dt
		if one.out then
			local way = self:_way(one)
			one.d += pace * LEAVES
			if
				self.plan.night == 1
				and (self.book.sacks[who] or 0) > 0
				and one.d >= way.long - Rules.TRIPS
			then
				self:_tell("trip", { who = who })
				self:_roll(one, nil)
				continue
			end
			if one.d >= way.long then
				local lights = self.book:Cart(who)
				self.crowd[who] = nil
				self:_tell("home", { who = who, lights = lights })
				continue
			end
			one.x, one.z = Yard.at(way, one.d)
			continue
		end
		local goal = self:_goal(one)
		if goal then
			self:_suck(one, goal, dt)
		elseif one.to then
			local place = self.places[one.to]
			local dx, dz = place.x - one.x, place.z - one.z
			local far = math.sqrt(dx * dx + dz * dz)
			if self.book.things[one.to].lights == 0 or far < AT then
				one.to = nil
				self:_bell(one)
			else
				local step = math.min(pace, far) / far
				one.x, one.z = one.x + dx * step, one.z + dz * step
			end
		else
			one.d -= pace
			one.x, one.z = Yard.at(self:_way(one), math.max(one.d, 0))
			if one.d <= BELL then
				self:_bell(one)
			end
		end
	end
	local count = 0
	for _ in self.crowd do
		count += 1
	end
	self.count = count
end

-- ─── The machine ─────────────────────────────────────────────────────────────────────

function Play:_ask(seconds: number)
	self.asked = self.t
	self.till = self.t + seconds
	self:_tell("ask", { sizes = self.asks[1] })
end

-- Things that are awake, have breath, and have the sizes it wants: all of them at once.
function Play:_answer(): { any }?
	local used, list = {}, {}
	for _, size in self.asks[1] do
		local found
		for id, thing in self.book.things do
			if not used[id] and thing.awake and thing.size == size and self.ready[id] <= self.t then
				found = id
				break
			end
		end
		if not found then
			return nil
		end
		used[found] = true
		table.insert(list, found)
	end
	return list
end

-- One wish is granted: by things of the yard, or by nobody but her.
function Play:_met(list: { any })
	for _, id in list do
		self.ready[id] = self.t + Rules.BREATH[self.book.things[id].size + 1]
	end
	self:_tell("met", { things = list })
	table.remove(self.asks, 1)
	if #self.asks > 0 then
		self:_ask(Rules.WISH)
	else
		local user = if self.last and self.book.hands[self.last] then self.last else next(self.book.hands)
		self.kept = (self.book.total - self.book.cart) / self.book.total
		self:_tell("tip", { user = user, lights = self.book:Tip(user) })
	end
end

function Play:Poke(user: any, size: number): boolean
	local ask = self.asks and self.asks[1]
	if
		self.over
		or not ask
		or #ask ~= 1
		or ask[1] ~= 0
		or size ~= 0
		or self.t < self.asked + Rules.POKE
		or (self.bumps[user] or 0) > self.t
	then
		return false
	end
	self.bumps[user] = self.t + Rules.BUMP
	self:_tell("poke", { user = user })
	self:_met({})
	return true
end

function Play:_machine()
	if not self.asks or #self.asks == 0 then
		return
	end
	local list = if self.t > self.asked + 3 then self:_answer() else nil
	if list then
		self:_met(list)
	elseif self.t >= self.till then
		local best, most = nil, 0
		for id, thing in self.book.things do
			if thing.lights > most then
				best, most = id, thing.lights
			end
		end
		if best and self.plan.night > 1 then -- in the first night it only asks again
			self:_tell("take", { thing = best, lights = self.book:Take(best) })
		end
		self.grabs += 1
		if self.grabs >= Rules.GRABS then
			self.asks = {}
			self:_tell("full")
		else
			self:_ask(Rules.GRAB)
		end
	end
end

-- Woken for somebody who is already coming it is beside itself. Blind drawing earns nothing.
function Play:_wakes(id: any)
	local thing, HOT = self.book.things[id], Rules.HOT
	for _, one in self.crowd do
		local d = not one.to and self.near[id][one.way][form(one.size)]
		if
			d
			and Rules.beats(thing.size, one.size)
			and one.last ~= self.acts[id]
			and one.d - d < HOT.sees
			and one.d - d > -HOT.behind
		then
			self.hot[id] = true
			self:_tell("hot", { thing = id })
			return
		end
	end
end

-- ─── One step, and the hands ─────────────────────────────────────────────────────────

function Play:Step(dt: number): { any }
	if self.over then
		return {}
	end
	self.t += dt
	self:_come()
	for _, one in self.book:Land(self.t) do
		self.ready[one.id] =
			math.max(self.ready[one.id], self.t + Rules.GROW[one.size + 1] * self.plan.rule.grow)
		self:_tell("land", { thing = one.id, size = one.size })
		self:_wakes(one.id)
	end
	self:_jokes()
	for act, much in self.told do
		self.told[act] = math.max(0, much - dt / Rules.OLD)
	end
	self:_bowl(dt)
	self:_walk(dt)
	self:_machine()
	local home = self.book:Home()
	local sacks = self.book.total - home - self.book.cart
	local done = self.wave == #self.plan.waves
		and #self.queue == 0
		and next(self.crowd) == nil
		and #self.asks == 0
	if home + sacks == 0 or done then
		self:_over(self.wave)
		self.over = { won = home > 0, kept = self.kept or home / self.book.total }
		self:_tell("over", self.over)
	end
	local news = self.news
	self.news = {}
	return news
end

function Play:_touch(user: any)
	self.moved[user] = true
	self.last = user
end

function Play:Draw(user: any, from: any, to: any, size: number): (any, string?)
	if self.over then
		return nil, "over"
	end
	local flight, why = self.book:Draw(user, from, to, size, self.t)
	if flight then
		self.hot[from] = nil
		self:_touch(user)
	end
	return flight, why
end

function Play:Shrink(user: any, id: any): boolean
	if self.over or not self.book:Shrink(user, id) then
		return false
	end
	self.ready[id] = math.max(self.ready[id], self.t + Rules.GROW[1] * self.plan.rule.grow)
	self.hot[id] = nil
	self:_touch(user)
	return true
end

function Play:Bump(user: any, who: number, size: number?): string?
	local one = self.crowd[who]
	if not one or self.over or (self.bumps[user] or 0) > self.t then
		return nil
	end
	self.bumps[user] = self.t + Rules.BUMP
	if one.sheet then
		one.sheet, one.hold = nil, self.t + 1.5 -- so that is no chair
		self:_tell("sheet", { who = who })
	end
	if not Rules.beats(size or 0, one.size) then
		one.hold = math.max(one.hold, self.t + 1) -- the wrong size: they only stop and stare
		return "stop"
	end
	if one.last == "rider" then
		one.hold = math.max(one.hold, self.t + 0.8) -- that one he knows: something else has to come between
		return "stop"
	elseif self:_laugh(one, 1, "rider") then
		self:_roll(one, nil)
	else
		one.hold = math.max(one.hold, self.t + 1)
	end
	return "laugh"
end

return Play
