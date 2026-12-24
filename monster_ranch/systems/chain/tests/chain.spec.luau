-- What sets off what, and when: the row that server and phones work out for themselves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Chain, Verbs = t.Shared("Chain", "Chain"), t.Shared("Chain", "Verbs")
	local Things = t.Shared("Home", "Things")
	local BRICK = "home_brick"
	local SIGNALS = { "push", "body", "sound", "light", "wind", "water" }
	local HIGH = { 2, 8, 26, 96 }

	local function piece(recipe, x, z, size, more)
		local one = { recipe = recipe, x = x, z = z, turn = 0, size = size }
		for key, value in more or {} do
			one[key] = value
		end
		return one
	end
	-- Bricks along +z, each half its height from the next.
	local function row(sizes)
		local pieces, z = {}, 0
		for index, size in sizes do
			local _, _, deep = Chain.shape(BRICK, size)
			z += deep
			pieces["p" .. index] = piece(BRICK, 0, z, size)
			z += deep + math.min(26, HIGH[size + 1]) * 0.5
		end
		return pieces
	end
	local function slots(links)
		local out = {}
		for _, link in links do
			table.insert(out, link.slot)
		end
		return out
	end
	local function find(links, slot)
		for _, link in links do
			if link.slot == slot then
				return link
			end
		end
		return nil
	end

	describe("Chain, bricks", function()
		it("lets four bricks from kitten to hill fall in 2.3 seconds, and the one below laughs", function()
			local pieces = row({ 0, 1, 2, 3 })
			local links = Chain.run(pieces, "p1")
			expect(slots(links)).toEqual({ "p1", "p2", "p3", "p4" })
			local sum = Chain.sum(pieces, links)
			expect(math.abs(sum.seconds - 2.3) < 0.2).toBe(true)
			expect(sum.hill).toBe(true)
			expect(sum.laugh).toBe(3) -- one kind of thing: a short laugh
			expect(links[1].to).toEqual({ "p2" })
		end)
		it("does not let a kitten topple a house", function()
			local pieces = row({ 0, 2 })
			local links = Chain.run(pieces, "p1")
			expect(slots(links)).toEqual({ "p1" })
			expect(links[1].tink).toBe("p2")
			expect(Chain.sum(pieces, links).laugh).toBe(0)
		end)
		it("lets a tower of three horses topple a hill, and one or two not", function()
			local function tower(n)
				local _, _, deep = Chain.shape(BRICK, 3)
				local pieces = { p9 = piece(BRICK, 0, 8 + deep, 3) }
				for index = 1, n do
					pieces["p" .. index] = piece(
						BRICK,
						0,
						0,
						1,
						if index > 1 then { on = "p" .. (index - 1), at = "top" } else nil
					)
				end
				return pieces
			end
			if not Things.get(BRICK) then
				return -- home does not know the brick yet: nothing can stand on another
			end
			expect(find(Chain.run(tower(1), "p1"), "p9")).toBe(nil)
			expect(find(Chain.run(tower(2), "p1"), "p9")).toBe(nil)
			local links = Chain.run(tower(3), "p1")
			expect(find(links, "p9") ~= nil).toBe(true)
			expect(find(links, "p3").base).toBe("p1")
			-- Whichever of the three one touches: it falls as one long brick.
			expect(slots(Chain.run(tower(3), "p2"))).toEqual(slots(links))
		end)
		it("gives the same row for the same start, whatever order the list comes in", function()
			local pieces = row({ 1, 1, 0, 1, 2, 1, 1 })
			pieces.p8 = piece("toon_cannon", 12, 6, 1)
			pieces.p9 = piece("toon_gong", -8, 8, 1)
			local other = {}
			for index = 9, 1, -1 do
				other["p" .. index] = pieces["p" .. index]
			end
			expect(Chain.run(pieces, "p1")).toEqual(Chain.run(pieces, "p1"))
			expect(Chain.run(other, "p1")).toEqual(Chain.run(pieces, "p1"))
		end)
		it("goes round a curve, and falls towards its neighbour when touched at the other end", function()
			local pieces = {}
			for index = 1, 12 do
				local a = index / 12 * math.pi
				pieces["p" .. index] = piece(
					BRICK,
					math.cos(a) * 18,
					math.sin(a) * 18,
					1,
					{ turn = math.round(4 - index / 3) % 8 }
				)
			end
			expect(#Chain.run(pieces, "p1")).toBe(12)
			local back = slots(Chain.run(pieces, "p12"))
			expect(#back).toBe(12)
			expect(back[12]).toBe("p1")
		end)
		it("goes on where the grid of a home puts them diagonally: kitten, horse, house, hill", function()
			local pieces = {
				p1 = piece(BRICK, -10, 10, 0),
				p2 = piece(BRICK, -12, 12, 1),
				p3 = piece(BRICK, -24, 12, 2),
				p4 = piece(BRICK, -44, 8, 3),
			}
			expect(#Chain.run(pieces, "p1")).toBe(4)
		end)
		it("splits where two stand beside each other", function()
			local pieces = {
				p1 = piece(BRICK, 0, 0, 1),
				p2 = piece(BRICK, -2.6, 6, 1),
				p3 = piece(BRICK, 2.6, 6, 1),
			}
			expect(#Chain.run(pieces, "p1")).toBe(3)
		end)
		it("is a tune: far ones answer later than close ones", function()
			local function second(gap)
				local pieces = { p1 = piece(BRICK, 0, 0, 1), p2 = piece(BRICK, 0, 2.56 + gap, 1) }
				return Chain.run(pieces, "p1")[2].at
			end
			expect(second(6) > second(3) and second(3) > second(1)).toBe(true)
		end)
		it("says nothing about a thing that is not there, or stands inside a house", function()
			expect(Chain.run(row({ 1 }), "p7")).toEqual({})
			local pieces = {
				p1 = piece("toon/cottage", 0, 0, 2),
				p2 = piece("toon_gong", 0, 0, 1, { on = "p1", at = "heart" }),
			}
			expect(Chain.run(pieces, "p2")).toEqual({})
		end)
	end)

	describe("Chain, verbs", function()
		it("has a row for each finished piece, with verbs and a family that exist", function()
			local Decor = t.Content("Decor")
			local missing = {}
			local rows = Verbs.all()
			for _, one in Decor.List do
				if not rows[one.id] then
					table.insert(missing, one.id)
				end
			end
			expect(missing).toEqual({})
			for id in rows do
				local verbs = Verbs.of(id)
				expect(table.find(Verbs.FAMILIES, verbs.act) ~= nil).toBe(true)
				expect(table.find(SIGNALS, verbs.says) ~= nil and next(verbs.hears) ~= nil).toBe(true)
			end
			expect(Verbs.of("toon/cottage").act).toBe("room")
			expect(Verbs.of("toon/sheep").act).toBe("hug")
			expect(Verbs.of("toon/cottage").verbs).toEqual({ "room", "light" })
		end)
		it(
			"runs from one thing to another: a brick fires the cannon, that rings the gong, that opens the house",
			function()
				local pieces = {
					p1 = piece(BRICK, 0, 0, 1),
					p2 = piece("toon_cannon", 0, 10, 1),
					p3 = piece("toon_gong", 0, 36, 1),
					p4 = piece("toon/cottage", 14, 44, 1),
				}
				local links = Chain.run(pieces, "p1")
				expect(slots(links)).toEqual({ "p1", "p2", "p3", "p4" })
				expect(links[2].verb).toBe("throw")
				expect(links[3].verb).toBe("ring")
				expect(links[4].verb).toBe("room")
				for index = 2, 4 do
					expect(links[index].at > links[index - 1].at).toBe(true)
				end
			end
		)
		it("wakes three with a bell and all with a call", function()
			local function ring(id)
				local pieces = { p1 = piece(id, 0, 0, 2) }
				for index = 2, 8 do
					pieces["p" .. index] = piece("jelly_octo", math.cos(index) * 40, math.sin(index) * 40, 0)
				end
				return #Chain.run(pieces, "p1")[1].to
			end
			expect(ring("toon_gong")).toBe(3)
			expect(ring("film_plunger")).toBe(7)
		end)
		it("works out a full ranch quickly", function()
			local pieces = {}
			for index = 1, 300 do
				pieces["p" .. index] = piece(BRICK, (index % 2) * 0.6 - 0.3, index * 1.6 - 240, 0)
			end
			local at = os.clock()
			local links = Chain.run(pieces, "p1")
			local took = os.clock() - at
			expect(#links).toBe(300)
			print(string.format("300 pieces, 300 links: %.1f ms", took * 1000))
			expect(took < 0.25).toBe(true) -- here without native code
		end)
	end)
end
