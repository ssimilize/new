--!strict
--[[
	Mother: way 11, "carried off" (design/wild/WAYS.md). In the morning a mother as tall as a house looks under the hats beside Uncle Floe. Whoever
	sits still beside her as a kitten is taken for hers: on her feet through the land, and with one leap onto the head of the bear, into her nest.
	There her little one has five wishes, one after the other, without a clock. Then it comes along.

	  Mother.open(hour) -> boolean                 does she look for somebody just now?
	  Mother.long() -> seconds                     from the hats into the nest; Mother.far() -> studs of it on foot
	  Mother.way(t) -> x, z, up, share, dx, dz     where she is t seconds after she has taken somebody: up = studs over the ground (share = 0)
	                                               or over the foot of the bear (share = how far through the leap); dx, dz = where to
	  Mother.new(size) -> state                    Mother.wish(state) -> id | nil
	  Mother.step(state, dt, { size, moves, fed }) -> "glad" | "puzzled" | "done" | nil
]]

local Config = require(script.Parent.Config)
local MOTHER = Config.MOTHER

local Mother = {}

type State = { n: number, t: number, size: number }

local legs: { { x: number, z: number, dx: number, dz: number, from: number, long: number } } = {}
local far = 0
for i = 1, #MOTHER.road - 1 do
	local a, b = MOTHER.road[i], MOTHER.road[i + 1]
	local long = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
	table.insert(
		legs,
		{ x = a[1], z = a[2], dx = (b[1] - a[1]) / long, dz = (b[2] - a[2]) / long, from = far, long = long }
	)
	far += long
end

function Mother.open(hour: number): boolean
	return hour >= MOTHER.from and hour < MOTHER.till
end

-- Studs on foot.
function Mother.far(): number
	return far
end

function Mother.long(): number
	return MOTHER.walk + MOTHER.leap
end

function Mother.way(t: number): (number, number, number, number, number, number)
	local gone = math.clamp(t / MOTHER.walk, 0, 1) * far
	local last = legs[#legs]
	for _, leg in legs do
		if gone <= leg.from + leg.long then
			last = leg
			break
		end
	end
	local x, z = last.x + last.dx * (gone - last.from), last.z + last.dz * (gone - last.from)
	if t <= MOTHER.walk then
		return x, z, 0, 0, last.dx, last.dz
	end
	local share = math.clamp((t - MOTHER.walk) / MOTHER.leap, 0, 1)
	local nest = MOTHER.nest
	local tx, tz = nest.x - x, nest.z - z
	local wide = math.max(math.sqrt(tx * tx + tz * tz), 1)
	return x + tx * share,
		z + tz * share,
		nest.up * share + 4 * MOTHER.high * share * (1 - share),
		share,
		tx / wide,
		tz / wide
end

function Mother.new(size: number): State
	return { n = 1, t = 0, size = size }
end

function Mother.wish(state: State): string?
	return MOTHER.wishes[state.n]
end

function Mother.step(state: State, dt: number, now: { size: number, moves: boolean, fed: boolean? }): string?
	local wish = Mother.wish(state)
	if not wish then
		return nil
	end
	local other = now.size ~= state.size
	state.size = now.size
	local good = false
	if wish == "eat" then
		good = now.fed == true
	elseif wish == "big" then
		good = now.size >= 2
	elseif wish == "small" then
		good = now.size == 0
	else -- to be washed and to sleep: a kitten that keeps still
		state.t = if now.size == 0 and not now.moves then state.t + dt else 0
		good = state.t >= MOTHER.still[wish]
	end
	if good then
		state.n, state.t = state.n + 1, 0
		return if Mother.wish(state) then "glad" else "done"
	end
	return if other or now.fed then "puzzled" else nil
end

return Mother
