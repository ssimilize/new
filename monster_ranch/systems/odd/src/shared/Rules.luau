--!strict
--[[
	Rules of the five ways, pure: phone and server mean the same.

	17  Rules.mirror(x, z, reach, floor) -> x, z | nil      water within reach: there one sees who sits on one's back
	    Rules.water(x, z, floor) -> x, z | nil              the nearest water of the land, for the cap
	16  Rules.delay(tries) -> seconds                       so late does it do what she did
	    Rules.tangled(queue) -> boolean                     queue = { { size, due } } what it still has to do
	28  Rules.photo(old, new) -> right, all             old, new = { x, z, size, hour, others = { { x, z, size } }, tries? }: how much of the
	                                                    second picture is as in the first (0..4), and whether all of it is
	9   Rules.sizes(luck) -> { size, size, size }           kitten, horse and house, one after the other; never the kitten first
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Config = require(script.Parent.Config)

export type Late = { size: number, due: number }

local Rules = {}

local function around(
	x: number,
	z: number,
	far: number,
	floor: (number, number) -> number,
	r: number?
): (number?, number?)
	local best, bx, bz = math.huge, nil, nil
	for step = 0, 15 do
		local a = step / 16 * 2 * math.pi
		local px, pz = x + far * math.sin(a), z + far * math.cos(a)
		local low = floor(px, pz)
		-- Deep is good, before her eyes (she looks along -Z) is better.
		local score = low - (if r then 8 * -math.cos(a - r) else 0)
		if low < Config.BACK.wet and score < best then
			best, bx, bz = score, px, pz
		end
	end
	return bx, bz
end

function Rules.mirror(
	x: number,
	z: number,
	reach: number,
	floor: (number, number) -> number,
	r: number?
): (number?, number?)
	for ring = 1, 3 do
		local px, pz = around(x, z, reach * ring / 3, floor, r)
		if px then
			return px, pz
		end
	end
	return nil, nil
end

function Rules.water(x: number, z: number, floor: (number, number) -> number): (number?, number?)
	for far = 30, Config.BACK.look, 30 do
		local px, pz = around(x, z, far, floor)
		if px then
			return px, pz
		end
	end
	return nil, nil
end

function Rules.delay(tries: number): number
	local delays = Config.COPY.delays
	return delays[math.min(tries + 1, #delays)]
end

function Rules.tangled(queue: { Late }): boolean
	local seen, n = {}, 0
	for _, late in queue do
		if not seen[late.size] then
			seen[late.size] = true
			n += 1
		end
	end
	return n >= Config.COPY.different
end

local ORDERS = { { 1, 2, 0 }, { 1, 0, 2 }, { 2, 0, 1 }, { 2, 1, 0 } }

function Rules.sizes(luck: number): { number }
	return table.clone(ORDERS[math.clamp(math.floor(luck * #ORDERS) + 1, 1, #ORDERS)])
end

local function near(ax: number, az: number, bx: number, bz: number, reach: number): boolean
	return (ax - bx) ^ 2 + (az - bz) ^ 2 <= reach * reach
end

function Rules.photo(old: any, new: any): (number, boolean)
	local PHOTO = Config.PHOTO
	local room = Big.SIZES[old.size + 1].studs / 3
	local place = near(old.x, old.z, new.x, new.z, PHOTO.place + room)
	local size = old.size == new.size
	local d = math.abs(old.hour - new.hour) % 24
	-- Nobody has to wait a day for the sun: after some wrong pictures it does not matter any more.
	local hour = math.min(d, 24 - d) <= PHOTO.hour or (old.tries or 0) >= PHOTO.outlines
	local others = true
	for _, one in old.others do
		local there = false
		for _, two in new.others do
			there = there or one.size == two.size and near(one.x, one.z, two.x, two.z, PHOTO.friend + room)
		end
		others = others and there
	end
	local right = 0
	for _, yes in { place, size, hour, others } do
		right += if yes then 1 else 0
	end
	return right, right == 4
end

return Rules
