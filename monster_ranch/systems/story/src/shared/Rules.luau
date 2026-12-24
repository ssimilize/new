--[[
	Story: pure rules, the same on both sides.

	  Rules.next(seen) -> id | "done"          the first step that has not happened
	  Rules.wishes(seen, most) -> { id }       the next ones: what may pull now
	  Rules.did(seen, id) -> { id }            marks a step and those it covers; what is new, in their order
	  Rules.hearts(twelfths) -> 0..10
	  Rules.add(twelfths, more) -> twelfths     never more than a full land
	  Rules.eye(seen, minutes) -> boolean       the hill under the ranch may open its eye
	  Rules.fits(size, r) -> boolean            a body has room in a footprint of this radius: nine prints, from a lake to a pinhead
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(script.Parent.Config)

local Rules = {}

function Rules.next(seen: { [string]: boolean }): string
	for _, row in Config.STEPS do
		if not seen[row.id] then
			return row.id
		end
	end
	return "done"
end

function Rules.wishes(seen: { [string]: boolean }, most: number): { string }
	local list = {}
	for _, row in Config.STEPS do
		if not seen[row.id] and #list < most then
			table.insert(list, row.id)
		end
	end
	return list
end

function Rules.did(seen: { [string]: boolean }, id: string): { string }
	local row, new = Config.ById[id], {}
	assert(row, "the story has no step " .. id)
	if seen[id] then
		return new
	end
	for _, earlier in row.covers or {} do
		if not seen[earlier] then
			seen[earlier] = true
			table.insert(new, earlier)
		end
	end
	seen[id] = true
	table.insert(new, id)
	return new
end

function Rules.hearts(twelfths: number?): number
	return math.floor((twelfths or 0) / Config.HEART)
end

function Rules.add(twelfths: number?, more: number): number
	return math.clamp((twelfths or 0) + math.max(0, more), 0, Config.MOST)
end

function Rules.eye(seen: { [string]: boolean }, minutes: number): boolean
	for _, id in Config.EYE.needs do
		if not seen[id] then
			return false
		end
	end
	return not seen.eye and minutes >= Config.EYE.minutes
end

function Rules.fits(size: number, r: number): boolean
	return size == 0 or Big.SIZES[size + 1].studs <= 2 * r
end

return Rules
