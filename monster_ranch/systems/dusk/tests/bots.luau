--[[
	Simple players for a visit: they do what is to be seen, in the size that is asked, and run no faster than one can. For the specs and for the
	stills (labs/hollow/giant).

		local Bots = require("./bots")(Wishes)
		Bots.new(see, count, pool?) -> folk            around him, as horses; pool = lights of each
		Bots.step(folk, see, now, dt)                  one moment further; every wish has its way below
]]
local SPEED = { [0] = 20, [1] = 60, [2] = 36, [3] = 44 }
local COST = { [0] = 0, [1] = 1, [2] = 3, [3] = 8 }

return function(Wishes: any): any
	local Bots = {}

	local function near(see: any, ahead: number, aside: number): (number, number)
		local x, z = -see.fx, -see.fz
		return see.x + x * ahead + z * aside, see.z + z * ahead - x * aside
	end

	-- id -> fn(me, see, now, n, count) -> x, z, size
	local WAYS: { [string]: any } = {
		wobble = function(_, see, _, n)
			return Wishes.seat(see, n % Wishes.SEATS + 1)
		end,
		race = function(_, see, now)
			return Wishes.star(see, now + 0.5)
		end,
		hug = function(_, see)
			return Wishes.biscuit(see)
		end,
		cherry = function(_, see, now, n)
			return Wishes.cake(see, (n + math.floor(now / 9)) % Wishes.CAKES + 1)
		end,
		tower = function(me, see, _, n, count)
			if count < see.plates and n == 1 then -- too few: her second house stays on the last one
				local px, pz = Wishes.plate(see, see.plates)
				me.pals = { { x = px, z = pz, size = 2 } }
			end
			return Wishes.plate(see, (n - 1) % see.plates + 1)
		end,
		-- Waits in the grass before her; when the paw hangs over her she turns away from its middle.
		mouse = function(me, see, now, n, count)
			local play = see.play
			local dx, dz = me.x - play.x, me.z - play.z
			local far = math.sqrt(dx * dx + dz * dz)
			if not play.done and far < 24 and now > play.from + 0.35 then
				return me.x + dx / math.max(far, 0.1) * 30, me.z + dz / math.max(far, 0.1) * 30
			end
			return near(
				see,
				105 + 12 * math.sin(now + n),
				(n - (count + 1) / 2) * 14 + 9 * math.cos(now * 0.7)
			)
		end,
		cradle = function(me, see, _, n, count)
			local Own = Wishes.ById.cradle
			local x, z = Own.high(see)
			if count == 1 then
				me.pals = { { x = x, z = z, size = 3, lights = 8 } }
			elseif n == 1 then
				return x, z, 3
			end
			return Own.low(see, see.play.k)
		end,
		-- Large under the lamp, and then small.
		glow = function(me, see, now, n, count)
			local x, z = Wishes.ById.glow.spot(see)
			local a = n / count * 6.28
			local large = if me.pool >= 8 and n % 2 == 1 then 3 elseif me.pool >= 3 then 2 else 1
			return x + 34 * math.cos(a),
				z + 34 * math.sin(a),
				if (now + n * 0.7) % 2.6 < 1.8 then large else 0
		end,
		-- One at a time goes where the outline is filled; the others wait beside the light.
		shade = function(me, see, _, n, count)
			local Own, play = Wishes.ById.shade, see.play
			if n == play.n % count + 1 then
				for _, size in { 2, 1, 3, 0 } do
					local x, z = Own.from(see, play, size)
					if x and COST[size] <= me.pool then
						return x, z, size
					end
				end
			end
			local x, z = near(see, 40 + 12 * n, 130 + 9 * (n % 3))
			return x, z, 1
		end,
		-- Stands in the ring and hops when the arm is about to come.
		skip = function(me, see, now, n, count)
			local a = (n - (count + 1) / 2) * math.min(0.5, 5 / count)
			local x, z = near(see, math.cos(a) * 122, math.sin(a) * 122)
			local pass = see.play.at + (a - math.pi) % (2 * math.pi) / (2 * math.pi) * see.play.long
			local size = if me.pool >= 3 then n % 3 else n % 2
			return x, z, size, if math.abs(pass - now) < 0.4 then 6 else 0
		end,
		-- Small under the ball, large when it touches.
		juggle = function(me, see, now, n)
			local ball = see.play[(n - 1) % #see.play + 1]
			local t = ball.at - now
			local a = n * 2.4
			return ball.x + 9 * math.cos(a),
				ball.z + 9 * math.sin(a),
				if t < 0.1 and t > -1 then (if me.pool >= 3 then 2 else 1) else 0
		end,
		-- Everybody who can be as large as the print stands on it.
		leap = function(me, see, _, n)
			local play = see.play
			if play and COST[play.size] <= me.pool then
				return play.x + n % 3 - 1, play.z + n % 2, play.size
			end
			local x, z = near(see, 150, 20 * n)
			return x, z, 1
		end,
		-- Jumps on the pad, again and again.
		thump = function(me, see, now, n, count)
			local x, z = Wishes.ById.thump.spot(see)
			local a = n / count * 6.28
			local far = if count == 1 then 0 else 14
			local up = math.max(0, math.sin((now + n * 0.4) * 3))
			return x + far * math.cos(a),
				z + far * math.sin(a),
				if me.pool >= 3 then 2 else 1,
				if up > 0.2 then 14 * up else 0
		end,
	}
	Bots.Ways = WAYS

	function Bots.new(see: any, count: number, pool: number?): { any }
		local folk = {}
		for n = 1, count do
			folk[n] = {
				user = n,
				x = see.x + 200 + n,
				z = see.z,
				up = 0,
				size = 1,
				lights = 1,
				pool = pool or 12,
				moved = 0,
			}
		end
		return folk
	end

	function Bots.step(folk: { any }, see: any, now: number, dt: number)
		for n, me in folk do
			me.moved, me.pals = 0, nil
			if see.mood == "wish" and now - see.since > 2 then
				local row = Wishes.ById[see.wish]
				local x, z, size, up = WAYS[row.id](me, see, now, n, #folk)
				me.size, me.up = size or row.size, up or 0
				me.lights = COST[me.size]
				local dx, dz = x - me.x, z - me.z
				local far = math.sqrt(dx * dx + dz * dz)
				local go = math.min(far, SPEED[me.size] * dt)
				me.moved = go
				if far > 0.1 then
					me.x += dx / far * go
					me.z += dz / far * go
				end
			end
		end
	end

	return Bots
end
