--[[
	Hunt: she plays hide and seek with everybody in the land (rules: shared/Seek). Only she decides where she looks: to whoever has to laugh, to
	whoever is heard running, and every other time with great care behind the wrong tree.

		local hunt = Hunt.new(shelf)       shelf = { ctx, Bag, Mount, Land, size(player), tell(fact), wave() }
		hunt:Wake(kind) -> boolean         false: she plays already, or has just played
		hunt:Step(dt, folk)                folk = { [player] = { moves = boolean } }: who is in the land
		hunt:Gone(player)

	Global    seek = false | { kind, began, n, x, z, found = { [u<id>] = true } }     n = which look, x z = where its light goes
	Save      seek = { small = day of the world it paid last, week = real day it paid last }
	Facts     giggle { user }     found { user }     sought { users }: who has not been found
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(ReplicatedStorage.Systems.Plush.Config)
local Seek = require(ReplicatedStorage.Systems.Plush.Seek)
local SEEK = Config.SEEK

local Hunt = {}
Hunt.__index = Hunt

function Hunt.new(shelf: any): any
	shelf.ctx:Global().seek = false
	return setmetatable({ shelf = shelf, who = {}, round = nil, over = -math.huge }, Hunt)
end

function Hunt:_hides(): { any }
	local Land = self.shelf.Land
	if not self.hides then
		self.hides = Seek.hides(Land:Rows("plush"), function(row)
			return Land:Place(row).Position.Y - Land:Floor(row.x, row.z)
		end)
	end
	return self.hides
end

function Hunt:_start(kind: string, began: number)
	-- The day it counts for is the one it began on: when everybody is found early, `began` moves back, maybe over the change of day.
	local day = if kind == "week" then Calendar.day(began) else self.shelf.ctx:Now() // Lands.DAY
	self.round = { kind = kind, began = began, day = day }
	self.rng = Rng.new(math.floor(began))
	self.who, self.n, self.waved, self.paid = {}, 0, 0, false
	local ctx = self.shelf.ctx
	ctx:Global().seek =
		{ kind = kind, began = began, n = 0, x = SEEK.face.x + 120, z = SEEK.face.z, found = {} }
	ctx:DirtyGlobal("seek")
end

function Hunt:Wake(kind: string): boolean
	local now = self.shelf.ctx:Exact()
	if self.round or now - self.over < SEEK.rest then
		return false
	end
	self:_start(kind, now)
	return true
end

function Hunt:_place(player: any): (number?, number?)
	local at = self.shelf.Mount:Where(player)
	-- Who is under the quilt or in a mouse hole is not in the game.
	if not at or at.y < -60 then
		return nil, nil
	end
	return at.x - Config.LAND.x, at.z - Config.LAND.z
end

-- Where to look next: a giggle, then by turns whoever is heard most and some tree near somebody.
function Hunt:_choose(folk: any): (number, number)
	local loud, most, all = nil, 0, {}
	for player in folk do
		local me = self.who[player]
		local x, z = self:_place(player)
		if me and x then
			table.insert(all, { x = x, z = z })
			local noise = if me.laughed then 1000 else me.noise
			if noise > most then
				loud, most = { x = x, z = z }, noise
			end
			me.noise, me.laughed = 0, false
		end
	end
	if loud and (most >= 1000 or self.n % 2 == 1) then
		return loud.x, loud.z
	end
	local near = {}
	if #all > 0 then
		local one = all[1 + math.floor(self.rng:Next() * #all)]
		for _, hide in self:_hides() do
			local far = math.sqrt((hide.x - one.x) ^ 2 + (hide.z - one.z) ^ 2)
			if hide.tall > 7 and far > 30 and far < 170 then
				table.insert(near, hide)
			end
		end
	end
	if #near == 0 then
		return SEEK.face.x + 200, SEEK.face.z
	end
	local hide = near[1 + math.floor(self.rng:Next() * #near)]
	return hide.x, hide.z
end

function Hunt:_seek(dt: number, folk: any, into: number)
	local shelf, state = self.shelf, self.shelf.ctx:Global().seek
	local n, light = Seek.look(into)
	for player, one in folk do
		if not self.who[player] then
			self.who[player] = { noise = 0, seen = 0, survived = 0, sit = {} }
		end
		local me = self.who[player]
		local x, z = self:_place(player)
		me.there = x ~= nil
		if one.moves then
			me.noise += dt * (1 + shelf.size(player))
		end
		if x and not me.found and Seek.sit(me.sit, dt, x, z) == "giggle" then
			me.laughed = true
			shelf.tell({ what = "giggle", user = player.UserId })
		end
	end
	if n ~= self.n then
		for _, me in self.who do
			me.seen = 0
			me.survived += if self.n > 0 and me.there and not me.found then 1 else 0
		end
		self.n = n
		state.n = n
		state.x, state.z = self:_choose(folk)
		shelf.ctx:DirtyGlobal("seek")
	end
	local hiding = false
	for player in folk do
		local me = self.who[player]
		hiding = hiding or not me.found
		if me.found or light ~= "lies" or shelf.Mount:Busy(player) then
			continue
		end
		local x, z = self:_place(player)
		local size = shelf.size(player)
		local reach = SEEK.wide + Config.WIDE[size + 1]
		if not x or (x - state.x) ^ 2 + (z - state.z) ^ 2 > reach * reach then
			continue
		end
		local hidden = not folk[player].moves
			and (me.sit.laughs or 0) < 2
			and Seek.passes(size, x, z, self:_hides()) ~= nil
		me.seen = if hidden then 0 else me.seen + dt
		if me.seen >= SEEK.sees then
			me.found = true
			state.found["u" .. player.UserId] = true
			shelf.ctx:DirtyGlobal("seek", "found", "u" .. player.UserId)
			shelf.tell({ what = "found", user = player.UserId })
		end
	end
	if not hiding and next(folk) then
		-- She has everybody: straight to the end of it.
		local _, _, left = Seek.phase(self.round, shelf.ctx:Exact())
		self.round.began -= left
		state.began = self.round.began
		shelf.ctx:DirtyGlobal("seek", "began")
	end
end

function Hunt:_pay(folk: any)
	local shelf, round, users = self.shelf, self.round, {}
	local ctx = shelf.ctx
	for player, me in self.who do
		local save = folk[player] and ctx:Section(player)
		if not save then
			continue
		end
		if not me.found and me.survived > 0 then
			table.insert(users, player.UserId)
		end
		local stars = 0
		if save.seek[round.kind] ~= round.day then
			stars = Seek.stars(round, me.survived, self.n, me.found == true)
			if stars > 0 then
				save.seek[round.kind] = round.day
				ctx:Dirty(player, "seek", round.kind)
				shelf.Bag:Add(player, "star", "all", stars, "seek")
			end
		end
		ctx.Bus:Publish("Sought", player, { kind = round.kind, found = me.found == true, stars = stars })
	end
	shelf.tell({ what = "sought", users = users })
end

function Hunt:Step(dt: number, folk: any)
	local ctx = self.shelf.ctx
	local now = ctx:Exact()
	local weekly = Seek.weekly(now)
	if weekly and self.stamp ~= weekly and not self.round and next(folk) then
		self.stamp = weekly
		self:_start("week", weekly)
	end
	if not self.round then
		return
	end
	local phase, into = Seek.phase(self.round, now)
	if phase == "laugh" then
		if into >= self.waved then
			self.waved = into + SEEK.laugh
			self.shelf.wave()
		end
	elseif phase == "seek" then
		self:_seek(dt, folk, into)
	elseif phase == "over" and not self.paid then
		self.paid = true
		self:_pay(folk)
	elseif phase == "done" then
		self.round, self.over = nil, now
		ctx:Global().seek = false
		ctx:DirtyGlobal("seek")
	end
end

function Hunt:Gone(player: any)
	self.who[player] = nil
end

return Hunt
