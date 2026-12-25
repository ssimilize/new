--[[
	Rounds: at sunset the friend Hill of each land goes its round (shared/Round), when somebody is here who has the silver piece "ride" of that
	land. It is there for everybody. This file only says when; where it is everybody works out from that.

		local rounds = Rounds.new(ctx, { Mount, Story, may = fn(land, key, till) -> boolean, ground = fn(x, z), clear = fn(hill, keep) })
		rounds:Step(now)                      once a second
		rounds:On(key, now?) -> boolean       it is on its feet: nobody can wake it
		rounds:Start(land) -> unix            now (scenes, specs)

	Global    rounds = { [land] = unix it got up | false }
	Topics    Round nil, { land, key, at, till }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Round = require(ReplicatedStorage.Systems.Hills.Round)

local Rounds = {}
Rounds.__index = Rounds

function Rounds.new(ctx: any, shelf: any): any
	ctx:Global().rounds = {}
	local self = setmetatable({ ctx = ctx, shelf = shelf, did = {} }, Rounds)
	for _, row in Round.List do
		for name, room in { Head = Round.HEAD, Basket = Round.BASKET } do
			local where = if name == "Head" then Round.head else Round.basket
			shelf.Mount:Frames("round_" .. string.lower(name) .. "_" .. row.land, function(now)
				local at = ctx:Global().rounds[row.land]
				return if at then where(row, at, now, shelf.ground) else nil
			end, room)
		end
	end
	return self
end

function Rounds:On(key: string, now: number?): boolean
	for _, row in Round.List do
		local at = row.key == key and self.ctx:Global().rounds[row.land]
		if at and (now or self.ctx:Exact()) < Round.till(row, at) then
			return true
		end
	end
	return false
end

function Rounds:_set(row: any, at: any)
	self.ctx:Global().rounds[row.land] = at
	self.ctx:DirtyGlobal("rounds", row.land)
end

-- Whoever stands where its cushion is goes up with it, or stays lying on its back when it is gone.
function Rounds:_clear(row: any, at: number, now: number)
	local head = Round.head(row, at, now, self.shelf.ground)
	self.shelf.clear(row.hill, function(x: number, z: number): boolean
		return head ~= nil and (head.X - x) ^ 2 + (head.Z - z) ^ 2 < Round.RIM ^ 2
	end)
end

function Rounds:Start(land: string): number
	local row, at = Round.ById[land], self.ctx:Exact()
	self:_clear(row, at, at)
	self:_set(row, at)
	self.ctx.Bus:Publish("Round", nil, { land = land, key = row.key, at = at, till = Round.till(row, at) })
	return at
end

function Rounds:Step(now: number)
	for _, row in Round.List do
		local at = self.ctx:Global().rounds[row.land]
		if at then
			if now >= Round.till(row, at) then
				self:_clear(row, at, Round.till(row, at) - 0.01)
				self:_set(row, false)
			end
			continue
		end
		local due = Round.due(now)
		if now - due > Round.LATE or self.did[row.land] == due or not Lands.open(row.land) then
			continue
		end
		for _, player in self.ctx:Players() do
			if self.shelf.Story:Sewn(player, row.land, "ride") then
				if self.shelf.may(row.land, row.key, Round.till(row, now)) then
					self.did[row.land] = due
					self:Start(row.land)
				end
				break
			end
		end
	end
end

return Rounds
