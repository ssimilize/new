-- The whole event with bots: one player or twenty, early or late, clever or lazy. Nobody is left out and nobody waits.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Event, Config = t.Shared("Hills", "Event"), t.Shared("Hills", "Config")
	local Bots = require("./bots")(t)

	local function facts(run, what)
		local n = 0
		for _, fact in run.facts do
			n += if fact.what == what then 1 else 0
		end
		return n
	end

	local function whole(label, run, least, most)
		if facts(run, "pop") ~= 3 or facts(run, "over") ~= 1 then
			error(label .. ": it did not pop three times")
		elseif run.seconds < least or run.seconds > most then
			error(label .. ": " .. math.floor(run.seconds) .. " seconds")
		end
		for _, b in run.bots do
			if not Event.helped(run.event, b.user) then
				error(label .. ": somebody who played was no helper: " .. (run.event.help[b.user] or 0))
			end
		end
	end

	describe("A Hill", function()
		it("goes through its four bodies for one player with three lights, and for twenty", function()
			for _, row in Config.Rows do
				for _, people in { 1, 2, 3, 6, 12, 20 } do
					local all = 0
					for seed = 1, 4 do
						local label = row.name .. ", " .. people .. " players, seed " .. seed
						local run = Bots.run(people, 3, seed, { row = row })
						whole(label, run, 100, 420)
						all += run.seconds / 4
					end
					-- Two to five minutes: a story, not a chore.
					if all < 120 or all > 330 then
						error(
							row.name
								.. ", "
								.. people
								.. " players: "
								.. math.floor(all)
								.. " seconds on average"
						)
					end
				end
			end
		end)

		it("is never too hard for the ones who have only one light", function()
			for _, row in Config.Rows do
				for _, people in { 1, 4, 20 } do
					whole(
						row.name .. ", " .. people .. " beginners",
						Bots.run(people, 1, 3, { row = row }),
						100,
						560
					)
				end
			end
		end)

		it("gives somebody who arrives late something to do within ten seconds", function()
			local slow = {}
			for seed = 1, 60 do
				local at = 5 + seed * 4
				local came, first = nil, nil
				Bots.run(12, 3, seed, {
					row = Config.Rows[seed % #Config.Rows + 1],
					late = function(n)
						return if n == 12 then at else n % 5
					end,
					watch = function(event, bots, now)
						local b, see = bots[12], event.see
						if not came and now >= at and see.mood ~= "home" and see.mood ~= "wake" then
							local x, z = Event.at(see.leg, now)
							b.x, b.z, came = x + 90, z + 40, now
							came = { now, see.mood, see.size }
						elseif came and not first and (event.help[12] or 0) > 0 then
							first = now - came[1]
						end
						return first ~= nil
					end,
				})
				if came then
					first = first or 99
					if first > 10 then
						table.insert(slow, string.format("%s%d %.0f", came[2], came[3], first))
					end
				end
			end
			if #slow > 0 then
				error("waited longer than ten seconds: " .. table.concat(slow, ", "))
			end
		end)

		it("pays nobody for standing about", function()
			local run = Bots.run(8, 3, 5, {
				play = function(b, see, row, now, dt)
					if b.user > 4 then
						Bots.play(b, see, row, now, dt)
					else -- in the middle of it, as a horse, and asleep
						b.x, b.z, b.moved, b.tap, b.pull = row.x, row.z, 0, 0, 0
					end
				end,
			})
			expect(facts(run, "pop")).toBe(3) -- and four sleepers do not hold up the others
			for user = 1, 4 do
				expect(Event.share(run.event, user)).toBe(0)
				expect(Event.helped(run.event, user)).toBe(false)
			end
		end)

		it("counts who holds an itch or pulls, and nobody else", function()
			local most, back, was, mood = 0, 0, 0, ""
			local function some(count, last)
				return function(b, see, row, now, dt)
					if b.user <= count and now < last then
						Bots.play(b, see, row, now, dt)
					else -- sixteen look on from right beside it; the others go home
						b.x, b.z, b.moved, b.tap, b.pull = row.x + 60, row.z + 90, 0, 0, 0
					end
				end
			end
			Bots.run(20, 3, 7, {
				play = some(4, 1e9),
				watch = function(event)
					local see = event.see
					most = math.max(most, see.people)
					-- What is done stays done, whoever comes or goes.
					if see.mood == mood then
						back = math.max(back, was - math.max(see.pulled, see.caught))
					end
					was, mood = math.max(see.pulled, see.caught), see.mood
				end,
			})
			expect(most).toBe(4)
			expect(back).toBe(0)
			local after
			Bots.run(12, 3, 7, {
				play = some(12, 60),
				watch = function(event, _, now)
					after = after or now > 60 + Config.ACTIVE + 1 and event.see.people or nil
				end,
			})
			expect(after).toBe(1)
		end)

		it("lies down again when nobody comes", function()
			local run = Bots.run(0, 3, 1)
			expect(facts(run, "pop")).toBe(0)
			expect(run.facts[#run.facts].alone).toBe(true)
			expect(run.seconds < 260).toBe(true)
		end)

		it("waits for whoever is on her way, and only as long as nobody has touched it", function()
			local rng = {
				Int = function(_, a)
					return a
				end,
			}
			local event, now = Event.new(Config.Rows[1], 0, rng, true), 0
			local function on(seconds, people)
				for _ = 1, seconds * 5 do
					now += 0.2
					Event.step(event, now, 0.2, people)
				end
			end
			on(Config.WAKE + 5, {})
			expect(event.see.mood).toBe("itch")
			expect(Event.lonely(event, now)).toBe(false) -- it has time
			on(math.floor(event.see.till - now), {})
			expect(Event.lonely(event, now)).toBe(true)
			local ends = event.ends
			for _ = 1, 18 do
				Event.wait(event, 5)
				on(5, {})
			end
			expect(event.over == true).toBe(false)
			expect(event.ends).toBe(ends + 90)
			on(3, {})
			expect(event.over).toBe(true)
		end)
	end)
end
