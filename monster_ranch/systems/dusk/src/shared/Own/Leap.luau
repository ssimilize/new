--[[
	Leap (only the sheep): they play leapfrog, and you are a sheep. A print in the grass says how large; the one of them that is as large as that comes
	running, and whoever stands there in the right size is jumped over. Too small, and she falls over you; too large, and she runs into your belly.
	As large as a hill comes one only when somebody near them can be that.

	play = { n, size, x, z, from, at, done = nil | "over" | "bump" }      she sets out at `from` and jumps at `at`
	Facts  { what = "over", user, x, z }  { what = "bump", x, z }
]]

local Config = require(script.Parent.Parent.Config)

local Leap = { id = "leap", size = 1, need = 4, few = 1.6, own = "sheep", any = true }

Leap.REACH = { [0] = 9, [1] = 13, [2] = 20, [3] = 34 } -- so near to the print one has to stand
Leap.RUNS = 4.6 -- seconds
local LANDS = 1.7 -- until the next one sets out
Leap.PLACES = { { 0.62, 116 }, { -0.62, 116 }, { 0, 134 } } -- angle from his front, how far

local function another(visit: any, now: number, folk: { any })
	local see, mem, rng = visit.see, visit.mem, visit.rng
	if #mem.sizes == 0 then
		mem.sizes = { 0, 1, 2 }
		for _, me in folk do
			if (me.pool or 0) >= 8 and (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < Config.NEAR ^ 2 then
				table.insert(mem.sizes, 3)
				break
			end
		end
	end
	local n = (see.play and see.play.n or 0) + 1
	local place = Leap.PLACES[(n - 1) % #Leap.PLACES + 1]
	local x, z = -see.fx, -see.fz
	local ahead, aside = math.cos(place[1]) * place[2], math.sin(place[1]) * place[2]
	see.play = {
		n = n,
		size = table.remove(mem.sizes, rng:Int(1, #mem.sizes)),
		x = see.x + x * ahead + z * aside,
		z = see.z + z * ahead - x * aside,
		from = now,
		at = now + Leap.RUNS,
	}
	visit.moved = true
end

function Leap.begin(visit: any, now: number, folk: { any })
	visit.mem = { sizes = { 1 } } -- the first one is a horse, as everybody is one
	visit.see.play = nil
	another(visit, now + 0.6, folk)
end

function Leap.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local play = visit.see.play
	if play.done then
		if now >= play.at + LANDS then
			another(visit, now, folk)
		end
		return 0
	end
	if now < play.at then
		return 0
	end
	for _, me in folk do
		if me.size == play.size and (me.x - play.x) ^ 2 + (me.z - play.z) ^ 2 < Leap.REACH[me.size] ^ 2 then
			play.done = "over" -- all who stand there: she jumps over the whole row
			helps(visit, me.user, 7)
			table.insert(facts, { what = "over", user = me.user, x = play.x, z = play.z })
		end
	end
	if not play.done then
		play.done = "bump"
		table.insert(facts, { what = "bump", x = play.x, z = play.z })
	end
	visit.moved = true
	return if play.done == "over" then 1 else 0
end

return Leap
