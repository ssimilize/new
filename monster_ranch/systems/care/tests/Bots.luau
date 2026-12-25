--[[
	Bots: somebody who does what the hint says, at the speed of a real body: how long a care takes with so many players, without a server.
		Bots.play(M, options) -> { seconds, facts = { [what] = n }, play }
		    M = the module of a kind; n = players, rng, site, most = seconds, Site = shared/Site, with site; does(user, hint, me, now) -> hint | nil (somebody lazier, or who errs),
		    now, wide = where it begins, frame(play, bots, facts, now, dt) -> true: enough (scenes)
]]
local Bots = {}
local Site: any

local SPEED = { [0] = 20, [1] = 60, [2] = 36, [3] = 44 }
local JUMP = { [0] = 40, [1] = 62, [2] = 80, [3] = 140 }
local TURNS = 0.5 -- seconds it takes to see what is wanted and to change

function Bots.play(M: any, o: any): any
	Site = o.Site
	local play = M.new(o.rng, o.site)
	local bots, facts = {}, {}
	for n = 1, o.n or 1 do
		bots[n] = {
			user = n,
			x = (n - 1) * 6 - 20,
			z = 80,
			up = 0,
			vy = 0,
			size = 0,
			was = 0,
			moved = 0,
			wait = 0,
			y = 0,
		}
	end
	local now, dt = o.now or 1000, 0.1
	local start = now
	play.at = now
	while now - start < (o.most or 900) do
		now += dt
		for n, me in bots do
			me.was, me.moved = me.size, 0
			me.carry = play.carry and play.carry["u" .. me.user]
			me.n = n
			if o.site then
				local wx, wz = Site.out(o.site, me.x, me.z)
				me.hx, me.hz = Site.hill(o.site, wx, wz)
			end
			local hint = M.hint(play, me, now, o.site)
			if o.does then
				hint = o.does(n, hint, me, now)
			end
			if me.up > 0 or me.vy > 0 then
				me.up += me.vy * dt
				me.vy -= 140 * dt
				if me.up <= 0 then
					me.up, me.vy = 0, 0
				end
			end
			if hint then
				if me.size ~= hint.size then
					me.wait += dt
					if me.wait > TURNS then
						me.size, me.wait = hint.size, 0
					end
				end
				local dx, dz = hint.x - me.x, hint.z - me.z
				local d = math.sqrt(dx * dx + dz * dz)
				local step = math.min(SPEED[me.size] * 0.8 * dt, d)
				if d > 0.5 then
					me.x += dx / d * step
					me.z += dz / d * step
					me.moved = step
				end
				if hint.push and d < 6 then
					me.moved = 2
				end
				local goes = hint.jump and me.wait == 0 and d < 8
				if hint.beat and d < 14 and me.size == hint.size then
					local _, share = M.beat(play, now)
					local air = 2 * JUMP[me.size] / 140
					goes = math.abs((1 - share) * M.BEAT - air) < 0.06 and now > play.drum - M.BEAT
				end
				if goes and me.up <= 0 then
					me.vy, me.up = JUMP[me.size], 0.1
				end
			end
		end
		play.hands = #bots
		local told = M.step(play, now, dt, bots, o.rng, o.site)
		if o.frame and o.frame(play, bots, told, now, dt) then
			return { seconds = nil, facts = facts, play = play }
		end
		for _, fact in told do
			facts[fact.what] = (facts[fact.what] or 0) + 1
			facts.last = now - start
			if o.tell then
				o.tell(fact, now - start)
			end
			if fact.what == "done" then
				return { seconds = now - start, facts = facts, play = play }
			end
		end
	end
	return { seconds = nil, facts = facts, play = play }
end

return Bots
