--[[
	Marvel: says when the wonder of a land begins (content/Wonders) and remembers who has seen it.

		local marvel = Marvel.new(ctx, { quiet = fn(from, till), busy = fn() -> unix | nil, calls = fn() -> unix | nil, Mount, Story })
		                                 busy: until when a Hill is up; calls: the same, also when it has only called yet (the stone trembles)
		marvel:Step(now)                 once a second
		marvel:Free(from, long) -> at    the first moment from then on at which a Hill may wake without falling into it
		marvel:Claim(from, long, who?, how?) -> at       something else that is great (dusk, a train) takes that time: no gong and no wonder falls
		                                 into it. One booking for each name: asking again moves it, long = 0 gives it back
		    how.first = true             she comes before everybody who has not called yet: only what is awake or has called goes before her, all else moves
		                                 behind her in its order. Asked again it is never later, and earlier when somebody has gone home early
		    how.moves = fn(at)           this booking may be moved behind such a one, and is told its new time; without it nobody moves it
		    how.told = seconds           so long before its time it calls: from then on it is not moved any more
		marvel:Near(land, till) -> boolean         a wonder of that land goes, or is decided and begins before then
		marvel:Pull(player, land) -> at, sure      her hand is on the cord of the land: when all hands there light the ten threads its next wonder
		                                 is theirs. sure = it is told already; else at is the first moment at which the land could
		marvel:Lit(player, land) -> bits           the threads she lights (Cords.lit)
		marvel:Sewn(player)              her patch has a new piece
		marvel:Joined(player) :Gone(player)

	One after the other: eleven minutes of rest behind each, thirty for the same land (shared/Cords). When it is somebody else's turn, a wonder of
	the clock comes afterwards; nobody's is lost. Where bookings and wonders follow each other so closely that no gong fits in between, there is
	never more than one of each: so no gong waits longer than for one booking and one wonder, however many ask.

	Global    wonder = false | { land, at, till, by? }      told minutes ahead, so nothing has to be sent when it begins; by = true: its cord
	          has been pulled, or the users whose it is, as soon as it goes
	          hands = { [land] = { user } }: who has a hand on its cord; whoever leaves takes it along and has used up nothing
	          threads = { [land] = bits }: lit by all hands there; reach = { [land] = true }: all who are here could light the ten together
	          could = { [land] = { ["3"] = user } }: a thread that is still dark and somebody here who has its heart
	          cords = { [land] = unix }: from then on the land has rested enough
	          flowers = { [land] = n }: so many have stayed at the last one that was pulled there
	Save      wonders = { [land] = Calendar.week in which she saw it last }
	          pulls = { [land] = Calendar.day of her last pull }, treats = { day, n }
	Topics    Wonder nil, { land, at, till, by? }          WonderSeen player, { land, first }
	Gives     500 stars for the first one of a real day, 150 for each other one (shared/Pay), to whoever had a hand on its cord or was
	          in the land for half of it; the next piece of its clothes (HeroStudio "wonder/<land>"), the silver square "wonder" of the land (Story)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Clock = require(ReplicatedStorage.Systems.Hills.Clock)
local Cords = require(ReplicatedStorage.Systems.Hills.Cords)
local Foods = require(ReplicatedStorage.Content.Foods)
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Pay = require(ReplicatedStorage.Systems.Hills.Pay)

local GAP = Clock.rows[1].long + 2 * Clock.QUIET - 0.1 -- a gong with its quiet fits in between
local BACK = 20 -- seconds between a walk at sunset and the wonder of that land
local BREATH = 20 -- seconds between the end of what was before her and whoever comes first; behind her it is as quiet as always
local LOOKS = 5 -- seconds between two looks at who is here and could light what

local Marvel = {}
Marvel.__index = Marvel

function Marvel.new(ctx: any, shelf: any): any
	local global = ctx:Global()
	global.wonder, global.flowers, global.hands, global.cords = false, {}, {}, {}
	global.threads, global.reach, global.could = {}, {}, {}
	Wonders.set(false)
	return setmetatable({
		ctx = ctx,
		shelf = shelf,
		last = -math.huge, -- when the last one of the clock began
		over = { till = -math.huge, land = {} }, -- until when the last one of all goes, and the last one of each land
		line = {}, -- { land, at, till, by? }: decided, not told yet; the first one is the next
		came = {},
		sewn = {}, -- [player] = { [land] = bits of her patch }
		seen = {},
		stays = {},
		paid = {}, -- [user] = true: has had the stars of this wonder
		claims = {} :: { [string]: any }, -- [name] = { at, till, kind }
	}, Marvel)
end

function Marvel:Joined(player: any)
	self.came[player] = self.ctx:Exact()
end

function Marvel:Gone(player: any)
	self.came[player], self.seen[player], self.stays[player], self.sewn[player] = nil, nil, nil, nil
	local hands = self.ctx:Global().hands
	for land, users in hands do
		local n = table.find(users, player.UserId)
		if n then
			hands[land] = table.clone(users)
			table.remove(hands[land], n)
			self.ctx:DirtyGlobal("hands", land)
			self:_threads(land)
		end
	end
end

function Marvel:_sewn(player: any, land: string): number
	local all = self.sewn[player]
	if not all then
		all = {}
		self.sewn[player] = all
	end
	if not all[land] then
		local sewn = 0
		for _, piece in Hearts.List do
			if self.shelf.Story:Sewn(player, land, piece.id) then
				sewn = Hearts.sew(sewn, piece.id)
			end
		end
		all[land] = sewn
	end
	return all[land]
end

function Marvel:Lit(player: any, land: string): number
	return Cords.lit(self:_sewn(player, land))
end

function Marvel:Sewn(player: any)
	self.sewn[player] = nil
	self.looked = nil
end

local function put(ctx: any, name: string, land: string, value: any)
	local all = ctx:Global()[name]
	if all[land] ~= value then
		all[land] = value
		ctx:DirtyGlobal(name, land)
	end
end

-- What the hands on the cord of a land light together, and who here could light one that is still dark. Their patches are laid on top of each
-- other first, each piece counts once, and then it is asked. A hand needs one whole heart of that land.
function Marvel:_threads(land: string)
	local ctx = self.ctx
	local users, there, all, brings = ctx:Global().hands[land] or {}, 0, 0, {}
	local others = {}
	for _, player in ctx:Players() do
		local hers = if self.came[player] and self:Lit(player, land) ~= 0 then self:_sewn(player, land) else 0
		all = bit32.bor(all, hers)
		if table.find(users, player.UserId) then
			there = bit32.bor(there, hers)
		elseif hers ~= 0 then
			table.insert(others, { user = player.UserId, sewn = hers })
		end
	end
	local bits = Cords.lit(there)
	put(ctx, "threads", land, bits)
	put(ctx, "reach", land, Cords.lit(all) == Cords.ALL)
	if users[1] and bits ~= Cords.ALL then
		for _, other in others do
			local with = Cords.lit(bit32.bor(there, other.sewn))
			for n = 1, #Cords.KINDS do
				if not Cords.has(bits, n) and Cords.has(with, n) and not brings[tostring(n)] then
					brings[tostring(n)] = other.user
				end
			end
		end
	end
	local was, same = ctx:Global().could[land] or {}, true
	for n = 1, #Cords.KINDS do
		same = same and was[tostring(n)] == brings[tostring(n)]
	end
	if not same then
		put(ctx, "could", land, brings)
	end
end

function Marvel:_full(land: string): boolean
	local global = self.ctx:Global()
	return global.threads[land] == Cords.ALL and #(global.hands[land] or {}) > 0
end

function Marvel:_lacks(at: number): { [string]: number }
	local lacks, week = {}, Calendar.week(at)
	for _, player in self.ctx:Players() do
		if at - (self.came[player] or at) >= Wonders.PLAYED then
			local wonders = self.ctx:Section(player).wonders or {}
			for _, land in Wonders.of(Calendar.day(at)) do
				if wonders[land] ~= week then
					lacks[land] = (lacks[land] or 0) + 1
				end
			end
		end
	end
	return lacks
end

function Marvel:_set(state: any)
	self.ctx:Global().wonder = state
	self.ctx:DirtyGlobal("wonder")
	Wonders.set(state)
end

function Marvel:Free(from: number, long: number, who: string?): number
	local one = self.ctx:Global().wonder
	local moved = true
	while moved do
		moved = false
		local function past(other: any)
			if from + long + Clock.QUIET > other.at and from < other.till + Clock.QUIET then
				from, moved = other.till + Clock.QUIET, true
			end
		end
		if one then
			past(one)
		end
		for name, other in self.claims do
			if name ~= who then
				past(other)
			end
		end
		for _, other in self.line do
			past(other)
		end
	end
	return from
end

-- Free time for one more booking or wonder. What lies so close together that no gong fits in between may be one booking and one wonder at most.
function Marvel:_place(kind: string, from: number, long: number, who: string?): number
	local all = {}
	for name, one in self.claims do
		if name ~= who then
			table.insert(all, { at = one.at, till = one.till, kind = "claim" })
		end
	end
	for _, one in self.line do
		table.insert(all, { at = one.at, till = one.till, kind = "wonder" })
	end
	local told = self.ctx:Global().wonder
	if told then
		table.insert(all, { at = told.at, till = told.till, kind = "wonder" })
	end
	while true do
		local at = self:Free(from, long, who)
		local lo, hi, near, n = at, at + long, {}, { claim = 0, wonder = 0 }
		n[kind] = 1
		local grown = true
		while grown do
			grown = false
			for _, one in all do
				if not near[one] and one.at < hi + GAP and one.till > lo - GAP then
					near[one], grown = true, true
					lo, hi = math.min(lo, one.at), math.max(hi, one.till)
					n[one.kind] += 1
				end
			end
		end
		if n.claim <= 1 and n.wonder <= 1 then
			return at
		end
		-- Behind the next one that lies after it; when there is none, a gong comes first.
		from = math.huge
		for one in near do
			if one.at >= at then
				from = math.min(from, one.till + Clock.QUIET)
			end
		end
		if from == math.huge then
			from = at + 60
		end
	end
end

-- What is awake or has called keeps its time: a wonder that is told, a Hill, a booking that nobody may move or that has been heard already.
function Marvel:_fixed(one: any): boolean
	return one.moves == nil or self.ctx:Exact() >= one.at - (one.told or 0) - 2
end

-- Hers is the first free time between those; whatever lies there and has not called moves behind her, one after the other.
function Marvel:_first(from: number, long: number, name: string): number
	local stays, goes = {}, {}
	for id, one in self.claims do
		if self:_fixed(one) then
			table.insert(stays, one)
		else
			table.insert(goes, { at = one.at, long = one.till - one.at, id = id, one = one })
		end
	end
	for id in self.claims do
		if not self:_fixed(self.claims[id]) then
			self.claims[id] = nil
		end
	end
	for _, one in self.line do
		table.insert(goes, { at = one.at, long = one.till - one.at, one = one })
	end
	table.clear(self.line)
	local told = self.ctx:Global().wonder
	if told then
		table.insert(stays, told)
	end
	local at = math.max(from, (self.shelf.calls and self.shelf.calls() or self.shelf.busy() or 0) + BREATH)
	local moved = true
	while moved do
		moved = false
		for _, one in stays do
			if at + long + Clock.QUIET > one.at and at < one.till + BREATH then
				at, moved = one.till + BREATH, true
			end
		end
	end
	self.claims[name] = { at = at, till = at + long }
	table.sort(goes, function(a, b)
		return a.at < b.at
	end)
	for _, go in goes do
		local one = go.one
		one.at = self:_place(if go.id then "claim" else "wonder", go.at, go.long)
		one.till = one.at + go.long
		if go.id then
			self.claims[go.id] = one
		else
			table.insert(self.line, one)
			self.over.till = math.max(self.over.till, one.till)
			self.over.land[one.land] = one.till
		end
	end
	table.sort(self.line, function(a, b)
		return a.at < b.at
	end)
	for _, go in goes do
		if go.id and go.one.at ~= go.at then
			go.one.moves(go.one.at)
		end
	end
	return at
end

function Marvel:Claim(from: number, long: number, who: string?, how: any?): number
	local now, name = self.ctx:Exact(), who or "somebody"
	local mine = self.claims[name]
	if how and how.first and mine and mine.at >= now then
		from = math.min(from, mine.at) -- she may ask every few seconds: that alone makes it no later
	end
	for id, one in self.claims do
		if now > one.till + Clock.QUIET or id == name then
			self.claims[id] = nil
		end
	end
	local at = from
	if long > 0 and how and how.first then
		at = self:_first(from, long, name)
	elseif long > 0 then
		at = self:_place("claim", math.max(from, (self.shelf.busy() or 0) + Clock.QUIET), long, name)
		self.claims[name] = { at = at, till = at + long, moves = how and how.moves, told = how and how.told }
	end
	self.shelf.quiet()
	return at
end

function Marvel:Near(land: string, till: number): boolean
	local one = self.ctx:Global().wonder
	if one and one.land == land then
		return true
	end
	for _, other in self.line do
		if other.land == land and other.at < till + Clock.QUIET then
			return true
		end
	end
	return false
end

-- Somebody has stayed in its land for so long: a flower at the cord, and something to eat for each who has pulled it. who = nil: from the folk.
function Marvel:_flower(one: any, who: number?)
	local ctx = self.ctx
	local flowers = ctx:Global().flowers
	flowers[one.land] = (flowers[one.land] or 0) + 1
	ctx:DirtyGlobal("flowers", one.land)
	local Bag, today = ctx:GetSystem("Bag"), Calendar.day(ctx:Exact())
	for _, user in one.by do
		local host = user ~= who and ctx:PlayerByUserId(user)
		local save = host and ctx:Section(host)
		if not save or not Bag then
			continue
		elseif save.treats.day ~= today then
			save.treats = { day = today, n = 0 }
		end
		if save.treats.n < Cords.TREATS then
			save.treats.n += 1
			ctx:Dirty(host, "treats")
			local foods = {}
			for _, food in Foods.List do
				if food.world == one.land then
					table.insert(foods, food.id)
				end
			end
			Bag:Add(host, "treat", foods[save.treats.n % #foods + 1], 1, "cord")
		end
	end
end

-- Stars for whoever had a hand on the cord, or has been there for half of it: once for each wonder.
function Marvel:_pay(player: any, one: any)
	if self.paid[player.UserId] then
		return
	end
	self.paid[player.UserId] = true
	local ctx = self.ctx
	local Bag, save = ctx:GetSystem("Bag"), ctx:Section(player)
	local stars = Pay.take("wonder", save.paid, Calendar.day(one.at))
	ctx:Dirty(player, "paid")
	if Bag then
		Bag:Add(player, "star", "all", stars, "wonder")
	end
end

-- Where few people are the folk come, too: one after the other, until there are as many flowers as five would have left.
function Marvel:_folk(now: number, one: any)
	local people = #self.ctx:Players() - 1
	local has = self.ctx:Global().flowers[one.land] or 0
	if people < Cords.FOLK and has < Cords.FOLK and now >= (self.next or one.at + Cords.STAYS + 6) then
		self.next = now + 5
		self:_flower(one)
	end
end

function Marvel:_watch(dt: number, one: any)
	local ctx, Mount, week = self.ctx, self.shelf.Mount, Calendar.week(one.at)
	for _, player in ctx:Players() do
		local save, at = ctx:Section(player), Mount:Where(player)
		local land = at and Lands.at(at.x, at.z)
		if not save or land ~= one.land then
			continue
		end
		local was = self.stays[player] or 0
		self.stays[player] = was + dt
		if one.by and was < Cords.STAYS and was + dt >= Cords.STAYS then
			self:_flower(one, player.UserId)
		end
		if was + dt >= (one.till - one.at) / 2 then
			self:_pay(player, one)
		end
		if (save.wonders or {})[one.land] ~= week then
			local been = (self.seen[player] or 0) + dt
			self.seen[player] = been
			if been >= Wonders.SEEN then
				save.wonders = save.wonders or {}
				local first = save.wonders[one.land] == nil
				save.wonders[one.land] = week
				ctx:Dirty(player, "wonders")
				local Studio = ctx:GetSystem("HeroStudio")
				if Studio then
					Studio:Earn(player, "wonder/" .. one.land)
				end
				self.shelf.Story:Sew(player, one.land, "wonder")
				ctx:RequestSave(player)
				ctx.Bus:Publish("WonderSeen", player, { land = one.land, first = first })
			end
		end
	end
end

-- When this land may do it, not before `from`: whoever is awake goes to sleep first, the giant at dusk goes home, and its own Hill comes back
-- from its walk.
function Marvel:_soonest(land: string, from: number): number
	local at = math.max(from, Cords.soonest(self.ctx:Exact(), land, self.over))
	at = math.max(at, (self.shelf.busy() or 0) + Clock.QUIET, (self.shelf.walks(land) or 0) + BACK)
	return self:_place("wonder", at, Wonders.ById[land].long)
end

function Marvel:_wait(land: string, at: number, by: any)
	local till = at + Wonders.ById[land].long
	self.over.till = math.max(self.over.till, till)
	self.over.land[land] = till
	table.insert(self.line, { land = land, at = at, till = till, by = by })
	self.shelf.quiet()
end

function Marvel:_tell(one: any)
	self.seen, self.stays, self.paid, self.next = {}, {}, {}, nil
	local state = { land = one.land, at = one.at, till = one.till, by = one.by }
	self:_set(state)
	self.shelf.quiet()
	self:_rests()
	self.ctx.Bus:Publish("Wonder", nil, state)
end

-- From when on each land could do it again: what its tassel says.
function Marvel:_rests()
	local ctx = self.ctx
	for _, row in Cords.List do
		local at = Cords.soonest(ctx:Exact(), row.land, self.over) - Cords.NOTICE
		if math.abs(at - (ctx:Global().cords[row.land] or 0)) > 2 then
			ctx:Global().cords[row.land] = at
			ctx:DirtyGlobal("cords", row.land)
		end
	end
end

-- It goes: now it is the wonder of all who have a hand on its cord, and their pull of the day.
function Marvel:_goes(one: any)
	local ctx = self.ctx
	local users = ctx:Global().hands[one.land] or {}
	if not self:_full(one.land) then
		if one.by then
			one.by = nil -- one of them has left, and with her a thread that nobody else has; the others keep their hands there
			self:_set(one)
		end
		return
	end
	one.by = users
	self:_set(one)
	ctx:Global().hands[one.land], ctx:Global().flowers[one.land] = {}, 0
	ctx:DirtyGlobal("hands", one.land)
	ctx:DirtyGlobal("flowers", one.land)
	self:_threads(one.land)
	for _, user in users do
		local player = ctx:PlayerByUserId(user)
		if player then
			ctx:Section(player).pulls[one.land] = Calendar.day(one.at)
			ctx:Dirty(player, "pulls", one.land)
			self:_pay(player, one)
			ctx:RequestSave(player)
		end
	end
end

function Marvel:Pull(player: any, land: string): (number, boolean)
	local ctx = self.ctx
	local hands, now = ctx:Global().hands, ctx:Exact()
	local users = hands[land] or {}
	if not table.find(users, player.UserId) then
		hands[land] = table.clone(users)
		table.insert(hands[land], player.UserId)
		ctx:DirtyGlobal("hands", land)
	end
	self:_threads(land)
	self:Step(now)
	local one = ctx:Global().wonder
	if one and one.land == land and now < one.at then
		return one.at, true
	end
	return self:_soonest(land, now + Cords.NOTICE), false
end

function Marvel:Step(now: number)
	local one = self.ctx:Global().wonder
	local dt = math.clamp(now - (self.was or now), 0, 2)
	self.was = now
	if now >= (self.looked or 0) then
		self.looked = now + LOOKS
		for _, row in Cords.List do
			self:_threads(row.land)
		end
	end
	if one and now >= one.till then
		self:_set(false)
		one = false
	elseif one and now >= one.at then
		if self.went ~= one.at then
			self.went = one.at
			self:_goes(one)
		end
		self:_watch(dt, one)
		if one.by then
			self:_folk(now, one)
		end
	end
	local land, slot = Wonders.plan(now, self.last, self:_lacks(now + Wonders.soon(now)))
	if land then
		local at = self:_soonest(land, slot)
		self.last = math.max(slot, at)
		self:_wait(land, at)
	end
	if not one and not self.line[1] then
		local hands = {}
		for id, users in self.ctx:Global().hands do
			hands[id] = if self:_full(id) then users else nil
		end
		local next = Cords.first(now, hands, function(id)
			return self:_soonest(id, now + Cords.NOTICE)
		end)
		if next then
			self:_wait(next, self:_soonest(next, now + Cords.NOTICE), true)
		end
	end
	local first = self.line[1]
	if first and not one and first.at - now <= (if first.by then Cords.NOTICE else Wonders.NOTICE) then
		table.remove(self.line, 1)
		-- Somebody has woken since it was decided: after her, and not into what lies behind her.
		local at = math.max(
			first.at,
			(self.shelf.busy() or 0) + Clock.QUIET,
			(self.shelf.walks(first.land) or 0) + BACK
		)
		if at > first.at then
			at = self:_place("wonder", at, first.till - first.at)
		end
		if at > first.at then
			first.till += at - first.at
			first.at = at
			self.over.till = math.max(self.over.till, first.till)
			self.over.land[first.land] = first.till
		end
		self:_tell(first)
	end
end

return Marvel
