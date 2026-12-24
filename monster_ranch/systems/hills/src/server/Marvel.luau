--[[
	Marvel: says when the wonder of a land begins (content/Wonders) and remembers who has seen it.

		local marvel = Marvel.new(ctx, { quiet = fn(from, till), busy = fn() -> unix | nil, Mount, Story })
		marvel:Step(now)                 once a second
		marvel:Free(from, long) -> at    the first moment from then on at which a Hill may wake without falling into it
		marvel:Claim(from, long) -> at   something else that is great (dusk) takes that time: it is kept free of gongs and wonders
		marvel:Joined(player) :Gone(player)

	Global    wonder = false | { land, at, till }      told minutes ahead, so nothing has to be sent when it begins
	Save      wonders = { [land] = Calendar.week in which she saw it last }
	Topics    Wonder nil, { land, at, till }          WonderSeen player, { land, first }
	Gives     the next piece of its clothes (HeroStudio "wonder/<land>"), the silver square "wonder" of the land (Story)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Clock = require(ReplicatedStorage.Systems.Hills.Clock)

local Marvel = {}
Marvel.__index = Marvel

function Marvel.new(ctx: any, shelf: any): any
	ctx:Global().wonder = false
	Wonders.set(false)
	return setmetatable(
		{ ctx = ctx, shelf = shelf, last = -math.huge, came = {}, seen = {}, claims = {} },
		Marvel
	)
end

function Marvel:Joined(player: any)
	self.came[player] = self.ctx:Exact()
end

function Marvel:Gone(player: any)
	self.came[player], self.seen[player] = nil, nil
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
		for _, other in if one then { one, table.unpack(self.claims) } else self.claims do
			if from + long + Clock.QUIET > other.at and from < other.till + Clock.QUIET then
				from, moved = other.till + Clock.QUIET, true
			end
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

function Marvel:_watch(dt: number, one: any)
	local ctx, Mount, week = self.ctx, self.shelf.Mount, Calendar.week(one.at)
	for _, player in ctx:Players() do
		local save, at = ctx:Section(player), Mount:Where(player)
		local land = at and Lands.at(at.x, at.z)
		if save and land == one.land and (save.wonders or {})[one.land] ~= week then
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

function Marvel:Step(now: number)
	local one = self.ctx:Global().wonder
	local dt = math.clamp(now - (self.was or now), 0, 2)
	self.was = now
	if one and now >= one.till then
		self:_set(false)
	elseif one and now >= one.at then
		self:_watch(dt, one)
	elseif not one then
		local land, at = Wonders.plan(now, self.last, self:_lacks(now + Wonders.soon(now)))
		if land then
			-- Whoever is awake goes to sleep first, and the giant at dusk goes home.
			at = math.max(at, (self.shelf.busy() or 0) + Clock.QUIET)
			at = self:Free(at, Wonders.ById[land].long)
			self.last, self.seen = at, {}
			local state = { land = land, at = at, till = at + Wonders.ById[land].long }
			self:_set(state)
			self.shelf.quiet(state)
			self.ctx.Bus:Publish("Wonder", nil, state)
		end
	end
end

return Marvel
