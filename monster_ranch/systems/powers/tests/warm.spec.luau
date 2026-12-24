-- The law of an ember sky: warm air over lamps, ovens and houses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Warm = t.Shared("Powers", "Warm")
	local World = require("./World")

	describe("Warm air", function()
		it("stands over lamps, ovens and houses, not over trees", function()
			for _, recipe in { "toon/lantern", "plush/lamp", "toon/baker", "toon/cottage", "toon/campfire" } do
				expect(Warm.is(recipe)).toBe(true)
			end
			for _, recipe in { "jelly/tentacle", "toon/tree", "toon/windmill", "toon/rock", "toon/sheep" } do
				expect(Warm.is(recipe)).toBe(false)
			end
		end)

		it("has at least eight places in each of the first three lands", function()
			for _, land in { "toon", "plush", "jelly" } do
				local n = 0
				for _, row in t.Shared("Land", "Things").of(land) do
					n += if row.key and Warm.is(row.recipe) then 1 else 0
				end
				expect(n >= 8).toBe(true)
			end
		end)

		it("carries a kitten over the roof, a horse half as high, and nobody larger", function()
			local house = Warm.column({ key = "a", x = 0, z = 0, natural = 2, wide = 24 }, 2, 4)
			local function top(size: number): number -- as Motion does it: the lift is a speed she comes to
				local y, vy = 6, 0
				for _ = 1, 60 * 12 do
					local lift = Warm.lift({ house }, 10, y, 0, size)
					vy += if lift > 0 then (60 * lift - vy) * math.min(4 / 60, 1) else -100 / 60
					y += vy / 60
					if y <= 4 then
						return 0
					end
				end
				return y - 4
			end
			local kitten, horse = top(0), top(1)
			expect(kitten > 26 and kitten < 48).toBe(true)
			expect(horse > 11 and horse < 28).toBe(true)
			expect(horse < kitten * 0.7).toBe(true)
			expect(Warm.lift({ house }, 0, 6, 0, 2)).toBe(0)
			expect(Warm.lift({ house }, 0, 6, 0, 3)).toBe(0)
			expect(Warm.lift({ house }, 60, 6, 0, 0)).toBe(0)
		end)

		it("grows and shrinks with the thing", function()
			local thing = { key = "a", x = 0, z = 0, natural = 1, wide = 6 }
			local small, large = Warm.column(thing, 0, 0), Warm.column(thing, 3, 0)
			expect(large.top > small.top and large.r > small.r).toBe(true)
		end)

		it("is told to clouds once she hangs in it, in this weather only", function()
			local used = {}
			local w = World.new(t, {
				things = { { "t_toon_1", "toon/lantern", 0, 0, 1 } },
				Clouds = {
					Use = function(_, _, coat)
						table.insert(used, coat)
					end,
					Busy = function()
						return nil
					end,
				},
			})
			local p = w:Join({ line = "staticat", size = 0, x = 3, y = 24, z = 0 })
			w.h:Advance(1.2)
			expect(#used).toBe(0)
			w.coat = "ember"
			w.riders[p].y = 5
			w.h:Advance(1.2)
			expect(#used).toBe(0)
			w.riders[p].y = 24
			w.h:Advance(0.6)
			expect(used[1]).toBe("ember")
		end)
	end)
end
