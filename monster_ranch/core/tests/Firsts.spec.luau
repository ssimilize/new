-- Whom the sunrise wakes (content/Firsts): every row is told apart by a topic that exists, and none can block the next.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Firsts, Lands, Opening, Release =
		t.Content("Firsts"), t.Content("Lands"), t.Content("Opening"), t.Content("Release")

	local Content = setmetatable({}, {
		__index = function(_, name)
			return t.Content(name)
		end,
	})

	local function rich(over: any?): any
		local state = {
			done = {},
			been = {},
			pool = 12,
			friends = 9,
			step = 10,
			hearts = 10,
			others = true,
			open = function()
				return true
			end,
			there = function()
				return true
			end,
		}
		for name, value in over or {} do
			state[name] = value
		end
		return state
	end

	describe("Firsts", function()
		it("has forty that can wake, each with a cap of its own", function()
			local built, caps, ids = 0, {}, {}
			for _, row in Firsts.List do
				expect(ids[row.id]).toBe(nil)
				ids[row.id] = true
				built += if row.built then 1 else 0
				expect(type(row.cap[1]) == "number" and type(row.cap[2]) == "number").toBe(true)
				expect(caps[row.cap[3]]).toBe(nil) -- a pattern nobody else has
				caps[row.cap[3]] = row.id
				expect(#row.name > 0).toBe(true)
				if row.land then
					expect(Lands.ById[row.land] ~= nil).toBe(true)
				end
				if row.opens then
					expect(Opening.ById[row.opens] ~= nil).toBe(true)
				end
			end
			expect(built >= 40).toBe(true)
		end)

		it("only waits for what a system of this release announces", function()
			for _, row in Firsts.List do
				local system, topic = string.match(row.when, "^(%u%w+)%.(%u%w+)$")
				expect(system ~= nil).toBe(true)
				if row.built then
					expect(table.find(Release.Only.wild, system) ~= nil).toBe(true)
					local contract = t.Shared(system, "Contract")(t.Package("T"), Content)
					expect(table.find(contract.Topics or {}, topic) ~= nil).toBe(true)
				end
			end
		end)

		it("wakes one after the other in its order, and nobody twice", function()
			local state, seen = rich(), {}
			for _ = 1, #Firsts.List do
				local row = Firsts.next(state)
				if not row then
					break
				end
				expect(seen[row.id]).toBe(nil)
				seen[row.id], state.done[row.id], state.been[row.id] = true, true, true
			end
			expect(Firsts.next(state)).toBe(nil)
			for _, row in Firsts.List do
				expect(seen[row.id] == true).toBe(row.built)
			end
		end)

		it("goes on past one she has walked by, and comes back to it at the end", function()
			local state = rich()
			local first = Firsts.next(state)
			state.been[first.id] = true
			expect(Firsts.next(state).id ~= first.id).toBe(true)
			for _, row in Firsts.List do
				if row.id ~= first.id then
					state.done[row.id] = true
				end
			end
			expect(Firsts.next(state).id).toBe(first.id)
		end)

		it("asks a new player only for what she can do: alone, with three lights and one friend", function()
			local state = rich({ pool = 3, friends = 1, step = 1, others = false })
			local count = 0
			while true do
				local row = Firsts.next(state)
				if not row then
					break
				end
				expect(row.others).toBe(nil)
				expect(((row.need or {}).friends or 0) <= 1).toBe(true)
				expect(((row.need or {}).pool or 0) <= 3).toBe(true)
				state.done[row.id] = true
				count += 1
			end
			expect(count >= 20).toBe(true) -- eight hours of sunrises before she needs anything more
		end)

		it("skips what is not there just now or not open yet", function()
			local state = rich({
				there = function(row: any)
					return row.id ~= Firsts.List[1].id
				end,
				open = function()
					return false
				end,
			})
			while true do
				local row = Firsts.next(state)
				if not row then
					break
				end
				expect(row.id ~= Firsts.List[1].id and row.opens == nil).toBe(true)
				state.done[row.id] = true
			end
		end)

		it("counts one sunrise a day of the land", function()
			local dawn = 100 * Lands.DAY + Firsts.SUNRISE / 24 * Lands.DAY
			expect(Firsts.sun(dawn)).toBe(100)
			expect(Firsts.sun(dawn - 1)).toBe(99)
			expect(Firsts.sun(dawn + Lands.DAY - 1)).toBe(100)
		end)

		it("puts only kinds of tasks to sleep, never one the first evening needs", function()
			local kinds, count = Firsts.kinds(), 0
			for kind, row in kinds do
				count += 1
				expect(row.when).toBe("Tasks.Done")
				expect(row.with.kind).toBe(kind)
			end
			expect(count).toBe(10)
			for _, kind in
				{
					"hole",
					"bridge",
					"gap",
					"plug",
					"lookout",
					"cork",
					"hat",
					"copy",
					"pudding",
					"keyhole",
					"scales",
				}
			do
				expect(kinds[kind]).toBe(nil)
			end
		end)
	end)
end
