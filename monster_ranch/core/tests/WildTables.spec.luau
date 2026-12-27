-- The shared tables of the open world: every row fits every other table.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Big, Lands, Lines = t.Content("Big"), t.Content("Lands"), t.Content("Lines")
	local Stuffs, Powers = t.Content("Stuffs"), t.Content("Powers")
	local Layout = require("../../scripts/lib/layout")

	local function isSystem(id: string): boolean
		return table.find(t.Content("Release").Only.wild, Layout.pascal(id)) ~= nil
	end

	describe("Big", function()
		it("has four sizes that cost 0, 1, 3 and 8", function()
			for index, cost in { 0, 1, 3, 8 } do
				expect(Big.cost(index - 1)).toBe(cost)
				expect(Big.sizeOf(cost)).toBe(index - 1)
			end
			expect(Big.sizeOf(7)).toBe(2)
			expect(Big.sizeOf(20)).toBe(3)
			expect(Big.sizeOf(-2)).toBe(0)
		end)

		it("lets the own pool grow 1, 3, then one for each land, to twelve", function()
			local grants, seen = {}, { Big.pool({}) }
			grants.friend = true
			table.insert(seen, Big.pool(grants))
			for _, land in Lands.List do
				grants[land.id] = true
				table.insert(seen, Big.pool(grants))
			end
			expect(seen).toEqual({ 1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 })
		end)

		it("gives a light more with the second and the third friend, so that growing is felt", function()
			local grants, seen = {}, {}
			for _, reason in { "friend", "friend_2", "friend_3" } do
				grants[reason] = true
				table.insert(seen, Big.pool(grants))
			end
			expect(seen).toEqual({ 3, 4, 5 })
			expect(Big.sizeOf(seen[1])).toBe(2) -- a house, with the very first one
		end)

		it("bigger wins, but a kitten tickles giants", function()
			local wins = { { 3, 2 }, { 3, 1 }, { 2, 1 }, { 1, 0 }, { 0, 2 }, { 0, 3 } }
			for _, pair in wins do
				expect(Big.clash(pair[1], pair[2])).toBe(1)
				expect(Big.clash(pair[2], pair[1])).toBe(-1)
			end
			for size = 0, 3 do
				expect(Big.clash(size, size)).toBe(0)
			end
		end)
	end)

	describe("Lands", function()
		it("are the nine worlds, one on each cell, each with a stuff of its own", function()
			local cells, stuffs = {}, {}
			for _, land in Lands.List do
				expect(t.Content("Worlds").ById[land.id] ~= nil).toBe(true)
				cells[land.x .. " " .. land.z] = land.id
				stuffs[land.stuff] = true
				expect(Stuffs.ById[land.stuff].land).toBe(land.id)
				expect(Lands.at(land.x + 600, land.z - 600)).toBe(land.id)
			end
			expect(t.Package("TableUtil").count(cells)).toBe(9)
			expect(t.Package("TableUtil").count(stuffs)).toBe(9)
			expect(#Stuffs.List).toBe(9)
		end)

		it("lie as the design says, and neighbours know each other", function()
			local toon = Lands.ById.toon.neighbours
			expect(toon).toEqual({ north = "fluff", east = "painted", south = "jelly", west = "plush" })
			expect(Lands.at(1300, -1300)).toBe("moon")
			expect(Lands.at(1300, 1300)).toBe("film")
			expect(Lands.at(-1300, 1300)).toBe("clay")
			expect(Lands.at(-1300, -1300)).toBe("foil")
			expect(Lands.at(99999, 0)).toBe("painted")
			local back = { north = "south", south = "north", east = "west", west = "east" }
			local count = 0
			for _, land in Lands.List do
				for side, other in land.neighbours do
					count += 1
					expect(Lands.ById[other].neighbours[back[side]]).toBe(land.id)
				end
			end
			expect(count).toBe(24)
			expect(#Lands.SEAMS).toBe(12)
		end)

		it("have each of the 36 families at home on one floor", function()
			local met = {}
			for _, land in Lands.List do
				expect(#land.homes).toBe(4)
				for _, id in land.homes do
					expect(Lines.ById[id].world).toBe(land.id)
					expect(met[id]).toBeNil()
					met[id] = true
				end
			end
			expect(t.Package("TableUtil").count(met)).toBe(36)
		end)

		it("have 24 places for a ranch that do not touch", function()
			expect(#Lands.SITES).toBe(24)
			for index, a in Lands.SITES do
				expect(Lands.at(a.x, a.z)).toBe("toon")
				expect(math.max(math.abs(a.x), math.abs(a.z)) + Lands.SITE / 2 < Lands.SIDE / 2).toBe(true)
				for other = index + 1, #Lands.SITES do
					local b = Lands.SITES[other]
					expect(math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) > Lands.SITE).toBe(true)
				end
			end
		end)
	end)

	describe("Powers, memories and ways", function()
		it("give every power three families, four sizes, a place in the ring and a workplace", function()
			expect(#Powers.List).toBe(12)
			local works, acts, families = {}, {}, {}
			for _, line in Lines.List do
				families[line.trick] = (families[line.trick] or 0) + 1
			end
			for _, power in Powers.List do
				expect(#power.world).toBe(4)
				expect(families[power.id]).toBe(3)
				works[power.work], acts[power.ring.act] = true, true
			end
			expect(t.Package("TableUtil").count(works)).toBe(12)
			expect(t.Package("TableUtil").count(acts)).toBe(12)
			expect(#Powers.SHAPES).toBe(4)
		end)

		it("36 memories and 30 ways, each with a system that exists", function()
			local Memories, Ways = t.Content("Memories"), t.Content("Ways")
			expect(#Memories.List).toBe(36)
			expect(#Ways.List).toBe(30)
			for _, list in { Memories, Ways } do
				expect(t.Package("TableUtil").count(list.ById)).toBe(#list.List)
				for _, row in list.List do
					expect(isSystem(row.system)).toBe(true)
				end
			end
		end)
	end)
end
