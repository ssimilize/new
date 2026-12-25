-- Who moves in, the ways between the doors, and what a guest wishes for. Pure: no server, no client.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Shops, Streets, Config =
		t.Shared("Village", "Rules"),
		t.Shared("Village", "Shops"),
		t.Shared("Village", "Streets"),
		t.Shared("Village", "Config")
	local Wishes, Fits, Match =
		t.Shared("Village", "Wishes"), t.Shared("Village", "Fits"), t.Shared("Village", "Match")
	local Measure, Home = t.Shared("Home", "Measure"), t.Shared("Home", "Config")
	local Decor = t.Content("Decor")
	local HOUSE = "toon/cottage"

	local function piece(recipe, x, z, size, more)
		local one = { recipe = recipe, x = x, z = z, turn = 0, size = size }
		for key, value in more or {} do
			one[key] = value
		end
		return one
	end
	local function off(point, x, z)
		return math.sqrt((point[1] - x) ^ 2 + (point[2] - z) ^ 2)
	end

	describe("Village, the rows", function()
		it("eighteen shops with a body and four goods each, six of them built first", function()
			local first, prices = 0, #Config.PRICES
			for _, row in Shops.List do
				expect(Measure[row.land .. "/" .. row.id] ~= nil).toBe(true)
				expect(#row.goods).toBe(prices)
				for _, good in row.goods do
					expect(table.find({ "look", "toy", "treat", "joke" }, good.kind) ~= nil).toBe(true)
				end
				first += if row.soon then 0 else 1
			end
			expect(#Shops.List).toBe(18)
			expect(first).toBe(6)
		end)

		it("whatever a shop or a wish means can be found out there or made", function()
			local ids = { "work_oven", "work_mill", "work_dye", "work_copier", "work_collector" }
			for id in Measure do
				table.insert(ids, id)
			end
			for _, row in Decor.List do
				table.insert(ids, row.id)
			end
			local empty = {}
			local function check(name, want)
				if not want or want.sky or type(want.flat) == "number" then
					return
				end
				for _, id in ids do
					if Match.is(id, want) then
						return
					end
				end
				table.insert(empty, name)
			end
			for _, row in Shops.List do
				check(row.id, row.beside)
			end
			for _, row in Wishes.List do
				check(row.id, row.want)
				check(row.id .. " beside", row.beside and row.beside.want)
				check(row.id .. " holds", row.holds)
			end
			expect(empty).toEqual({})
		end)

		it("forty-six wishes, each for somebody, each leaves something", function()
			expect(#Wishes.List).toBe(46)
			for _, row in Wishes.List do
				local may = false
				for g = 0, 2 do
					may = may or Wishes.may(row, g)
				end
				expect(may).toBe(true)
				expect(next(Wishes.leaves(row, false)) ~= nil).toBe(true)
			end
			expect(Wishes.leaves(Wishes.ById.swim, true)).toEqual({ treat = 4, like = 1 })
			expect(Wishes.leaves(Wishes.ById.swim, false)).toEqual({ treat = 2, like = 1 })
		end)
	end)

	describe("Village, what a visitor leaves", function()
		it("things, never stars, and twice as many the first time", function()
			for _, row in Wishes.List do
				for _, first in { true, false } do
					local leaves = Wishes.leaves(row, first)
					expect(leaves.star).toBeNil()
					expect(next(leaves) ~= nil).toBe(true)
				end
			end
			expect(Wishes.leaves(Wishes.ById.sun, false)).toEqual({ stuff = 10 })
			expect(Wishes.leaves(Wishes.ById.sun, true)).toEqual({ stuff = 20 })
			expect(Config.HELPER).toEqual({ treat = 1 })
		end)
	end)

	describe("Village, who moves in", function()
		local NOW, shops = 1800000000, t.Content("Opening").ById.shops
		-- The shops sleep until an update (content/Opening): here they are awake.
		local function awake(fn)
			return function()
				local was = shops.built
				shops.built = true
				local ok, why = pcall(fn)
				shops.built = was
				assert(ok, why)
			end
		end
		local function street()
			return {
				p1 = piece(HOUSE, 0, 0, 2),
				p2 = piece("toon_fountain", 20, 0, 1),
			}
		end

		it(
			"sits down before a large house beside which stands what it needs",
			awake(function()
				local pieces = street()
				local who, slot = Rules.comes(pieces, 6, {}, 7, 100, NOW)
				expect(who ~= nil and slot == "p1").toBe(true)
				expect(Rules.likes("goose", pieces, "p1")).toBe("p2")
				-- the same morning asked twice is the same one
				expect(Rules.comes(pieces, 6, {}, 7, 100, NOW)).toBe(who)
				-- too far, too small, or in the air: nobody
				pieces.p2.x = 44
				expect(Rules.likes("goose", pieces, "p1")).toBeNil()
				pieces.p2.x = 20
				pieces.p1.size = 1
				expect(Rules.comes(pieces, 6, {}, 7, 100, NOW)).toBeNil()
				pieces.p1.size = 2
				expect(Rules.stays("goose", pieces, "p1")).toBe(true)
				pieces.p1 = piece(HOUSE, 0, 0, 2, { on = "p2", at = "top" })
				expect(Rules.stays("goose", pieces, "p1")).toBe(false)
			end)
		)

		it(
			"comes only while there is room, only once, and never one who is not built yet",
			awake(function()
				local pieces = street()
				expect(Rules.most(1, NOW)).toBe(0)
				expect(Rules.most(4, NOW)).toBe(0) -- the first one at step 5
				expect(Rules.most(10, NOW)).toBe(9)
				expect(Rules.comes(pieces, 1, {}, 7, 100, NOW)).toBeNil()
				expect(Rules.comes(pieces, 9, { goose = { slot = "p1", since = 1 } }, 7, 100, NOW)).toBeNil()
				pieces.p3 = piece(HOUSE, -6, -30, 2)
				for day = 1, 60 do
					local who = Rules.comes(pieces, 9, { goose = { slot = "p1", since = 1 } }, 7, day, NOW)
					expect(who ~= "goose").toBe(true)
					expect(who == nil or not Shops.ById[who].soon).toBe(true)
				end
			end)
		)

		it(
			"has as much on the shelf as the house is large tonight",
			awake(function()
				expect(#Rules.shelf("baker", 0)).toBe(1)
				expect(#Rules.shelf("baker", 3)).toBe(4)
				expect(Rules.good("baker", 2, 3)).toBeNil()
				expect(Rules.good("baker", 3, 3).stars).toBe(400)
				expect(Rules.good("nobody", 3, 0)).toBeNil()
			end)
		)

		it("nobody at all before the day of the shops", function()
			local was = shops.built
			shops.built = false
			local most, who = Rules.most(10, NOW), Rules.comes(street(), 10, {}, 7, 100, NOW)
			shops.built = was
			expect({ most, who }).toEqual({ 0 })
		end)
	end)

	describe("Village, the ways", function()
		local GATE = Home.GATE
		local function town()
			return {
				p1 = piece(HOUSE, -20, 10, 2),
				p2 = piece(HOUSE, 12, -14, 2),
				p3 = piece("toon_fountain", -20, -16, 1),
			}
		end
		local SHOPS = { goose = { slot = "p1", since = 0 }, dillo = { slot = "p2", since = 8 } }

		it("lead from each door to the gate and age with whoever walks them", function()
			local pieces = town()
			local plan = Streets.lay(pieces, SHOPS, 12, { goose = "p3" })
			local atGate, doors, looks = false, {}, {}
			for _, way in plan.ways do
				for _, point in { way.points[1], way.points[#way.points] } do
					atGate = atGate or off(point, GATE.x, GATE.z) < 2
					for who, one in SHOPS do
						local x, z = Streets.door(Match.yard(pieces)[one.slot])
						doors[who] = doors[who] or off(point, x, z) < 2.5
					end
				end
				looks[way.look] = true
			end
			expect(atGate).toBe(true)
			expect(doors).toEqual({ goose = true, dillo = true })
			expect(looks).toEqual({ [2] = true, [3] = true }) -- stones since four days, cobbles since twelve
			expect(#plan.lamps).toBe(0)
			-- the same again is the same, and on the day somebody comes there is nothing to see yet
			expect(Streets.lay(pieces, SHOPS, 12, { goose = "p3" })).toEqual(plan)
			expect(#Streets.lay(pieces, { goose = { slot = "p1", since = 12 } }, 12).ways).toBe(0)
			expect(#Streets.lay(pieces, SHOPS, 40).lamps > 0).toBe(true)
		end)

		it("go round what stands there, and under it when there is no other way", function()
			local pieces = { p1 = piece(HOUSE, 0, -20, 2), p2 = piece("toon/cottage", 0, 12, 2) }
			local shops = { goose = { slot = "p1", since = 0 } }
			local yard = Match.yard(pieces)
			for _, way in Streets.lay(pieces, shops, 5).ways do
				for index = 2, #way.points do
					local a, b = way.points[index - 1], way.points[index]
					for u = 0, 1, 0.1 do
						local x, z = a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u
						expect(off({ x, z }, yard.p2.x, yard.p2.z) > yard.p2.wide - 1.5).toBe(true)
					end
				end
			end
			-- a wall from fence to fence
			local n = 2
			for x = -60, 60, 8 do
				n += 1
				pieces["p" .. n] = piece("toon_bouncer", x, 12, 2)
			end
			pieces.p2 = nil
			expect(#Streets.lay(pieces, shops, 5).ways > 0).toBe(true)
		end)

		it("washing hangs between two old shops that look at each other", function()
			local pieces = {
				p1 = piece(HOUSE, -16, 0, 2, { turn = 2 }),
				p2 = piece(HOUSE, 16, 0, 2, { turn = 6 }),
			}
			local shops = { goose = { slot = "p1", since = 0 }, baker = { slot = "p2", since = 0 } }
			expect(Streets.lay(pieces, shops, 25).lines).toEqual({ { a = "baker", b = "goose" } })
			expect(#Streets.lay(pieces, shops, 15).lines).toBe(0)
			pieces.p2.turn = 2
			expect(#Streets.lay(pieces, shops, 25).lines).toBe(0)
		end)
	end)

	describe("Village, the wishes", function()
		it("a tub that fits: nothing there, one size off, and there it is", function()
			local pieces = {}
			expect(Fits.now("tub", 0, pieces)).toBeNil()
			pieces.p1 = piece("toon_fountain", 0, 0, 3)
			pieces.p2 = piece("jelly_aqua", 0, 20, 2)
			expect(Fits.now("tub", 0, pieces)).toEqual({ slot = "p1", size = 1 })
			pieces.p2.recipe = "toon_fountain"
			expect(Fits.now("tub", 0, pieces)).toEqual({ slot = "p2", size = 1 })
			pieces.p2.size = 1
			expect(Fits.now("tub", 0, pieces).met).toBe(true)
			expect(Fits.now("tub", 3, pieces)).toBeNil() -- there is nothing larger than a hill
			expect(Fits.now("nothing", 0, pieces)).toBeNil()
		end)

		it("what has to stand beside it counts, and is asked for second", function()
			local pieces = { p1 = piece("toon_bouncer", 0, 0, 2), p2 = piece(HOUSE, 16, 0, 0) }
			expect(Fits.now("roof", 1, pieces)).toEqual({ slot = "p1", size = 1 })
			pieces.p1.size = 1
			expect(Fits.now("roof", 1, pieces)).toEqual({ slot = "p2", size = 2 })
			pieces.p2.size = 2
			expect(Fits.now("roof", 1, pieces).met).toBe(true)
			pieces.p2.x = 48
			expect(Fits.now("roof", 1, pieces)).toBeNil()
		end)

		it("three in three sizes, four of the same, the largest there is", function()
			local pieces = {
				p1 = piece("toon_bouncer", 0, 0, 1),
				p2 = piece("toon_bouncer", 10, 0, 1),
				p3 = piece("toon_bouncer", 20, 0, 1),
				p4 = piece("toon_bouncer", 30, 0, 1),
			}
			for _, id in { "turns", "tidy", "largest", "wrong" } do
				local one = table.clone(pieces)
				for slot, row in one do
					one[slot] = table.clone(row)
				end
				local steps = 0
				while steps < 8 do
					local answer = Fits.now(id, 1, one)
					expect(answer ~= nil).toBe(true)
					if answer.met then
						break
					end
					one[answer.slot].size = answer.size
					steps += 1
				end
				expect(steps > 0 and steps < 5).toBe(true)
			end
		end)

		it("some only fit for a moment: friends, a fright, all turned away", function()
			local pieces = { p1 = piece(HOUSE, 0, 0, 1) }
			expect(Fits.now("hide", 1, pieces)).toEqual({ wait = "turn", slot = "p1" })
			expect(Fits.now("hide", 1, pieces, { turned = true }).met).toBe(true)
			expect(Fits.now("twin", 1, pieces)).toBeNil()
			expect(Fits.now("twin", 1, pieces, { pals = { { id = "m1", size = 0 } } })).toEqual({
				pal = "m1",
				size = 1,
			})
			expect(Fits.now("boo", 1, pieces, { pals = { { id = "m1", size = 2, was = 2 } } })).toEqual({
				pal = "m1",
				size = 0,
			})
			expect(Fits.now("boo", 1, pieces, { pals = { { id = "m1", size = 2, was = 0 } } }).met).toBe(true)
			expect(Fits.now("sea", 1, pieces, { land = "toon", wants = "jelly" })).toEqual({ wait = "land" })
			expect(Fits.now("smell", 1, { p1 = piece("work_oven", 0, 0, 1) })).toEqual({ wait = "work" })
		end)

		it(
			"every first and second guest asks for something that can be done, nobody for the same twice",
			function()
				local pieces = {
					p1 = piece(HOUSE, 0, 0, 1),
					p2 = piece("toon_fountain", 20, 0, 1),
					p3 = piece("toon_bouncer", -20, 0, 1),
					p4 = piece("toon_tree", 0, 24, 1),
					p5 = piece("toon_gong", 0, -24, 1),
					p6 = piece("toon/sheep", 24, 24, 0),
				}
				local past, all = {}, {}
				for visit = 1, 30 do
					for index = 1, 3 do
						local g = (visit + index) % 3
						local id = Fits.pick(7, visit, index, g, pieces, nil, past)
						expect(id ~= nil).toBe(true)
						for back = math.max(1, #past - Config.PAST + 1), #past do
							expect(past[back] ~= id).toBe(true)
						end
						local answer = Fits.now(id, g, pieces)
						if index % 3 ~= 0 then
							expect(answer ~= nil and not answer.met).toBe(true)
						end
						table.insert(past, id)
						all[id] = true
					end
				end
				local many = 0
				for _ in all do
					many += 1
				end
				expect(many > 25).toBe(true)
				-- another day another wish, the same day the same
				expect(Fits.pick(7, 1, 1, 1, pieces, nil, {})).toBe(Fits.pick(7, 1, 1, 1, pieces, nil, {}))
			end
		)
	end)
end
