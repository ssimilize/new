-- The light knows what the tailors have sewn for her.
return function(t)
	local Sews, Pull = t.Shared("Story", "Sews"), t.Shared("Story", "Pull")
	local Rules, Rows = t.Shared("HeroStudio", "Rules"), t.Shared("HeroStudio", "Rows")
	local NOW = 1_800_000_000

	local function save(change: any?): any
		local own = { owned = {}, hands = {}, since = NOW }
		for key, value in change or {} do
			own[key] = value
		end
		return own
	end
	local function has(own: any, stuff: any, stars: number, at: any?): any
		return {
			save = own,
			bag = { stuff = stuff, star = { all = stars } },
			now = NOW,
			at = at or { x = -380, z = -300 },
		}
	end

	t.describe("What a tailor has sewn", function()
		t.it("pulls when she has twice what it costs, and is hers for the price", function()
			t.expect(#(Sews(has(save(), { ink = 39 }, 0)))).toBe(0)
			local own = save()
			local list = Sews(has(own, { ink = 40 }, 0))
			t.expect(#list).toBe(1)
			t.expect(list[1].id).toBe("coat")
			t.expect(list[1].away).toBe(nil)
			t.expect(Rows.ById[list[1].path].way.n).toBe(20)
			t.expect(math.abs(list[1].x + 361) + math.abs(list[1].z + 321) < 12).toBe(true)
		end)
		t.it("one hand for all tailors: the nearest she can pay, and none when she has fetched it", function()
			local rich = { ink = 90, plush = 90, jelly = 90 }
			t.expect(#(Sews(has(save(), rich, 0)))).toBe(1)
			local far = (Sews(has(save(), { jelly = 90 }, 0)))[1]
			t.expect(far.away).toBe(true)
			local own = save()
			Rules.sewn(own, "tailor/jelly", NOW)
			local list, empty = Sews(has(own, rich, 0))
			t.expect(#list).toBe(0)
			t.expect(empty.coat).toBe(true)
			t.expect(empty["coat shop"]).toBe(nil)
		end)
		t.it("the suitcase wants stars", function()
			t.expect(#(Sews(has(save(), {}, 1999)))).toBe(0)
			t.expect((Sews(has(save(), {}, 2000)))[1].id).toBe("coat shop")
		end)
		t.it("nothing without a save", function()
			t.expect(#(Sews(has(nil, { ink = 90 }, 9000)))).toBe(0)
		end)
	end)

	t.describe("and the light", function()
		local function state(first: any, fetched: any?, owned: any?): any
			return {
				seen = {},
				at = { x = -380, z = -250 },
				paid = {},
				open = {},
				first = first,
				fetched = fetched,
				owned = owned,
			}
		end
		t.it("flies there, and is content when she has it", function()
			local first = Sews(has(save(), { ink = 90 }, 0))
			local goal = Pull.new(state(first))
			t.expect(goal.what).toBe("coat")
			t.expect(Pull.icon(goal)).toBe("hanger")
			t.expect((Pull.still(state(first), goal))).toBe("on")
			t.expect((Pull.still(state({}, { coat = true }), goal))).toBe("done")
			t.expect((Pull.still(state({}), goal))).toBe("gone")
		end)
		t.it("a new piece is something new", function()
			t.expect(Pull.known(state({}, nil, { hat = true })) > Pull.known(state({}))).toBe(true)
		end)
	end)
end
