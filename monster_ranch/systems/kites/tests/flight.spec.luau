-- The flight as pure rules: four sizes that fly differently, gusts that are told ahead, and who catches how much.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Kites", "Config")
	local Wind = t.Shared("Kites", "Wind")
	local Flight = t.Shared("Kites", "Flight")
	local FRAME = 1 / 30

	-- Four minutes with somebody who chooses a size: brain(now, kite, items, gusts) -> size
	local function plays(seed, brain, long)
		long = long or Config.LONG
		local gusts = Wind.gusts(seed, long)
		local items = Wind.stream(seed, 1, gusts, long)
		local kite = Flight.new(0)
		local got = { items = items, caught = 0, snaps = 0, sheep = 0, bumps = 0, idle = 0, sheeps = 0 }
		local taken, was, size = {}, 0, 1
		local now = 0
		while now < long do
			now += FRAME
			size = brain(now, kite, items, gusts, size)
			if Flight.step(kite, FRAME, now, size, 0, gusts) >= 1 then
				got.snaps += 1
				kite.sheep = false
				Flight.snap(kite, now, Config.HAY[2])
			end
			local seen = false
			for _, item in items do
				local x, y = Wind.item(item, now)
				if x and not taken[item.id] then
					seen = true
					if Flight.touches(kite, size, x, y) and not (item.kind == "sheep" and kite.sheep) then
						taken[item.id] = true
						if item.kind == "sheep" then
							kite.sheep, kite.fell = true, 0
							got.sheeps += 1
						else
							got.caught += 1
							kite.tail += 1
						end
					end
				end
			end
			was = if seen then 0 else was + FRAME
			if now < long - Config.FEAST.long then
				got.idle = math.max(got.idle, was)
			end
			local laid = kite.sheep and Flight.laid(kite, size)
			if laid then
				kite.sheep = false
				got[if laid == "gently" then "sheep" else "bumps"] += 1
			end
		end
		got.share = got.caught / #items
		return got
	end

	-- Looks at what comes next and at the trees, and needs a third of a second for both.
	local function careful(delay)
		local wish, since = 1, 0
		return function(now, kite, items, gusts, size)
			local want = size
			local gust = Wind.next(gusts, now)
			local told = gust and now > gust.at - Config.TELLS
			local soon = nil
			for _, item in items do
				if item.at > now - 0.25 and not soon then
					soon = item
				end
			end
			if soon then
				want = 3 - soon.lane
			end
			if kite.sheep and not told then
				want = if kite.y > 23 then 1 else 2
			end
			if told and gust then
				want = math.max(want, gust.need)
			end
			if want ~= wish then
				wish, since = want, now
			end
			return if now - since >= delay then wish else size
		end
	end
	local function sleepy()
		return 1
	end

	local function settle(size, from)
		local kite = Flight.new(0)
		local now = 0
		for _ = 1, 150 do
			now += FRAME
			Flight.step(kite, FRAME, now, from, 0, {})
		end
		local start, trace = kite.y, {}
		for _ = 1, 150 do
			now += FRAME
			Flight.step(kite, FRAME, now, size, 0, {})
			table.insert(trace, kite.y)
		end
		return start, trace, kite
	end

	describe("Four sizes in the wind", function()
		it("answers within a tenth of a second, whatever is chosen", function()
			for from = 0, 2 do
				for to = 0, 2 do
					if from ~= to then
						local start, trace = settle(to, from)
						expect(math.sign(trace[3] - start)).toBe(if to < from then 1 else -1)
						expect(math.abs(trace[6] - start) > 0.5).toBe(true)
					end
				end
			end
		end)
		it("a kitten shoots up past its place, a horse glides there, a house sinks", function()
			local _, kitten = settle(0, 2)
			local top = 0
			for _, y in kitten do
				top = math.max(top, y)
			end
			expect(top > Config.SIZES[1].high + 4).toBe(true)
			local _, horse, kite = settle(1, 0)
			expect(math.abs(horse[#horse] - Config.SIZES[2].high) < 1.5).toBe(true)
			for _, y in horse do
				expect(y > Config.SIZES[2].high - 2.5).toBe(true)
			end
			expect(kite.mode).toBe("fly")
			local _, house = settle(2, 1)
			expect(house[60] < 12).toBe(true)
		end)
		it("is shaken less with a tail", function()
			local function shaken(tail)
				local kite, now, sum, last = Flight.new(0), 0, 0, 0
				kite.tail = tail
				for n = 1, 600 do
					now += FRAME
					Flight.step(kite, FRAME, now, 0, 0, {})
					if n > 200 then
						sum += math.abs(kite.vx - last)
					end
					last = kite.vx
				end
				return sum
			end
			expect(shaken(12) < 0.7 * shaken(0)).toBe(true)
		end)
	end)

	describe("A gust", function()
		it("is told a second before, and a great one twice as loud", function()
			for seed = 1, 20 do
				local gusts = Wind.gusts(seed, Config.LONG)
				expect(#gusts > 18 and #gusts < 32).toBe(true)
				expect(gusts[1].need).toBe(1)
				expect(gusts[2].need).toBe(1)
				for n, gust in gusts do
					expect(Wind.bends(gusts, gust.at - Config.TELLS - 0.05) < 0.35).toBe(true)
					expect(Wind.bends(gusts, gust.at - 0.45) > (if gust.need == 2 then 1.4 else 0.75)).toBe(
						true
					)
					expect(n == 1 or gust.at - gusts[n - 1].at >= Config.GUSTS.least).toBe(true)
				end
			end
		end)
		it("tears the rope of whoever is too small, and of nobody else", function()
			for need = 1, 2 do
				for size = 0, 3 do
					local gusts = { { at = 5, need = need, long = Config.GUSTS.long } }
					local kite, now, torn = Flight.new(0), 0, false
					for _ = 1, 240 do
						now += FRAME
						torn = torn or Flight.step(kite, FRAME, now, size, 0, gusts) >= 1
					end
					expect(torn).toBe(size < need)
				end
			end
		end)
		it("costs under five seconds, and then she is up again", function()
			expect(Flight.LOST < 5).toBe(true)
			local kite = Flight.new(0)
			Flight.snap(kite, 10, Config.HAY[1])
			local now = 10
			while now < 10 + Flight.LOST - 0.1 do
				now += FRAME
				Flight.step(kite, FRAME, now, 1, 0, {})
				expect(Flight.flies(kite)).toBe(false)
			end
			for _ = 1, 45 do
				now += FRAME
				Flight.step(kite, FRAME, now, 1, 0, {})
			end
			expect(Flight.flies(kite)).toBe(true)
			expect(kite.y > 12).toBe(true)
		end)
	end)

	describe("What flies past", function()
		it("is never asked for in a size the gust forbids, and never keeps anybody waiting", function()
			for seed = 1, 12 do
				local gusts = Wind.gusts(seed, Config.LONG)
				for _, item in Wind.stream(seed, 3, gusts, Config.LONG) do
					for _, gust in gusts do
						if item.at > gust.at - 0.6 and item.at < gust.at + gust.long + 0.4 then
							expect(3 - item.lane >= gust.need).toBe(true)
						end
					end
				end
			end
			expect(plays(4, sleepy).idle < 3).toBe(true)
		end)
		it("a careful one catches much, a sleepy one little", function()
			local good, slow, torn, dull = 0, 0, 0, 0
			for seed = 1, 10 do
				local one, two = plays(seed, careful(0.33)), plays(seed, sleepy)
				good += one.share / 10
				slow += two.share / 10
				torn += one.snaps
				dull += two.snaps
				expect(one.sheep >= 2).toBe(true)
				expect(two.sheep).toBe(0)
			end
			if good <= 0.75 or slow >= 0.45 or torn > 5 or dull <= 40 then
				error(string.format("careful %.2f, sleepy %.2f, ropes %d and %d", good, slow, torn, dull))
			end
			expect(good > 0.75).toBe(true)
			expect(slow < 0.45).toBe(true)
			expect(torn <= 5).toBe(true)
			expect(dull > 40).toBe(true)
		end)
		it("is the same for everybody who asks", function()
			local gusts = Wind.gusts(7, 240)
			expect(Wind.stream(7, 2, gusts, 240)).toEqual(Wind.stream(7, 2, gusts, 240))
			expect(Wind.stream(7, 2, gusts, 240)[3].at ~= Wind.stream(7, 3, gusts, 240)[3].at).toBe(true)
		end)
	end)

	describe("A sheep", function()
		local function down(way)
			local kite, now = Flight.new(0), 0
			kite.sheep = true
			local function live(size, seconds)
				for _ = 1, seconds * 30 do
					now += FRAME
					Flight.step(kite, FRAME, now, size, 0, {})
					local laid = Flight.laid(kite, size)
					if laid then
						return laid
					end
				end
				return nil
			end
			for _, step in way do
				local laid = live(step[1], step[2])
				if laid then
					return laid
				end
			end
			return nil
		end
		it("wants to be set down by way of the horse", function()
			expect(down({ { 0, 3 }, { 1, 2 }, { 2, 2 } })).toBe("gently")
			expect(down({ { 0, 3 }, { 2, 2 } })).toBe("bump")
			expect(down({ { 1, 5 } })).toBeNil()
		end)
	end)
end
