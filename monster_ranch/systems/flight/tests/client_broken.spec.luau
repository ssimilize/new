-- Flight, the phone: whatever another system does, the flight comes home and its stars are paid.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)

	local function fails()
		error("not built yet")
	end

	describe("Flight, others are broken", function()
		it("Eggs, Worlds and Pets throw on the phone: it lands, the sum is told", function()
			local h, p, c, flight = phone.start({ clients = { "flight", "eggs", "worlds", "pets" } })
			local plan, ended = phone.launch(h, p, c, flight, { base = 420, seconds = phone.SHORT })
			phone.answer(c, flight, plan)
			for name, methods in
				{
					Eggs = { "New", "Cell", "Land" },
					Worlds = { "Climb", "Turn", "Fall", "Home", "Items" },
					Pets = { "Expect", "Kg" },
				}
			do
				for _, method in methods do
					c.kernel:Get(name)[method] = fails
				end
			end
			phone.play(c, flight, plan, { thumb = true })
			expect(#ended).toBe(1)
			expect(ended[1].stars > 0).toBe(true)
			expect(flight:Busy()).toBe(false)
			for _, problem in c:Problems() do -- said, each once, and nothing else
				expect(string.find(problem, "the flight goes on", 1, true) ~= nil).toBe(true)
			end
		end)

		it(
			"a method that is missing is no reason to stay in the air, and an egg that breaks is put down",
			function()
				local h, p, c, flight = phone.start({ clients = { "flight", "eggs" } })
				local plan, ended = phone.launch(h, p, c, flight, { base = 420, seconds = phone.SHORT })
				phone.answer(c, flight, plan)
				c.kernel:Get("Eggs").Land = nil
				c.kernel:Get("Eggs").New = function()
					return { Studs = 3, grow = 0, Place = fails, Odds = fails, Destroy = fails }
				end
				phone.play(c, flight, plan, { thumb = true })
				expect({ #ended, flight:Busy() }).toEqual({ 1, false })
			end
		)

		it("the server pays when Eggs and Worlds throw", function()
			local h, p, c, flight = phone.start()
			local plan, ended = phone.launch(h, p, c, flight, { base = 420, seconds = phone.SHORT })
			phone.answer(c, flight, plan)
			for name, methods in
				{ Eggs = { "Draw", "DefaultNest", "MayPick", "Weather", "Size" }, Worlds = { "Reach" } }
			do
				for _, method in methods do
					h:System(name)[method] = fails
				end
			end
			local before = h:Section(p, "Pets").jar
			phone.play(c, flight, plan, { thumb = true })
			expect(#ended).toBe(1)
			expect({ ended[1].egg, ended[1].stars > 0 }).toEqual({ false, true })
			expect(h:Section(p, "Pets").jar - before).toBe(ended[1].stars)
			expect(h:System("Flight"):Running(p)).toBe(nil)
		end)
	end)
end
