--[[
	Sites: where something may stand: level dry ground with nothing in the way, away from the ranches and the rim of the land. The same
	question gets the same answer for a whole day of the land, so a cap can hang over a place long before anybody is there.

		local sites = Sites.new(ctx, Land)
		sites:Level(x, z, land, room) -> boolean      dry, not too steep, nothing thick with a key in the way
		sites:Open(x, z, land, room) -> boolean       the same and as flat as a table, off the roads and the rails, away from every place that
		                                              means something and from under everything that is wide: here somebody can build
		sites:Line(name, land, near, steps, room?) -> { { x, z } } | nil      the first place and one more for each step (studs), nearly in a row:
		                                Open if there is any, else Open on a wave, else Level; never on the rails
		sites:Drop(name, land)          the next question may get another answer
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

local Free = require(ReplicatedStorage.Systems.Land.Things) :: any
local Train = ReplicatedStorage.Systems:FindFirstChild("Train")
local Way = Train and (require(Train.Way) :: any)

local Sites = {}
Sites.__index = Sites

local RIM = 70 -- studs inside the border
local RANCH = 120 -- studs around the middle of a ranch
local STEEP = 0.45 -- studs up for each stud along
local BLOCKS = 1.2 -- studs: whoever is thicker is in the way
local TRIES = 60
local FLAT = { 0.09, 0.2 } -- studs up for each stud along, where something with a floor is built: as it should be, and where a land is all waves
local LOOKS = 160 -- so many places one search may try with each rule before it takes the next, easier one
local RAILS = 13 -- studs beside the middle of the rails: the wagons are as wide as a house
local WIDE = 2.4 -- studs: whatever is wider may not hang over it
local CELL = 80 -- studs: as far as a wide thing can be in the way (Things.free: 40 and the largest room)

local sin, cos, abs, max = math.sin, math.cos, math.abs, math.max

function Sites.new(ctx: any, Land: any): any
	return setmetatable({ ctx = ctx, Land = Land, known = {}, squares = {} }, Sites)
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

-- What is wide and near. Every thing is in one square with a number for its key; whoever asks looks into nine.
function Sites:_wide(x: number, z: number, land: string): { any }
	local squares = self.squares[land]
	if not squares then
		squares = {}
		self.squares[land] = squares
		for _, row in self.Land:Rows(land) do
			if row.wide > WIDE and not row.on then
				local key = row.x // CELL * 4096 + row.z // CELL
				local square = squares[key]
				if square then
					square[#square + 1] = row
				else
					squares[key] = { row }
				end
			end
		end
	end
	local list = {}
	for cx = x // CELL - 1, x // CELL + 1 do
		for cz = z // CELL - 1, z // CELL + 1 do
			local square = squares[cx * 4096 + cz]
			if square then
				table.move(square, 1, #square, #list + 1, list)
			end
		end
	end
	return list
end

function Sites:Rails(x: number, z: number, land: string, room: number): boolean
	local way = Way and Way.of(land)
	if not way then
		return false
	end
	local _, aside = way:Near(x, z)
	return abs(aside) < room + RAILS
end

function Sites:Open(x: number, z: number, land: string, room: number, flat: number?): boolean
	local Land = self.Land
	local y = Land:Height(x, z)
	if y < 1.5 then
		return false
	end
	for side = 0, 7 do
		local a = side * math.pi / 4
		for _, far in { room, room / 2 } do
			if abs(Land:Height(x + sin(a) * far, z + cos(a) * far) - y) > 0.8 + far * (flat or FLAT[1]) then
				return false
			end
		end
	end
	return self:Level(x, z, land, room)
		and not self:Rails(x, z, land, room)
		and Free.free(land, x, z, room, self:_wide(x, z, land))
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
	local rule, looks = 1, 0
	local function good(x: number, z: number): boolean
		looks += 1
		if FLAT[rule] then
			return self:Open(x, z, land, wide, FLAT[rule])
		end
		return self:Level(x, z, land, wide) and not self:Rails(x, z, land, wide)
	end
	for try = 0, (#FLAT + 1) * TRIES - 1 do
		local turn = try % TRIES
		if turn == 0 then
			rule, looks = try // TRIES + 1, 0
		elseif looks > LOOKS then
			continue
		end
		local a, d = (from + turn) * 2.39996, 110 + (from + turn * 97) % 260
		local x, z = near.x + sin(a) * d, near.z + cos(a) * d
		if not good(x, z) then
			continue
		end
		for lean = 0, 7 do
			local r = a + lean * math.pi / 4
			local line, px, pz, fine = { { x = x, z = z } }, x, z, true
			for n, step in steps do
				local bend, there = 0.28 * sin(from + n * 2.1), false
				for _, more in { 0, 0.16, -0.16, 0.32, -0.32 } do
					local nx, nz = px + sin(r + bend + more) * step, pz + cos(r + bend + more) * step
					if good(nx, nz) then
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
