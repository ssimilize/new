--[[
	Rows: from fire to fire (design/wild/NUMBERS.md 21.3). Whoever has won at a fire finds the next team sitting there at once: real teams of
	real players from the shelf, made-up ones while it is empty, and each third one a band stronger. On and on until she loses or gets up.

		local rows = Rows.new(ctx, { Mount, Ring, camps })
		rows:Foe(player, land, size) -> { team, habit?, size, hops } | nil     who sits there for her now; nil = the team of the day
		rows:Won(player, land) -> n, best        rows:Lost(player)              rows:Step()        rows:Gone(player)

	Save (profile.Folk.row)          { now, best }        best = how many hands long her scarf is
	Session (session.Folk.fire)      false | { land, n, team }      who sits at the fire of this land for her alone; n = won in a row
	Global (global.Folk.rows)        { [u<id>] = best }   for whoever draws her scarf

	No stars and no jars here: those are for the first win of a real day (init). So a row is worth nothing to a cheat, only to her.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Camp = require(ReplicatedStorage.Systems.Folk.Camp)
local Config = require(ReplicatedStorage.Systems.Folk.Config).CAMP

type Any = any

local Rows = {}
Rows.__index = Rows

function Rows.new(ctx: Any, others: Any): Any
	ctx:Global().rows = {}
	return setmetatable({
		_ctx = ctx,
		_Mount = others.Mount,
		_Ring = others.Ring,
		_camps = others.camps,
		_next = {}, -- [player] = { land, n, row = Camp.Row }
	}, Rows) :: Any
end

local function keyOf(player: Any): string
	return "u" .. player.UserId
end

function Rows:_mine(player: Any): Any
	local save = self._ctx:Section(player)
	save.row = save.row or { now = 0, best = 0 }
	return save.row
end

-- The scarf, for everybody.
function Rows:Show(player: Any)
	local best = self:_mine(player).best
	if best > 0 then
		self._ctx:Global().rows[keyOf(player)] = best
		self._ctx:DirtyGlobal("rows", keyOf(player))
	end
end

function Rows:_sit(player: Any, one: Any)
	local session = self._ctx:Session(player)
	self._next[player] = one
	session.fire = if one then { land = one.land, n = one.n, team = one.row.team } else false
	self._ctx:DirtySession(player, "fire")
end

function Rows:Foe(player: Any, land: string, size: number): Any
	local one = self._next[player]
	local n = if one and one.land == land then one.n else 0
	-- Whoever comes after this one is fetched while they fight.
	self._camps:Warm(Camp.band_of(land, n + 1))
	if n == 0 then
		return nil
	end
	local up = Camp.up(n)
	return {
		team = one.row.team,
		habit = one.row.habit,
		size = math.min(3, size + up),
		hops = up >= Config.HOPS,
	}
end

function Rows:Won(player: Any, land: string): (number, number)
	local ctx, mine = self._ctx, self:_mine(player)
	local was = self._next[player]
	mine.now = if was and was.land == land then was.n + 1 else 1
	if mine.now > mine.best then
		mine.best = mine.now
		self:Show(player)
	end
	ctx:Dirty(player, "row")
	self:_sit(player, { land = land, n = mine.now, row = self._camps:Next(land, player.UserId, mine.now) })
	return mine.now, mine.best
end

-- Is somebody in a row at this fire?
function Rows:At(land: string): boolean
	for _, one in self._next do
		if one.land == land then
			return true
		end
	end
	return false
end

function Rows:Lost(player: Any)
	local mine = self:_mine(player)
	if mine.now ~= 0 then
		mine.now = 0
		self._ctx:Dirty(player, "row")
	end
	if self._next[player] then
		self:_sit(player, nil)
	end
end

-- Whoever gets up and goes has ended her row.
function Rows:Step()
	for player, one in table.clone(self._next) do
		local _, at = self._camps:At(one.land)
		if not at or not self._Ring:Of(player) and not self._Mount:Near(player, at.x, at.z, Config.GOES) then
			self:Lost(player)
		end
	end
end

function Rows:Gone(player: Any)
	self._next[player] = nil
	self._ctx:Global().rows[keyOf(player)] = nil
	self._ctx:DirtyGlobal("rows", keyOf(player))
end

return Rows
