--[[
	Sites: where something may stand: level dry ground with nothing in the way, away from the ranches and the rim of the land. The same
	question gets the same answer for a whole day of the land, so a cap can hang over a place long before anybody is there.

		local sites = Sites.new(ctx, Land)
		sites:Level(x, z, land, room) -> boolean
		sites:Line(name, land, near, steps, room?) -> { { x, z } } | nil      the first place and one more for each step (studs), nearly in a row
		sites:Drop(name, land)          the next question may get another answer
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

local Sites = {}
Sites.__index = Sites

local RIM = 70 -- studs inside the border
local RANCH = 120 -- studs around the middle of a ranch
local STEEP = 0.45 -- studs up for each stud along
local BLOCKS = 1.2 -- studs: whoever is thicker is in the way
local TRIES = 60

local sin, cos, abs, max = math.sin, math.cos, math.abs, math.max

function Sites.new(ctx: any, Land: any): any
	return setmetatable({ ctx = ctx, Land = Land, known = {} }, Sites)
end

function Sites:Level(x: number, z: number, land: string, room: number): boolean
	local home, Land = Lands.ById[land], self.Land
	local most = Lands.SIDE / 2 - RIM
	if abs(x - home.x) > most or abs(z - home.z) > most then
		return false
	end
	if land == Lands.FIRST[1] then
		for _, site in Lands.SITES do
			if (site.x - x) ^ 2 + (site.z - z) ^ 2 < RANCH * RANCH then
				return false
			end
		end
	end
	local y = Land:Height(x, z)
	if y < 1 then
		return false
	end
	for side = 0, 3 do
		local a = side * math.pi / 2
		local other = Land:Height(x + sin(a) * room, z + cos(a) * room)
		if other < 0.5 or abs(other - y) > room * STEEP then
			return false
		end
	end
	for _, thing in Land:Things(x, z, room + 8) do
		local r = thing.r or 0
		if r > BLOCKS and (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < (room + r) ^ 2 then
			return false
		end
	end
	return true
end

local function seed(name: string, land: string, day: number): number
	local sum = day % 9973
	for i = 1, #name do
		sum = (sum * 31 + string.byte(name, i)) % 9973
	end
	for i = 1, #land do
		sum = (sum * 31 + string.byte(land, i)) % 9973
	end
	return sum
end

function Sites:Line(name: string, land: string, near: any, steps: { number }, room: number?): any
	local day = self.ctx:Now() // Lands.DAY
	local key = name .. " " .. land
	local known = self.known[key]
	if known and known.day == day then
		return known.line
	end
	local from, wide = seed(name, land, day), room or 7
	local home = Lands.ById[land]
	near = near or home
	local found: any = nil
	for turn = 0, TRIES - 1 do
		local a, d = (from + turn) * 2.39996, 110 + (from + turn * 97) % 260
		local x, z = near.x + sin(a) * d, near.z + cos(a) * d
		if not self:Level(x, z, land, wide) then
			continue
		end
		for lean = 0, 7 do
			local r = a + lean * math.pi / 4
			local line, px, pz, fine = { { x = x, z = z } }, x, z, true
			for n, step in steps do
				local bend, there = 0.28 * sin(from + n * 2.1), false
				for _, more in { 0, 0.16, -0.16, 0.32, -0.32 } do
					local nx, nz = px + sin(r + bend + more) * step, pz + cos(r + bend + more) * step
					if self:Level(nx, nz, land, wide) then
						px, pz, there = nx, nz, true
						break
					end
				end
				if not there then
					fine = false
					break
				end
				table.insert(line, { x = px, z = pz })
			end
			if fine then
				found = line
				break
			end
		end
		if found then
			break
		end
	end
	self.known[key] = { day = day, line = found or false }
	return found
end

function Sites:Drop(name: string, land: string)
	self.known[name .. " " .. land] = nil
end

-- How far it is from x, z to the nearest place of this line.
function Sites.far(line: any, x: number, z: number): number
	local best = math.huge
	for _, at in line do
		best = math.min(best, (at.x - x) ^ 2 + (at.z - z) ^ 2)
	end
	return math.sqrt(max(0, best))
end

return Sites
