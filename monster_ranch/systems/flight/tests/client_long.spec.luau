-- Flight, the phone: the sky rules, ten flights in a row, languages, and what a frame costs.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local start, launch, answer, play = phone.start, phone.launch, phone.answer, phone.play
	local SHORT = phone.SHORT
	describe("Flight client, long", function()
		it("every sky rule can be flown, and the sum stays the server's", function()
			for _, rule in { "mirror", "thick", "planet", "twins", "tide", "night" } do
				local h, p, c, flight = start()
				local plan, ended = launch(h, p, c, flight, { base = 180, rule = rule, seconds = SHORT })
				answer(c, flight, plan)
				local tally
				play(c, flight, plan, {
					thumb = true,
					each = function(inside)
						tally = inside.tally
					end,
				})
				expect({ rule, c:Problems() }).toEqual({ rule, {} })
				expect({ rule, ended[1].caught, ended[1].plain }).toEqual({ rule, tally.caught, tally.plain })
			end
		end)

		it("ten flights leave nothing behind", function()
			local h, p, c, flight = start()
			local counts = {}
			for round = 1, 10 do
				local plan = launch(h, p, c, flight, { seconds = SHORT })
				answer(c, flight, plan)
				play(c, flight, plan)
				c:Advance(4)
				counts[round] = #c.world.workspace:GetDescendants() + #c.playerGui:GetDescendants()
			end
			expect(c:Problems()).toEqual({})
			expect(counts[10]).toBe(counts[2])
		end)

		it("all eighteen trails: worn, changed, gone; three flights leave as much as one", function()
			local h, p, c, flight = start()
			local Trails = t.Content("Trails").List
			expect(#Trails).toBe(18)
			h:System("Flight"):RegisterTrail("Test", function()
				return "ducks"
			end)
			local counts = {}
			for round = 1, 3 do
				local plan = launch(h, p, c, flight, { seconds = SHORT })
				answer(c, flight, plan)
				local next, seen = 0, false
				play(c, flight, plan, {
					each = function(inside)
						seen = seen or inside.plan.trail == "ducks"
						if inside.phase == "climb" and inside.leg.Now > 0.6 and next < #Trails then
							next += 1
							c.world:Run(function()
								flight._trail(Trails[next].id)
							end)
						end
					end,
				})
				expect({ seen, next }).toEqual({ true, #Trails })
				c:Advance(4)
				counts[round] = #c.world.workspace:GetDescendants()
			end
			expect(c:Problems()).toEqual({})
			expect(counts[3]).toBe(counts[1])
		end)

		it("every word is there in Spanish and Portuguese", function()
			local _, _, c = start()
			expect(c.kernel.Core.UI.Gaps()).toEqual({})
		end)

		it("a frame of the climb is cheap", function()
			local h, p, c, flight = start({ lines = { "staticat", "budling", "inklet" } })
			local plan = launch(h, p, c, flight, { base = 420, full = true, crew = { "budling", "inklet" } })
			answer(c, flight, plan)
			-- The clock of the mock stands still inside a frame, so the job is wrapped in a real one.
			local job
			for _, one in c.kernel.Steps._jobs do
				job = if string.find(one.name, "Fly") then one else job
			end
			local times, inner = {}, job.fn
			job.fn = function(dt)
				local from = os.clock()
				inner(dt)
				local inside = flight._now()
				if inside and inside.phase == "climb" then
					table.insert(times, (os.clock() - from) * 1000)
				end
			end
			local slot = 0
			play(c, flight, plan, {
				thumb = true,
				each = function(inside)
					if inside.phase == "climb" and inside.leg.Now > 2 + slot * 3 then
						slot += 1
						flight._trick(slot % 2 + 1)
					end
				end,
			})
			local sum = 0
			for _, one in times do
				sum += one
			end
			table.sort(times)
			local average, usual = sum / #times, times[math.floor(#times * 0.99)]
			local said =
				string.format("%.2f ms average, %.2f at 99 of 100, %.2f worst", average, usual, times[#times])
			-- On a mock of Roblox and on a shared computer: far more than a phone may take, far less than a mistake.
			expect({ average < 6, said }).toEqual({ true, said })
		end)
	end)
end
