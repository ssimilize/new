--[[
	Asks: one question at a time (design/wild/NUMBERS.md 21.17). Whatever one player wants from another one, a swap or a play fight,
	comes through here: one picture on her screen, and whoever is waved off or gets no answer has ten minutes of quiet;
	after three waves from the same one it is quiet for the whole day (PEOPLE.md 2).

		local asks = Asks.new(ctx, { Mount, Ring, Home, Hud, deal = fn(player) -> busy })
		asks:May(from, to) -> ok, why         ok = false: not now, and she is told nothing more (a "nobody" in the settings stays her own business)
		asks:Ask(from, to, kind, seconds, more?)       "swap" | "ring" | "ride"; after May
		asks:Of(to) -> { from, kind, till } | nil       asks:Said(from, to, yes)       asks:Wave(to)       asks:Take(from)       asks:Welcome(a, b): they have shaken hands, no quiet between them
		asks:Step(now)        asks:Gone(player)        asks:Part(user, user): one has hidden the other

	Save (profile.Folk.asks)        "all" | "friends" | "none": who may ask me
	Session (session.Folk.asked)    false | { user, kind, till, cup? }

	Nobody is asked by whom she has hidden (or who has hidden her), by a stranger on her first day (friends on Roblox may from the first minute), in a film, a night, a dream, a ring, or with the hammer in her hand.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Folk.Config).ASKS

type Any = any

local Asks = {}
Asks.__index = Asks

local NOT_NOW, SOON = "Not just now.", "You have just asked. Wait a little."

function Asks.new(ctx: Any, others: Any): Any
	return setmetatable({
		_ctx = ctx,
		_Mount = others.Mount,
		_Ring = others.Ring,
		_Home = others.Home,
		_Hud = others.Hud,
		_deal = others.deal,
		_rows = {}, -- [player asked] = { from, kind, till }
		_quiet = {}, -- [user who asked] = { [user] = until when she may not ask her again }
		_waves = {}, -- [user who asked] = { [user] = { day, n } }
		_sweep = 0,
	}, Asks) :: Any
end

function Asks:Of(to: Any): Any
	return self._rows[to]
end

function Asks:_show(to: Any, what: any)
	local session = self._ctx:Session(to)
	if session and session.asked ~= what then
		session.asked = what
		self._ctx:DirtySession(to, "asked")
	end
end

function Asks:May(from: Any, to: Any): (boolean, string?)
	local ctx = self._ctx
	if from == to or not ctx:IsReady(to) then
		return false, NOT_NOW
	end
	local quiet = self._quiet[from.UserId]
	if quiet and (quiet[to.UserId] or 0) > ctx:Exact() then
		return false, SOON
	end
	local waves = self._waves[from.UserId]
	local no = waves and waves[to.UserId]
	if no and no.n >= Config.WAVES and no.day == Calendar.day(ctx:Now()) then
		return false, NOT_NOW
	end
	local save = ctx:Section(to)
	-- On Roblox; asked for only when it matters.
	local function friends(): boolean
		return ctx.Services.Players.IsFriendsWith(from, to.UserId) == true
	end
	if
		self._rows[to]
		or save.since == Calendar.day(ctx:Now()) and not friends() -- the first day is closed for strangers only
		or self._deal(to)
		or self._Hud and self._Hud:Hidden(from, to) -- one of the two does not want to see the other
		or self._Mount:Busy(to)
		or self._Ring:Of(to)
		or self._Home and self._Home.Busy and self._Home:Busy(to)
		or save.asks == "none"
		or save.asks == "friends" and not friends()
	then
		return false, NOT_NOW
	end
	return true
end

-- What was put before her without a question counts as one.
function Asks:Hush(from: Any, to: Any)
	self:_hush(from, to, self._ctx:Exact() + Config.QUIET)
end

-- The two have done something together: both may ask each other again at once.
function Asks:Welcome(a: Any, b: Any)
	self:_hush(a, b, nil)
	self:_hush(b, a, nil)
end

function Asks:_hush(from: Any, to: Any, till: number?)
	local mine = self._quiet[from.UserId] or {}
	self._quiet[from.UserId] = mine
	mine[to.UserId] = till
end

function Asks:Ask(from: Any, to: Any, kind: string, seconds: number, more: Any?)
	local now = self._ctx:Exact()
	self:Take(from) -- one asks one at a time, too
	self._rows[to] = { from = from, kind = kind, till = now + seconds }
	self:_hush(from, to, now + seconds + Config.QUIET) -- until she says yes
	local shown = { user = from.UserId, kind = kind, till = now + seconds }
	for key, value in more or {} do
		shown[key] = value
	end
	self:_show(to, shown)
end

function Asks:_close(to: Any)
	self._rows[to] = nil
	self:_show(to, false)
end

function Asks:Said(from: Any, to: Any, yes: boolean)
	local row = self._rows[to]
	if row and row.from == from then
		self:_close(to)
		self:_hush(from, to, if yes then nil else self._ctx:Exact() + Config.QUIET)
	end
end

function Asks:Wave(to: Any)
	local row = self._rows[to]
	if row then
		local from = row.from
		self:Said(from, to, false)
		local day = Calendar.day(self._ctx:Now())
		local mine = self._waves[from.UserId] or {}
		local was = mine[to.UserId]
		local n = if was and was.day == day then was.n + 1 else 1
		self._waves[from.UserId] = mine
		mine[to.UserId] = { day = day, n = n }
	end
end

-- She takes her question back; the quiet stays, else one could ask on and on.
function Asks:Take(from: Any)
	for to, row in table.clone(self._rows) do
		if row.from == from then
			self:_close(to)
		end
	end
end

function Asks:Step(now: number)
	for to, row in table.clone(self._rows) do
		if row.till < now then
			self:_close(to)
		end
	end
	if now < self._sweep then
		return
	end
	self._sweep = now + 600
	local day = Calendar.day(self._ctx:Now())
	for user, mine in self._quiet do
		for other, till in mine do
			if till < now then
				mine[other] = nil
			end
		end
		if next(mine) == nil then
			self._quiet[user] = nil
		end
	end
	for user, mine in self._waves do
		for other, row in mine do
			if row.day ~= day then
				mine[other] = nil
			end
		end
		if next(mine) == nil then
			self._waves[user] = nil
		end
	end
end

-- One of the two has hidden the other: what waits between them is gone, without a word.
function Asks:Part(a: number, b: number)
	for to, row in table.clone(self._rows) do
		local from = row.from.UserId
		if from == a and to.UserId == b or from == b and to.UserId == a then
			self:_close(to)
		end
	end
end

-- Not her quiet: whoever leaves and comes back has not been forgotten.
function Asks:Gone(player: Any)
	self:Take(player)
	self._rows[player] = nil
end

return Asks
