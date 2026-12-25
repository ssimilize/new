--[[
	Story: pure rules, the same on both sides.

	  Rules.next(seen) -> id | "done"          the first step that has not happened
	  Rules.wishes(seen, most) -> { id }       the next ones: what may pull now
	  Rules.did(seen, id) -> { id }            marks a step and those it covers; what is new, in their order
	  Rules.eye(seen, minutes) -> boolean       the hill under the ranch may open its eye
	  Rules.gong(seen, minutes, under) -> boolean      it is time for a Hill: she has helped none yet, or was not under one (under)
	  Rules.hour(minutes) -> 0..24              what time of day it is in the first evening of a player, after so many minutes of play
	  Rules.full(bits) -> 0..10                 hearts of a land with their fraction, from what is sewn (content/Hearts)
	  Rules.fits(size, r) -> boolean            a body has room in a footprint of this radius: nine prints, from a lake to a pinhead
	  Rules.stand(stands, x, z, size) -> n | nil   on which of these places she stands with the body it wants
	  Rules.passes(a, b, p, r) -> boolean       on the way from a to b she comes this near to p; all are { x, z }
	  Rules.sweep(ring, a, b, marks) -> new     the cells of a ring { x, z, from, to, cells } she rides over from a to b; cell 1 lies west,
	                                            then south, east, north
	  Rules.seam(a, b) -> n | nil               the stitch from post a to post b of six: a star has only those that leave out one post
	  Rules.loose(tear, caught) -> { x, z, r }  where the loose end of the red thread lies: at the tear where she was caught, or before the next
	  Rules.needed(enough, land) -> 6..10       hearts of this land until its Hill may be called; enough = { [land] = what it took }
	  Rules.drop(n) -> x, z, up                     where the n-th drop of gold lies on the way from the sneeze to the bridge
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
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

-- Morning when she comes over the hill, golden when the gong sounds, the first night when she walks home and the hill opens its eye.
-- From then on it goes half as fast as the world's own day, so that the two meet.
local HOURS = { { 0, 9 }, { 12, 12.5 }, { 24, 16.5 }, { 30, 18 }, { 38, 19.4 }, { 44, 21 } }
Rules.NIGHT = HOURS[#HOURS][1]
function Rules.hour(minutes: number): number
	for i = 2, #HOURS do
		local a, b = HOURS[i - 1], HOURS[i]
		if minutes < b[1] then
			return a[2] + (b[2] - a[2]) * math.max(0, minutes - a[1]) / (b[1] - a[1])
		end
	end
	return (HOURS[#HOURS][2] + (minutes - Rules.NIGHT) * 60 / Lands.DAY * 12) % 24
end

function Rules.eye(seen: { [string]: boolean }, minutes: number): boolean
	for _, id in Config.EYE.needs do
		if not seen[id] then
			return false
		end
	end
	return not seen.eye and minutes >= Config.EYE.minutes
end

function Rules.gong(seen: { [string]: boolean }, minutes: number, under: boolean?): boolean
	return not (seen.hill and under) and seen[Config.GONG.after] == true and minutes >= Config.GONG.minutes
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

function Rules.passes(a: any, b: any, p: any, r: number): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local long = dx * dx + dz * dz
	local k = if long > 0 then math.clamp(((p.x - a.x) * dx + (p.z - a.z) * dz) / long, 0, 1) else 0
	return (a.x + dx * k - p.x) ^ 2 + (a.z + dz * k - p.z) ^ 2 <= r * r
end

function Rules.sweep(ring: any, a: any, b: any, marks: { [number]: boolean }): boolean
	local new = false
	for i = 0, 10 do
		local x, z = a.x + (b.x - a.x) * i / 10 - ring.x, a.z + (b.z - a.z) * i / 10 - ring.z
		local far = math.sqrt(x * x + z * z)
		if far >= ring.from and far <= ring.to then
			local cell = math.floor(math.atan2(z, -x) / (2 * math.pi) * ring.cells + 0.5) % ring.cells + 1
			new = new or not marks[cell]
			marks[cell] = true
		end
	end
	return new
end

function Rules.seam(a: number, b: number): number?
	local apart = (b - a) % 6
	return if apart == 2 then a elseif apart == 4 then b else nil
end

function Rules.loose(tear: number, caught: number?): any
	local C = Config.PLUSH
	return C.TEARS[caught or tear - 1] or C.END
end

-- One more for each land that has had enough before this one. What it took stays, whatever is sewn later.
function Rules.needed(enough: { [string]: number }, land: string): number
	local lands = 0
	for _ in enough do
		lands += 1
	end
	return enough[land] or math.min(Hearts.ENOUGH, Config.ENOUGH + lands)
end

function Rules.drop(n: number): (number, number, number)
	local at = Config.GOLD[n]
	return at[1], at[2], at[3]
end

return Rules
