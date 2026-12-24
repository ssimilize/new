-- The index of recipes (scripts/kits): a built place reads a recipe file only when the first thing of it is made.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The index of recipes", function()
		it("gives the same list as reading every file, and makes the same things", function()
			local Loader = t.Loader
			local Recipes = Loader.get("Packages.Craft.Recipes")
			local systems = Loader.game:GetService("ReplicatedStorage").Systems
			local two = {
				GetChildren = function()
					return { systems.WorldToon, systems.Land }
				end,
			}
			local index = require("../../scripts/lib/kits")(Loader)
			Recipes.Index = nil
			local before = Recipes.collect(two)
			Recipes.Index = index
			local after, problems = Recipes.collect(two)
			Recipes.Index = nil
			expect(problems).toEqual({})
			expect(#before > 50).toBe(true)
			expect(#after).toBe(#before)
			for i, entry in before do
				local other = after[i]
				if
					other.name ~= entry.name
					or other.landmark ~= entry.landmark
					or other.order ~= entry.order
				then
					error(entry.name .. " is not the same in the index: " .. other.name)
				end
				if i % 9 == 0 then
					expect(Recipes.compute(other).triangles).toBe(Recipes.compute(entry).triangles)
				end
			end
		end)
	end)
end
