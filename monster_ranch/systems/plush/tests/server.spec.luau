-- The server of the cords with the real ledger of lights: who may pull what, and what comes of it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Pull = t.Shared("Plush", "Config"), t.Shared("Plush", "Pull")
	local Wash = t.Shared("Plush", "Wash")

	local function world()
		local where, taken, out, puts, lent, behind = {}, {}, {}, {}, {}, {}
		local Mount = {
			Where = function(_, p)
				return where[behind[p] or p]
			end,
			Lead = function(_, p)
				return "m_" .. p.UserId .. "_1"
			end,
			Behind = function(_, p)
				return behind[p]
			end,
			Busy = function(_, p)
				return taken[p]
			end,
			Take = function(_, p, why)
				if taken[p] then
					return false
				end
				taken[p] = why
				return true
			end,
			Give = function(_, p, why)
				if taken[p] == why then
					taken[p] = nil
				end
			end,
			Stuff = function()
				return "jelly"
			end,
			Lend = function(_, p, move)
				lent[p] = move.studs
			end,
			Put = function(_, p, x, y, z, why)
				where[p], behind[p] = { x = x, y = y, z = z, r = 0, land = "plush" }, nil
				table.insert(puts, { why = why, x = x, y = y, z = z })
			end,
		}
		local wild = { rests = {}, given = {}, families = {}, hour = 8 }
		local h = t.TestKernel.new({
			systems = { "bag", "big", "plush" },
			stubs = {
				Mount = Mount,
				Wild = {
					RegisterWay = function(_, _, fn)
						wild.look = fn
					end,
					Spawn = function(_, one)
						wild.one = one
						return "w_1"
					end,
					Get = function(_, key)
						return if key == "w_1" then wild.one else nil
					end,
					Remove = function()
						wild.one = nil
					end,
					Tell = function() end,
					Face = function() end,
					Ready = function(_, p)
						return not wild.rests[p]
					end,
					Rest = function(_, p)
						wild.rests[p] = true
					end,
					Give = function(_, p, way, who, size)
						table.insert(wild.given, { p = p, way = way, line = who.line, size = size })
					end,
				},
				Friends = {
					Families = function(_, p)
						return wild.families[p] or 0
					end,
					Out = function(_, p)
						return out[p] or {}
					end,
				},
				Land = {
					Hour = function()
						return wild.hour
					end,
					Floor = function()
						return 24
					end,
					Height = function()
						return 24
					end,
					RegisterTop = function() end,
					-- One tree as high as a horse, in the middle of the land.
					Rows = function()
						return { { x = Config.LAND.x, z = Config.LAND.z, wide = 8, tall = 12 } }
					end,
					Place = function(_, row)
						return { Position = { X = row.x, Y = 24, Z = row.z } }
					end,
				},
			},
		})
		local Big = h:System("Big")
		Big:RegisterKind("m", {
			Look = function(key)
				local user = string.match(key, "^m_(%d+)_")
				return { natural = 0, cap = 3, owner = tonumber(user), purse = "hand", may = true }
			end,
		})
		local w: any = {
			h = h,
			Big = Big,
			where = where,
			taken = taken,
			out = out,
			puts = puts,
			lent = lent,
			behind = behind,
			wild = wild,
		}
		local walkers, watcher = {}, nil
		function w.put(p, x, z, y)
			local wx, wz = Config.at(x, z)
			where[p] = { x = wx, y = y or 24, z = wz, r = 0, land = "plush" }
		end
		function w.join(size)
			local p = h:Join()
			watcher = watcher or p
			for _, why in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				Big:Grant(p, why)
			end
			w.put(p, 0, 0)
			w.size(p, size)
			return p
		end
		function w.size(p, size)
			expect((Big:SetSize(p, "m_" .. p.UserId .. "_1", size))).toBe(true)
		end
		function w.cord(id)
			return h:System("Plush"):Out(id)
		end
		function w.stand(p, id)
			local row = Config.ById[id]
			w.put(p, row.x, row.z, 24 + (row.up or 0))
		end
		-- Grabs it and from then on walks away from it as far as it lets her.
		function w.pull(p, id, seconds)
			w.stand(p, id)
			local answer = h:Call(p, "Plush.Grab", { cord = id })
			walkers[p] = if answer.slips then nil else id
			w.go(seconds or 0)
			return answer
		end
		function w.go(seconds)
			for _ = 1, math.floor(seconds / 0.1 + 0.5) do
				for p, id in walkers do
					local row, size = Config.ById[id], Big:Size("m_" .. p.UserId .. "_1")
					local state = Pull.new(row)
					state.out = w.cord(id)
					local x, z, far = Pull.leash(state, Config.WIDE[size + 1])
					local dir = row.dir or { 0, 1 }
					w.put(p, x + dir[1] * far, z + dir[2] * far, 24 + (row.up or 0))
				end
				h:Advance(0.1)
			end
		end
		function w.stop(p)
			walkers[p] = nil
		end
		function w.global()
			return h:Client(watcher).global.Plush
		end
		return w
	end

	describe("Plush, server", function()
		it(
			"carries a kitten off that sits still, into the nest, and gives the little one after five wishes",
			function()
				local w = world()
				local M = Config.MOTHER
				local p, big, new = w.join(0), w.join(1), w.join(0)
				w.wild.families[p], w.wild.families[big] = 30, 30
				w.go(0.5)
				w.wild.hour = 12
				w.wild.look()
				expect(w.wild.one).toBe(nil)
				w.wild.hour = 8
				w.wild.look()
				expect(w.wild.one.line).toBe("pengling")
				local carried
				w.h.kernel.Bus:Subscribe("Plush.Carried", function(_, news)
					carried = news.by
				end)
				-- A horse is not hers, and somebody with few friends is not yet.
				w.put(big, M.road[1][1] + 10, M.road[1][2])
				w.put(new, M.road[1][1] - 10, M.road[1][2])
				w.go(4)
				expect(w.taken[big]).toBe(nil)
				expect(w.taken[new]).toBe(nil)
				w.put(p, M.road[1][1], M.road[1][2] + 10)
				w.go(3.5)
				expect(w.taken[p]).toBe("nest")
				expect(w.global().mother.who).toEqual({ p.UserId })
				expect(w.wild.one).toBe(nil)
				w.go(M.walk + M.leap)
				expect(w.taken[p]).toBe(nil)
				local up = w.puts[#w.puts]
				expect(up.y).toBe(24 + M.nest.up)
				local function wish()
					local nest = w.h:Session(p, "Plush").nest
					return nest and nest.wish
				end
				expect(wish()).toBe("eat")
				w.h:Call(p, "Plush.Tend")
				w.go(0.5)
				expect(wish()).toBe("wash")
				w.go(3)
				expect(wish()).toBe("big")
				w.size(p, 1) -- not that
				w.go(0.5)
				expect(wish()).toBe("big")
				w.size(p, 2)
				w.go(0.5)
				expect(wish()).toBe("small")
				w.size(p, 0)
				w.go(0.5)
				expect(wish()).toBe("sleep")
				w.go(3.5)
				expect(wish()).toBe(false)
				expect(w.wild.given).toEqual({ { p = p, way = "carriedOff", line = "pengling", size = 0 } })
				expect(carried).toBe("mother")
				w.go(0.5)
				expect(w.global().mother).toBe(false)
				expect(w.wild.rests[p]).toBe(true)
			end
		)

		it("lets go whoever jumps out of the nest, and takes nothing for it", function()
			local w = world()
			local M = Config.MOTHER
			local p = w.join(0)
			w.wild.families[p] = 30
			w.go(0.5)
			w.wild.look()
			w.put(p, M.road[1][1], M.road[1][2])
			w.go(3.5 + M.walk + M.leap)
			expect(w.h:Session(p, "Plush").nest.wish).toBe("eat")
			w.put(p, 0, 0)
			w.go(1)
			expect(w.h:Session(p, "Plush").nest).toBe(false)
			expect(w.global().mother).toBe(false)
			expect(#w.wild.given).toBe(0)
			expect(w.wild.rests[p]).toBe(nil)
			w.h:Reject(p, "Plush.Tend", {})
		end)

		it("lets a hill open the zip and a house half of it; from afar nobody", function()
			local w = world()
			local p = w.join(3)
			w.put(p, 300, 300)
			w.h:Reject(p, "Plush.Grab", { cord = "zip" })
			w.go(1)
			w.pull(p, "zip", 3)
			expect(w.cord("zip") >= 0.99).toBe(true)
			local q = world()
			local small = q.join(2)
			q.pull(small, "zip", 3)
			expect(math.abs(q.cord("zip") - 0.5) < 0.01).toBe(true)
			-- And alone, without a friend: lets go, turns small, walks in.
			q.stop(small)
			q.h:Call(small, "Plush.Let", {})
			q.size(small, 0)
			q.go(6)
			q.put(small, Config.ById.zip.x - 20, Config.ById.zip.z)
			q.go(1)
			expect(q.h:Session(small, "Plush").lining).toBe(true)
		end)

		it("shows a cord only while something is with it", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 3)
			expect(w.global().cords.line_spools.by["u" .. p.UserId]).toBe(true)
			w.stop(p)
			w.h:Call(p, "Plush.Let", {})
			w.go(1)
			expect(w.global().cords.line_spools).toBe(nil)
		end)

		it("takes the cord away from whoever rides off or is taken", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 1)
			w.stop(p)
			w.put(p, 300, 0)
			w.go(0.3)
			expect(w.h:Session(p, "Plush").cord).toBe(false)
		end)

		it(
			"seeks when somebody pulls her whisker: found on the meadow, not beside a tree, and each is paid once",
			function()
				local w = world()
				local plain, clever, sought = w.join(1), w.join(1), {}
				w.h.kernel.Bus:Subscribe("Plush.Sought", function(player, news)
					sought[player] = news
				end)
				local Bag = w.h:System("Bag")
				for round = 1, 2 do
					w.pull(plain, "whisker", 3)
					expect(w.global().seek ~= false).toBe(true)
					w.stop(plain)
					w.h:Call(plain, "Plush.Let", {})
					-- One runs about in the open, the other stands beside the tree and changes the side now and then.
					local side = 8
					for i = 1, 1100 do
						w.put(plain, 200 + i % 40, 60)
						if i % 300 == 0 then
							side = -side
						end
						w.put(clever, side, 0)
						w.go(0.1)
					end
					expect(sought[plain].found).toBe(true)
					expect(sought[clever].found).toBe(false)
					expect(w.global().seek).toBe(false)
					if round == 1 then
						expect(sought[clever].stars).toBe(Config.SEEK.stars.small)
						expect(sought[plain].stars < Config.SEEK.stars.small).toBe(true)
					else
						expect(sought[clever].stars).toBe(0)
					end
					w.go(Config.SEEK.rest + 1)
				end
				expect(Bag:Count(clever, "star")).toBe(Config.SEEK.stars.small)
			end
		)

		it("finds whoever never moves from his tree: he has to laugh twice", function()
			local w = world()
			local p, laughed = w.join(1), nil
			w.pull(p, "whisker", 3)
			w.stop(p)
			w.h:Call(p, "Plush.Let", {})
			w.h.kernel.Bus:Subscribe("Plush.Sought", function(_, news)
				laughed = news
			end)
			for _ = 1, 1100 do
				w.put(p, 8, 0)
				w.go(0.1)
			end
			expect(laughed.found).toBe(true)
		end)

		it("kicks whoever rubs the toe and puts her down where her size lands", function()
			for size, spot in { [0] = Config.TOE.kicks[1], [1] = Config.TOE.kicks[2] } do
				local w = world()
				local p = w.join(size)
				local flew = false
				for i = 1, 60 do
					if w.taken[p] == "kick" then
						flew = true
					elseif not flew then
						w.put(p, Config.TOE.x + (i % 2) * 4, Config.TOE.z)
					end
					w.go(0.1)
				end
				expect(flew).toBe(true)
				w.go(2)
				local x, z = Config.at(spot.x, spot.z)
				expect(w.where[p].x == x and w.where[p].z == z and w.taken[p] == nil).toBe(true)
			end
		end)

		it("does not kick whoever stands still under it", function()
			local w = world()
			local p = w.join(1)
			w.put(p, Config.TOE.x, Config.TOE.z)
			w.go(8)
			expect(#w.puts).toBe(0)
		end)

		it("washes: a horse opens, goes in, holds on, and flies out at the back wet", function()
			local w, held = world(), 0
			local p = w.join(1)
			w.pull(p, "washer", 2)
			expect(w.global().wash ~= false).toBe(true)
			w.stop(p)
			w.h:Call(p, "Plush.Let", {})
			w.put(p, Config.WASH.mouth.x, Config.WASH.mouth.z)
			w.go(0.3)
			expect(w.taken[p]).toBe("wash")
			expect(w.puts[1].y).toBe(0)
			for _ = 1, (Config.WASH.door + 7 * Config.WASH.round + 0.5) * 10 do
				w.go(0.1)
				local wash = w.global().wash
				if wash then
					local _, _, share = Wash.phase({ shuts = wash.shuts }, w.h.adapters.Clock.Unix())
					if share > 0.65 and share < 0.75 then
						held = math.max(held, w.h:Call(p, "Plush.Hold", {}).held)
					end
				end
			end
			expect(held).toBe(7)
			expect(w.taken[p]).toBe(nil)
			expect(w.global().wash).toBe(false)
			local x, z = Config.at(Config.WASH.out.x, Config.WASH.out.z)
			expect(w.where[p].x == x and w.where[p].z == z).toBe(true)
		end)

		it(
			"lets the sheep win against a horse, and a duck go along until its string is pulled again",
			function()
				local w = world()
				local p, over = w.join(1), nil
				w.h.kernel.Bus:Subscribe("Plush.Tug", function(_, news)
					over = news.won
				end)
				w.put(p, Config.TUG.x, Config.TUG.z)
				w.h:Call(p, "Plush.Grab", { cord = "tug" })
				w.h:Call(p, "Plush.Lean", { walk = true })
				w.go(15)
				expect(over).toBe(false)
				w.pull(p, "duck_1", 2)
				expect(w.h:System("Plush"):Follows(p)).toBe("duck_1")
				w.stop(p)
				w.go(2)
				w.pull(p, "duck_1", 2)
				expect(w.h:System("Plush"):Follows(p)).toBe(false)
			end
		)

		it(
			"drops a kitten through the open zip; pockets pay once a day, the knot lets her out at the chin",
			function()
				local w = world()
				local Lining = t.Shared("Plush", "Lining")
				local Bag = w.h:System("Bag")
				local big, p = w.join(3), w.join(0)
				local L = Config.LINING
				-- shut, nobody falls in
				w.put(p, -150, -9)
				w.go(1)
				expect(w.h:Session(p, "Plush").lining).toBe(false)
				w.pull(big, "zip", 3)
				w.go(0.5)
				expect(w.h:Session(p, "Plush").lining).toBe(true)
				expect(w.where[p].y < L.y + L.high).toBe(true)
				w.go(1.5)
				local function pull(id)
					local row = Config.ById[id]
					w.put(p, row.x, row.z, L.y + row.up)
					w.h:Call(p, "Plush.Grab", { cord = id })
					for _ = 1, 25 do
						local state = Pull.new(row)
						state.out = w.cord(id)
						local x, z, far = Pull.leash(state, Config.WIDE[1])
						w.put(p, x, z - (if row.z > 0 then 1 else -1) * far, L.y)
						w.go(0.1)
					end
					w.h:Call(p, "Plush.Let", {})
					w.go(0.5)
				end
				pull("pocket_1")
				expect(Bag:Count(p, "star")).toBe(L.stars.pocket)
				w.put(p, -200, 0, L.y)
				w.go(31) -- it closes again
				pull("pocket_1")
				expect(Bag:Count(p, "star")).toBe(L.stars.pocket)
				-- at the wall of the chin with the knot still tied: nothing
				w.put(p, L.west + 3, 0, L.y)
				w.go(0.5)
				expect(w.h:Session(p, "Plush").lining).toBe(true)
				local order = Lining.order(w.global().knot.seed)
				pull("knot_" .. order[1])
				expect(w.global().knot.loose).toBe(1)
				pull("knot_" .. order[3])
				expect(w.global().knot.loose).toBe(0)
				for i = 1, 3 do
					pull("knot_" .. order[i])
				end
				expect(w.global().knot.loose).toBe(3)
				w.put(p, L.west + 3, 0, L.y)
				w.go(0.3)
				expect(w.h:Session(p, "Plush").lining).toBe(false)
				expect(w.where[p].y).toBe(24)
				expect(Bag:Count(p, "star")).toBe(L.stars.pocket + L.stars.through)
				expect(w.global().knot.loose).toBe(0)
			end
		)

		it(
			"does not let anybody down there take a cord of the meadow, and whoever grows bursts out",
			function()
				local w = world()
				local big, p = w.join(3), w.join(0)
				w.put(p, -150, -9)
				w.pull(big, "zip", 3)
				w.go(2)
				expect(w.h:Session(p, "Plush").lining).toBe(true)
				w.put(p, Config.ById.duck_3.x, Config.ById.duck_3.z, Config.LINING.y)
				w.h:Reject(p, "Plush.Grab", { cord = "duck_3" })
				w.size(p, 2)
				w.go(0.3)
				expect(w.h:Session(p, "Plush").lining).toBe(false)
				expect(w.where[p].y).toBe(24)
			end
		)

		it(
			"takes along who sits behind her, and lets go of whoever is called home from down there",
			function()
				local w = world()
				local big, p, guest = w.join(3), w.join(0), w.join(0)
				w.put(p, -150, -9)
				w.behind[guest] = p
				w.pull(big, "zip", 3)
				w.go(1)
				expect(w.h:Session(p, "Plush").lining).toBe(true)
				expect(w.h:Session(guest, "Plush").lining).toBe(true)
				expect(w.behind[guest]).toBe(nil)
				w.where[p] = { x = 0, y = 24, z = 0, r = 0, land = "toon" }
				w.go(0.3)
				expect(w.h:Session(p, "Plush").lining).toBe(false)
				expect(w.h:Session(guest, "Plush").lining).toBe(true)
			end
		)

		it(
			"the bear hugs whoever sits still before him and puts her on his head; whoever rides past not",
			function()
				local w = world()
				local p, by = w.join(1), nil
				w.h.kernel.Bus:Subscribe("Plush.Carried", function(_, news)
					by = news.by
				end)
				for i = 1, 30 do
					w.put(p, Config.HUG.x + i % 2 * 5, Config.HUG.z)
					w.go(0.1)
				end
				expect(w.taken[p]).toBe(nil)
				w.put(p, Config.HUG.x, Config.HUG.z)
				w.go(2.5)
				expect(w.taken[p]).toBe("hug")
				w.go(Config.HUG.seconds)
				expect(w.taken[p]).toBe(nil)
				expect(by).toBe("bear")
				expect(w.where[p].y).toBe(24 + Config.HUG.up)
			end
		)

		it("whoever sits still on top of the three friends goes up and down on the needle", function()
			local w = world()
			local p, by = w.join(0), nil
			w.h.kernel.Bus:Subscribe("Plush.Carried", function(_, news)
				by = news.by
			end)
			local N = Config.NEEDLE
			w.put(p, N.x + 10, N.z, 24 + 200) -- on the chick, not on the cushion
			w.go(2)
			expect(w.taken[p]).toBe(nil)
			w.put(p, N.x + 10, N.z, 24 + 368)
			w.go(2)
			expect(w.taken[p]).toBe("needle")
			w.go(N.seconds)
			expect(w.taken[p]).toBe(nil)
			expect(by).toBe("needle")
			expect(w.where[p].y).toBe(24 + N.up)
		end)

		it("the game is over: whoever steps on the quilt is pulled up and sledges down to Toon", function()
			local w = world()
			local Slope, SLOPE = t.Shared("Plush", "Slope"), Config.SLOPE
			local kitten, house, hill, below = w.join(0), w.join(2), w.join(3), w.join(1)
			w.go(0.3)
			local clock = w.h.adapters.Clock
			t.Content("Wonders").Force("plush", clock.Unix() - Config.SEEK.rounds.week[1] - SLOPE.rises - 1)
			local x = 200
			local up = Slope.line(x)
			w.put(kitten, x, 20, up)
			w.put(house, x, -20, up)
			w.put(hill, x, 0, up)
			w.put(below, x, 0, 24)
			w.go(1)
			expect(w.taken[kitten]).toBe("sledge")
			expect(w.taken[house]).toBe("sledge")
			expect(w.taken[hill]).toBe(nil)
			expect(w.taken[below]).toBe(nil) -- she rides through under it
			local runs = w.global().sledges
			local run = runs["u" .. kitten.UserId]
			expect(run.size == 0 and run.lane ~= runs["u" .. house.UserId].lane).toBe(true)
			-- A finger just before the second seam, and one that is nowhere.
			local pulled, all = Slope.long(run)
			local at = run.began + pulled + SLOPE.sits + Slope.crest(0, 2) - 0.15
			w.go(at - clock.Unix() + 0.1)
			local answer = w.h:Call(kitten, "Plush.Hold", { at = at })
			expect(answer.good == true and answer.held == 1).toBe(true)
			local news
			w.h.kernel.Bus:Subscribe("Plush.Sledged", function(p, one)
				news = if p == kitten then one else news
			end)
			w.go(run.began + all - clock.Unix() + 0.3)
			t.Content("Wonders").Force(nil)
			expect(w.taken[kitten]).toBe(nil)
			expect(news).toEqual({ size = 0, hops = 1 })
			local toon = Config.at(SLOPE.foot.x, 0)
			expect(w.where[kitten].x > toon).toBe(true)
			expect(w.global().sledges["u" .. kitten.UserId]).toBe(nil)
		end)

		it("the toes are ticklish: whoever has climbed up her sole is kicked in half the time", function()
			local w = world()
			local p = w.join(0)
			local function rubs(x, up)
				w.go(Config.HUG.rest)
				for i = 1, 60 do
					w.put(p, x, Config.TOE.z, 24 + up + i % 4 * 3)
					w.go(0.1)
					if w.taken[p] then
						return i / 10
					end
				end
				return nil
			end
			local down = rubs(Config.TOE.x, 0)
			w.go(6)
			local up = rubs(Config.TOE.under.x, 70)
			expect(down ~= nil and up ~= nil and up < down * 0.75).toBe(true)
			w.go(6)
			expect(rubs(Config.TOE.under.x, 30)).toBe(nil) -- half way up nothing tickles yet
		end)

		it("lets another way under the quilt, but no house and nobody who is busy", function()
			local w = world()
			local p, q = w.join(1), w.join(2)
			w.go(0.2)
			local Plush = w.h:System("Plush")
			expect(Plush:Under(q)).toBe(false)
			w.taken[p] = "seat"
			expect(Plush:Under(p)).toBe(false)
			w.taken[p] = nil
			expect(Plush:Under(p)).toBe(true)
			expect(w.h:Session(p, "Plush").lining).toBe(true)
			expect(Plush:Under(p)).toBe(false)
		end)

		it("the mobile takes along whoever hangs on it while it turns, and only then", function()
			local w = world()
			local p, q = w.join(1), w.join(0)
			w.put(q, Config.LIFT.x + 6, Config.LIFT.z)
			w.go(1)
			expect(w.taken[q]).toBe(nil)
			w.pull(p, "mobile", 3)
			expect(w.taken[q]).toBe("lift")
			w.go(Config.LIFT.seconds + 0.5)
			expect(w.where[q].y).toBe(24 + Config.LIFT.up)
		end)

		it("believes whoever is shaken off the sheep", function()
			local w = world()
			local p = w.join(1)
			for _ = 1, 250 do
				w.put(p, Config.SHEEP.x + 40, Config.SHEEP.z, 24 + 160)
				w.go(0.1)
			end
			expect(w.lent[p]).toBe(90)
		end)

		it("lets go of whoever turns small on a taut cord that springs", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 3)
			w.stop(p)
			w.size(p, 0)
			expect(w.h:Session(p, "Plush").cord).toBe(false)
			-- Riding has to believe that she flies.
			expect(w.lent[p] >= Config.FLING.most * Config.FLING.along).toBe(true)
		end)

		it("costs nothing while nobody is in the land, and little with twenty", function()
			local w = world()
			local all = {}
			for i = 1, 20 do
				all[i] = w.join(1)
				w.pull(all[i], Config.Cords[i % 8 + 4].id, 0)
			end
			local start = os.clock()
			w.go(5)
			expect((os.clock() - start) / 50 < 0.02).toBe(true)
		end)
	end)
end
