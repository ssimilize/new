-- Where the light on her shoulder flies when nothing happens.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Pull, Config = t.Shared("Story", "Pull"), t.Shared("Story", "Config")

	local function state(change: any): any
		local s = {
			seen = { mama = true, horse = true, bridge = true, friend = true },
			hearts = 0,
			step = 0,
			at = { x = 0, z = 300 },
			site = { x = -552, z = -117 },
			day = 3,
			paid = {},
			open = {
				near = { kind = "bridge", x = 40, z = 300 },
				far = { kind = "gate", x = 300, z = 300 },
				mouse = { kind = "hole", x = 10, z = 300 },
				glad = { kind = "plate", x = 1, z = 300, till = 99 },
			},
		}
		for key, value in change do
			s[key] = value
		end
		return s
	end
	local function id(change: any): string?
		local there = Pull.where(state(change))
		return there and there.id
	end
	local function after(step: string): any
		local seen = {}
		for _, row in Config.STEPS do
			seen[row.id] = true
			if row.id == step then
				break
			end
		end
		return seen
	end

	describe("What pulls", function()
		it("goes through the first evening in its order", function()
			expect(id({ seen = {} })).toBe(nil) -- the film
			expect(id({ seen = after("mama") })).toBe(nil) -- the hand shows the silhouette
			expect(id({ seen = after("horse") })).toBe("bridge")
			expect(id({ seen = after("bridge") })).toBe("friend")
			expect(id({})).toBe("touch")
			expect(id({ seen = after("touch") })).toBe("gap")
			expect(id({ seen = after("gap") })).toBe("hole")
			expect(id({ seen = after("hole") })).toBe("pocket")
			expect(id({ seen = after("pocket") })).toBe("place")
			expect(id({ seen = after("giant") })).toBe("eye")
		end)

		it("takes the nearest task that is open and not paid today", function()
			local seen = after("touch")
			expect(Pull.where(state({ seen = seen })).x).toBe(40)
			expect(Pull.where(state({ seen = seen, paid = { near = 3 } })).x).toBe(300)
			expect(Pull.where(state({ seen = seen, paid = { near = 2 } })).x).toBe(40)
		end)

		it("lets an old one that is awake come first, but not before there is a friend", function()
			expect(id({ hill = { x = 365, z = -75 } })).toBe("hill")
			expect(id({ hill = { x = 365, z = -75 }, seen = after("horse") })).toBe("bridge")
			expect(id({ hill = { x = 365, z = 2600 } })).toBe("touch")
		end)

		it(
			"goes on when the evening is over: the washing, who was in it, the footprint, tasks, the next land",
			function()
				local all = after("eye")
				expect(id({ seen = all })).toBe("task")
				expect(id({ seen = all, hearts = 2 })).toBe("pants")
				expect(id({ seen = all, hearts = 3, step = 5 })).toBe("stolen")
				expect(id({ seen = all, hearts = 8, step = 6 })).toBe("print")
				expect(id({ seen = all, hearts = 8, step = 6, print = true })).toBe("task")
				local none = Pull.where(state({ seen = all, step = 6, open = {} }))
				expect(none.id).toBe("over")
				expect(none.z > 600).toBe(true) -- she stands in the south: the south border is the nearest
			end
		)

		it(
			"shows a hill the nearest cloud, whatever else there is; an old one that gets up is more",
			function()
				local wool = { x = 300, z = 40, y = 130 }
				local there = Pull.where(state({ cloud = wool, seen = after("giant"), waits = true }))
				expect(there.id).toBe("cloud")
				expect(there.y).toBe(130)
				expect(id({ cloud = wool, hill = { x = 365, z = -75 } })).toBe("hill")
			end
		)

		it("leads home first when something waits there, then to the land with a new family", function()
			local all = after("eye")
			local there = Pull.where(state({ seen = all, waits = true, came = { "jelly" } }))
			expect(there.id).toBe("home")
			expect(there.x).toBe(-552)
			expect(id({ seen = all, waits = true, site = false })).toBe("task") -- she has no ranch here
			expect(id({ seen = all, came = { "jelly" } })).toBe("came")
			expect(id({ seen = all, came = { "toon" } })).toBe("task") -- it came to where she stands
			expect(id({ seen = after("touch"), waits = true })).toBe("gap") -- the first evening knows its way
		end)

		it("knows what waits: a ripe egg, finished work, a present, somebody in a sack", function()
			local has = {
				eggs = {
					e1 = { bed = "ink", till = 50 },
					e2 = { bed = "ink", till = 500 },
					e3 = { bed = false, till = 0 },
				},
				guests = { g1 = { gift = false }, g2 = { gift = { kind = "treat" } } },
				morning = false,
				sack = false,
			}
			expect(Pull.waits(has, 100)).toEqual({ ["egg e1"] = true, ["gift g2"] = true })
			expect(Pull.waits({ morning = { works = {} }, sack = { who = "bo" } }, 100)).toEqual({
				work = true,
				sack = true,
			})
			expect(Pull.waits({}, 100)).toEqual({})
		end)

		it("counts what one could go to from here", function()
			local list = Pull.sight(state({}), 320)
			expect(list[1].id).toBe("mouse")
			expect(#list).toBe(4) -- three tasks and the bank; the glad one waits for nobody
		end)
	end)
end
