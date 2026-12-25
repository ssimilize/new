-- The pure rules: which body reaches across, how one lies still, who comes over the bridge.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Fit, Lie = t.Shared("Tasks", "Fit"), t.Shared("Tasks", "Lie")
	local Bridge = t.Shared("Tasks", "Kinds.Bridge")

	describe("Fit", function()
		it("knows the smallest body that reaches across", function()
			expect({ Fit.needs(2), Fit.needs(11), Fit.needs(18), Fit.needs(30), Fit.needs(90) }).toEqual({
				0,
				1,
				2,
				2,
				3,
			})
			expect(Fit.needs(500)).toBe(4)
			expect({ Fit.across(1, 30), Fit.across(2, 30), Fit.across(3, 30) }).toEqual({
				"short",
				"fits",
				"steep",
			})
		end)
		it("turns a point into the frame of a place and back, the way a CFrame turns", function()
			local place = { x = 40, z = -70, turn = 0.7 }
			local right, ahead = Fit.into(place, 51, -64)
			local x, z = Fit.out(place, right, ahead)
			expect(math.abs(x - 51) < 1e-9 and math.abs(z + 64) < 1e-9).toBe(true)
			-- CFrame.Angles(0, turn, 0) takes +z to (sin, cos).
			local fx, fz = Fit.out(place, 0, 5)
			expect(math.abs(40 + 5 * math.sin(0.7) - fx) < 1e-9).toBe(true)
			expect(math.abs(-70 + 5 * math.cos(0.7) - fz) < 1e-9).toBe(true)
		end)
	end)

	describe("Lie", function()
		local plan = { giggles = { 2, 5 }, total = 8 }
		it("lets everybody across when one lets go at each giggle", function()
			local state = Lie.new(100)
			Lie.hold(state, plan, 100, true)
			Lie.step(state, plan, 102.1)
			expect(state.mode).toBe("tickle")
			Lie.hold(state, plan, 102.5, false)
			expect(state.mode).toBe("laugh")
			Lie.hold(state, plan, 103, true) -- too soon is no harm: they start when she has laughed
			Lie.step(state, plan, 106.3)
			expect(state.mode).toBe("tickle")
			Lie.hold(state, plan, 106.4, false)
			Lie.hold(state, plan, 107.2, true)
			expect(Lie.step(state, plan, 111)).toBe(true)
			expect(state.bursts).toBe(0)
		end)
		it("makes whoever never lets go burst, which only takes longer", function()
			local state = Lie.new(0)
			Lie.hold(state, plan, 0, true)
			expect(Lie.step(state, plan, 8 + 2 * (Lie.WINDOW + Lie.BURST) - 0.1)).toBe(false)
			expect(Lie.step(state, plan, 8 + 2 * (Lie.WINDOW + Lie.BURST) + 0.1)).toBe(true)
			expect(state.bursts).toBe(2)
		end)
		it("lets nobody walk while she does not hold", function()
			local state = Lie.new(0)
			expect(Lie.step(state, plan, 500)).toBe(false)
			expect(Lie.walked(state, 500)).toBe(0)
		end)
		it("comes to the same end however often one looks", function()
			local often, once = Lie.new(0), Lie.new(0)
			Lie.hold(often, plan, 0, true)
			Lie.hold(once, plan, 0, true)
			for tick = 1, 60 do
				Lie.step(often, plan, tick * 0.2)
			end
			Lie.step(once, plan, 12)
			expect(math.abs(often.walked - once.walked) < 1e-6).toBe(true)
			expect({ often.mode, often.bursts }).toEqual({ once.mode, once.bursts })
		end)
	end)

	describe("Bridge", function()
		it("is the same for everybody and different the tenth time", function()
			expect(Bridge.make(7, 30)).toEqual(Bridge.make(7, 30))
			local seen, kinds = {}, 0
			for seed = 1, 60 do
				local plan = Bridge.make(seed, 30)
				if not seen[plan.who] then
					seen[plan.who] = true
					kinds += 1
				end
				-- Every giggle leaves time to laugh and to lie still again before the next.
				local before = 0
				for _, when in plan.giggles do
					expect(when - before >= Bridge.FIRST).toBe(true)
					before = when
				end
				expect(#plan.giggles >= 2 and plan.total - before >= Bridge.LAST).toBe(true)
				expect(plan.total > 10 and plan.total < 20).toBe(true)
			end
			expect(kinds).toBe(#Bridge.ORDER)
		end)
		it(
			"has the last one across when the walk is over, and nobody before the first edge at the start",
			function()
				local plan = Bridge.make(3, 30)
				expect(Bridge.at(plan, 1, 0)).toBe(0)
				expect(Bridge.at(plan, 2, 0) < 0).toBe(true)
				expect(math.abs(Bridge.at(plan, plan.many, plan.total) - 1) < 1e-9).toBe(true)
			end
		)
	end)

	describe("What a minute pays", function()
		it("is 60 to 160 stars for whoever sees a kind for the first time", function()
			for id, kind in t.Shared("Tasks", "Config").KINDS do
				-- peeking over a roof is a toy, and a pond fills while she is somewhere else
				if id ~= "lookout" and id ~= "pond" then
					local pay = (kind.stars or 0) / ((kind.takes or 0) + 15) * 60
					expect({ id, pay >= 60 and pay <= 160 }).toEqual({ id, true })
				end
			end
		end)
	end)

	describe("What the hands do", function()
		it("says for every kind what it sews and pays, or the reward breaks off in the middle", function()
			local Config = t.Shared("Tasks", "Config")
			local sews = { wrong = true, hole = true, game = true, shape = true }
			for id, kind in Config.KINDS do
				expect({ id, sews[kind.sew], type(kind.stars) }).toEqual({
					id,
					true,
					"number",
				})
			end
		end)
		it("is said in one of eight words for every kind", function()
			local words = { "fit", "steer", "drive", "look", "still", "time", "pull", "carry" }
			for id, kind in t.Shared("Tasks", "Config").KINDS do
				expect({ id, table.find(words, kind.verb) ~= nil }).toEqual({ id, true })
			end
		end)
	end)
end
