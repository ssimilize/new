-- The numbers of Whale Bay: a whale one rides through, and the sand below her sea.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").JELLY
	local Belly, Sand = t.Shared("Story", "Belly"), t.Shared("Story", "Sand")
	local V = t.Roblox.Vector3.new

	describe("Whale Bay, from inside", function()
		it("has twelve ribs from the mouth to the back door, each once on the way through", function()
			expect(#Belly.RIBS).toBe(12)
			local seen = {}
			for z = 100, -94, -3 do
				for _, n in Belly.passed(z, z - 3) do
					table.insert(seen, n)
				end
			end
			expect(table.concat(seen, " ")).toBe("1 2 3 4 5 6 7 8 9 10 11 12")
		end)

		it("has a tongue one stands on, and that ends under water at the mouth", function()
			for z = -94, 100, 7 do
				local half = Belly.half(z)
				expect(half > 20 and half < Belly.inner(z)).toBe(true)
				expect(Belly.ground(0, z) ~= nil).toBe(true)
				expect(Belly.ground(half + 9, z)).toBe(nil)
			end
			expect(Belly.ground(0, 101) + Belly.UP + Belly.DECK < 0).toBe(true)
			expect(Belly.ground(0, 110)).toBe(nil)
			expect(Belly.back(0, 0) > 60).toBe(true)
			expect(Belly.IN.high + Belly.DECK < Belly.OUT.low).toBe(true) -- two rooms that never want the same body
		end)

		it("stays in the bay on her whole way round", function()
			local middle = V(C.BAY.x, 0, C.BAY.z)
			for now = 0, 60, 0.7 do
				local at = Belly.at(now, middle)
				for _, z in { 104, -100 } do
					expect(((at * t.Roblox.CFrame.new(0, 0, z)).Position - middle).Magnitude < C.BAY.r).toBe(
						true
					)
				end
			end
		end)

		it("has a tongue one sees from above", function()
			local found = false
			for _, entry in
				t.Loader.get("Packages.Craft.Recipes").collect({
					GetChildren = function()
						return { t.Loader.game:GetService("ReplicatedStorage").Systems.Story }
					end,
				})
			do
				if entry.name == "jelly/whale_path" then
					local shape = t.Loader.get("Packages.Craft.Recipes").compute(entry).pieces[1].shape
					local up, all = 0, 0
					for i = 1, #shape.f, 3 do
						local a, b, c = shape.f[i], shape.f[i + 1], shape.f[i + 2]
						local x, z = shape.x, shape.z
						all += 1
						up += if (z[b] - z[a]) * (x[c] - x[a]) - (x[b] - x[a]) * (z[c] - z[a]) > 0
							then 1
							else 0
					end
					expect(up / all).toBe(1)
					found = true
				end
			end
			expect(found).toBe(true)
		end)

		it("lies flat round the hole, and rises to the shore", function()
			expect(Sand.height(Sand.HOLE.x, Sand.HOLE.z)).toBe(0)
			expect(Sand.HOLE.z).toBe(C.HOLE.z - C.BAY.z)
			expect(Sand.height(0, 141) > 2).toBe(true)
			for x = -130, 130, 13 do
				expect(Sand.height(x, 20) >= 0 and Sand.height(x, 20) < 9).toBe(true)
			end
		end)
	end)
end
