--[[
	Glow (only the lamp fish): the lamp over his nose has gone out, and he is afraid of the dark. The light in a large body can be let go: whoever
	stands under his lamp and makes herself small sends it up into the shade. A hill that becomes a kitten is eight at once, a horse only one.

	play = { n = lights that have flown in }
	Facts  { what = "lit", user, n, x, z }
]]

local Glow = { id = "glow", size = 2, need = 9, own = "angler", any = true }

Glow.AHEAD, Glow.REACH = 112, 62 -- where the prints lie, and how far from there it still counts
local HELD = 0.5 -- seconds a body has to be large before its light is worth something
local MOST = 8 -- at once

function Glow.spot(see: any): (number, number)
	return see.x - see.fx * Glow.AHEAD, see.z - see.fz * Glow.AHEAD
end

function Glow.begin(visit: any)
	visit.mem = { who = {}, did = {} } -- did: has made herself large here
	visit.see.play = { n = 0 }
end

function Glow.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, who, work = visit.see, visit.mem.who, 0
	local x, z = Glow.spot(see)
	for _, me in folk do
		local was = who[me.user]
		local cost = me.lights
		local near = (me.x - x) ^ 2 + (me.z - z) ^ 2 < Glow.REACH ^ 2
		if near and was and cost > was.cost and not visit.mem.did[me.user] then
			visit.mem.did[me.user] = true
			helps(visit, me.user, 1) -- with twenty the lamp is full before everybody had her turn; who only stands there has nothing
		end
		if was and cost < was.cost then
			-- She was as large as that for a moment, and here.
			local n = if near
					and was.near
					and now - was.since >= HELD
				then math.min(MOST, was.cost - cost)
				else 0
			if n > 0 then
				work += n
				helps(visit, me.user, n * 2.5)
				table.insert(facts, { what = "lit", user = me.user, n = n, x = me.x, z = me.z })
			end
		end
		if not was or was.cost ~= cost or was.near ~= near then
			who[me.user] = { cost = cost, since = now, near = near }
		end
	end
	if work > 0 then
		see.play, visit.moved = { n = see.play.n + work }, true
	end
	return work
end

return Glow
