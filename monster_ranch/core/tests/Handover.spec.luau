--[[
	A gift and a swap while the server dies (core/server/Handover): after each write of the store and before it, one server or two,
	in every order of coming back, or never. What there is in the world is counted in the store each time.

	Ann (1) has the apple, Bob (2) has the pear; the nut is Ann's and never moves.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local MockAdapters = t.MockAdapters
	local ANN, BOB = 1, 2
	local DAY = 86400

	--[[
		Servers over one store.
		  w.server(later?) -> s       s.join(user) s.leave(player) s.get(user) s.run(seconds)
		  s.at(n, when, fn)           fn at the n-th write counted from now, when = "before" | "after" it is in the store
		  s.die()                     from now on nothing on it goes on
	]]
	local function world()
		local w = { store = {}, now = 1790000000 }
		function w.server()
			local adapters = MockAdapters.new({ startTime = w.now })
			adapters.store = w.store
			local s: any = {
				adapters = adapters,
				dead = false,
				writes = 0,
				keys = {},
				room = true,
				players = {},
				asked = 0,
			}
			local plan: any = nil
			local plain = adapters.DataStore.Update
			local function stop()
				if s.dead then
					coroutine.yield() -- nobody ever wakes it
				end
			end
			adapters.Spawn = function(fn, ...)
				local ok, why = coroutine.resume(coroutine.create(fn), ...)
				if not ok then
					error(why, 0)
				end
			end
			adapters.DataStore.Update = function(self, key, transform)
				stop()
				local wrote = false
				local now = plan
				s.writes += 1
				s.keys[s.writes] = key
				local hit = now and s.writes == now.n
				if hit then
					plan = nil
				end
				if hit and now.when == "before" and now.fn() then
					return false, "the store is down"
				end
				stop()
				local ok, result = plain(self, key, function(old)
					local new = transform(old)
					wrote = new ~= nil
					return new
				end)
				if hit and now.when == "after" and now.fn() then
					return false, "it is in the store, but nobody heard"
				end
				stop()
				return ok, result, wrote
			end
			local kernel = t.Core("server", "Kernel").new({
				adapters = adapters,
				contracts = t.Package("Contracts").new(),
			})
			s.kernel = kernel
			s.kind = {
				leave = function(player, name)
					local things = s.ctx:Section(player).things
					if not things[name] then
						return nil, "not hers"
					end
					local what = { name = name, was = things[name] }
					things[name] = nil
					return what
				end,
				take = function(player, what, from)
					s.asked += 1
					if not s.room then
						return false
					end
					s.ctx:Section(player).things[what.name] = { from = from }
					return "new " .. what.name
				end,
				back = function(player, what)
					s.ctx:Section(player).things[what.name] = what.was
					return true
				end,
			}
			kernel:AddSystem({
				Name = "Shop",
				Profile = {
					Version = 1,
					Default = function()
						return { things = {} }
					end,
				},
				Init = function(ctx)
					s.ctx = ctx
					ctx.Handover:Kind("thing", s.kind)
				end,
			})
			kernel:Start()
			function s.at(n, when, fn)
				plan = { n = s.writes + n, when = when, fn = fn }
			end
			function s.die()
				s.dead = true
			end
			function s.join(user)
				local player = t.TestKernel.fakePlayer(user)
				s.players[user] = player
				adapters.Spawn(adapters._onAdded, player)
				return player
			end
			function s.leave(user)
				adapters.Spawn(adapters._onRemoving, s.players[user])
			end
			function s.run(seconds)
				for _ = 1, seconds do
					adapters.advance(1)
					w.now += 1
					adapters._step()
				end
			end
			function s.begin(what)
				local a, b = s.players[ANN], s.players[BOB]
				s.said = nil
				adapters.Spawn(function()
					if what == "gift" then
						s.said = table.pack(s.ctx.Handover:Give("thing", a, "apple", b))
					else
						s.said = table.pack(s.ctx.Handover:Swap("thing", a, "apple", b, "pear"))
					end
				end)
			end
			return s
		end

		-- Who has it by what is in the store: in her section, or in a row that will be hers. "ann", "bob", "ann bob", ""
		function w.owners(name: string): string
			local list = {}
			for user, who in { "ann", "bob" } do
				local data = w.store["player_" .. user].data
				if data and data.Shop.things[name] then
					table.insert(list, who)
				end
				for id, row in data and data._hand or {} do
					local box = w.store["hand_" .. ANN]
					local yes = row.yes
					if yes == nil then
						yes = box ~= nil and box[id] ~= nil and box[id].yes
					end
					local mine = if yes then row.gets else row.gave
					if mine and mine.name == name then
						table.insert(list, who)
					end
				end
			end
			return table.concat(list, " ")
		end
		function w.all(): string
			return w.owners("apple") .. " / " .. w.owners("pear") .. " / " .. w.owners("nut")
		end
		function w.open(): number
			local n = 0
			for user = ANN, BOB do
				for _ in w.store["player_" .. user].data._hand or {} do
					n += 1
				end
			end
			return n
		end
		return w
	end

	local BEFORE = "ann / bob / ann"
	local AFTER = { gift = "bob / bob / ann", swap = "bob / ann / ann" }

	-- Both here, everything saved.
	local function start(): (any, any)
		local w = world()
		local s = w.server()
		local a, b = s.join(ANN), s.join(BOB)
		s.ctx:Section(a).things = { apple = { from = 0 }, nut = { from = 0 } }
		s.ctx:Section(b).things = { pear = { from = 0 } }
		s.ctx:SaveNow(a)
		s.ctx:SaveNow(b)
		assert(w.all() == BEFORE, "the store is not as it should be")
		return w, s
	end

	local function whole(w: any, what: string, where: string): boolean
		local now = w.all()
		if now ~= BEFORE and now ~= AFTER[what] then
			error(where .. ": " .. now, 0)
		end
		return now == AFTER[what]
	end

	-- How many writes one takes, by a server that lives.
	local function writes(what: string): number
		local _, s = start()
		local before = s.writes
		s.begin(what)
		return s.writes - before
	end

	-- Who comes back, and where: { user, server }
	local RETURNS = {
		{ name = "Ann, then Bob, on one server", back = { { ANN, 1 }, { BOB, 1 } } },
		{ name = "Bob, then Ann, on one server", back = { { BOB, 1 }, { ANN, 1 } } },
		{ name = "Ann, then Bob, on two", back = { { ANN, 1 }, { BOB, 2 } } },
		{ name = "Bob, then Ann, on two", back = { { BOB, 1 }, { ANN, 2 } } },
		{ name = "Ann alone", back = { { ANN, 1 } } },
		{ name = "Bob alone", back = { { BOB, 1 } } },
		{ name = "nobody", back = {} },
	}

	for _, what in { "gift", "swap" } do
		describe("A " .. what, function()
			it("goes through: at once, in the store, with nothing left over", function()
				local w, s = start()
				local before = s.writes
				s.begin(what)
				expect(s.said[1]).toBe("new apple")
				expect(s.said[2]).toBe(if what == "swap" then "new pear" else nil)
				expect(w.all()).toBe(AFTER[what])
				expect(s.ctx:Section(s.players[BOB]).things.apple).toEqual({ from = ANN })
				expect({ w.open(), w.store.hand_1 }).toEqual({ 0, {} })
				expect(table.concat(s.keys, " ", before + 1)).toBe(
					"player_1 player_2 hand_1 player_1 player_2 hand_1"
				)
			end)

			for _, back in RETURNS do
				it("the server dies at every write; back: " .. back.name, function()
					local went, stayed = 0, 0
					for n = 1, writes(what) do
						for _, when in { "before", "after" } do
							local w, s = start()
							s.at(n, when, s.die)
							s.begin(what)
							expect(s.dead).toBe(true)
							local where = string.format("%s write %d", when, n)
							local gone = whole(w, what, where)
							w.now += 3600
							local servers = {}
							for _, one in back.back do
								servers[one[2]] = servers[one[2]] or w.server()
								servers[one[2]].join(one[1])
								whole(w, what, where .. ", somebody back")
							end
							for _, server in servers do
								server.run(130)
							end
							-- What the store said when the server died is what comes of it.
							expect({ where, whole(w, what, where .. ", later") }).toEqual({ where, gone })
							if #back.back == 2 then
								expect({ where, w.open() }).toEqual({ where, 0 })
							end
							if gone then
								went += 1
							else
								stayed += 1
							end
						end
					end
					expect(went > 3 and stayed > 3).toBe(true) -- both ends were seen
				end)
			end

			it("the next server dies as well, at every write of theirs", function()
				for n = 1, writes(what) do
					for m = 1, 14 do
						for _, when in { "before", "after" } do
							local w, s = start()
							s.at(n, "after", s.die)
							s.begin(what)
							local where = string.format("after write %d, then %s write %d", n, when, m)
							local gone = whole(w, what, where)
							w.now += 3600
							local two = w.server()
							two.at(m, when, two.die)
							two.join(BOB)
							two.join(ANN)
							two.run(65)
							expect({ where, whole(w, what, where) }).toEqual({ where, gone })
							w.now += 3600
							local three = w.server()
							three.join(ANN)
							three.join(BOB)
							three.run(100)
							expect({ where, whole(w, what, where), w.open() }).toEqual({ where, gone, 0 })
						end
					end
				end
			end)

			it("the autosave of Bob is first, then the server dies: his row alone is in the store", function()
				local w, s = start()
				s.at(1, "before", function()
					s.kernel:SaveNow(s.players[BOB])
					s.die()
				end)
				s.begin(what)
				expect({ w.open(), w.all() }).toEqual({ 1, BEFORE })
				w.now += 3600
				local two = w.server()
				two.join(BOB)
				two.join(ANN)
				two.run(100)
				expect({ w.open(), w.all() }).toEqual({ 0, BEFORE })
			end)

			it("the store fails at every write, also when it did write", function()
				for n = 1, writes(what) do
					for _, when in { "before", "after" } do
						local w, s = start()
						s.at(n, when, function()
							return true
						end)
						s.begin(what)
						local where = string.format("%s write %d", when, n)
						local moved, why = s.said[1], s.said[if what == "gift" then 2 else 3]
						whole(w, what, where)
						s.run(200)
						local gone = whole(w, what, where .. ", later")
						expect({ where, w.open() }).toEqual({ where, 0 })
						expect({ where, why }).toEqual({
							where,
							if n < 3 then "store" elseif n == 3 then "later" else nil,
						})
						if why ~= "later" then -- what was said is what is
							expect({ where, moved ~= nil }).toEqual({ where, gone })
						end
					end
				end
			end)

			for user, who in { "Ann", "Bob" } do
				it(
					who .. " leaves in the middle and is on another server before the first one goes on",
					function()
						for n = 1, 6 do
							for _, when in { "before", "after" } do
								local w, s = start()
								local two = w.server()
								s.at(n, when, function()
									if s.keys[s.writes] ~= "player_" .. user then -- while hers is written she cannot be let go
										s.leave(user)
										two.join(user)
										two.run(5)
									end
								end)
								s.begin(what)
								local where = string.format("%s write %d", when, n)
								local gone = whole(w, what, where)
								s.run(100)
								two.run(100)
								expect({ where, whole(w, what, where), w.open() }).toEqual({ where, gone, 0 })
								expect({ where, s.said[1] ~= nil }).toEqual({ where, gone })
							end
						end
					end
				)
			end
		end)
	end

	describe("Somebody comes back after four hundred days", function()
		it("and gets what the verdict said, however many handovers went by", function()
			for n = 2, 4 do
				local w, s = start()
				s.at(n, "after", s.die)
				s.begin("swap")
				local gone = whole(w, "swap", "dead")
				w.now += DAY
				local two = w.server()
				two.join(ANN)
				two.run(70)
				w.now += 200 * DAY
				two.adapters.advance(200 * DAY)
				local cat = two.join(3)
				two.ctx.Handover:Give("thing", two.players[ANN], "nut", cat) -- old verdicts of hers are looked through
				w.now += 200 * DAY
				local three = w.server()
				three.join(BOB)
				expect({ n, w.owners("apple") .. " " .. w.owners("pear") }).toEqual({
					n,
					if gone then "bob ann" else "ann bob",
				})
				expect(w.open()).toBe(0)
			end
		end)
	end)

	describe("What cannot be", function()
		it("moves nothing and says why", function()
			local w, s = start()
			local a, b = s.players[ANN], s.players[BOB]
			local Handover = s.ctx.Handover
			local function why(...)
				local got = table.pack(...)
				return got[got.n]
			end
			expect(why(Handover:Give("thing", a, "plum", b))).toBe("not hers")
			expect(why(Handover:Swap("thing", a, "apple", b, "plum"))).toBe("not hers") -- hers had left already
			expect(why(Handover:Give("thing", a, "apple", a))).toBe("away")
			expect(why(Handover:Give("thing", a, "apple", t.TestKernel.fakePlayer(9)))).toBe("away")
			s.ctx:Section(a).things.apple = { from = 0 / 0 }
			expect(why(Handover:Give("thing", a, "apple", b))).toBe("away")
			expect(table.concat(t.warnings, "\n")).toContain(
				"Shop.thing cannot be stored: value.was.from is nan"
			)
			s.ctx:Section(a).things.apple = { from = 0 }
			s.run(100)
			expect({ w.all(), w.open() }).toEqual({ BEFORE, 0 })
			expect(pcall(function()
				Handover:Give("nothing", a, "apple", b)
			end)).toBe(false)
		end)

		it("no room: it waits in her save, also over a rejoin, and comes when there is", function()
			local w, s = start()
			s.room = false
			s.begin("gift")
			expect(s.said[1]).toBe(true)
			expect({ w.all(), w.open() }).toEqual({ AFTER.gift, 1 })
			s.leave(BOB)
			s.join(BOB)
			s.run(130)
			expect({ w.all(), w.open() }).toEqual({ AFTER.gift, 1 })
			s.room = true
			s.run(61)
			expect({ w.all(), w.open(), w.store.hand_1 }).toEqual({ AFTER.gift, 0, {} })
			expect(s.ctx:Section(s.players[BOB]).things.apple).toEqual({ from = ANN })
		end)

		it("not more than MOST wait", function()
			local _, s = start()
			local most = t.Core("server", "Handover").MOST
			s.room = false
			local a, b = s.players[ANN], s.players[BOB]
			for n = 1, most + 1 do
				s.ctx:Section(a).things["t" .. n] = { from = 0 }
				local got, why = s.ctx.Handover:Give("thing", a, "t" .. n, b)
				expect({ n, got, why }).toEqual({
					n,
					if n > most then nil else true,
					if n > most then "busy" else nil,
				})
			end
			expect(s.ctx:Section(a).things["t" .. most + 1] ~= nil).toBe(true)
		end)

		it(
			"a take that throws half way is laid aside, asked once, and once more when it is mended",
			function()
				local w, s = start()
				local take = s.kind.take
				s.kind.take = function(...)
					take(...)
					error("and then it stumbled")
				end
				s.begin("gift")
				s.run(130)
				s.leave(BOB)
				s.join(BOB)
				s.run(130)
				expect(s.asked).toBe(1)
				expect(w.open()).toBe(1)
				local said = 0
				for _, one in t.warnings do
					said += if string.find(one, "laid aside", 1, true) then 1 else 0
				end
				expect(said).toBe(1)
				s.kind.take, s.kind.version = take, 2
				s.run(61)
				expect({ s.asked, w.open() }).toEqual({ 2, 0 })
			end
		)

		it("a system that is switched off leaves its rows where they are", function()
			local w, s = start()
			s.room = false
			s.begin("gift")
			s.leave(BOB)
			local two = w.server()
			two.kernel.Handover._kinds = {}
			two.join(BOB)
			two.run(130)
			two.leave(BOB)
			expect({ w.all(), w.open() }).toEqual({ AFTER.gift, 1 })
			w.server().join(BOB)
			expect({ w.all(), w.open() }).toEqual({ AFTER.gift, 0 })
		end)
	end)
end
