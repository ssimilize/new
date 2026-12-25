--[[
	Camps: the shelf on which whoever leaves puts her three, and the nine fires for which one of them is taken every day.

		local camps = Camps.new(ctx, { Ring, Friends, Big, Land, sits = fn(land, at) -> boolean })
		camps:Step(now)            at 05:00 UTC the next ones sit down; a fire at which somebody still sits stays until they have gone
		camps:Leave(player)        she goes: her three stay out here
		camps:At(land) -> row, global.Folk.camps[land] | nil
		camps:Noses(x, z, reach)   for Mount: the first of the three can be touched with the nose
		camps:Warm(band)           fetches some teams of this strength, for whoever is about to win
		camps:Next(land, user, n) -> row        the n-th team in a row for her: from what was fetched, else made up

	The shelf (ctx.Services.Shelf) is one record for each strength and shard: { rows = { Camp.Row } }, the newest LONG of them. Which team
	sits in a land today is one more record a land, { day, row }: whoever comes first chooses, so all servers show the same. No store, no
	matter: then somebody made up sits there. Nothing in a row says whose it is.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Camp = require(ReplicatedStorage.Systems.Folk.Camp)
local Config = require(ReplicatedStorage.Systems.Folk.Config).CAMP

type Any = any

local Camps = {}
Camps.__index = Camps

function Camps.new(ctx: Any, others: Any): Any
	ctx:Global().camps = {}
	return setmetatable({
		_ctx = ctx,
		_Ring = others.Ring,
		_Friends = others.Friends,
		_Big = others.Big,
		_Land = others.Land,
		_sits = others.sits,
		_day = nil,
		_days = {}, -- [land] = the day of the fire that burns there
		_rows = {},
		_shelves = {}, -- [band] = { rows, till }
	}, Camps) :: Any
end

local function shelf(band: number, shard: number): string
	return "camps_" .. band .. "_" .. shard
end

-- Flat, dry, and no tree in it. A land that has nothing better gives its first place.
function Camps:_place(land: string, day: number): Any
	local Land, list = self._Land, Camp.places(land, day)
	for _, at in list do
		local y = Land:Height(at.x, at.z)
		local good = y > 1
		for step = 0, 3 do
			local a = step * math.pi / 2
			local there = Land:Height(at.x + math.cos(a) * Config.ROOM, at.z + math.sin(a) * Config.ROOM)
			good = good and math.abs(there - y) < Config.STEEP
		end
		if good and #Land:Things(at.x, at.z, Config.ROOM) == 0 then
			return at
		end
	end
	return list[1]
end

function Camps:_sit(land: string, day: number, at: Any, row: Any)
	local ctx = self._ctx
	self._rows[land] = row
	ctx:Global().camps[land] = {
		x = at.x,
		z = at.z,
		turn = at.turn,
		day = day,
		coat = Camp.coat(land, day),
		team = row.team,
	}
	ctx:DirtyGlobal("camps", land)
end

-- Who sits here today: whoever another server has chosen, else one from the shelf, chosen now for all.
function Camps:_fetch(land: string, day: number): Any
	local Shelf = self._ctx.Services.Shelf
	local key = "camp_" .. land
	local ok, today = Shelf.Get(key)
	if not ok then
		return nil
	elseif today and today.day >= day then -- or the clock of this server is behind
		return Camp.good(today.row)
	end
	local seed = Rng.hash(land .. "|" .. day)
	local _, list = Shelf.Get(shelf(Camp.of(land), seed % Config.SHARDS))
	local rows = list and list.rows or {}
	local row = #rows > 0 and Camp.good(rows[seed // 64 % #rows + 1]) or nil
	if not row then
		return nil
	end
	local _, chosen = Shelf.Update(key, function(now)
		return if now and now.day >= day then now else { day = day, row = row }
	end)
	return chosen and Camp.good(chosen.row) or row
end

function Camps:Step(now: number)
	local day = Calendar.day(now)
	self._day = day
	local places = {}
	for _, land in Lands.List do
		local was = self._ctx:Global().camps[land.id]
		if self._days[land.id] == day or was and self._sits(land.id, was) then
			continue
		end
		self._days[land.id] = day
		local at = if Lands.open(land.id) then self:_place(land.id, day) else nil
		if at then
			places[land.id] = at
			self:_sit(land.id, day, at, Camp.made(land.id, day))
		end
	end
	if next(places) == nil then
		return
	end
	self._ctx.Services.Spawn(function()
		for land, at in places do
			local row = self:_fetch(land, day)
			if self._days[land] ~= day then
				return
			elseif row then
				self:_sit(land, day, at, row)
			end
		end
	end)
end

-- Whose noses can be touched here (Mount:RegisterNoses, NUMBERS 21.13): the first one at the fire, so an empty server has it as well.
function Camps:Noses(x: number, z: number, reach: number): { Any }
	local list = {}
	for land, camp in self._ctx:Global().camps do
		local sx, sz = Camp.seat(camp, 1)
		if (sx - x) ^ 2 + (sz - z) ^ 2 < reach * reach then
			table.insert(list, { id = "camp_" .. land, x = sx, z = sz, tall = Config.BODY })
		end
	end
	return list
end

function Camps:At(land: string): (Any, Any)
	return self._rows[land], self._ctx:Global().camps[land]
end

function Camps:Warm(band: number)
	local now = self._ctx:Now()
	local known = self._shelves[band]
	if known and known.till > now then
		return
	end
	self._shelves[band] = { rows = known and known.rows or {}, till = now + Config.FRESH }
	local shard = self._ctx.Rng:Int(0, Config.SHARDS - 1)
	self._ctx.Services.Spawn(function()
		local ok, list = self._ctx.Services.Shelf.Get(shelf(band, shard))
		if ok and list and list.rows and #list.rows > 0 then
			self._shelves[band].rows = list.rows
		end
	end)
end

function Camps:Next(land: string, user: number, n: number): Any
	local known = self._shelves[Camp.band_of(land, n)]
	local rows = known and known.rows or {}
	local seed = Rng.hash(user .. "|" .. (self._day or 0) .. "|" .. n)
	return #rows > 0 and Camp.good(rows[seed % #rows + 1])
		or Camp.made(land, self._day or 0, user .. "|" .. n)
end

function Camps:Leave(player: Any)
	local Friends = self._Friends
	local team = {}
	for index, id in Friends:Team(player) do
		local monster = Friends:Get(player, id)
		if monster then
			team[index] = { line = monster.line, stuff = monster.stuff, coat = monster.coat }
		end
	end
	local row = Camp.row(team, self._Ring:Habit(player))
	if not row then
		return
	end
	local key = shelf(
		Camp.band(self._Big:Pool(player)),
		Rng.hash(player.UserId .. "|" .. (self._day or 0)) % Config.SHARDS
	)
	local Services = self._ctx.Services
	Services.Spawn(function()
		Services.Shelf.Update(key, function(now)
			local rows = now and now.rows or {}
			table.insert(rows, row)
			while #rows > Config.LONG do
				table.remove(rows, 1)
			end
			return { rows = rows }
		end)
	end)
end

return Camps
