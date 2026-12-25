-- The hour as numbers: who reaches it when. The players here give as real ones do, not as often as the clock allows.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hour = t.Shared("Warm", "Config"), t.Shared("Warm", "Hour")
	local STAND = { x = 0, z = 0, r = 0 }

	-- every = { seconds between two glows of each player }: false = he is there and does nothing. -> hours until she is warm (nil: more than 4)
	local function plays(every)
		local warm = 0
		for n = 0, 3 do
			local at = n * Config.EVERY
			local hour = Hour.new("toon", STAND, at, warm)
			for now = at, at + Config.LONG + 1 do
				for user, gap in every do
					if gap and (now - at) % gap == (user * 37) % gap then
						Hour.give(hour, user, now, #every)
					end
				end
				for _, fact in Hour.step(hour, now, #every) do
					if fact.what == "warm" then
						return n + (now - at) / 3600
					end
				end
			end
			expect(hour.see.phase).toBe("sleepy")
			expect(hour.see.warm >= warm).toBe(true)
			warm = hour.see.warm
		end
		return nil
	end
	local function crowd(n, share, gap)
		local list = {}
		for i = 1, n do
			list[i] = if i <= math.ceil(n * share) then gap else false
		end
		return list
	end

	describe("Her hour", function()
		it(
			"somebody alone who comes back whenever she can does it in one, at leisure in the second",
			function()
				expect(plays({ 185 }) <= 1).toBe(true)
				local slow = plays({ 600 })
				expect(slow > 1 and slow <= 2).toBe(true)
			end
		)

		it("five and twenty reach it in one hour when half of them come now and then", function()
			for _, n in { 5, 12, 20 } do
				local took = plays(crowd(n, 0.5, 360))
				expect(took ~= nil and took > 0.4 and took <= 1).toBe(true)
			end
		end)

		it("twenty who all give at once do not do it in ten minutes", function()
			expect(plays(crowd(20, 1, 180)) > 0.35).toBe(true)
		end)

		it("nobody does it for you, and one light is enough to be followed", function()
			expect(plays({ false })).toBe(nil)
			local hour = Hour.new("toon", STAND, 0)
			Hour.give(hour, 1, 1, 1)
			for now = 1, 600 do
				Hour.step(hour, now, 1)
			end
			expect(hour.see.folk >= 3).toBe(true)
		end)

		it("whoever joins never makes her colder, and nobody gives twice in three minutes", function()
			local hour = Hour.new("toon", STAND, 0)
			expect(Hour.give(hour, 1, 10, 1)).toBe(nil)
			local before = hour.see.warm
			expect(Hour.give(hour, 1, 60, 20)).toBe("rest")
			Hour.step(hour, 61, 20)
			expect(hour.see.warm >= before).toBe(true)
			expect(Hour.give(hour, 1, 191, 20)).toBe(nil)
		end)

		it("goes through call, growing, stars and nap by its clock, and waits for the sky", function()
			local hour = Hour.new("toon", STAND, 0, 0.99)
			Hour.give(hour, 1, 5, 1)
			local seen = {}
			for now = 6, 1200 do
				for _, fact in Hour.step(hour, now, 1) do
					table.insert(seen, fact.what)
					if fact.what == "warm" then
						Hour.claim(hour, now + 100)
					elseif fact.what == "call" then
						expect(now >= 106).toBe(true)
					elseif fact.what == "over" then
						break
					end
				end
			end
			expect(table.concat(seen, " ")).toBe("warm call rise up down nap over")
		end)

		it("one land after the other", function()
			local n, at = Hour.at(Config.EVERY * 5 + 10)
			expect(n == 5 and at == Config.EVERY * 5).toBe(true)
			n, at = Hour.at(Config.EVERY * 5 + Config.LONG)
			expect(n == 6 and at == Config.EVERY * 6).toBe(true)
			local open = { "toon", "plush", "jelly" }
			expect(Hour.land(5, open) ~= Hour.land(6, open)).toBe(true)
		end)
	end)
end
