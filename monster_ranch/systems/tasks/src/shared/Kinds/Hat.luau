--!strict
--[[
	The hat thief: it has put on a hat that is far too large and sees nothing. It hears everybody who is large and moves, from far away, and
	runs, faster than a horse. A kitten it does not hear at all. Now and then it lifts the brim and looks: then a kitten has to stand
	still, and whoever is large should not be there. So one creeps up small, and grows large right beside it: off flies the hat. It
	has THINGS hats. Or two do it: one is loud, the other sits where it will run.

		Hat.make(seed) -> { hats = { recipe }, lost = { recipe } }      what it wears, one after the other; what else it has stolen
		Hat.at(now, time) -> angle, runs, x, z      where it is on its ring round the hill, x z from the middle of the place
		Hat.looks(now, time) -> lift, sees          lift 0..1 = how high the brim is; sees = its eyes are open
		Hat.reach(size) -> studs                    so near, somebody who has just grown to this size takes its hat
		Hat.hears(size) -> studs
		Hat.flees(now, time, x, z) -> turn          radians it runs, away from who stands there
		Hat.next(now) -> turn                       where it goes after it has lost a hat: nobody knows
	now = { seed, n = how often it has run, a = angle, turn, at = since when it runs, caught, bald = since when | false, who }
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Hat = {}

Hat.THINGS = 4
Hat.SHORT = 2 -- the second thief of a day
Hat.RING = 26 -- studs from the middle of the hill
Hat.SPEED = 66 -- studs a second: a horse has 60
Hat.TURN = math.pi * 0.72
Hat.BALD = 1.3 -- seconds without a hat
Hat.SEES = 34 -- studs
Hat.POUNCE = 0.7 -- seconds after she has grown: only then she takes a hat, before it understands what that was
Hat.MOVES = 5 -- studs a second: slower is standing still
Hat.RISE = 0.4 -- seconds the brim takes to go up, and down again
local BLINK = 0.3 -- it is up that long before it sees anything: who is quick can still stop
local OPEN = { 0.9, 1.05, 1.2 } -- by how many hats it has lost
local FIRST = 0.3
local BLIND = { 1.6, 1.35, 1.15 }
Hat.HATS = {
	"toon/hat_party",
	"toon/hat_chef",
	"toon/hat_mushroom",
	"toon/hat_propeller",
	"plush/hat_bunny",
	"plush/hat_nightcap",
	"toon/hat_crown",
}

function Hat.make(seed: number): any
	local hats = Rng.new(seed):Shuffle(table.clone(Hat.HATS))
	return { hats = { hats[1], hats[2], hats[3], hats[4] }, lost = { hats[5], hats[6], hats[7] } }
end

function Hat.at(now: any, time: number): (number, boolean, number, number)
	local long = math.abs(now.turn) * Hat.RING / Hat.SPEED
	local share = if long > 0 then math.clamp((time - now.at) / long, 0, 1) else 1
	local a = now.a + now.turn * share
	return a, share < 1, math.sin(a) * Hat.RING, math.cos(a) * Hat.RING
end

function Hat.looks(now: any, time: number): (number, boolean)
	local since = time - now.at - math.abs(now.turn) * Hat.RING / Hat.SPEED
	if since < 0 or now.bald then
		return 0, false
	end
	local step = math.min(now.caught + 1, #OPEN)
	local whole = OPEN[step] + 2 * Hat.RISE
	-- no two times it is blind are equally long, so nobody can count
	local rng = Rng.new(now.seed * 31 + now.n * 7 + 1)
	for look = 1, 60 do
		-- where it has just arrived it looks round at once
		local blind = if look == 1 and now.n > 0 then FIRST else BLIND[step] * (0.65 + 0.7 * rng:Next())
		if since < blind then
			return 0, false
		end
		since -= blind
		if since < whole then
			local up = math.min(1, since / Hat.RISE, (whole - since) / Hat.RISE)
			return up, since > Hat.RISE + BLINK and since < whole - Hat.RISE
		end
		since -= whole
	end
	return 0, false -- nobody has come for minutes: it has fallen asleep under its hat
end

function Hat.reach(size: number): number
	return if size == 0 then 0 else 7.5 + Big.SIZES[size + 1].studs * 0.3
end

function Hat.hears(size: number): number
	return if size == 0 then 0 else Hat.reach(size) + 20
end

function Hat.flees(now: any, time: number, x: number, z: number): number
	local a = Hat.at(now, time)
	local side = math.sin(math.atan2(x, z) - a) -- + = she stands where the angles grow
	return if side > 0 then -Hat.TURN else Hat.TURN
end

function Hat.next(now: any): number
	local rng = Rng.new(now.seed * 17 + now.caught)
	local far = (0.7 + 0.6 * rng:Next()) * math.pi
	return if rng:Next() < 0.5 then -far else far
end

return Hat
