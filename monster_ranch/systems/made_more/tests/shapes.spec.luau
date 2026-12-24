-- Every work of these places has its picture, under the name the game asks for, and no picture is too dear.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Recipes = t.Package("Craft.Recipes")
	local Works = t.Content("Works")
	local systems = t.Loader.game:GetService("ReplicatedStorage").Systems

	local list, problems = Recipes.collect(systems)
	local byName = {}
	for _, entry in list do
		byName[entry.name] = entry
	end

	describe("Made at home, the later places", function()
		it("draws the works of dye tub, call tower and post, each once", function()
			expect(problems).toEqual({})
			for _, place in { "dye", "tower", "post" } do
				for size = 0, 3 do
					local name = "toon/made_" .. Works.At[place][size].id
					local entry = byName[name]
					expect({ name, entry ~= nil and entry.system }).toEqual({ name, "MadeMore" })
					-- kitten and horse works are small fry, house and hill works are landmarks
					expect({ name, entry.landmark }).toEqual({ name, size >= 2 })
				end
			end
		end)

		it("has the parts that move as recipes of their own", function()
			for _, id in { "invitation", "chest", "dinnerbell" } do
				expect(byName["toon/made_" .. id .. "_top"] ~= nil).toBe(true)
			end
		end)

		it("keeps the workplaces that are not open yet under their names", function()
			for _, name in
				{
					"collector",
					"collector_swirl",
					"copier",
					"copier_light",
					"dynamo",
					"dynamo_bulb",
					"dynamo_wheel",
					"rain",
					"rain_cloud",
					"tower",
					"tower_horn",
				}
			do
				expect(byName["toon/work_" .. name] ~= nil).toBe(true)
			end
		end)

		it("stays inside its triangles, the twelve works under 34,000", function()
			local twelve, all = 0, 0
			for _, entry in list do
				if entry.system == "MadeMore" then
					local result = Recipes.compute(entry)
					expect({ entry.name, Recipes.judge(result) }).toEqual({ entry.name, {} })
					all += result.triangles
					if string.find(entry.name, "toon/made_", 1, true) then
						twelve += result.triangles
					end
				end
			end
			expect(twelve < 34000).toBe(true)
			expect(all <= Recipes.most("toon", "MadeMore")).toBe(true)
		end)
	end)
end
