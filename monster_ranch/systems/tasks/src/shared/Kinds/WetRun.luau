--!strict
--[[
	Wet run: whoever comes out of the bath drips, and along the way sit chicks of chalk with the beak open to the sky: small, large and as
	large as a house. Whoever changes size shakes, and the water flies as high as she then is: a chick drinks only from somebody its own
	size. The water runs out, faster the larger one goes, and a chick that has drunk is dry again after a while.

		WetRun.make(seed, place) -> { { x, z, size, turn } }      the first sits at the place itself, COUNT of them, away from the bath
		WetRun.drip(size, seconds) -> water lost                 of FULL
		WetRun.reach(size) -> studs                              how far the shaking flies
		WetRun.hit(chicks, x, z, size) -> n | nil, wrong | nil   whom it hits; wrong = one that is near enough, but of another size
		WetRun.drops(water) -> 0..DROPS                          what one sees of it
		WetRun.bath(place) -> x, z, r, stuff
	place.bath = { x, z, r, stuff }, place.way = where the others may sit, in order.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local WetRun = {}

WetRun.COUNT = 4
WetRun.FULL = 100
WetRun.SHAKE = 8 -- water that one shake takes
WetRun.DRIP = { 2, 3, 6, 14 } -- a second, by size
WetRun.DROPS = 5
WetRun.WELL = 40 -- so much left at the end is well done
WetRun.DRY = 60 -- seconds until a chick is thirsty again
WetRun.TALL = { 3, 8, 24 } -- studs, a chick of each size
local REACH = { 9, 17, 36, 60 }

function WetRun.drip(size: number, seconds: number): number
	return WetRun.DRIP[size + 1] * seconds
end

function WetRun.reach(size: number): number
	return REACH[size + 1]
end

function WetRun.drops(water: number): number
	return math.clamp(math.ceil(water / WetRun.FULL * WetRun.DROPS), 0, WetRun.DROPS)
end

function WetRun.bath(place: any): (number, number, number, string)
	local bath = place.bath
	return bath[1], bath[2], bath[3], bath[4]
end

function WetRun.make(seed: number, place: any): { any }
	local rng = Rng.new(seed)
	local spots = table.clone(place.way)
	while #spots > WetRun.COUNT - 1 do
		table.remove(spots, 1 + math.floor(rng:Next() * #spots))
	end
	-- each size once and one of the small ones twice, never the same next to each other: one house is enough for three lights
	local twice = math.floor(rng:Next() * 2)
	local orders = {}
	local bag = { 0, 1, 2, twice }
	for a = 1, 4 do
		for b = 1, 4 do
			for c = 1, 4 do
				local d = 10 - a - b - c
				if a == b or a == c or b == c or d < 1 or d > 4 or d == a or d == b or d == c then
					continue
				end
				local list = { bag[a], bag[b], bag[c], bag[d] }
				if list[1] ~= list[2] and list[2] ~= list[3] and list[3] ~= list[4] and list[1] ~= 2 then
					table.insert(orders, list)
				end
			end
		end
	end
	local sizes = orders[1 + math.floor(rng:Next() * #orders)]
	local chicks = { { x = place.x, z = place.z, size = sizes[1], turn = 0 } }
	for n, spot in spots do
		table.insert(chicks, { x = spot[1], z = spot[2], size = sizes[n + 1], turn = 0 })
	end
	local x, z = WetRun.bath(place)
	for _, chick in chicks do
		chick.turn = math.atan2(x - chick.x, z - chick.z) -- it looks to where the wet ones come from
		x, z = chick.x, chick.z
	end
	return chicks
end

function WetRun.hit(chicks: { any }, x: number, z: number, size: number): (number?, number?)
	local wrong: number? = nil
	for n, chick in chicks do
		local far = math.sqrt((chick.x - x) ^ 2 + (chick.z - z) ^ 2)
		if far <= WetRun.reach(size) + WetRun.TALL[chick.size + 1] / 3 then
			if chick.size == size then
				return n, nil
			end
			wrong = n
		end
	end
	return nil, wrong
end

return WetRun
