-- One thing on another, more of the same, a second one, suitcases and moods, as the server keeps them.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Things, Config =
		t.Shared("Home", "Rules"), t.Shared("Home", "Things"), t.Shared("Home", "Config")
	local HOUSE = "toon/cottage"

	-- So many friends, each of another family: that many lights of the home.
	local function names(count)
		local list = {}
		for index = 1, count do
			list[index] = "m" .. index
		end
		return list
	end

	local function boot(friends)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function()
						return nil
					end,
					Busy = function()
						return nil
					end,
				},
				Friends = {
					List = function()
						return names(friends or 0)
					end,
					Team = function()
						return names(friends or 0)
					end,
					Get = function(_, _, id)
						return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		local p = h:Join()
		local Home = h:System("Home")
		for slot in table.clone(Home:Pieces(p)) do
			Home:Pieces(p)[slot] = nil
		end
		return h, p, Home, h:System("Bag")
	end
	local function call(h, p, name, args)
		h:Advance(1.2)
		return h:Call(p, "Home." .. name, args)
	end
	local function no(h, p, name, args)
		h:Advance(1.2)
		return h:Reject(p, "Home." .. name, args)
	end

	describe("Home, hands", function()
		it("stands one on another, in a house, and packs all of it into a suitcase", function()
			local h, p, Home, Bag = boot(20)
			Bag:Add(p, "thing", HOUSE, 2, "test")
			Bag:Add(p, "thing", "toon_piano", 1, "test")
			local a = call(h, p, "Place", { recipe = HOUSE, x = 10, z = 0, turn = 2 }).slot
			local b = call(h, p, "Place", { recipe = HOUSE, x = 0, z = 0, turn = 0, on = a, at = "top" }).slot
			expect(Home:Pieces(p)[b].on).toBe(a)
			expect(no(h, p, "Move", { slot = a, x = 0, z = 0, turn = 0, on = b, at = "top" })).toBe(
				"Something stands there."
			)
			local inside = { recipe = "toon_piano", x = 0, z = 0, turn = 0, on = a, at = "heart" }
			expect(no(h, p, "Place", inside)).toBe("Nobody fits in there.")
			expect(Bag:Count(p, "thing", "toon_piano")).toBe(1)
			call(h, p, "Move", { slot = a, x = 12, z = 2, turn = 3 })
			expect(Home:Pieces(p)[b].x).toBe(0) -- it goes along by itself
			call(h, p, "Move", { slot = b, x = -10, z = 0, turn = 0 })
			expect(Home:Pieces(p)[b].on).toBeNil()
			call(h, p, "Move", { slot = b, x = 1, z = 1, turn = 0, on = a, at = "top" })
			expect(h:System("Big"):SetSize(p, Rules.key(p.UserId, a), 2)).toBe(true)
			local c = call(h, p, "Place", inside).slot
			local packed = call(h, p, "Away", { slot = a })
			expect(packed.case).toBe("c1")
			expect(next(Home:Pieces(p))).toBeNil()
			expect(Bag:Count(p, "thing", HOUSE)).toBe(0)
			expect(no(h, p, "Place", { recipe = "toon_piano", case = "c1", x = 0, z = 0, turn = 0 })).toBe(
				"It is not in your bag."
			)
			local again = call(h, p, "Place", { recipe = HOUSE, case = "c1", x = -10, z = 4, turn = 1 }).slot
			expect(Home:Pieces(p)[again].size).toBe(2) -- the furnished house, and no teacup
			local seen = {}
			for slot, piece in Home:Pieces(p) do
				table.insert(seen, piece.recipe .. "|" .. tostring(piece.at))
				expect(slot == again or piece.on == again).toBe(true)
			end
			table.sort(seen)
			expect(seen).toEqual({ "toon/cottage|nil", "toon/cottage|top", "toon_piano|heart" })
			expect(h:Section(p, "Home").cases.c1).toBeNil()
			expect(c ~= nil).toBe(true)
		end)

		it("strings more of the same behind it, out of the bag first, then for stars", function()
			local h, p, Home, Bag = boot(6)
			local price, stuff, n = Rules.again(HOUSE)
			local slot = Home:Add(p, HOUSE, -20, 0)
			expect(h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 1)).toBe(true)
			local at = Home:Pieces(p)[slot]
			local gap = math.ceil(2 * Things.wide(Things.get(HOUSE), 1) + 0.5) -- as the thumb strings them
			local to = {}
			for index = 1, 4 do
				to[index] = { x = at.x + gap * index, z = at.z, turn = 0 }
			end
			expect(no(h, p, "Row", { slot = slot, to = to })).toBe("Not enough for that yet.")
			Bag:Add(p, "thing", HOUSE, 1, "test")
			Bag:Take(p, "star", "all", Bag:Count(p, "star", "all"), "test") -- a new kind of thing has paid
			Bag:Add(p, "star", "all", price * 2 + 5, "test")
			Bag:Add(p, "stuff", stuff, n * 9, "test")
			local answer = call(h, p, "Row", { slot = slot, to = to })
			expect(#answer.slots).toBe(3) -- one from the bag, two for stars
			expect(Bag:Count(p, "star", "all")).toBe(5)
			for _, new in answer.slots do
				expect(Home:Pieces(p)[new].size).toBe(1)
			end
			expect(Rules.again("home_seed")).toBeNil()
		end)

		it("sneezes out a second tower, as large as the lights allow", function()
			local h, p, Home, Bag = boot(2) -- 2 friends and the first step: 4 lights
			local a = Home:Add(p, HOUSE, -10, 0)
			Bag:Add(p, "thing", "toon/sheep", 1, "test")
			local b = call(h, p, "Place", { recipe = "toon/sheep", x = 0, z = 1, turn = 5, on = a }).slot
			expect(h:System("Big"):SetSize(p, Rules.key(p.UserId, a), 2)).toBe(true)
			Bag:Add(p, "star", "all", 1000, "test")
			for _, id in { "toon/cottage", "toon/sheep" } do
				local _, stuff = Rules.again(id)
				Bag:Add(p, "stuff", stuff, 9, "test")
			end
			local answer = call(h, p, "Copy", { slot = a })
			expect(#answer.slots).toBe(2)
			local first, second = Home:Pieces(p)[answer.slots[1]], Home:Pieces(p)[answer.slots[2]]
			expect(first.size).toBe(1) -- three of the four are in the old one
			expect(second.on).toBe(answer.slot)
			expect(second.turn).toBe(5)
			expect(Home:Pieces(p)[b].on).toBe(a)
		end)

		it("keeps three moods and changes the whole ranch between them", function()
			local h, p, Home = boot(4) -- 6 lights
			local a, b = Home:Add(p, HOUSE, -14, 0), Home:Add(p, HOUSE, 14, 0)
			local Big = h:System("Big")
			local one, two = Rules.key(p.UserId, a), Rules.key(p.UserId, b)
			Big:SetSize(p, one, 2)
			expect(string.find(no(h, p, "Mood", { n = 2, keep = false }), "lantern") ~= nil).toBe(true)
			expect(call(h, p, "Mood", { n = 1, keep = true }).sizes).toBe(1)
			Big:SetSize(p, one, 0)
			Big:SetSize(p, two, 2)
			Big:SetSize(p, one, 1)
			call(h, p, "Mood", { n = 2, keep = true })
			call(h, p, "Mood", { n = 1, keep = false })
			expect(Big:Size(one)).toBe(2)
			expect(Big:Size(two)).toBe(0)
			call(h, p, "Mood", { n = 2, keep = false })
			expect(Home:Pieces(p)[a].size).toBe(1)
			expect(Home:Pieces(p)[b].size).toBe(2)
			call(h, p, "Away", { slot = b })
			expect(h:Section(p, "Home").moods.m2[b]).toBeNil()
			expect(Config.CASES > 0).toBe(true)
		end)
	end)
end
