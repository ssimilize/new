--[[
	Mother, server: who is carried off, and how far she is with the wishes (rules: shared/Mother). The mother beside the hats is one of Wild's; as soon
	as she has somebody she is only a time (global mother), and every client lets her walk by it.

		local mother = Mother.new(shelf)     shelf = { ctx, Mount, Land, Wild | nil, Friends, size(player), tell(fact), has(player, cord), anybody() }
		mother:Meet()                        Wild is there now: it asks for her every five seconds
		mother:Step(dt, folk)                mother:Tend(player)        mother:Gone(player)
	Global    mother = false | { began, who = { user id } }
	Session   nest = false | { n, wish }
	Facts     glad | puzzled | hers { user }
	Topic     Carried { by = "mother" }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plush.Config)
local Rules = require(ReplicatedStorage.Systems.Plush.Mother)
local MOTHER = Config.MOTHER
local WAY = "carriedOff"

local Mother = {}
Mother.__index = Mother

function Mother.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, key = nil, trip = nil, still = {}, spot = 0 }, Mother)
	shelf.ctx:Global().mother = false
	if shelf.Wild then
		self:Meet()
	end
	return self
end

function Mother:Meet()
	self.shelf.Wild:RegisterWay(WAY, function()
		self:_look()
	end)
end

-- Every five seconds: she comes in the morning, goes from hat to hat, and has gone by nine.
function Mother:_look()
	local shelf = self.shelf
	local Wild = shelf.Wild
	local open = Rules.open(shelf.Land:Hour())
	if self.key and not Wild:Get(self.key) then
		self.key = nil
	end
	if self.key and not open then
		Wild:Remove(self.key, "home")
		self.key = nil
	elseif open and not self.key and not self.trip and shelf.anybody() then
		local x, z = Config.at(MOTHER.road[1][1], MOTHER.road[1][2])
		self.key = Wild:Spawn({ line = MOTHER.line, stuff = "plush", size = 2, x = x, z = z, way = WAY })
	elseif self.key and next(self.still) == nil then
		self.spot = self.spot % #MOTHER.hats + 1
		local hat = MOTHER.hats[self.spot]
		local x, z = Config.at(hat[1], hat[2])
		Wild:Tell(self.key, "peek", 3, x, z)
	end
end

function Mother:_may(player: any, one: any): boolean
	local shelf = self.shelf
	return not one.moves
		and shelf.size(player) == 0
		and shelf.Mount:Lead(player) ~= nil
		and not shelf.Mount:Busy(player)
		and not shelf.Mount:Behind(player)
		and not shelf.ctx:Session(player).cord
		and shelf.Friends:Families(player) >= MOTHER.friends
		and shelf.Wild:Ready(player, WAY)
end

function Mother:_wait(dt: number, folk: any)
	local shelf = self.shelf
	local row = shelf.Wild:Get(self.key)
	if not row then
		self.key = nil
		return
	end
	local first = false
	for player, one in folk do
		local at = shelf.Mount:Where(player)
		if at and (at.x - row.x) ^ 2 + (at.z - row.z) ^ 2 < MOTHER.reach ^ 2 and self:_may(player, one) then
			self.still[player] = (self.still[player] or 0) + dt
			shelf.Wild:Face(self.key, at.x, at.z)
			first = first or self.still[player] >= MOTHER.sits
		else
			self.still[player] = nil
		end
	end
	if first then
		self:Take(self.still)
	end
end

-- Off they go: three at most of these players.
function Mother:Take(list: { [any]: any })
	local shelf = self.shelf
	local trip = { began = shelf.ctx:Exact(), who = {}, home = false }
	local users = {}
	for player in list do
		if #users < MOTHER.most and shelf.Mount:Take(player, "nest") then
			shelf.has(player, "nest")
			table.insert(users, player.UserId)
			trip.who[player] = { state = Rules.new(0), fed = false }
		end
	end
	table.clear(self.still)
	if #users == 0 then
		return
	end
	if self.key then
		shelf.Wild:Remove(self.key, "carried")
	end
	self.key, self.trip = nil, trip
	shelf.ctx:Global().mother = { began = trip.began, who = users }
	shelf.ctx:DirtyGlobal("mother")
end

function Mother:_nest(player: any)
	local ctx, me = self.shelf.ctx, self.trip.who[player]
	local session = ctx:Session(player)
	if session then
		session.nest = if me then { n = me.state.n, wish = Rules.wish(me.state) } else false
		ctx:DirtySession(player, "nest")
	end
end

function Mother:_drop(player: any)
	self.trip.who[player] = nil
	self:_nest(player)
end

function Mother:_foot(): number
	local x, z = Config.at(MOTHER.nest.x, MOTHER.nest.z)
	return self.shelf.Land:Floor(x, z)
end

function Mother:_arrive()
	local shelf, nest, n = self.shelf, MOTHER.nest, 0
	self.trip.home = true
	for player in self.trip.who do
		n += 1
		local x, z = Config.at(nest.x + (n - 2) * 5, nest.z + 4)
		shelf.Mount:Put(player, x, self:_foot() + nest.up, z, "nest")
		shelf.Mount:Give(player, "nest")
		shelf.has(player, false)
		self:_nest(player)
	end
end

function Mother:_wishes(dt: number, folk: any)
	local shelf, nest = self.shelf, MOTHER.nest
	local x, z = Config.at(nest.x, nest.z)
	local foot = self:_foot()
	for player, me in table.clone(self.trip.who) do
		local at, one = shelf.Mount:Where(player), folk[player]
		if
			not at
			or not one
			or at.y < foot + nest.up * 0.7
			or (at.x - x) ^ 2 + (at.z - z) ^ 2 > nest.edge ^ 2
		then
			self:_drop(player) -- she has jumped off: nothing is lost, tomorrow there is another morning
			continue
		end
		local what = Rules.step(me.state, dt, { size = shelf.size(player), moves = one.moves, fed = me.fed })
		me.fed = false
		if what == "done" then
			self:_drop(player)
			shelf.tell({ what = "hers", user = player.UserId })
			shelf.Wild:Rest(player, WAY)
			shelf.ctx.Bus:Publish("Carried", player, { by = "mother" })
			shelf.Wild:Give(player, WAY, { line = MOTHER.line, stuff = "plush" }, 0)
		elseif what then
			shelf.tell({ what = what, user = player.UserId })
			if what == "glad" then
				self:_nest(player)
			end
		end
	end
end

function Mother:Step(dt: number, folk: any)
	local trip = self.trip
	if not trip then
		if self.key then
			self:_wait(dt, folk)
		end
		return
	end
	if not trip.home then
		if self.shelf.ctx:Exact() - trip.began < Rules.long() then
			return
		end
		self:_arrive()
	else
		self:_wishes(dt, folk)
		-- Whoever only sits there may stay, but no longer keeps her from all the others.
		if self.shelf.ctx:Exact() - trip.began > MOTHER.longest then
			for player in table.clone(trip.who) do
				self:_drop(player)
			end
		end
	end
	if next(trip.who) == nil then
		self.trip = nil
		self.shelf.ctx:Global().mother = false
		self.shelf.ctx:DirtyGlobal("mother")
	end
end

-- Something to eat for the little one.
function Mother:Tend(player: any): boolean
	local me = self.trip and self.trip.home and self.trip.who[player]
	if me then
		me.fed = true
	end
	return me ~= nil and me ~= false
end

function Mother:Gone(player: any)
	self.still[player] = nil
	if self.trip then
		self.trip.who[player] = nil
	end
end

return Mother
