--[[
	Story: pure rules, the same on both sides.

	  Rules.next(seen) -> id | "done"          the first step that has not happened
	  Rules.wishes(seen, most) -> { id }       the next ones: what may pull now
	  Rules.did(seen, id) -> { id }            marks a step and those it covers; what is new, in their order
	  Rules.eye(seen, minutes) -> boolean       the hill under the ranch may open its eye
	  Rules.full(bits) -> 0..10                 hearts of a land with their fraction, from what is sewn (content/Hearts)
	  Rules.fits(size, r) -> boolean            a body has room in a footprint of this radius: nine prints, from a lake to a pinhead
	  Rules.stand(stands, x, z, size) -> n | nil   on which of these places she stands with the body it wants
	  Rules.drop(n) -> x, z                     where the n-th drop of gold lies on the way from the sneeze to the bridge
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Hearts = require(ReplicatedStorage.Content.Hearts)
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

-- Hearts with what the next one has already: 2.5 = two and a half.
function Rules.full(bits: number?): number
	local twelfths = 0
	for _, row in Hearts.List do
		if Hearts.has(bits or 0, row.id) then
			twelfths += row.twelfths
		end
	end
	return math.min(Hearts.ENOUGH, twelfths / 12)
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

function Rules.stand(stands: { any }, x: number, z: number, size: number): number?
	for i, at in stands do
		if at.size == size and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= at.r * at.r then
			return i
		end
	end
	return nil
end

function Rules.drop(n: number): (number, number)
	local a, b = Config.SNEEZE, Config.BRIDGE
	local k = 0.06 + 0.84 * n / Config.DROPS
	local dx, dz = b.x - a.x, b.z - a.z
	local far = math.sqrt(dx * dx + dz * dz)
	local side = math.sin(k * math.pi * 1.5) * 16 -- a bend, so that one leans into it
	return a.x + dx * k - dz / far * side, a.z + dz * k + dx / far * side
end

return Rules
