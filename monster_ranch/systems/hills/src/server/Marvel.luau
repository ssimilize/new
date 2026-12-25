--[[
	Marvel: says when the wonder of a land begins (content/Wonders) and remembers who has seen it.

		local marvel = Marvel.new(ctx, { quiet = fn(from, till), busy = fn() -> unix | nil, Mount, Story })
		marvel:Step(now)                 once a second
		marvel:Free(from, long) -> at    the first moment from then on at which a Hill may wake without falling into it
		marvel:Claim(from, long) -> at   something else that is great (dusk) takes that time: it is kept free of gongs and wonders
		marvel:Pull(player, land) -> true, at | false, seconds     she has pulled the cord of the land: its wonder comes for everybody. false = it
		                                 would have to rest longer than Cords.WAIT; then the pull is not used up
		marvel:Joined(player) :Gone(player)

	One after the other: ten minutes of rest behind each, thirty for the same land (shared/Cords). When it is somebody else's turn, a wonder of
	the clock comes afterwards; nobody's is lost.

	Global    wonder = false | { land, at, till, by? }      told minutes ahead, so nothing has to be sent when it begins; by = the user
	          who has pulled it.  flowers = { [land] = n }: so many guests have stayed at the last one that was pulled there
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
	ctx:Global().wonder, ctx:Global().flowers = false, {}
	Wonders.set(false)
	return setmetatable({
		ctx = ctx,
		shelf = shelf,
		last = -math.huge, -- when the last one of the clock began
		over = { till = -math.huge, land = {} }, -- until when the last one of all goes, and the last one of each land
		line = {}, -- { land, at, by? }: decided, not told yet; the first one is the next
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

-- She has stayed in its land for so long: a flower at the cord, and something to eat for whoever has pulled it.
function Marvel:_flower(one: any)
	local ctx = self.ctx
	local flowers = ctx:Global().flowers
	flowers[one.land] = (flowers[one.land] or 0) + 1
	ctx:DirtyGlobal("flowers", one.land)
	local host = ctx:PlayerByUserId(one.by)
	local Bag = ctx:GetSystem("Bag")
	if not host or not Bag then
		return
	end
	local save, today = ctx:Section(host), Calendar.day(ctx:Exact())
	if save.treats.day ~= today then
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

function Marvel:_watch(dt: number, one: any)
	local ctx, Mount, week = self.ctx, self.shelf.Mount, Calendar.week(one.at)
	for _, player in ctx:Players() do
		local save, at = ctx:Section(player), Mount:Where(player)
		local land = at and Lands.at(at.x, at.z)
		if not save or land ~= one.land then
			continue
		end
		if one.by and one.by ~= player.UserId then
			local was = self.stays[player] or 0
			self.stays[player] = was + dt
			if was < Cords.STAYS and was + dt >= Cords.STAYS then
				self:_flower(one)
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

function Marvel:_wait(land: string, at: number, by: number?)
	local till = at + Wonders.ById[land].long
	self.over.till = math.max(self.over.till, till)
	self.over.land[land] = till
	table.insert(self.line, { land = land, at = at, till = till, by = by })
	self.shelf.quiet()
end

function Marvel:_begin(one: any)
	self.seen, self.stays = {}, {}
	local state = { land = one.land, at = one.at, till = one.till, by = one.by }
	if one.by then
		self.ctx:Global().flowers[one.land] = 0
		self.ctx:DirtyGlobal("flowers", one.land)
	end
	self:_set(state)
	self.shelf.quiet(state)
	self.ctx.Bus:Publish("Wonder", nil, state)
end

function Marvel:Pull(player: any, land: string): (boolean, number)
	local now, save = self.ctx:Exact(), self.ctx:Section(player)
	local at = self:_soonest(land, now + Cords.NOTICE)
	if at - now > Cords.WAIT then
		return false, at - now
	end
	save.pulls[land] = Calendar.day(now)
	self.ctx:Dirty(player, "pulls", land)
	self.ctx:RequestSave(player)
	self:_wait(land, at, player.UserId)
	self:Step(now)
	return true, at
end

function Marvel:Step(now: number)
	local one = self.ctx:Global().wonder
	local dt = math.clamp(now - (self.was or now), 0, 2)
	self.was = now
	if one and now >= one.till then
		self:_set(false)
		one = false
	elseif one and now >= one.at then
		self:_watch(dt, one)
	end
	local land, slot = Wonders.plan(now, self.last, self:_lacks(now + Wonders.soon(now)))
	if land then
		local at = self:_soonest(land, slot)
		self.last = math.max(slot, at)
		self:_wait(land, at)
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
		self:_begin(first)
	end
end

return Marvel
