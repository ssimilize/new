--[[
	Thump (only the sheep): they stand on one end of a seesaw. Whoever comes down on the other end, out of a jump, throws all five of them into the
	air: a hill so high that the coat flies off, a kitten just so that they hiccup.

	play = { n, at = the last time somebody landed, high = studs they fly }
	Facts  { what = "thump", user, high, x, z }
	Thump.fly(play, now) -> studs, share      where they are over their end of the plank
]]

local Thump = { id = "thump", size = 2, need = 7, own = "sheep", any = true }

Thump.AHEAD, Thump.REACH = 122, 24 -- the pad
Thump.TIP = 9 -- studs their end is lower than the pad while they stand on it
local WORTH = { [0] = 0.3, [1] = 0.7, [2] = 1.2, [3] = 2.6 }
local HIGHS = { [0] = 5, [1] = 17, [2] = 42, [3] = 84 }
local FROM = 3.5 -- studs one has to come down from
local GRAVITY = 95

function Thump.spot(see: any): (number, number)
	return see.x - see.fx * Thump.AHEAD, see.z - see.fz * Thump.AHEAD
end

function Thump.begin(visit: any, now: number)
	visit.mem = { who = {} }
	visit.see.play = { n = 0, at = now - 60, high = 0 }
end

function Thump.fly(play: any, now: number): (number, number)
	if play.high <= 0 then
		return 0, 1
	end
	local long = 2 * math.sqrt(2 * play.high / GRAVITY)
	local t = math.clamp((now - play.at) / long, 0, 1)
	return play.high * 4 * t * (1 - t), t
end

function Thump.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, who, work = visit.see, visit.mem.who, 0
	local x, z = Thump.spot(see)
	for _, me in folk do
		local top, up = who[me.user] or 0, me.up or 0
		local near = (me.x - x) ^ 2 + (me.z - z) ^ 2 < Thump.REACH ^ 2
		if up < 1.5 then
			if top >= FROM and near then
				work += WORTH[me.size]
				helps(visit, me.user, 2 + 2 * me.size)
				table.insert(
					facts,
					{ what = "thump", user = me.user, high = HIGHS[me.size], x = me.x, z = me.z }
				)
				-- Whoever lands while they are still flying only counts when it goes higher.
				if HIGHS[me.size] > Thump.fly(see.play, now) then
					see.play = { n = see.play.n + 1, at = now, high = HIGHS[me.size] }
					visit.moved = true
				end
			end
			who[me.user] = 0
		else
			who[me.user] = math.max(top, up)
		end
	end
	return work
end

return Thump
