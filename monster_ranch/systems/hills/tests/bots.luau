--# selene: allow(mixed_table)
-- Simple players for a Hill: each looks at what everybody can see (event.see), picks a job and rides there at the speed of its body.
local SPEED = { [0] = 20, 60, 36, 44 }

return function(t)
	local Config, Event, Rng = t.Shared("Hills", "Config"), t.Shared("Hills", "Event"), t.Package("Rng")
	local Bots = {}

	-- pool: how much Big each has. late: seconds after the gong at which the n-th one hears of it.
	function Bots.new(count: number, pool: number, seed: number, late: ((number) -> number)?, at: any?)
		at = at or Config.Rows[1]
		local rng = Rng.new(seed)
		local list = {}
		for n = 1, count do
			local a = rng:Next() * 6.28
			local far = 200 + rng:Next() * 700
			table.insert(list, {
				user = n,
				x = at.x + math.cos(a) * far,
				z = at.z + math.sin(a) * far,
				size = 1,
				lights = 1,
				pool = pool,
				moved = 0,
				tap = 0,
				pull = 0,
				wait = (if late then late(n) else rng:Next() * 5),
				job = n,
			})
		end
		return list, rng
	end

	local function toward(b, x, z, dt)
		local dx, dz = x - b.x, z - b.z
		local d = math.sqrt(dx * dx + dz * dz)
		local step = math.min(d, SPEED[b.size] * dt)
		if d > 0.01 then
			b.x, b.z = b.x + dx / d * step, b.z + dz / d * step
		end
		b.moved = step
		return d
	end
	local COST = { [0] = 0, 1, 3, 8 }
	local function wear(b, size)
		while COST[size] > b.pool do
			size -= 1
		end
		b.size, b.lights = size, COST[size]
	end

	function Bots.play(b, see, row, now, dt)
		b.moved, b.tap, b.pull = 0, 0, 0
		b.wait -= dt
		if b.wait > 0 then
			return
		end
		local x, z = Event.at(see.leg, now)
		local away = math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2)
		if see.mood == "itch" then
			local open = {}
			for i, done in see.spots do
				local spot = row.spots[i]
				if done and done < 100 and COST[if spot.kind == "light" then 1 else spot.size] <= b.pool then
					table.insert(open, i)
				end
			end
			if #open == 0 then
				return
			end
			local spot = row.spots[open[b.job % #open + 1]]
			local sx, sz = Event.world(row, spot.x, spot.z)
			local d = math.sqrt((b.x - sx) ^ 2 + (b.z - sz) ^ 2)
			if d > spot.r * 0.7 then
				wear(b, 1)
				b.lap = false
				toward(b, sx, sz, dt)
			else
				wear(b, if spot.kind == "light" then 3 else spot.size)
				if spot.kind == "run" then -- to and fro along the back
					b.way = ((b.way or 0) + dt) % 2
					local side = if b.way < 1 then 1 else -1
					toward(b, sx + side * spot.r * 0.6, sz, dt)
				end
			end
		elseif see.mood == "laugh" or see.mood == "feast" then
			if away > 60 then
				wear(b, 1)
				toward(b, x, z, dt)
			end
			b.pull = if away < 105 then dt else 0
		elseif see.mood == "run" and see.size == 2 then
			if away > 90 then
				wear(b, 1)
				toward(b, x, z, dt)
			else
				wear(b, 2)
			end
		elseif see.mood == "run" then
			wear(b, 1)
			local leg = see.leg
			toward(b, (x + leg.x1) / 2, (z + leg.z1) / 2, dt)
		elseif see.mood == "hide" then
			wear(b, 1)
			local h = row.hides[(b.job + math.floor(now / 3)) % #row.hides + 1]
			toward(b, h[1], h[2], dt)
		end
	end

	-- Plays a whole Hill. -> { seconds, moods = { { mood, size, seconds } }, facts, event }
	function Bots.run(count, pool, seed, o)
		o = o or {}
		local row = o.row or Config.Rows[1]
		local bots, rng = Bots.new(count, pool, seed, o.late, row)
		local event = Event.new(row, 0, rng, o.called)
		local dt, now = 0.2, 0
		local moods, all, since = {}, {}, 0
		while not event.over and now < 900 do
			now += dt
			for _, b in bots do
				(o.play or Bots.play)(b, event.see, row, now, dt)
			end
			local was, size = event.see.mood, event.see.size
			for _, fact in Event.step(event, now, dt, bots) do
				table.insert(all, fact)
			end
			if o.watch and o.watch(event, bots, now) then
				break
			end
			if event.see.mood ~= was or event.over then
				table.insert(moods, { mood = was, size = size, seconds = now - since })
				since = now
			end
		end
		return { seconds = now, moods = moods, facts = all, event = event, bots = bots }
	end

	return Bots
end
