--[[
	Asks: one question at a time (design/wild/NUMBERS.md 21.17). Whatever one player wants from another one, a swap or a play fight,
	comes through here: one picture on her screen, and whoever is waved off or gets no answer has ten minutes of quiet.

		local asks = Asks.new(ctx, { Mount, Ring, Home, Hud, deal = fn(player) -> busy })
		asks:May(from, to) -> ok, why         ok = false: not now, and she is told nothing more (a "nobody" in the settings stays her own business)
		asks:Ask(from, to, kind, seconds, more?)       "swap" | "ring" | "ride"; after May
		asks:Of(to) -> { from, kind, till } | nil       asks:Said(from, to, yes)       asks:Wave(to)       asks:Take(from)
		asks:Step(now)        asks:Gone(player)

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
		_quiet = {}, -- [player who asked] = { [user] = until when she may not ask her again }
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
	local quiet = self._quiet[from]
	if quiet and (quiet[to.UserId] or 0) > ctx:Exact() then
		return false, SOON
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

function Asks:_hush(from: Any, to: Any, till: number?)
	self._quiet[from] = self._quiet[from] or {}
	self._quiet[from][to.UserId] = till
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
		self:Said(row.from, to, false)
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
end

function Asks:Gone(player: Any)
	self:Take(player)
	self._rows[player] = nil
	-- Not her quiet: whoever leaves and comes back has not been forgotten.
	local mine = self._quiet[player]
	self._quiet[player] = nil
	self._left = self._left or {}
	self._left[player.UserId] = mine
end

function Asks:Back(player: Any)
	if self._left and self._left[player.UserId] then
		self._quiet[player] = self._left[player.UserId]
		self._left[player.UserId] = nil
	end
end

return Asks
