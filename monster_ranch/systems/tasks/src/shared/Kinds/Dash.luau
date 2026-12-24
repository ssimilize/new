--!strict
--[[
	The dash: a sack on two feet that has stolen what is in it. It runs from hiding place to hiding place, and each says by itself which
	body gets it out: a small hole a kitten, a high pole a house, and where it sits in the open and pants, a horse. While it runs a horse
	gets it as well. Every time something falls out, and it is thinner; after THINGS it is empty and gives in.

		Dash.make(seed, place) -> { stops = { { x, z, size } }, things = { { recipe, high } } }
		Dash.where(now, plan, time) -> x, z, runs, turn        now = { n, at, x, z }: since `at` on its way from x z to stop n; 0 = it
		                                                        waits at its place until somebody comes
		Dash.arrives(now, plan) -> time
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Dash = {}

Dash.THINGS = 4
Dash.STOPS = 9
Dash.SPEED = 50 -- studs a second; a horse does 60
Dash.STAY = 14 -- seconds it stays in one place when nobody gets it
Dash.SHY = 34 -- studs: so near, and it runs
Dash.AWAY = 1.2 -- seconds after which one can get it again
Dash.REACH = { 6, 11, 22 } -- studs by the size that gets it
local FALLS = {
	{ "plush/decor_clock", 9.4 },
	{ "clay/decor_harp", 8.8 },
	{ "film/decor_gramophone", 5.4 },
	{ "plush/decor_chair", 9.7 },
	{ "toon/task_sock", 6 },
	{ "toon/task_carrot", 7 },
}

function Dash.make(seed: number, place: any): any
	local rng = Rng.new(seed)
	local left, at = table.clone(place.way), { place.x, place.z }
	local stops, last = {}, 2
	for n = 1, Dash.STOPS do
		-- one of the three nearest, but never so near that it has arrived before it has begun to run
		table.sort(left, function(a, b)
			return (a[1] - at[1]) ^ 2 + (a[2] - at[2]) ^ 2 < (b[1] - at[1]) ^ 2 + (b[2] - at[2]) ^ 2
		end)
		at = table.remove(left, 1 + math.floor(rng:Next() * math.min(3, #left))) :: any
		local size = if n == 1 then 1 else (last + 1 + math.floor(rng:Next() * 2)) % 3
		stops[n] = { x = at[1] + (rng:Next() - 0.5) * 12, z = at[2] + (rng:Next() - 0.5) * 12, size = size }
		last = size
	end
	local things = rng:Shuffle(table.clone(FALLS))
	for n = Dash.THINGS + 1, #things do
		things[n] = nil
	end
	return { stops = stops, things = things }
end

local function way(now: any, plan: any): (number, number, number)
	local stop = plan.stops[now.n]
	local dx, dz = stop.x - now.x, stop.z - now.z
	return dx, dz, math.max(1, math.sqrt(dx * dx + dz * dz))
end

function Dash.arrives(now: any, plan: any): number
	local _, _, far = way(now, plan)
	return now.at + far / Dash.SPEED
end

function Dash.where(now: any, plan: any, time: number): (number, number, boolean, number)
	if now.n == 0 then
		return now.x, now.z, false, 0
	end
	local dx, dz, far = way(now, plan)
	local share = math.clamp((time - now.at) * Dash.SPEED / far, 0, 1)
	return now.x + dx * share, now.z + dz * share, share < 1, math.atan2(dx, dz)
end

return Dash
