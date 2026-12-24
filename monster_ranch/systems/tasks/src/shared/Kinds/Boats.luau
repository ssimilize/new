--!strict
--[[
	Washed away: the bridge has torn, and those who were on it come down the brook in what floats: a mouse in a nutshell, a sheep in a tub, a
	snail in half a barn. In the middle stands one stone. Whoever stands on it holds out a paw, and a paw catches what is of its own size:
	one too large makes a wave, and the boat topples over; one too small is knocked off the stone. Whoever slips by swims ashore, shakes, and
	walks up again to come once more. So: look upstream, and be the right one when it is there.

		Boats.make(seed) -> { boats = { size } }              seven of them, never three alike in a row
		Boats.gap(saved) -> seconds from one to the next      they come quicker the more are ashore
		Boats.along(row, time) -> studs past the stone        below 0: it is still coming
		Boats.catch(size, biggest) -> "caught" | "wave" | "knock" | "by"
	now = { seed, since = false | when, run = { { n, at } }, next = the first of run that has not passed, ends = { [i] = what }, saved, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Boats = {}

Boats.MANY = 7
Boats.SPEED = 11
Boats.FIRST = 4.5 -- seconds until the first is there
Boats.REACH = 9 -- studs from the middle of the stone
Boats.EARLY, Boats.LATE = 0.35, 0.35 -- so many seconds before and after the stone the right one catches it
Boats.OUT = 0.4 -- so long she must have had her size: the paw has to be out before the boat is there
local SIZES = { 0, 0, 1, 1, 2, 2 }

function Boats.make(seed: number): any
	local rng = Rng.new(seed)
	local list = table.clone(SIZES)
	table.insert(list, math.floor(rng:Next() * 3))
	rng:Shuffle(list)
	for n = 3, #list do
		if list[n] == list[n - 1] and list[n] == list[n - 2] then
			for m = 1, #list do
				if list[m] ~= list[n] then
					list[m], list[n] = list[n], list[m]
					break
				end
			end
		end
	end
	return { boats = list }
end

function Boats.gap(saved: number): number
	return math.max(1.9, 3 - saved * 0.18)
end

function Boats.along(row: any, time: number): number
	return (time - row[2]) * Boats.SPEED
end

function Boats.catch(size: number, biggest: number): string
	if biggest < 0 then
		return "by"
	elseif biggest == size then
		return "caught"
	end
	return if biggest > size then "wave" else "knock"
end

return Boats
