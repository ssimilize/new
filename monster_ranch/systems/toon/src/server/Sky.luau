--[[
	Sky: the top of the beanstalk. The small cloud beside it goes by the weight of who stands on it: kittens rise, a horse stays, a house sinks,
	a hill falls softly. Left alone it waits a while and goes home, up. Whoever stands on the large one opens the flower for the whole land.

	  Sky.new(ctx, size) -> sky      size(player) -> 0..3      sky:Look(now)      sky:Top(player, now) -> { ok, stars }
	Global of Toon      lift = { y, v, at }      bloom = unix until when the flower is open | 0
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Shared = ReplicatedStorage.Systems.Toon
local Config = require(Shared.Config)
local Stalk = require(Shared.Stalk)

local S = Config.STALK
local L = S.lift
local FLIES = { studs = 170 } -- as fast as the longest flight round the stalk
local FOR = 4 -- seconds

local Sky = {}
Sky.__index = Sky

function Sky.new(ctx: any, size: (any) -> number): any
	local self = setmetatable(
		{ ctx = ctx, size = size, alone = 0, Mount = ctx:GetSystem("Mount"), was = {}, on = {} },
		Sky
	)
	local state = ctx:Global()
	state.lift, state.bloom = { y = L.high, v = 0, at = ctx:Exact() }, 0
	ctx.Bus:Subscribe("Big.Sized", function(player, sized)
		-- She has poured herself small on a leaf, perhaps: then her client flies. Under a balloon she has another speed already.
		if
			player
			and sized.key == self.Mount:Lead(player)
			and sized.size < sized.was
			and self.Mount:Near(player, S.x, S.z, 100)
			and not state.floats["u" .. player.UserId]
		then
			self.Mount:Lend(player, FLIES, FOR)
		end
	end)
	return self
end

function Sky:_go(now: number, v: number)
	local state = self.ctx:Global()
	local y = Stalk.lift(state.lift, now)
	if (v > 0 and y >= L.high) or (v < 0 and y <= L.low) then
		v = 0
	end
	if state.lift.v ~= v then
		state.lift = { y = y, v = v, at = now }
		self.ctx:DirtyGlobal("lift")
	end
end

function Sky:Look(now: number)
	local state = self.ctx:Global().lift
	local y = Stalk.lift(state, now)
	local late = 3 + math.abs(state.v) * 0.6 -- where she was when she last said so; standing, it has to be exact: kittens walk under it
	local sizes, on = {}, {}
	for _, player in self.Mount:Within(L.x, L.z, L.wide + 4) do
		local at = self.Mount:Where(player)
		local was = self.on[player]
		-- Who only stands on it says so once in 1.5 seconds: as long as she has said nothing new, she is still on it.
		local silent = at and was and was.x == at.x and was.y == at.y and was.z == at.z
		if at and (silent or math.abs(at.y - y) < late) and not self.Mount:Behind(player) then
			table.insert(sizes, self.size(player))
			on[player] = { x = at.x, y = at.y, z = at.z }
		end
	end
	self.on = on
	if #sizes > 0 then
		self.alone = now
		self:_go(now, Stalk.weigh(sizes))
	elseif now - self.alone < L.waits then
		self:_go(now, 0)
	else
		self:_go(now, L.home)
	end
end

function Sky:Top(player: any, now: number): any
	local at = self.Mount:Where(player)
	if not at or at.y < S.top - 12 or (at.x - S.x) ^ 2 + (at.z - S.z) ^ 2 > (S.wide + 20) ^ 2 then
		return { ok = false, stars = 0 }
	end
	local ctx, stars = self.ctx, 0
	local save, today = ctx:Section(player), Calendar.day(now)
	if save and save.top ~= today then
		save.top = today
		ctx:Dirty(player, "top")
		stars = ctx:GetSystem("Bag"):Add(player, "star", "all", S.stars, "beanstalk")
	end
	ctx:Global().bloom = now + S.blooms
	ctx:DirtyGlobal("bloom")
	ctx.Bus:Publish("Climbed", player, { stars = stars })
	return { ok = true, stars = stars }
end

return Sky
