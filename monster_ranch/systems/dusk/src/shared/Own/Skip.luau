--[[
	Skip (only the kraken): he lays one arm out over the grass and turns it round like a skipping rope, and all the others he holds up. Whoever is in
	the ring jumps over it when it comes; it gets faster with every round. How large somebody is does not matter: a hill jumps, too.

	play = { n = round, at = it began behind him, long = seconds of this round }
	Facts  { what = "over", user }  { what = "tripped", user }
	Skip.angle(play, now) -> radians from his front to his left, where the arm is
]]

local Skip = { id = "skip", size = 1, need = 6, own = "kraken", any = true }

Skip.INNER, Skip.OUTER = 70, 178 -- the ring in which one can be hit
local HIGH = 2.6 -- studs over the ground: a kitten jumps twice as high
local HANGS = 2.8 -- whoever has not been on the ground for so long is flying, not jumping
local LATE = 0.2 -- so much later the server judges it: where somebody is comes over the net

function Skip.angle(play: any, now: number): number
	return math.pi + (now - play.at) / play.long * 2 * math.pi
end

function Skip.begin(visit: any, now: number)
	visit.mem = { up = {}, low = {}, last = now }
	visit.see.play = { n = 1, at = now + 1.6, long = 5 }
end

function Skip.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, mem, work = visit.see, visit.mem, 0
	local play = see.play
	for _, me in folk do
		local up = me.up or 0
		local list = mem.up[me.user] or { 0, 0, 0 }
		mem.up[me.user] = { up, list[1], list[2] }
		if up < 1.5 then
			mem.low[me.user] = now
		end
		local dx, dz = me.x - see.x, me.z - see.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far > Skip.INNER and far < Skip.OUTER then
			local ahead, aside = -(dx * see.fx + dz * see.fz), -(dx * see.fz - dz * see.fx)
			local pass = play.at
				+ (math.atan2(aside, ahead) - math.pi) % (2 * math.pi) / (2 * math.pi) * play.long
				+ LATE
			if mem.last < pass and pass <= now then
				local high = math.max(up, list[1], list[2])
				if high >= HIGH and now - (mem.low[me.user] or -9) < HANGS then
					work += 1
					helps(visit, me.user, 4)
					table.insert(facts, { what = "over", user = me.user })
				elseif high < HIGH then
					table.insert(facts, { what = "tripped", user = me.user })
				end
			end
		end
	end
	mem.last = now
	if now >= play.at + play.long + LATE then
		see.play = { n = play.n + 1, at = play.at + play.long, long = math.max(3.5, play.long - 0.25) }
		visit.moved = true
	end
	return work
end

return Skip
