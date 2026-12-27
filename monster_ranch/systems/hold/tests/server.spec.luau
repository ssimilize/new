-- After the fight: hearts, lights that go back, who comes along, four who hold the same one, and what a cheat gets.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Hold", "Config")

	-- Friends, Big and Bag are real; the wild ones and the ride are small tables.
	local function world(sky: string?)
		local w = { busy = {}, wild = {}, held = {}, gone = {}, log = {}, used = {} }
		w.h = t.TestKernel.new({
			systems = { "big", "bag", "friends", "hold" },
			stubs = {
				Mount = {
					Where = function()
						return { x = 0, z = 0 }
					end,
					Take = function(_, player, why)
						if w.busy[player] then
							return false
						end
						w.busy[player] = why
						return true
					end,
					Give = function(_, player, why)
						assert(w.busy[player] == why, "given back what was not taken")
						w.busy[player] = nil
					end,
				},
				Wild = {
					Hold = function(_, key, why)
						if w.held[key] or not w.wild[key] then
							return false
						end
						w.held[key] = why
						return true
					end,
					Free = function(_, key)
						w.held[key] = nil
					end,
					Remove = function(_, key, why)
						w.gone[key], w.wild[key], w.held[key] = why, nil, nil
					end,
				},
				Land = {
					WeatherAt = function()
						return sky or "clear"
					end,
					Hour = function()
						return 12
					end,
				},
				Clouds = {
					Use = function(_, _, coat)
						table.insert(w.used, coat)
					end,
				},
			},
		})
		w.Hold, w.Big, w.Friends, w.Bag =
			w.h:System("Hold"), w.h:System("Big"), w.h:System("Friends"), w.h:System("Bag")
		w.Big:RegisterKind("w", {
			Look = function(key)
				local row = w.wild[key]
				return row and { natural = row.size, cap = 3, owner = false, may = false }
			end,
		})
		for _, topic in { "Held", "Given" } do
			w.h.kernel.Bus:Subscribe("Hold." .. topic, function(player, detail)
				table.insert(w.log, { topic = topic, player = player, detail = detail })
			end)
		end
		return w
	end

	-- She has won over it: it has shrunk to a kitten, its lights fly around her.
	local function win(w, players, key, row, first, more)
		w.wild[key] = { size = row.size }
		local got = {}
		for index, p in players do
			got[index] = -w.Big:Free(p)
		end
		for _ = 1, row.size do
			w.Big:Shake(players, key)
		end
		for index, p in players do
			w.h.kernel.Bus:Publish("Ring.Over", p, {
				fight = "f1",
				kind = "wild",
				won = true,
				first = first ~= false,
				lights = got[index] + w.Big:Free(p),
				hearts = more and more.hearts or 0,
				loved = more ~= nil and more.loved == true,
				own = more ~= nil and more.own == true,
				foe = { key = key, line = row.line, stuff = "ink", coat = false, size = row.size },
			})
		end
	end

	local function now(w, p)
		return w.h:Client(p).session.Hold.now
	end

	local function friends(w, p, line)
		local n = 0
		for _, id in w.Friends:List(p) do
			n += if w.Friends:Get(p, id).line == line then 1 else 0
		end
		return n
	end

	-- She has met this family before: so many hearts are missing until it comes along.
	local function lacks(w, p, line, hearts)
		local need = t.Shared("Friends", "Config").HEARTS[t.Content("Lines").ById[line].rarity]
		w.Friends:Trust(p, line, need - hearts)
		return need
	end

	describe("Hold.Server", function()
		it(
			"whoever has won over a common one has it: one fight, one monster, and nothing to choose",
			function()
				local w = world()
				for n, line in { "staticat", "budling", "staticat" } do -- the third is one she has a friend of already
					local p = w.h:Join()
					if n == 3 then
						w.Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
					end
					local free, had = w.Big:Free(p), friends(w, p, line)
					win(w, { p }, "w_" .. n, { line = line, size = 2 })
					expect(now(w, p).sure).toBe(true)
					expect(now(w, p).lights).toBe(3)
					expect(w.busy[p]).toBe("hold")
					expect(w.held["w_" .. n]).toBe("hold")
					w.h:Advance(6)
					local said = w.h:Call(p, "Hold.Done", { share = 80 })
					expect({ said.over, said.hearts, said.need }).toEqual({ true, 1, 1 })
					local id = said.joined
					expect(w.Friends:Get(p, id).line).toBe(line)
					expect(w.Friends:Get(p, id).way).toBe("giveBack")
					expect(friends(w, p, line)).toBe(had + 1)
					expect(w.Big:Free(p)).toBe(free) -- its lights went back by themselves
					expect(w.gone["w_" .. n]).toBe("friend")
					expect(now(w, p)).toBe(false)
					expect(w.busy[p]).toBeNil()
					expect(w.log[1].detail.right).toBe(true)
					expect(w.log[2].topic).toBe("Given")
					expect(w.log[2].detail.lights).toBe(3)
					table.clear(w.log)
				end
			end
		)

		it("it is hers whatever she does: never touched, put down at once, or she leaves the game", function()
			local w = world()
			local a, b, c = w.h:Join(), w.h:Join(), w.h:Join()
			for n, p in { a, b, c } do
				win(w, { p }, "w_" .. n, { line = "budling", size = 2 }, n ~= 2)
			end
			expect(now(w, b).sure).toBe(false) -- the same one again today brings nothing
			w.Hold.PlayerRemoving(b)
			win(w, { b }, "w_4", { line = "budling", size = 2 })
			w.h:Advance(3)
			expect(type(w.h:Call(a, "Hold.Done", { share = 0 }).joined)).toBe("string")
			local free = w.Big:Free(b)
			expect(type(w.h:Call(b, "Hold.Give", { back = false }).joined)).toBe("string")
			expect(w.Big:Free(b)).toBe(free - 3)
			c = w.h:Rejoin(c, 5) or c
			for _, p in { a, b, c } do
				expect(friends(w, p, "budling")).toBe(1)
			end
		end)

		it("a rare one with its last heart: it comes along, as large as she met it", function()
			local w = world()
			local p = w.h:Join()
			local need = lacks(w, p, "inklet", 2)
			local free = w.Big:Free(p)
			win(w, { p }, "w_1", { line = "inklet", size = 2 })
			expect(now(w, p).sure).toBe(false)
			w.h:Advance(6)
			local said = w.h:Call(p, "Hold.Done", { share = 80 })
			expect({ said.hearts, said.over }).toEqual({ need - 1, false })
			w.h:Advance(2)
			said = w.h:Call(p, "Hold.Give", { back = true })
			expect(said.hearts).toBe(need)
			expect(w.Friends:Get(p, said.joined).start).toBe(2)
			expect(w.Big:Free(p)).toBe(free)
		end)

		it("keeping the Big of a rare one: the lights stay hers for their time, one heart stays", function()
			local w = world()
			local p = w.h:Join()
			local free = w.Big:Free(p)
			win(w, { p }, "w_1", { line = "inklet", size = 2 })
			w.h:Advance(5)
			w.h:Call(p, "Hold.Done", { share = 80 })
			local said = w.h:Call(p, "Hold.Give", { back = false })
			expect(said.joined).toBe(false)
			expect(w.Big:Free(p)).toBe(free + 3)
			expect(friends(w, p, "inklet")).toBe(0)
			expect(w.held.w_1).toBeNil()
			expect(w.gone.w_1).toBeNil()
			w.h:Advance(95)
			expect(w.Big:Free(p)).toBe(free)
			expect((w.Friends:Trust(p, "inklet", 0))).toBe(1)
			-- The second one: that heart was all it needed.
			win(w, { p }, "w_2", { line = "inklet", size = 2 })
			expect(now(w, p).sure).toBe(true)
			w.h:Advance(5)
			expect(type(w.h:Call(p, "Hold.Done", { share = 80 }).joined)).toBe("string")
		end)

		it("let go early it hops off: no heart, a few stars, and only the first time that day", function()
			local w = world()
			local p = w.h:Join()
			local function stars()
				return w.Bag:Count(p, "star", "all")
			end
			local had = stars()
			win(w, { p }, "w_1", { line = "inklet", size = 2 })
			local said = w.h:Call(p, "Hold.Give", { back = false })
			expect(said.over).toBe(true)
			expect(said.hearts).toBe(0)
			expect(now(w, p)).toBe(false)
			expect(stars() - had).toBe(Config.EARLY)
			w.h:Advance(2)
			win(w, { p }, "w_1", { line = "inklet", size = 2 }, false)
			w.h:Call(p, "Hold.Give", { back = false })
			expect(stars() - had).toBe(Config.EARLY)
		end)

		it(
			"a loved pop is worth what its Big given back is: one heart, not both; who does more is given a treat",
			function()
				for _, case in
					{
						-- a legend needs eight: how many it loved, hearts when it sits down, after holding, after giving back
						{ 0, 0, 1, 2 },
						{ 1, 1, 2, 2 },
						{ 2, 1, 2, 2 },
						{ 3, 1, 2, 2 },
					}
				do
					local w = world()
					local p = w.h:Join()
					win(
						w,
						{ p },
						"w_1",
						{ line = "floelet", size = 2 },
						true,
						{ hearts = case[1], loved = case[1] >= 2 }
					)
					local row = now(w, p)
					expect(row.eager).toBe(case[1] >= 2)
					expect(row.hearts).toBe(case[2])
					w.h:Advance(3)
					expect(w.h:Call(p, "Hold.Done", { share = 80 }).hearts).toBe(math.min(row.need, case[3]))
					w.h:Advance(1.1)
					local food = Config.favourite("floelet")
					expect(w.Bag:Count(p, "treat", food)).toBe(0)
					expect(w.h:Call(p, "Hold.Give", { back = true }).hearts).toBe(math.min(row.need, case[4]))
					expect(w.Bag:Count(p, "treat", food)).toBe(if case[1] > 0 then 1 else 0) -- one, however often
				end
				-- Read well, she may keep the Big and loses no heart.
				do
					local w = world()
					local p = w.h:Join()
					win(w, { p }, "w_1", { line = "floelet", size = 2 }, true, { hearts = 1, loved = false })
					w.h:Advance(3)
					w.h:Call(p, "Hold.Done", { share = 80 })
					w.h:Advance(1.1)
					expect(w.h:Call(p, "Hold.Give", { back = false }).hearts).toBe(2)
					expect(w.Bag:Count(p, "treat", Config.favourite("floelet"))).toBe(0)
				end
				-- not today: it knows her already
				local w = world()
				local p = w.h:Join()
				win(w, { p }, "w_1", { line = "floelet", size = 2 }, false, { hearts = 2, loved = true })
				expect(now(w, p).hearts).toBe(0)
			end
		)

		it(
			"the treat for a second reason comes once a real day, and is only promised when it comes",
			function()
				local w = world()
				local p = w.h:Join()
				local food = Config.favourite("floelet")
				local function meet(key: string)
					w.Friends:Trust(p, "floelet", -9) -- as if it had never seen her
					win(w, { p }, key, { line = "floelet", size = 2 }, true, { hearts = 1, loved = false })
					local spare = now(w, p).spare
					w.h:Advance(3)
					w.h:Call(p, "Hold.Done", { share = 80 })
					w.h:Advance(1.1)
					w.h:Call(p, "Hold.Give", { back = true })
					w.h:Advance(1.1)
					return spare
				end
				expect(meet("w_1")).toBe(true)
				expect(w.Bag:Count(p, "treat", food)).toBe(1)
				expect(meet("w_2")).toBe(false)
				expect(w.Bag:Count(p, "treat", food)).toBe(1)
				w.h:Advance(24 * 3600)
				expect(meet("w_3")).toBe(true)
				expect(w.Bag:Count(p, "treat", food)).toBe(2)
			end
		)

		it("the first friend of all is only stroked: nothing to choose, and it stays", function()
			local w = world()
			local p = w.h:Join()
			win(w, { p }, "w_1", { line = "budling", size = 2 }, true, { own = true })
			expect(now(w, p).own).toBe(true)
			w.h:Advance(3)
			local said = w.h:Call(p, "Hold.Done", { share = 0 })
			expect(said.over).toBe(true)
			expect(type(said.joined)).toBe("string")
			expect(friends(w, p, "budling")).toBe(1)
			expect(w.gone.w_1).toBe("friend")
			expect(w.log[#w.log].topic).toBe("Given")
			expect(now(w, p)).toBe(false)
		end)

		it("a rare kitten has nothing to give back: its favourite treat, or another day", function()
			local w = world()
			local p = w.h:Join()
			local food = Config.favourite("inklet")
			win(w, { p }, "w_1", { line = "inklet", size = 0 })
			w.h:Advance(5)
			local said = w.h:Call(p, "Hold.Done", { share = 80 })
			expect({ said.over, said.joined, said.hearts }).toEqual({ true, false, 1 }) -- the basket is empty
			w.Friends:Trust(p, "inklet", -9)
			w.Bag:Add(p, "treat", "cheese", 1, "test")
			win(w, { p }, "w_2", { line = "inklet", size = 0 })
			w.h:Advance(5)
			expect(w.h:Call(p, "Hold.Done", { share = 80 }).over).toBe(true) -- it loves something else
			w.Friends:Trust(p, "inklet", -9)
			w.Bag:Add(p, "treat", food, 2, "test")
			win(w, { p }, "w_3", { line = "inklet", size = 0 })
			w.h:Advance(5)
			expect(w.h:Call(p, "Hold.Done", { share = 80 }).over).toBe(false)
			w.h:Advance(2)
			said = w.h:Call(p, "Hold.Treat", { food = food })
			expect({ said.over, type(said.joined) }).toEqual({ true, "string" }) -- its last heart
			expect(w.Bag:Count(p, "treat", food)).toBe(1)
		end)

		it("a treat is a heart in between, and only the right one is taken", function()
			local w = world()
			local p = w.h:Join()
			local need = lacks(w, p, "floelet", 3)
			local food = Config.favourite("floelet")
			w.Bag:Add(p, "treat", food, 1, "test")
			w.Bag:Add(p, "treat", "cheese", 1, "test")
			win(w, { p }, "w_1", { line = "floelet", size = 1 })
			w.h:Advance(5)
			w.h:Reject(p, "Hold.Treat", { food = food }) -- first it wants to be held
			w.h:Advance(2)
			w.h:Call(p, "Hold.Done", { share = 80 })
			w.h:Advance(2)
			w.h:Reject(p, "Hold.Treat", { food = "cheese" })
			expect(w.Bag:Count(p, "treat", "cheese")).toBe(1)
			w.h:Advance(2)
			local said = w.h:Call(p, "Hold.Treat", { food = food })
			expect(said.hearts).toBe(need - 1)
			expect(said.over).toBe(false)
			said = w.h:Call(p, "Hold.Give", { back = true })
			expect(said.hearts).toBe(need)
			expect(friends(w, p, "floelet")).toBe(1)
		end)

		it(
			"under a sky of candy every treat is its favourite, and the page of the book hears of it",
			function()
				local w = world("candy")
				local p = w.h:Join()
				local need = lacks(w, p, "floelet", 3)
				w.Bag:Add(p, "treat", "cheese", 2, "test")
				win(w, { p }, "w_1", { line = "floelet", size = 1 })
				w.h:Advance(5)
				w.h:Reject(p, "Hold.Treat", { food = "cheese" }) -- first it wants to be held, all the same
				w.h:Advance(2)
				w.h:Call(p, "Hold.Done", { share = 80 })
				w.h:Advance(2)
				expect(#w.used).toBe(0)
				expect(w.h:Call(p, "Hold.Treat", { food = "cheese" }).love).toBe(true)
				expect(w.Bag:Count(p, "treat", "cheese")).toBe(1)
				expect(w.used).toEqual({ "candy" })
				expect(need > 0).toBe(true)
			end
		)

		it("nobody is held when the ranch is full, and she is told so", function()
			local w = world()
			local p = w.h:Join()
			lacks(w, p, "budling", 2)
			w.Friends.Full = function()
				return true
			end
			win(w, { p }, "w_1", { line = "budling", size = 2 })
			expect(w.Hold:Now(p)).toBeNil()
			expect(w.busy[p]).toBeNil()
			expect(w.h:LastEvent(p, "Kernel.Notify").payload.text).toBe("Your ranch is full of friends.")
		end)

		it("four hold the same one, each for himself, and it is there until the last has let go", function()
			local w = world()
			local a, b = w.h:Join(), w.h:Join()
			win(w, { a, b }, "w_1", { line = "budling", size = 2 })
			expect(now(w, a).lights + now(w, b).lights).toBe(3)
			w.h:Advance(5)
			w.h:Call(a, "Hold.Done", { share = 80 })
			expect(friends(w, a, "budling")).toBe(1)
			expect(w.wild.w_1 ~= nil).toBe(true)
			w.h:Call(b, "Hold.Done", { share = 80 })
			expect(friends(w, b, "budling")).toBe(1) -- one for each who has won
			expect(w.gone.w_1).toBe("friend")
		end)

		it("from another way it comes along whatever happens, even when she leaves", function()
			local w = world()
			local a, b, c = w.h:Join(), w.h:Join(), w.h:Join()
			local row = { line = "cometkit", stuff = "ink", size = 1, way = "cub", hearts = true }
			expect(w.Hold:Offer(a, row)).toBe(true)
			expect(w.Hold:Offer(a, row)).toBe(false)
			expect(w.Hold:Offer(b, row)).toBe(true)
			expect(w.Hold:Offer(c, row)).toBe(true)
			w.h:Advance(4)
			expect(w.h:Call(a, "Hold.Done", { share = 30 }).joined ~= false).toBe(true)
			expect(friends(w, a, "cometkit")).toBe(1)
			local again = w.h:Rejoin(b, 5)
			expect(friends(w, again, "cometkit")).toBe(1)
			w.h:Advance(Config.MOST)
			expect(friends(w, c, "cometkit")).toBe(1)
			expect(now(w, c)).toBe(false)
			expect(w.busy[c]).toBeNil()
		end)

		it(
			"three honest defeats by one family on one day are a heart, once a week, and never a friend",
			function()
				local w = world()
				local p = w.h:Join()
				local function lose(line: string, times: number, real: boolean?, draw: boolean?)
					for _ = 1, times do
						w.h.kernel.Bus:Publish("Ring.Over", p, {
							kind = "wild",
							won = false,
							draw = draw == true,
							real = real ~= false,
							lights = 0,
							hearts = 0,
							foe = { key = "w_1", line = line, stuff = "ink", coat = false, size = 1 },
						})
					end
					return w.Friends:Trust(p, line, 0)
				end
				local rare, shy, common = nil, nil, "inklet"
				for _, line in t.Content("Lines").List do
					rare = rare or line.rarity == 4 and line.id
					shy = shy or line.rarity == 3 and line.id
				end
				local line = rare or shy
				expect(lose(line, 6, false)).toBe(0) -- never tapped
				expect(lose(line, 6, true, true)).toBe(0) -- both laughed
				expect(lose(line, 2)).toBe(0)
				expect(lose(line, 1)).toBe(1)
				expect(w.h:LastEvent(p, "Hold.Comfort").payload.line).toBe(line)
				expect(lose(line, 6)).toBe(1) -- once a week
				w.h:Advance(8 * 86400)
				local need = t.Shared("Friends", "Config").HEARTS[t.Content("Lines").ById[common].rarity]
				w.Friends:Trust(p, common, need - 1)
				expect(lose(common, 9)).toBe(need - 1) -- the last one is not given
				expect(w.Hold:Now(p)).toBeNil()
			end
		)

		it("whoever has only watched has nothing to hold", function()
			local w = world()
			local p = w.h:Join()
			w.h.kernel.Bus:Publish("Ring.Over", p, {
				kind = "wild",
				won = true,
				helped = false,
				lights = 0,
				hearts = 0,
				foe = { key = "w_1", line = "budling", stuff = "ink", coat = false, size = 1 },
			})
			expect(w.Hold:Now(p)).toBeNil()
		end)

		it("a cheat gets what playing gives, and not sooner", function()
			local w = world()
			local p = w.h:Join()
			w.h:Reject(p, "Hold.Done", { share = 100 })
			w.h:Reject(p, "Hold.Give", { back = true })
			w.h:Advance(2)
			win(w, { p }, "w_1", { line = "inklet", size = 2 })
			w.h:Reject(p, "Hold.Done", { share = 100 }) -- at once
			w.h:Reject(p, "Hold.Give", { back = true }) -- without holding it
			w.h:Advance(3)
			w.h:Call(p, "Hold.Done", { share = 100 })
			w.h:Advance(2)
			w.h:Reject(p, "Hold.Done", { share = 100 })
			w.h:Advance(2)
			w.h:Call(p, "Hold.Give", { back = false })
			-- The same one again today, and one that is never touched.
			win(w, { p }, "w_1", { line = "inklet", size = 2 }, false)
			w.h:Advance(3)
			local said = w.h:Call(p, "Hold.Done", { share = 100 })
			expect(said.hearts).toBe(1)
			expect(said.over).toBe(true) -- its lights are with her already
			win(w, { p }, "w_2", { line = "floelet", size = 0 })
			w.h:Advance(3)
			expect(w.h:Call(p, "Hold.Done", { share = 0 }).hearts).toBe(0)
		end)

		it("a friend of hers remembers its favourite snack", function()
			local w = world()
			local p = w.h:Join()
			local mama = w.Friends:Lead(p)
			local food = Config.favourite(w.Friends:Get(p, mama).line)
			w.Bag:Add(p, "treat", food, 1, "test")
			w.Bag:Add(p, "treat", "cheese", 1, "test")
			expect(w.h:Call(p, "Hold.Treat", { food = "cheese", id = mama }).love).toBe(false)
			expect(w.Friends:Get(p, mama).memories.snack).toBeNil()
			w.h:Advance(2)
			expect(w.h:Call(p, "Hold.Treat", { food = food, id = mama }).love).toBe(true)
			expect(w.Friends:Get(p, mama).memories.snack ~= nil).toBe(true)
			w.h:Advance(2)
			w.h:Reject(p, "Hold.Treat", { food = food, id = mama })
		end)
	end)
end
