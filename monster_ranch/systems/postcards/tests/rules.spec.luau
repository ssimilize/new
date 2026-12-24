-- Postcards, rules: everybody has room in the picture, a finger finds its sticker, every world has its paper.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Postcards", "Config")
	local Papers = t.Shared("Postcards", "Papers")
	local Rules = t.Shared("Postcards", "Rules")
	local Worlds = t.Content("Worlds")

	describe("Postcards rules", function()
		it("knows a pose of the hero for every pose of the pets", function()
			local Poses = t.Package("Wear").Poses
			for _, row in t.Shared("Postcards", "Config").POSES do
				if not (Poses.ROWS[row.hero] or Poses.ACTS[row.hero]) then
					error("the hero does not know " .. tostring(row.hero))
				end
			end
		end)

		it("nobody stands in the player or in front of a smaller one, whatever they weigh", function()
			local sizes = { 1.2, 1.4, 2, 3, 4.9, 5.1, 8, 14, 22 }
			local rng = t.Package("Rng").new(7)
			for _ = 1, 200 do
				local pets = {}
				for index = 1, Config.MOST_PETS do
					pets[index] = { line = "pet" .. index, studs = sizes[rng:Int(1, #sizes)] }
				end
				local places, wide, tall = Rules.group(pets)
				expect(#places).toBe(#pets)
				local studs = {}
				for _, pet in pets do
					studs[pet.line] = pet.studs
					expect(tall >= pet.studs).toBe(true)
				end
				for i, one in places do
					expect(math.abs(one.x) <= wide).toBe(true)
					if studs[one.line] < 5 then
						expect(math.abs(one.x) > 1.6).toBe(true)
						expect(one.z > -1.5).toBe(true)
					else
						expect(one.z < -2).toBe(true)
					end
					for j = i + 1, #places do
						local two = places[j]
						local apart = math.sqrt((one.x - two.x) ^ 2 + (one.z - two.z) ^ 2)
						expect(apart > 0.5 * math.min(studs[one.line], studs[two.line])).toBe(true)
					end
				end
			end
			local places, wide = Rules.group({})
			expect(#places).toBe(0)
			expect(wide > 0).toBe(true)
		end)

		it("the uppermost sticker is taken, off the card it is thrown away", function()
			local list = {
				{ x = 0.5, y = 0.5, size = 1 },
				{ x = 0.52, y = 0.5, size = 1 },
				{ x = 0.1, y = 0.1, size = 3 },
			}
			expect(Rules.sticker(list, 0.5, 0.5, 1.7)).toBe(2)
			expect(Rules.sticker(list, 0.1, 0.1, 1.7)).toBe(3)
			expect(Rules.sticker(list, 0.9, 0.9, 1.7)).toBeNil()
			expect(Rules.out(0.5, 0.5)).toBe(false)
			expect(Rules.out(-0.1, 0.5)).toBe(true)
			expect(Rules.out(0.5, 0.99)).toBe(true)
		end)

		it("every world has a paper in its own colours", function()
			for _, world in Worlds.List do
				local paper = Papers[world.id]
				expect(paper ~= nil).toBe(true)
				expect(world.colours[paper.paper] ~= nil).toBe(true)
				for _, tint in paper.tints do
					expect(world.colours[tint] ~= nil).toBe(true)
				end
			end
		end)
	end)
end
