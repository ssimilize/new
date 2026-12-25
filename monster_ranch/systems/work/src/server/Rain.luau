--[[
	Rain, server: what comes out of the rain cloud (design/wild/home/WORK.md 2). The rules: shared/Rain, the numbers: Config.RAIN.

	  dew        at the washing line: for a game day every hidden way of the land near her wobbles, for her eyes only
	  cans       at the washing line: the garden works twice as quickly for a game day. With Tasks:Water(player) they fill the footprint
	             pond she stands at instead
	  bathcloud  the great one in her yard: everybody who lies at home has a bath and remembers it, and somebody who hid in the fur
	             comes to visit (Home:Call). Then it is small again and its maker gets up
	  weather    the great one, taken along: where she stands it rains rainbow on that land for ten minutes, for everybody (Clouds:Rain).
	             Not while there is a cloud already. Then it is small again

		local rain = Rain.new(ctx, { great, Friends, Home, Mount, Again = fn(player), Clouds = fn(), Tasks = fn(),
			Have = fn(player, id) -> boolean, Use = fn(player, id) -> boolean })
		rain:Do(player, what) -> ok, news | why          news = { n } | { n, till } | { n, pond }
		rain:Boost(player, place) -> times               for the day's speeds
		rain:Fresh(player, work)      a new great one stands in the yard: day says so
		rain:Come(player)      rain:Step() once a second

	Save      dew = nil | till, cans = nil | till, bathcloud = nil | "fresh" | "laid", weather = the same
	Session   dew = nil | true, cans = nil | true, ponds = nil | true (cans can be poured into a pond)

	The laziest cheats: a drop or can one does not have, twice, watering with nobody in the garden, a bath with nobody at home, weather
	under a cloud that is there already (none is spent), from afar or without the great one.
]]
local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Rain)

local Rain = {}
Rain.__index = Rain

local BATH, WEATHER = "made_bathcloud", "made_weather"

function Rain.new(ctx: any, tools: any): any
	return setmetatable({ ctx = ctx, tools = tools }, Rain)
end

-- One that lasts: in the save until its hour, and in the session so that she sees it.
function Rain:_set(player: any, name: string, till: number?)
	self.ctx:Section(player)[name] = till
	self.ctx:Session(player)[name] = if till then true else nil
	self.ctx:DirtySession(player, name)
end

function Rain:_on(player: any, name: string): boolean
	return Rules.on(self.ctx:Section(player)[name], self.ctx:Exact())
end

function Rain:_dew(player: any): (boolean, any)
	local tools = self.tools
	if not tools.Have(player, "dew") then
		return false, "Not just now."
	elseif not tools.great:atLine(player) then
		return false, "It is too far away."
	elseif self:_on(player, "dew") then
		return false, "You see it already."
	end
	tools.Use(player, "dew")
	local till = self.ctx:Exact() + Config.RAIN.dew.seconds
	self:_set(player, "dew", till)
	return true, { n = 1, till = till }
end

function Rain:_cans(player: any): (boolean, any)
	local tools = self.tools
	if not tools.Have(player, "cans") then
		return false, "Not just now."
	end
	local Tasks = tools.Tasks()
	if Tasks and Tasks.Water and Tasks:Water(player) then
		tools.Use(player, "cans")
		return true, { n = 1, pond = true }
	elseif not tools.great:atLine(player) then
		return false, "It is too far away."
	end
	local row = self.ctx:Section(player).places.garden
	if not row or table.find(tools.Friends:Team(player), row.id) then
		return false, "Nobody is in the garden."
	elseif self:_on(player, "cans") then
		return false, "It is watered already."
	end
	tools.Use(player, "cans")
	local till = self.ctx:Exact() + Config.RAIN.cans.seconds
	self:_set(player, "cans", till)
	tools.Again(player)
	return true, { n = 1, till = till }
end

function Rain:_shrink(player: any, name: string, recipe: string)
	if self.ctx:Section(player)[name] == "laid" and self.tools.great:shrink(player, recipe) then
		self.ctx:Section(player)[name] = nil
		self.ctx:Dirty(player, name)
	end
end

function Rain:_spent(player: any, name: string, recipe: string)
	self.ctx:Section(player)[name] = "laid"
	self.ctx:Dirty(player, name)
	self:_shrink(player, name, recipe)
	self.ctx:RequestSave(player)
end

function Rain:_bathcloud(player: any): (boolean, any)
	local tools = self.tools
	if self.ctx:Section(player).bathcloud ~= "fresh" then
		return false, "Not just now."
	end
	local why = tools.great:near(player, BATH, 2, Config.RAIN.bath.beyond)
	if why then
		return false, why
	end
	local home = Rules.home(tools.Friends:List(player), tools.Friends:Team(player))
	if #home == 0 then
		return false, "Nobody is at home."
	end
	for _, id in home do
		tools.Friends:Remember(player, "bath", id)
	end
	if tools.Home.Call then
		tools.Home:Call(player)
	end
	self:_spent(player, "bathcloud", BATH)
	return true, { n = #home }
end

function Rain:_weather(player: any): (boolean, any)
	local tools = self.tools
	local at = tools.Mount:Where(player)
	local _, piece = tools.Home:Find(player, WEATHER)
	if
		self.ctx:Section(player).weather ~= "fresh"
		or not piece
		or piece.size < 3
		or not at
		or tools.Mount:Busy(player)
	then
		return false, "Not just now."
	end
	local Clouds = tools.Clouds()
	if not Clouds or not Clouds.Rain then
		return false, "Not just now."
	end
	local ok = Clouds:Rain(
		Lands.at(at.x, at.z),
		"rainbow",
		{ player },
		Config.RAIN.weather.seconds,
		{ x = at.x, z = at.z }
	)
	if not ok then
		return false, "There is a cloud up there already."
	end
	self:_spent(player, "weather", WEATHER)
	return true, { n = 1 }
end

function Rain:Do(player: any, what: string): (boolean, any)
	if what == "dew" then
		return self:_dew(player)
	elseif what == "cans" then
		return self:_cans(player)
	elseif what == "bathcloud" then
		return self:_bathcloud(player)
	end
	return self:_weather(player)
end

function Rain:Boost(player: any, place: string): number
	return if place == "garden" and self:_on(player, "cans") then Config.RAIN.cans.times else 1
end

function Rain:Fresh(player: any, work: string)
	if work == "bathcloud" or work == "weather" then
		self.ctx:Section(player)[work] = "fresh"
		self.ctx:Dirty(player, work)
	end
end

function Rain:Come(player: any)
	local save = self.ctx:Section(player)
	for _, name in { "dew", "cans" } do
		self:_set(player, name, if self:_on(player, name) then save[name] else nil)
	end
	local Tasks = self.tools.Tasks()
	self.ctx:Session(player).ponds = if Tasks and Tasks.Water then true else nil
	self.ctx:DirtySession(player, "ponds")
end

function Rain:Step()
	for _, player in self.ctx:Players() do
		local save = self.ctx:Section(player)
		for _, name in { "dew", "cans" } do
			if save[name] and not self:_on(player, name) then
				self:_set(player, name, nil)
				if name == "cans" then
					self.tools.Again(player) -- what the watered hours have made is counted, then it goes as before
				end
			end
		end
		self:_shrink(player, "bathcloud", BATH)
		self:_shrink(player, "weather", WEATHER)
	end
end

return Rain
