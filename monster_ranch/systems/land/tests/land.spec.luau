return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")

	describe("Land", function()
		it("puts the same things in the same places every time, each in its own land", function()
			local Ground = t.Shared("Land", "Ground")
			for _, land in Lands.List do
				local all = Ground.All(land.id)
				expect(#all).toBe(40)
				for _, row in all do
					expect(Ground.At(row.x, row.z)).toBe(land.id)
					expect(Ground.Thing(row.key) == row).toBe(true)
				end
				for _, kind in { "bath", "hill", "print", "champion", "hole", "gate", "seesaw" } do
					for _, spot in Ground.Spots(land.id, kind) do
						expect(Ground.At(spot.x, spot.z)).toBe(land.id)
					end
				end
			end
			expect(Ground.Thing("t_nowhere_1")).toBeNil()
			expect(Ground.Thing("t_toon_4000")).toBeNil()
			expect(#Ground.Things(0, 0, 200) > 0).toBe(true)
		end)

		it("gives only what is as small as a kitten into a pocket, once, and grows it again", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local Land, Big, p = h:System("Land"), h:System("Big"), h:Join()
			local house
			for _, row in Land:All("toon") do
				house = if row.natural == 2 then row else house
			end
			local recipe, why = Land:Pocket(house.key)
			expect(recipe).toBeNil()
			expect(why).toBe("It must be as small as a kitten.")
			h:Call(p, "Big.Size", { key = house.key, size = 0 })
			expect(Land:Pocket(house.key)).toBe(house.recipe)
			expect(Land:Pocket(house.key)).toBeNil()
			expect(h:Reject(p, "Big.Size", { key = house.key, size = 1 })).toBe("This one says no.")
			h:Advance(61)
			expect(Big:Size(house.key)).toBe(2)
			h:Advance(60) -- the borrowed lights are home as well, and the new house is as large as ever
			expect(Big:Size(house.key)).toBe(2)
			expect(Big:Free(p)).toBe(1)
		end)

		it("stands on the client, in the size it has now, and is gone when it is pocketed", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(2)
			local Land = c.kernel:Get("Land")
			for _, list in t.Shared("Land", "Config").THINGS do
				for _, names in list do
					for _, name in names do
						if not c.kernel.Core.World.Kit:Has(name) then
							error("no recipe " .. name)
						end
					end
				end
			end
			expect(Land:Near()).toEqual({ "toon" })
			local row = Land:All("toon")[1]
			for _, other in Land:All("toon") do
				row = if other.natural == 1 then other else row
			end
			expect(Land:Root(row.key):GetAttribute("Body")).toBe(row.key)
			h:System("Big"):SetSize(p, row.key, 0)
			h:System("Land"):Pocket(row.key)
			c:Advance(0.5)
			expect(Land:Root(row.key)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
