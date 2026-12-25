--[[
	Joy: how a giant is happy, once he has everything. On every beat something of him comes down on the meadow, somewhere, and whoever is near
	flies up with it. The king jumps, all of him; the kitten pats the grass with one paw and then the other; the fish swims through the evening
	in a circle and one floats up under him; along the arms of the kraken a wave runs round; the sheep fall apart and each hops by itself. Pure.

	  Joy.beat(see, now) -> n, share          the how manieth beat, 1 is the first, and how far the next one is (it ends at 1)
	  Joy.hit(see, n) -> { x, z, reach, up }  where the n-th comes down, how far it throws, how hard (studs a second)
	  Joy.wave(hit, far) -> seconds           until it has run so far through the ground
	                                        soft = true: nothing comes down, it only carries one up
]]

local Config = require(script.Parent.Config)

local Joy = {}

local WAVE = 90 -- studs a second

function Joy.beat(see: any, now: number): (number, number)
	if see.mood ~= "joy" then
		return 0, 0
	end
	local t = (now - see.since) / Config.ById[see.giant].joy
	return math.floor(t), t % 1
end

function Joy.wave(_hit: any, far: number): number
	return far / WAVE
end

-- Studs before him and to his left, as he stands.
local function spot(see: any, ahead: number, aside: number): (number, number)
	local x, z = -see.fx, -see.fz
	return see.x + x * ahead + z * aside, see.z + z * ahead - x * aside
end
Joy.spot = spot

-- The lamp fish: where he is after so many beats, how high, and where he swims to (the angle for CFrame.Angles).
function Joy.swims(see: any, beats: number): (number, number, number, number)
	local all = (see.till - see.since) / Config.ById.angler.joy
	-- Out of his place in a wider and wider circle, and home again.
	local wide = math.clamp(beats / 2, 0, 1) * math.clamp((all - beats) / 1.5, 0, 1)
	wide = wide * wide * (3 - 2 * wide)
	local a = beats * math.pi / 2
	local x, z = spot(see, 70 * wide * math.sin(a) + 20 * wide, 70 * wide * math.cos(a))
	-- The way of the circle: he turns into it in half a beat, and out of it as fast.
	local ax, az = spot(see, math.cos(a), -math.sin(a))
	local front = math.atan2(-see.fx, -see.fz)
	local turn = (math.atan2(ax - see.x, az - see.z) - front + math.pi) % (2 * math.pi) - math.pi
	turn *= math.clamp(beats * 2, 0, 1) * math.clamp((all - beats) * 2, 0, 1)
	return x, z, (46 + 14 * math.sin(a * 2)) * wide, front + turn
end

-- The arms of the kraken, from his front to his left, in the order in which the wave runs round. 3 and 6 are those that wave.
Joy.ARMS = { 2.66, 1.98, 1.26, 0.6, -0.6, -1.26, -1.98, -2.66 }

-- The five sheep: each has a place of its own to hop on, and comes down there on every fifth beat, one after the other.
-- share = how far she has got away from the others, 0 to 1; hop = 0 to 1 and back to 0 between two of her beats.
local PLACES = { { 0.95, 84 }, { -2.1, 92 }, { -0.75, 96 }, { 2.3, 86 }, { 0.1, 112 } }
function Joy.flock(see: any, i: number, beats: number): (number, number, number, number)
	local all = (see.till - see.since) / Config.ById.sheep.joy
	local share = math.clamp((beats - i * 0.3) / 3, 0, 1)
		* math.clamp((all - beats - (5 - i) * 0.4) / 4, 0, 1)
	share = share * share * (3 - 2 * share)
	local a, far = PLACES[i][1], PLACES[i][2]
	local x, z = spot(see, math.cos(a) * far * share, math.sin(a) * far * share)
	return x, z, share, ((beats - i) % 5) / 5
end

local WAYS: { [string]: (any, number) -> any } = {
	king = function(see)
		return { x = see.x, z = see.z, reach = 150, up = 74 }
	end,
	-- He swims round over the meadow, four beats for a circle, and where he is the air goes up with him.
	angler = function(see, n)
		local x, z = Joy.swims(see, n)
		return { x = x, z = z, reach = 100, up = 50, soft = true }
	end,
	kraken = function(see, n)
		local a = Joy.ARMS[(n - 1) % #Joy.ARMS + 1]
		local x, z = spot(see, math.cos(a) * 122, math.sin(a) * 122)
		return { x = x, z = z, reach = 66, up = 62 }
	end,
	sheep = function(see, n)
		local i = (n - 1) % 5 + 1
		local x, z = Joy.flock(see, i, n)
		return { x = x, z = z, reach = 58, up = 60 }
	end,
	kitten = function(see, n)
		local x, z = spot(see, 74, if n % 2 == 1 then 46 else -46)
		return { x = x, z = z, reach = 95, up = 66 }
	end,
}

function Joy.hit(see: any, n: number): any
	return (WAYS[see.giant] or WAYS.king)(see, n)
end

return Joy
