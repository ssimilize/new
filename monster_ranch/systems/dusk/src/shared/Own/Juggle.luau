--[[
	Juggle (only the kraken): he throws his balls so high that they come down in the meadow. Whoever sits under one as a kitten and grows in the moment
	it touches her sends it back up to him; too early it rolls off, too late it is flat. More balls at once when there are more people.

	play = { { n, x, z, from, at, done = nil | "up" | "flat" } }      ball by ball: thrown at `from`, down at `at`
	Facts  { what = "up", user, i, x, z }  { what = "splat", i, x, z }
]]

local Config = require(script.Parent.Parent.Config)

local Juggle = { id = "juggle", size = 0, need = 4, few = 1.7, own = "kraken", any = true }

Juggle.FLIES = 2.9
Juggle.REACH = 24 -- from the middle of the shadow
Juggle.BEFORE, Juggle.AFTER = 0.7, 0.5 -- of the moment it touches
local BACK = 1.5 -- until he has it again, and throws

local function throw(visit: any, now: number, i: number)
	local see, rng = visit.see, visit.rng
	local a = (rng:Next() - 0.5) * 2.1 + (i - 1) * 0.5
	local far = 118 + rng:Next() * 58
	local x, z = -see.fx, -see.fz
	local ahead, aside = math.cos(a) * far, math.sin(a) * far
	local old = see.play[i]
	see.play[i] = {
		n = (old and old.n or 0) + 1,
		x = see.x + x * ahead + z * aside,
		z = see.z + z * ahead - x * aside,
		from = now,
		at = now + Juggle.FLIES,
	}
	visit.moved = true
end

function Juggle.begin(visit: any, now: number, folk: { any })
	visit.mem = { who = {} }
	visit.see.play = {}
	local see, near = visit.see, 0
	for _, me in folk do
		if (me.x - see.x) ^ 2 + (me.z - see.z) ^ 2 < Config.NEAR ^ 2 then
			near += 1
		end
	end
	for i = 1, if near >= 9 then 3 elseif near >= 4 then 2 else 1 do
		throw(visit, now + 0.8 + (i - 1) * 1.3, i)
	end
end

function Juggle.step(visit: any, now: number, _dt: number, folk: { any }, facts: { any }, helps: any): number
	local see, who, work = visit.see, visit.mem.who, 0
	for _, me in folk do
		local was = who[me.user]
		if not was then
			was = { size = me.size, grew = -99, by = 0 }
			who[me.user] = was
		end
		if me.size > was.size then
			was.grew, was.by = now, me.size - was.size
		end
		was.size = me.size
	end
	for i, ball in see.play do
		if ball.done then
			if now >= ball.at + BACK + (if ball.done == "flat" then 0.6 else 0) then
				throw(visit, now, i)
			end
		elseif now >= ball.at then
			for _, me in folk do
				local was = who[me.user]
				if
					not ball.done
					and was.grew >= ball.at - Juggle.BEFORE
					and was.grew <= ball.at + Juggle.AFTER
					and (me.x - ball.x) ^ 2 + (me.z - ball.z) ^ 2 < Juggle.REACH ^ 2
				then
					ball.done = "up"
					work += if was.by >= 2 then 1 else 0.6
					was.grew = -99
					helps(visit, me.user, 7)
					table.insert(facts, { what = "up", user = me.user, i = i, x = ball.x, z = ball.z })
				end
			end
			if not ball.done and now > ball.at + Juggle.AFTER then
				ball.done = "flat"
				table.insert(facts, { what = "splat", i = i, x = ball.x, z = ball.z })
			end
			visit.moved = visit.moved or ball.done ~= nil
		end
	end
	return work
end

return Juggle
