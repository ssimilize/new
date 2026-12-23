-- Decor, the rules: what fits, what is near, what an old save keeps, who loves which food; and that every piece is whole.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Decor", "Rules"), t.Shared("Decor", "Config")
	local Decor, Foods, Lines, Worlds =
		t.Content("Decor"), t.Content("Foods"), t.Content("Lines"), t.Content("Worlds")

	describe("Decor rules: pieces", function()
		it("twelve or more in each world, each with a price a week of wishes can pay", function()
			local count = {}
			for _, row in Decor.List do
				count[row.world] = (count[row.world] or 0) + 1
				expect(row.hearts >= 1 and row.hearts <= 8).toBe(true)
				expect(row.size >= 2 and row.size <= 9).toBe(true)
				local names = {}
				for _, part in row.parts do
					local name = part.as or part[1]
					expect(row.id .. "." .. name .. tostring(names[name])).toBe(
						row.id .. "." .. name .. "nil"
					)
					names[name] = true
				end
			end
			for _, world in Worlds.List do
				expect(count[world.id] >= 12).toBe(true)
				expect(Decor.ById[Config.WELCOME[world.id]].world).toBe(world.id)
				expect(#Config.PAGE[world.id]).toBe(3)
				for _, id in Config.PAGE[world.id] do
					expect(Decor.ById[id].world).toBe(world.id)
				end
			end
		end)

		it("nothing may stand where the game is played", function()
			for _, row in Decor.List do
				for _, at in
					{
						{ 2, -17 },
						{ 19, 1 },
						{ 24, -9 },
						{ -18, 18 },
						{ 0, -28 },
						{ 28, 28 },
						{ -28, 0 },
						{ 22, 20 },
					}
				do
					expect(row.id .. tostring(Rules.blocked(row.id, at[1], at[2]))).toBe(row.id .. "true")
				end
				expect(Rules.blocked(row.id, 0, 8)).toBe(false)
			end
		end)

		it("two may stand snug, not in each other; the piece that moves is not in its own way", function()
			local placed = { s1 = { id = "toon_bouncer", x = 0, z = 8, turn = 0 } }
			expect(Rules.clash(placed, "toon_bouncer", 1, 9)).toBe("s1")
			expect(Rules.clash(placed, "toon_bouncer", 1, 9, "s1")).toBe(nil)
			expect(Rules.clash(placed, "toon_bouncer", 4, 8)).toBe(nil)
		end)

		it("near finds the nearest free spot, and none when there is none", function()
			local placed = {}
			local x, z = Rules.near(placed, "toon_bouncer", 0.4, 16.7)
			expect({ x, z }).toEqual({ 0, 8 })
			placed.s1 = { id = "toon_bouncer", x = 0, z = 8, turn = 0 }
			x, z = Rules.near(placed, "toon_bouncer", 0, 16)
			expect(Rules.fits(placed, "toon_bouncer", x, z)).toBe(true)
			expect(math.sqrt((x * 2) ^ 2 + (z * 2 - 16) ^ 2) < 10).toBe(true)
			-- A finger on the seesaw gets a place beside it.
			x, z = Rules.near(placed, "toon_bouncer", 4, -34)
			expect(x ~= nil and Rules.fits(placed, "toon_bouncer", x, z)).toBe(true)
			expect(Rules.near(placed, "toon_bouncer", 400, 400)).toBe(nil)
		end)

		it("forty pieces have room on a ranch", function()
			local placed = {}
			for index = 1, Config.MOST do
				local id = Decor.List[index * 7 % #Decor.List + 1].id
				local done = false
				for _, from in
					{
						{ 0, 12 },
						{ 20, 24 },
						{ -20, 4 },
						{ -10, 45 },
						{ -40, -50 },
						{ 45, -50 },
						{ 50, -5 },
						{ 20, 0 },
					}
				do
					local x, z = Rules.near(placed, id, from[1], from[2])
					if x then
						placed[Rules.slot(placed)] = { id = id, x = x, z = z, turn = 0 }
						done = true
						break
					end
				end
				expect(done).toBe(true)
			end
			expect(Rules.slot(placed)).toBe(nil)
			expect(Rules.count(Rules.tidy(placed, {}))).toBe(0)
		end)

		it("an old save keeps what fits; what is gone or too many goes, the count stays", function()
			local owned = { toon_bouncer = 1, toon_box = 2 }
			local tidy = Rules.tidy({
				s1 = { id = "toon_bouncer", x = 0, z = 8, turn = 0 },
				s2 = { id = "toon_bouncer", x = 8, z = 8, turn = 0 }, -- owns one
				s3 = { id = "toon_nothing", x = 8, z = 20, turn = 0 }, -- no such piece any more
				s4 = { id = "toon_box", x = 2, z = -17, turn = 0 }, -- on the seesaw
				s9 = { id = "toon_box", x = -8, z = 8, turn = 3 },
			}, owned)
			expect(tidy).toEqual({
				s1 = { id = "toon_bouncer", x = 0, z = 8, turn = 0 },
				s9 = { id = "toon_box", x = -8, z = 8, turn = 3 },
			})
		end)
	end)

	describe("Decor rules: food", function()
		it("three foods a world; every line loves one within two worlds of home", function()
			expect(#Foods.List).toBe(27)
			local loved, place = {}, {}
			for index, world in Worlds.List do
				place[world.id] = index
			end
			for _, line in Lines.List do
				local love = Rules.favourite(line.id)
				loved[love] = (loved[love] or 0) + 1
				expect(place[Foods.ById[love].world] <= place[line.world] + 2).toBe(true)
				local no, like = 0, 0
				for _, food in Foods.List do
					local taste = Rules.taste(line.id, food.id)
					no += if taste == "no" then 1 else 0
					like += if taste == "like" then 1 else 0
				end
				expect(like >= 12).toBe(true)
				expect(no >= 3).toBe(true) -- faces!
			end
			local most, kinds = 0, 0
			for _, count in loved do
				most, kinds = math.max(most, count), kinds + 1
			end
			expect(most <= 4).toBe(true)
			expect(kinds >= 16).toBe(true)
		end)

		it("hearts to spend: all that were ever given less all that was spent", function()
			expect(Rules.hearts({ a = { hearts = 5 }, b = { hearts = 2 } }, 3)).toBe(4)
			expect(Rules.hearts({}, 3)).toBe(0)
		end)
	end)
end
