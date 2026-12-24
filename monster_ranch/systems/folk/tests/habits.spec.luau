-- The champions of Plush Hills and Jelly Lagoon: each keeps the promise of his sentence, and whoever knows it wins more often.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Habits, Brains = t.Shared("Folk", "Habits"), t.Shared("Ring", "Brains")
	local Cast, Rng = t.Shared("Folk", "Cast"), t.Package("Rng")

	local function beats(a, b)
		if a == 0 then
			return b >= 2
		elseif b == 0 then
			return a == 1
		end
		return a > b
	end

	-- One fight: `answer(seen) -> my body`; seen = all bodies he has had so far.
	local function fight(name, most, seed, beatsLong, answer)
		local rng = Rng.new(seed)
		local seen, mine, hit, last, hits = {}, -1, false, -1, 0
		local log = {}
		for beat = 1, beatsLong do
			local bodies = {}
			for body = 0, most do
				table.insert(bodies, body)
			end
			local body = Brains.pick(
				name,
				{ bodies = bodies, last = last, most = most, beat = beat, mine = mine, hit = hit },
				rng
			)
			local me = answer(seen, rng, hits)
			hit = beats(me, body)
			table.insert(log, { body = body, me = me, hit = hit, hurts = beats(body, me), hits = hits })
			hits += if hit then 1 else 0
			table.insert(seen, body)
			last, mine = body, me
		end
		return log
	end
	local function chance(most)
		return function(_, rng)
			return rng:Int(0, most)
		end
	end

	describe("The habits of champions", function()
		it("are rows of the ring, and every champion has one", function()
			for name in Habits do
				expect(Brains.Rows[name] ~= nil).toBe(true)
			end
			for _, one in Cast.Champions do
				expect(Brains.Rows[one.brain] ~= nil).toBe(true)
			end
		end)

		it("Mister Hold: what hit you comes back two beats later", function()
			for seed = 1, 20 do
				local log = fight("holds", 2, seed, 30, chance(2))
				for n = 1, 28 do
					if log[n].hurts then
						expect(log[n + 2].body).toBe(log[n].body)
					end
				end
			end
		end)

		it("Professor Darn: the first and the third are a pair, the one between is not", function()
			for seed = 1, 20 do
				local log = fight("socks", 2, seed, 30, chance(2))
				for n = 1, 28, 3 do
					expect(log[n + 2].body).toBe(log[n].body)
					expect(log[n + 1].body ~= log[n].body).toBe(true)
				end
			end
		end)

		it("Sir Thimble: braver with every star", function()
			for seed = 1, 20 do
				for _, beat in fight("courage", 3, seed, 30, chance(3)) do
					local low = math.min(2, beat.hits)
					expect(beat.body == low or beat.body == low + 1).toBe(true)
				end
			end
			for _, beat in fight("courage", 0, 1, 5, chance(0)) do
				expect(beat.body).toBe(0) -- shrunk to a kitten by a power: nothing breaks
			end
		end)

		it("Moo: never a kitten while the ring holds, then every second beat", function()
			for seed = 1, 20 do
				local log = fight("swims", 2, seed, 30, chance(2))
				local dives = false
				for _, beat in log do
					if beat.hits < 2 then
						expect(beat.body > 0).toBe(true)
					else
						dives = not dives
						expect(beat.body).toBe(if dives then 0 else 2)
					end
				end
			end
		end)

		it("Custard: hit he is a kitten, and one larger after he has hit you", function()
			for seed = 1, 20 do
				local log = fight("nerves", 2, seed, 30, chance(2))
				for n = 1, 29 do
					if log[n].hit then
						expect(log[n + 1].body).toBe(0)
					elseif log[n].hurts then
						expect(log[n + 1].body).toBe(math.min(2, log[n].body + 1))
					end
				end
			end
		end)

		it("Pulpino: horse, house, kitten in turn, the other way round after a star", function()
			for seed = 1, 20 do
				local log = fight("juggles", 2, seed, 30, chance(2))
				expect(log[1].body).toBe(1)
				for n = 1, 29 do
					local way = if log[n + 1].hits % 2 == 0 then 1 else -1
					expect(log[n + 1].body).toBe((log[n].body + way) % 3)
				end
			end
		end)

		it(
			"whoever has understood him hits two times in three and more; guessing hits one in three",
			function()
				local function share(name, answer)
					local hits, all = 0, 0
					for seed = 1, 60 do
						for _, beat in fight(name, 2, seed, 12, answer) do
							hits += if beat.hit then 1 else 0
							all += 1
						end
					end
					return hits / all
				end
				local to = { [0] = 1, [1] = 2, [2] = 0 }
				local reader = {
					juggles = function(seen, _, hits)
						local last = seen[#seen]
						return if last then to[(last + (if hits % 2 == 0 then 1 else -1)) % 3] else 2
					end,
					swims = function(seen, _, hits)
						local last = seen[#seen]
						if hits < 2 then
							return if last == 2 then 2 else 0
						end
						return if last == 0 then 0 else 1
					end,
				}
				for name, read in reader do
					expect(share(name, read) > 0.66).toBe(true)
					local blind = share(name, chance(2))
					expect(blind > 0.2 and blind < 0.45).toBe(true)
				end
			end
		)
	end)
end
