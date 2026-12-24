--[[
	Lost: what lies under the dog of Toon Meadows (rows with `lost`). While he sleeps nobody can see, take or grow it: it counts as
	pocketed (state gone). When he gets up it is there, some of it only every fourth week.

		Lost.new(ctx) -> lost      lost:Step(unix)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Things = require(ReplicatedStorage.Systems.Land.Things)

local NEVER = 1e12 -- nothing under him grows again by itself
local FROM, TILL = 2, Dog.DOWN + 7 -- seconds of his walk

local Lost = {}
Lost.__index = Lost

function Lost.new(ctx: any)
	local self = setmetatable({ _ctx = ctx, _shown = nil, _rows = {} }, Lost)
	for _, row in Things.list("toon") do
		if row.lost then
			table.insert(self._rows, row)
		end
	end
	return self
end

function Lost.here(row: any, week: number): boolean
	return row.lost == 0 or (week + row.lost) % 4 == 0
end

function Lost:Step(unix: number)
	local s = Dog.since(unix)
	local shown = s ~= nil and s > FROM and s < TILL
	if shown == self._shown then
		return
	end
	self._shown = shown
	local gone = self._ctx:Global().gone
	local week = Dog.week(unix)
	for _, row in self._rows do
		gone[row.key] = if shown and Lost.here(row, week) then nil else NEVER
		self._ctx:DirtyGlobal("gone", row.key)
	end
end

return Lost
