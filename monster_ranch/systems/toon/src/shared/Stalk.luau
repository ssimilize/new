--[[
	Stalk: the beanstalk of Toon Meadows, 330 studs into a cloud. Its leaves bend under whoever is large; whoever pours itself small on one is
	flung up round the stalk, so many leaves as she has lost sizes, and one more when it was on the beat. On top is a cloud with a flower that
	opens for whoever comes, and beside it a small cloud that rises with the light and sinks with the heavy. Pure, both sides.

	  Stalk.leaves() -> { { x, y, z, a, long, row } }      the lowest first; a = which way it points (0 = south, a quarter = east)
	  Stalk.on(x, y, z) -> n | nil                         on which leaf these feet stand
	  Stalk.goal(n, lost, beat) -> n, golden               where she goes from leaf n; #leaves + 1 is the cloud
	  Stalk.spot(n) -> x, y, z                             where one comes down there
	  Stalk.flight(x, y, z, n) -> flight      Stalk.at(flight, t) -> x, y, z      flight.seconds
	  Stalk.top(x, z) -> top, under | nil                  the cloud, for Ground.RegisterTop
	  Stalk.lift(state | nil, now) -> y                    how high the small cloud is; state = { y, v, at } (global.Toon.lift)
	  Stalk.weigh({ size }) -> studs a second              what it does with these on it
	  Stalk.deck(where: () -> state) -> fn(now), room      for Mount:Frames
]]

local Systems = game:GetService("ReplicatedStorage").Systems
local Things = require(Systems.Land.Things)
local Config = require(script.Parent.Config)

local S = Config.STALK
local TAU = 2 * math.pi

export type Leaf = { x: number, y: number, z: number, a: number, long: number, row: any }
export type Lift = { y: number, v: number, at: number }

local Stalk = {}

local list: { Leaf }? = nil

function Stalk.leaves(): { Leaf }
	if list then
		return list
	end
	local found: { Leaf } = {}
	for _, row in Things.of("toon") do
		if row.recipe == "toon/leaf_big" and (row.x - S.x) ^ 2 + (row.z - S.z) ^ 2 < 60 * 60 then
			local place = Things.place(row, 1)
			local out = -place.LookVector
			table.insert(found, {
				x = place.X,
				y = place.Y,
				z = place.Z,
				a = math.atan2(out.X, out.Z),
				long = row.scale,
				row = row,
			})
		end
	end
	table.sort(found, function(a, b)
		return a.y < b.y
	end)
	list = found
	return found
end

function Stalk.on(x: number, y: number, z: number): number?
	for n, leaf in Stalk.leaves() do
		local dx, dz = x - leaf.x, z - leaf.z
		local along = (dx * math.sin(leaf.a) + dz * math.cos(leaf.a)) / leaf.long
		local across = (dx * math.cos(leaf.a) - dz * math.sin(leaf.a)) / leaf.long
		local up = (y - leaf.y) / leaf.long
		if along > -2 and along < 52 and math.abs(across) < 14 and up > -5 and up < 12 then
			return n
		end
	end
	return nil
end

function Stalk.goal(n: number, lost: number, beat: number): (number, boolean)
	local off = math.abs(beat - math.floor(beat + 0.5))
	local golden = off < S.beat
	return math.min(n + lost + (if golden then 1 else 0), #Stalk.leaves() + 1), golden
end

function Stalk.spot(n: number): (number, number, number)
	local leaf = Stalk.leaves()[n]
	if leaf then
		local out = 27 * leaf.long
		return leaf.x + math.sin(leaf.a) * out, leaf.y + 8 * leaf.long, leaf.z + math.cos(leaf.a) * out
	end
	-- on the cloud, on the side one comes from, before the flower
	return S.x + math.sin(S.front) * 34, S.top, S.z + math.cos(S.front) * 34
end

-- Round the stalk the way the leaves go, further out than the knots are thick, up fast and softly down.
function Stalk.flight(x: number, y: number, z: number, n: number): any
	local tx, ty, tz = Stalk.spot(n)
	local a, b = math.atan2(x - S.x, z - S.z), math.atan2(tx - S.x, tz - S.z)
	local round = (a - b) % TAU
	if round > TAU - 0.5 then -- she stood a little further round than the leaf above
		round -= TAU
	end
	local leaves = math.clamp((ty - y) / 22, 1, 5)
	return {
		a = a,
		round = round,
		r = math.sqrt((x - S.x) ^ 2 + (z - S.z) ^ 2),
		tr = math.sqrt((tx - S.x) ^ 2 + (tz - S.z) ^ 2),
		y = y,
		ty = ty,
		arch = 5 + 2 * leaves,
		bulge = if ty >= S.top then 30 else 13,
		seconds = math.max(0.5 + 0.24 * leaves, math.abs(round) * 0.37), -- never faster than the server lends
	}
end

function Stalk.at(flight: any, t: number): (number, number, number)
	local s = math.clamp(t / flight.seconds, 0, 1)
	local a = flight.a - flight.round * s
	local r = flight.r + (flight.tr - flight.r) * s + flight.bulge * math.sin(math.pi * s)
	local up = 1 - (1 - s) ^ 1.7
	return S.x + math.sin(a) * r,
		flight.y + (flight.ty - flight.y) * up + flight.arch * 4 * s * (1 - s),
		S.z + math.cos(a) * r
end

function Stalk.top(x: number, z: number): (number?, number?)
	local dx, dz = x - S.x, z - S.z
	if dx * dx + dz * dz < S.wide * S.wide then
		return S.top, S.top - 20
	end
	return nil, nil
end

function Stalk.lift(state: Lift?, now: number): number
	if not state then
		return S.lift.high
	end
	return math.clamp(state.y + state.v * (now - state.at), S.lift.low, S.lift.high)
end

function Stalk.weigh(sizes: { number }): number
	local sum = 0
	for _, size in sizes do
		sum += S.lift.weight[size + 1]
	end
	return if sum < 0 then S.lift.up elseif sum == 0 then 0 else -S.lift.down * math.min(sum, 2)
end

function Stalk.deck(where: () -> Lift?): ((number) -> CFrame, any)
	local L = S.lift
	return function(now: number): CFrame
		return CFrame.new(L.x, Stalk.lift(where(), now), L.z)
	end, {
		half = L.wide,
		low = -4,
		high = 110,
		ground = function(x: number, z: number): number?
			return if x * x + z * z < L.wide * L.wide then 0 else nil
		end,
	}
end

return Stalk
