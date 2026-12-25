-- The light holds on to one goal until something has come of it (shared/Lead, Pull.still).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lead, Pull, Config =
		t.Shared("Story", "Lead"), t.Shared("Story", "Pull"), t.Shared("Story", "Config")

	-- An evening long after the first one, with two places open left and right of her.
	local function evening(change: any?): any
		local seen = {}
		for _, row in Config.STEPS do
			seen[row.id] = true
		end
		local state = {
			seen = seen,
			hearts = 0,
			step = 6,
			print = true,
			at = { x = 0, z = 0 },
			open = {
				left = { kind = "race", x = -200, z = 0 },
				right = { kind = "race", x = 210, z = 0 },
			},
			paid = {},
			day = 100,
			shown = {},
		}
		for key, value in change or {} do
			(state :: any)[key] = value
		end
		return state
	end

	local function walk(lead: any, state: any, x: number, seconds: number): { string }
		local said = {}
		local from = state.at.x
		for n = 1, seconds do
			state.at.x = from + (x - from) * n / seconds
			local one = lead:Step(1, state, true)
			if one then
				table.insert(said, one)
			end
		end
		return said
	end

	describe("The one goal of the light", function()
		it("stays with the first place, also when another one has come nearer", function()
			local lead, state = Lead.new(), evening()
			expect(lead:Step(1, state, true)).toBe("new")
			expect(lead.goal.task).toBe("left")
			expect(walk(lead, state, 60, 10)).toEqual({}) -- now the right one is nearer
			expect(Pull.where(state).task).toBe("right")
			expect(lead.goal.task).toBe("left")
		end)

		it("says when she is there, waits, and is glad when she has done it", function()
			local lead, state = Lead.new(), evening()
			lead:Step(1, state, true)
			expect(walk(lead, state, -190, 20)).toEqual({ "there" })
			expect(lead.there).toBe(true)
			walk(lead, state, -190, 5)
			expect(lead.idle >= 5).toBe(true)
			lead:Moved()
			expect(lead.idle).toBe(0)
			state.paid.left = 100
			expect(lead:Step(1, state, true)).toBe("done")
			expect(lead.was.task).toBe("left")
			expect(lead.goal).toBe(nil)
			-- It dances first, and only then there is something new.
			expect(lead:Step(1, state, true)).toBe(nil)
			expect(walk(lead, state, -190, 3)).toEqual({ "new" })
			expect(lead.goal.task).toBe("right")
		end)

		it("does not mistake for hers what somebody else has done", function()
			local lead, state = Lead.new(), evening()
			lead:Step(1, state, true)
			state.open.left.till = 5000
			expect(lead:Step(1, state, true)).toBe("gone")
		end)

		it("stays the goal when she walks away from it", function()
			local lead, state = Lead.new(), evening()
			lead:Step(1, state, true)
			walk(lead, state, -190, 20)
			expect(walk(lead, state, -60, 10)).toEqual({ "left" })
			expect(lead.goal.task).toBe("left")
		end)

		it("gives up what she plainly does not want, but not while she is busy", function()
			local lead, state = Lead.new(), evening()
			lead:Step(1, state, true)
			for _ = 1, 200 do
				expect(lead:Step(1, state, false)).toBe(nil)
			end
			local said = walk(lead, state, 0, Config.LEAD.tires + 4)
			expect(said).toEqual({ "gone", "new" })
			expect(lead.goal.task).toBe("right")
		end)

		it("shows with a finger twice what to do, for some seconds, and then leaves her alone", function()
			local LEAD = Config.LEAD
			local lead, state = Lead.new(), evening({})
			lead:Step(1, state, true)
			state.at = { x = lead.goal.x, z = lead.goal.z }
			local shown, times, was = 0, 0, false
			for _ = 1, LEAD.tires do
				lead:Step(1, state, true)
				local now = lead:Points()
				shown += if now then 1 else 0
				times += if now and not was then 1 else 0
				was = now
				expect(now and lead.idle < LEAD.helps).toBe(false)
			end
			expect({ times, shown }).toEqual({ 2, 2 * LEAD.points })
			lead:Moved() -- something has come of it: she may be stuck anew
			for _ = 1, LEAD.helps do
				lead:Step(1, state, true)
			end
			expect(lead:Points()).toBe(true)
		end)

		it("goes to a Hill that wakes, and afterwards back to what it was about", function()
			local lead, state = Lead.new(), evening()
			lead:Step(1, state, true)
			state.hill = { x = 0, z = 600 }
			expect(lead:Step(1, state, true)).toBe("new")
			expect(lead.goal.id).toBe("hill")
			state.hill = nil
			expect(lead:Step(1, state, true)).toBe("gone")
			expect(walk(lead, state, 50, 3)).toEqual({ "new" })
			expect(lead.goal.task).toBe("left") -- although the right one is nearer now
		end)

		it("lets her own errand come before everything but a Hill", function()
			local lead, state = Lead.new(), evening({ errand = { x = 300, z = 300 } })
			lead:Step(1, state, true)
			expect(lead.goal.id).toBe("errand")
			state.errand = { x = 100, z = 0 } -- she has enough of it: home
			lead:Step(1, state, true)
			expect({ lead.goal.x, lead.goal.z }).toEqual({ 100, 0 })
			state.errand = nil
			expect(lead:Step(1, state, true)).toBe("done")
		end)

		it("follows a family that walks about, until it lives with her", function()
			local wild = {
				{ line = "boolet", x = 150, z = 0, size = 1 },
				{ line = "boolet", x = 260, z = 0, size = 1 },
			}
			local lead = Lead.new()
			local state = evening({ quiet = 61, open = {}, wild = wild, book = {} })
			lead:Step(1, state, true)
			expect(lead.goal.line).toBe("boolet")
			wild[1].x = 170
			lead:Step(1, state, true)
			expect(lead.goal.x).toBe(170)
			state.book = { boolet_ink = true }
			expect(lead:Step(1, state, true)).toBe("done")
		end)

		it("leads over the border to something, not to an empty meadow", function()
			local state = evening({ open = { far = { kind = "race", x = 1500, z = 0 } } })
			local goal = Pull.where(state)
			expect({ goal.id, goal.task }).toEqual({ "over", "far" })
		end)

		it("has something she sees at the end of every step of the first evening", function()
			for _, row in Config.STEPS do
				local state = evening({ site = { x = 100, z = 100 }, step = 4 })
				state.seen[row.id] = nil
				local goal = Pull.where(state)
				if goal and goal.id == row.id then
					expect((Pull.still(state, goal))).toBe("on")
					state.seen[row.id] = true
					expect((Pull.still(state, goal))).toBe("done")
				end
			end
		end)
	end)
end
