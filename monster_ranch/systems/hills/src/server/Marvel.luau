--[[
	Marvel: says when the wonder of a land begins (content/Wonders) and remembers who has seen it.

		local marvel = Marvel.new(ctx, { quiet = fn(from, till), busy = fn() -> unix | nil, Mount, Story })
		marvel:Step(now)                 once a second
		marvel:Free(from, long) -> at    the first moment from then on at which a Hill may wake without falling into it
		marvel:Claim(from, long) -> at   something else that is great (dusk) takes that time: it is kept free of gongs and wonders
		marvel:Pull(player, land) -> at, sure      her hand is on the cord of the land: its next wonder is hers and that of all who have one there.
		                                 sure = it is told already; else at is the first moment at which the land could
		marvel:Joined(player) :Gone(player)

	One after the other: eleven minutes of rest behind each, thirty for the same land (shared/Cords). When it is somebody else's turn, a wonder of
	the clock comes afterwards; nobody's is lost.

	Global    wonder = false | { land, at, till, by? }      told minutes ahead, so nothing has to be sent when it begins; by = true: its cord
	          has been pulled, or the users whose it is, as soon as it goes
	          hands = { [land] = { user } }: who has a hand on its cord; whoever leaves takes it along and has used up nothing
	          cords = { [land] = unix }: from then on the land has rested enough
	          flowers = { [land] = n }: so many have stayed at the last one that was pulled there
	Save      wonders = { [land] = Calendar.week in which she saw it last }
	          pulls = { [land] = Calendar.day of her last pull }, treats = { day, n }
	Topics    Wonder nil, { land, at, till, by? }          WonderSeen player, { land, first }
	Gives     the next piece of its clothes (HeroStudio "wonder/<land>"), the silver square "wonder" of the land (Story)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Clock = require(ReplicatedStorage.Systems.Hills.Clock)
local Cords = require(ReplicatedStorage.Systems.Hills.Cords)
local Foods = require(ReplicatedStorage.Content.Foods)

local Marvel = {}
Marvel.__index = Marvel

function Marvel.new(ctx: any, shelf: any): any
	local global = ctx:Global()
	global.wonder, global.flowers, global.hands, global.cords = false, {}, {}, {}
	Wonders.set(false)
	return setmetatable({
		ctx = ctx,
		shelf = shelf,
		last = -math.huge, -- when the last one of the clock began
		over = { till = -math.huge, land = {} }, -- until when the last one of all goes, and the last one of each land
		line = {}, -- { land, at, till, by? }: decided, not told yet; the first one is the next
		came = {},
		seen = {},
		stays = {},
		claims = {},
	}, Marvel)
end

function Marvel:Joined(player: any)
	self.came[player] = self.ctx:Exact()
end

function Marvel:Gone(player: any)
	self.came[player], self.seen[player], self.stays[player] = nil, nil, nil
	local hands = self.ctx:Global().hands
	for land, users in hands do
		local n = table.find(users, player.UserId)
		if n then
			hands[land] = table.clone(users)
			table.remove(hands[land], n)
			self.ctx:DirtyGlobal("hands", land)
		end
	end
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

function Marvel:Free(from: number, long: number): number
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
		for _, other in self.claims do
			past(other)
		end
		for _, other in self.line do
			past(other)
		end
	end
	return from
end

function Marvel:Claim(from: number, long: number): number
	local now = self.ctx:Exact()
	for i = #self.claims, 1, -1 do
		if now > self.claims[i].till + Clock.QUIET then
			table.remove(self.claims, i)
		end
	end
	local at = math.max(self:Free(from, long), (self.shelf.busy() or 0) + Clock.QUIET)
	table.insert(self.claims, { at = at, till = at + long })
	self.shelf.quiet()
	return at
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
		if one.by then
			local was = self.stays[player] or 0
			self.stays[player] = was + dt
			if was < Cords.STAYS and was + dt >= Cords.STAYS then
				self:_flower(one, player.UserId)
			end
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

-- When this land may do it, not before `from`: whoever is awake goes to sleep first, and the giant at dusk goes home.
function Marvel:_soonest(land: string, from: number): number
	local at = math.max(from, Cords.soonest(self.ctx:Exact(), land, self.over))
	at = math.max(at, (self.shelf.busy() or 0) + Clock.QUIET)
	return self:Free(at, Wonders.ById[land].long)
end

function Marvel:_wait(land: string, at: number, by: any)
	local till = at + Wonders.ById[land].long
	self.over.till = math.max(self.over.till, till)
	self.over.land[land] = till
	table.insert(self.line, { land = land, at = at, till = till, by = by })
	self.shelf.quiet()
end

function Marvel:_tell(one: any)
	self.seen, self.stays, self.next = {}, {}, nil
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
	if #users == 0 then
		if one.by then
			one.by = nil -- they have all left
			self:_set(one)
		end
		return
	end
	one.by = users
	self:_set(one)
	ctx:Global().hands[one.land], ctx:Global().flowers[one.land] = {}, 0
	ctx:DirtyGlobal("hands", one.land)
	ctx:DirtyGlobal("flowers", one.land)
	for _, user in users do
		local player = ctx:PlayerByUserId(user)
		if player then
			ctx:Section(player).pulls[one.land] = Calendar.day(one.at)
			ctx:Dirty(player, "pulls", one.land)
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
		local next = Cords.first(now, self.ctx:Global().hands, function(id)
			return self:_soonest(id, now + Cords.NOTICE)
		end)
		if next then
			self:_wait(next, now + Cords.NOTICE, true)
		end
	end
	local first = self.line[1]
	if first and not one and first.at - now <= (if first.by then Cords.NOTICE else Wonders.NOTICE) then
		table.remove(self.line, 1)
		-- Somebody has woken since it was decided: after her.
		local at = math.max(first.at, (self.shelf.busy() or 0) + Clock.QUIET)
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
