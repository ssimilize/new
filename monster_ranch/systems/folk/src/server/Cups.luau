--[[
	Cups: everybody rings everybody once, with the same lights, and nothing to lose. A ring of lanterns stands on every square: whoever
	puts a paw on the small bowl (3 lights) or the great one (8) waits there; folk take the places that stay empty.

		local cups = Cups.new(ctx, { Ring, Mount, Bag, Land, Friends })
		cups:Enter(player, 3 | 8) -> { cup = id }     cups:Step(now)     cups:Over(player, told) -> was it one of mine?     cups:Gone(player)
		cups:Of(player) -> row | nil                          cups:Show(player)     her belt, for everybody

	Global (global.Folk.cups[id])
	    { id, land, x, z, cup, law = n | false, phase = "gather" | "play" | "rest" | "over", till, round, rounds,
	      who = { [u<id> | f_<who>] = { name = of folk, "" of a player, user = id | false, wins, sash = false | id, out = boolean } } }
	Global (global.Folk.belts)   { [u<id>] = { n } }        the rules she has won a ring under, for whoever draws her belt
	Save (profile.Folk.cup)      { day, paid, sashes = { [id] = n }, small = n, last = day, belt = { r<n> = week } }      small: evenings with
	                             a small cup, last: the newest

	Every week the cups have another rule (shared/Turns; ring plays it). It is written into the cup when it is opened, so no midnight changes
	a cup. The first real ring won under a rule sews its patch on her belt.

	When they open is written in content/Opening (NUMBERS.md 20.4): Rules.cup says what is still missing, here and on her screen.

	Who leaves loses only the rings that are still to come. A ring pays whoever stayed in it, won or not, PAID times a real day: with folk if
	she really played, with somebody else only the first real one of the day of these two (NUMBERS.md 17.4: Ring says which).
	The sash is for something she has really done: nobody goes home without one.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Cast = require(ReplicatedStorage.Systems.Folk.Cast)
local Rules = require(ReplicatedStorage.Systems.Folk.Rules)
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)
local Config = require(ReplicatedStorage.Systems.Folk.Config).CUP

type Any = any

local Cups = {}
Cups.__index = Cups

function Cups.new(ctx: Any, systems: Any): Any
	ctx:Global().cups = {}
	ctx:Global().belts = {}
	return setmetatable({
		_ctx = ctx,
		_Ring = systems.Ring,
		_Mount = systems.Mount,
		_Bag = systems.Bag,
		_Land = systems.Land,
		_Friends = systems.Friends,
		_cups = {}, -- [id] = { row, people = { [key] = person }, order, plan, matches }
		_in = {}, -- [player] = cup
		_count = 0,
	}, Cups) :: Any
end

local function keyOf(player: Any): string
	return "u" .. player.UserId
end

function Cups:Of(player: Any): Any
	local cup = self._in[player]
	return cup and cup.row
end

function Cups:_show(cup: Any)
	self._ctx:DirtyGlobal("cups", cup.row.id)
end

-- How many of her friends have won a ring.
function Cups:_winners(player: Any): number
	local n = 0
	for _, id in self._Friends:List(player) do
		local one = self._Friends:Get(player, id)
		n += if one and one.memories and one.memories.fight then 1 else 0
	end
	return n
end

-- ─── Before it begins ────────────────────────────────────────────────────────────────

function Cups:_square(player: Any): (any, string?)
	local at = self._Mount:Where(player)
	local land = at and Lands.at(at.x, at.z)
	local spot = land and Rules.square(land, self._Land:Spots(land, "square"))
	if spot and self._Mount:Near(player, spot.x, spot.z, Config.NEAR) then
		return spot, land
	end
	return nil, nil
end

function Cups:_add(cup: Any, key: string, name: string, player: Any?)
	cup.people[key] =
		{ key = key, player = player, wins = 0, rings = 0, beats = 0, longest = 0, quickest = 1e9 }
	table.insert(cup.order, key)
	cup.row.who[key] = {
		name = name,
		user = if player then player.UserId else false,
		wins = 0,
		sash = false,
		out = false,
	}
end

function Cups:Enter(player: Any, lights: number): any
	local ctx = self._ctx
	if self._in[player] then
		-- The same paw again: I have thought better of it.
		if self._in[player].row.phase == "gather" then
			self:Gone(player)
			return { cup = false }
		end
		ctx:Fail("Not just now.")
	end
	local spot, land = self:_square(player)
	if not spot then
		ctx:Fail("Go to the lanterns on the square.")
	end
	local lacks = Rules.cup(lights, ctx:Now(), ctx:Section(player), self:_winners(player))
	if lacks then
		ctx:Fail(Config.LACKS[lacks] or "Not just now.")
	end
	local open
	for _, cup in self._cups do
		local row = cup.row
		if row.x == spot.x and row.z == spot.z and row.phase ~= "over" then
			open = cup
		end
	end
	if open and (open.row.phase ~= "gather" or open.row.cup ~= lights or #open.order >= Config.MOST) then
		ctx:Fail("They are playing already. Watch, and stamp along!")
	end
	if not open then
		self._count += 1
		open = {
			people = {},
			order = {},
			matches = {},
			row = {
				id = "c" .. self._count,
				land = land,
				x = spot.x,
				z = spot.z,
				cup = lights,
				law = Turns.now(ctx:Now()) or false,
				phase = "gather",
				till = ctx:Exact() + Config.GATHER,
				round = 0,
				rounds = 0,
				who = {},
			},
		}
		self._cups[open.row.id] = open
		ctx:Global().cups[open.row.id] = open.row
	end
	self:_add(open, keyOf(player), "", player)
	self._in[player] = open
	if #open.order >= Config.MOST then
		open.row.till = ctx:Exact()
	end
	self:_show(open)
	return { cup = open.row.id }
end

-- Rows of a round robin: in each round everybody has one ring, with an odd number one has a rest.
local function plan(order: { string }): { { { string } } }
	local list = table.clone(order)
	if #list % 2 == 1 then
		table.insert(list, "")
	end
	local n, rounds = #list, {}
	for round = 1, n - 1 do
		local pairs_ = {}
		for index = 1, n / 2 do
			local a, b = list[index], list[n + 1 - index]
			if a ~= "" and b ~= "" then
				table.insert(pairs_, { a, b })
			end
		end
		rounds[round] = pairs_
		table.insert(list, 2, table.remove(list) :: string)
	end
	return rounds
end

function Cups:_begin(cup: Any)
	local row = cup.row
	local names = {}
	for _, list in { Cast.Muchlings, Cast.Champions } do
		for who in list do
			table.insert(names, who)
		end
	end
	table.sort(names)
	local shift = Rng.hash(row.id .. row.land)
	for index = 1, #names do
		if #cup.order >= Config.LEAST then
			break
		end
		local who = names[(shift + index) % #names + 1]
		local one: Any = Cast.Muchlings[who] or Cast.Champions[who]
		self:_add(cup, "f_" .. who, one.name, nil)
	end
	cup.plan = plan(cup.order)
	row.rounds = #cup.plan
	self:_round(cup)
end

-- ─── The rounds ──────────────────────────────────────────────────────────────────────

local function there(cup: Any, key: string): boolean
	return not cup.row.who[key].out
end

function Cups:_folk(cup: Any, key: string): any
	local who = string.sub(key, 3)
	local one: Any = Cast.Muchlings[who] or Cast.Champions[who]
	local stuff = Lands.ById[one.land].stuff
	local team
	if one.team then
		team = {}
		for n, line in one.team do
			team[n] = { line = line, stuff = stuff }
		end
	else
		team = Rules.team(who, one.land, Rules.day(self._ctx:Exact()), 0)
	end
	return {
		key = key,
		name = one.name,
		line = team[1].line,
		stuff = team[1].stuff,
		team = team,
		kind = "rival",
		brain = Turns.brain(cup.row.law or nil) or "even",
		law = Turns.cup(cup.row.law or nil),
		size = BigRules.sizeOf(cup.row.cup),
		cup = cup.row.cup,
	}
end

function Cups:_done(cup: Any, match: Any, winner: string?)
	if match.done then
		return
	end
	match.done = true
	if winner then
		cup.people[winner].wins += 1
		cup.row.who[winner].wins += 1
	end
	self:_show(cup)
end

function Cups:_start(cup: Any, a: string, b: string)
	local match: Any = { a = a, b = b, done = false, told = {} }
	table.insert(cup.matches, match)
	if not there(cup, a) or not there(cup, b) then
		-- Nobody has to wait for whoever went home.
		self:_done(cup, match, if there(cup, a) then a elseif there(cup, b) then b else nil)
		return
	end
	local one, two = cup.people[a].player, cup.people[b].player
	local fight
	if one and two then
		fight = self._Ring:Duel(one, two, cup.row.cup, Turns.cup(cup.row.law or nil))
	elseif one or two then
		fight = self._Ring:Start({ one or two }, self:_folk(cup, if one then b else a))
	else
		self:_done(cup, match, if Rng.hash(cup.row.id .. a .. b) % 2 == 0 then a else b)
		return
	end
	if fight then
		match.fight = fight
	else
		self:_done(cup, match, nil)
	end
end

function Cups:_round(cup: Any)
	local row = cup.row
	row.round += 1
	row.phase = "play"
	row.till = self._ctx:Exact() + Config.LONGEST
	cup.matches = {}
	for _, pair in cup.plan[row.round] do
		self:_start(cup, pair[1], pair[2])
	end
	self:_show(cup)
end

function Cups:Over(player: Any, told: any): boolean
	local cup = self._in[player]
	if not cup then
		return false
	end
	local key = keyOf(player)
	for _, match in cup.matches do
		if match.fight == told.fight and not match.told[key] then
			match.told[key] = true
			local other = if match.a == key then match.b else match.a
			local rival = cup.people[other].player
			local row = rival and self._Ring:Of(rival)
			local left = told.fled == true or row ~= nil and row.id == told.fight
			local person = cup.people[key]
			if not left then
				person.rings += 1
				person.beats += told.beats
				person.longest = math.max(person.longest, told.beats)
				if told.won then
					person.quickest = math.min(person.quickest, told.beats)
				end
				self:_pay(player, if rival then told.first else told.real and told.beats >= Config.BEATS)
			end
			if told.won and not left and told.beats >= Config.BEATS then
				self:_patch(player, cup.row.law)
			end
			if told.won then
				self:_done(cup, match, key)
			elseif not told.draw and (left or not rival) then
				-- She has gone and the other one still stands there; or folk have won.
				self:_done(cup, match, other)
			elseif told.draw or match.told[other] then
				-- Both laughed: the ring belongs to nobody.
				self:_done(cup, match, nil)
			end
			return true
		end
	end
	return false
end

-- ─── The belt ────────────────────────────────────────────────────────────────────────

function Cups:Show(player: Any)
	local list = {}
	for n in Turns.List do
		if (self._ctx:Section(player).cup.belt or {})[Turns.key(n)] then
			table.insert(list, n)
		end
	end
	if #list > 0 then
		self._ctx:Global().belts[keyOf(player)] = list
		self._ctx:DirtyGlobal("belts", keyOf(player))
	end
end

function Cups:_patch(player: Any, law: any)
	local ctx = self._ctx
	local mine = ctx:Section(player).cup
	mine.belt = mine.belt or {}
	if not law or mine.belt[Turns.key(law)] then
		return
	end
	mine.belt[Turns.key(law)] = Calendar.week(ctx:Now())
	ctx:Dirty(player, "cup")
	self:Show(player)
	local n = #ctx:Global().belts[keyOf(player)]
	ctx.Net:Fire(player, "Patch", { law = law, n = n })
	ctx.Bus:Publish("Patch", player, { law = law, n = n })
	ctx:RequestSave(player)
end

function Cups:_pay(player: Any, real: boolean)
	local ctx = self._ctx
	local mine = ctx:Section(player).cup
	local today = Calendar.day(ctx:Now())
	if mine.day ~= today then
		mine.day, mine.paid = today, 0
	end
	if real and mine.paid < Config.PAID then
		mine.paid += 1
		self._Bag:Add(player, "star", "all", Config.STARS, "cup")
	end
	ctx:Dirty(player, "cup")
end

-- Everybody is the most something. The first who fits takes it; what nobody else is, the last one is as well.
local SASHES = {
	{
		id = "cup",
		most = function(one)
			return one.wins
		end,
	},
	{
		id = "quick",
		most = function(one)
			return if one.quickest < 1e9 then -one.quickest else nil
		end,
	},
	{
		id = "long",
		most = function(one)
			return if one.longest > 0 then one.longest else nil
		end,
	},
	{
		id = "dance",
		most = function(one)
			return if one.beats > 0 then one.beats else nil
		end,
	},
	{
		id = "brave",
		most = function(one)
			return one.rings - one.wins
		end,
	},
}

function Cups:_end(cup: Any)
	local row, ctx = cup.row, self._ctx
	row.phase, row.till = "over", ctx:Exact() + Config.AFTER
	local left = {}
	for _, key in cup.order do
		if there(cup, key) then
			table.insert(left, key)
		end
	end
	for _, sash in SASHES do
		local best, most = nil, -math.huge
		for index, key in left do
			local n = sash.most(cup.people[key])
			if n and n > most then
				best, most = index, n
			end
		end
		if best then
			row.who[table.remove(left, best) :: string].sash = sash.id
		end
	end
	for _, key in left do
		row.who[key].sash = "brave"
	end
	for _, key in cup.order do
		local player = cup.people[key].player
		if player and there(cup, key) then
			local mine = ctx:Section(player).cup
			local id = row.who[key].sash
			mine.sashes[id] = (mine.sashes[id] or 0) + 1
			local today = Calendar.day(ctx:Now())
			if row.cup == 3 and mine.last ~= today then
				mine.small, mine.last = (mine.small or 0) + 1, today
			end
			self._Friends:Remember(player, "cup")
			ctx:Dirty(player, "cup")
			ctx.Bus:Publish("Cup", player, { cup = row.cup, sash = id, wins = row.who[key].wins })
			ctx:RequestSave(player)
			self._in[player] = nil
		end
	end
	self:_show(cup)
end

-- ─── Time, and whoever goes ──────────────────────────────────────────────────────────

function Cups:Gone(player: Any)
	local cup = self._in[player]
	if not cup then
		return
	end
	self._in[player] = nil
	local key = keyOf(player)
	if cup.row.phase == "gather" then
		cup.row.who[key], cup.people[key] = nil, nil
		table.remove(cup.order, table.find(cup.order, key) :: number)
	else
		cup.row.who[key].out = true
		for _, match in cup.matches do
			if not match.done and (match.a == key or match.b == key) then
				self:_done(cup, match, if match.a == key then match.b else match.a)
			end
		end
	end
	self:_show(cup)
end

function Cups:_away(cup: Any)
	for _, person in table.clone(cup.people) do
		local player = person.player
		if
			player
			and self._in[player] == cup
			and not self._Ring:Of(player)
			and not self._Mount:Near(player, cup.row.x, cup.row.z, Config.AWAY)
		then
			self:Gone(player)
		end
	end
end

function Cups:Step(now: number)
	for id, cup in table.clone(self._cups) do
		local row = cup.row
		if row.phase ~= "over" then
			self:_away(cup)
			local players = 0
			for _, person in cup.people do
				if person.player and there(cup, person.key) then
					players += 1
				end
			end
			if players == 0 then
				-- Folk alone go home.
				row.phase, row.till = "over", now
			end
		end
		if row.phase == "gather" and now >= row.till then
			self:_begin(cup)
		elseif row.phase == "play" then
			local open = false
			for _, match in cup.matches do
				if not match.done and now >= row.till then
					self:_done(cup, match, nil)
					if match.fight then
						self._Ring:Stop(match.fight, "cup")
					end
				end
				open = open or not match.done
			end
			if not open then
				if row.round >= row.rounds then
					self:_end(cup)
				else
					row.phase, row.till = "rest", now + Config.REST
					self:_show(cup)
				end
			end
		elseif row.phase == "rest" and now >= row.till then
			self:_round(cup)
		elseif row.phase == "over" and now >= row.till then
			self._cups[id] = nil
			self._ctx:Global().cups[id] = nil
			self:_show(cup)
		end
	end
end

return Cups
