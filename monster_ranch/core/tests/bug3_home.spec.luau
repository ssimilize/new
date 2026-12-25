-- Faults of the server of systems/home that somebody else has found by reading (previews/reports/bugs_server_home.md, 25 Dec). Each case
-- says what should be true, so it is red until the fault is mended; the ones called "control" are green and show that the case itself is
-- sound. It lies here because home was held by another session; whoever mends it may move it to systems/home/tests.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Shared("Home", "Config"), t.Shared("Home", "Rules")

	local function boot(more: any?)
		local at, state = {}, { families = {} }
		local stubs = {
			Land = {
				Height = function()
					return 0
				end,
			},
			Mount = {
				Where = function(_, p)
					return at[p.UserId]
				end,
				Near = function(_, p, x, z, reach)
					local one = at[p.UserId]
					return one ~= nil and (one.x - x) ^ 2 + (one.z - z) ^ 2 < reach * reach
				end,
				Busy = function()
					return nil
				end,
				Fresh = function()
					return true
				end,
				Put = function(_, p, x, y, z)
					at[p.UserId] = { x = x, y = y, z = z }
				end,
			},
			Story = {
				Did = function(_, _, step)
					return step == "mama"
				end,
			},
			Friends = {
				Families = function(_, p)
					return state.families[p.UserId] or 12
				end,
				List = function()
					return { "m1", "m2", "m3", "m4" }
				end,
				Team = function()
					return { "m1" }
				end,
				Get = function()
					return { line = "budling", stuff = "ink", coat = false, hat = false }
				end,
				Key = function(_, p, id)
					return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
				end,
				Join = function()
					state.joined = (state.joined or 0) + 1
					return "m9"
				end,
			},
		}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = stubs,
			startTime = more and more.startTime,
		})
		local Home = h:System("Home")
		local function go(p, owner, x, z)
			local X, Z = Home:Spot(owner, x, z)
			at[p.UserId] = { x = X, y = 0, z = Z }
		end
		return h, go, state, at
	end

	local function count(list: any): number
		return Rules.count(list)
	end

	describe("Home, faults of the server", function()
		-- Init asks for Hills, and Hills begins after Home (it needs Nests, Nests needs Home): the answer is always nil.
		it("1: in the real game the second step waits until she has been under a Hill", function()
			local h = t.TestKernel.new({
				systems = {
					"big",
					"land",
					"mount",
					"friends",
					"hold",
					"bag",
					"story",
					"nests",
					"home",
					"hills",
				},
			})
			local p = h:Join()
			h:Advance(1.1)
			expect(h:Section(p, "Home").down).toBe(false)
			expect(h:Session(p, "Home").held).toBe("First look under a Hill.")
		end)

		-- Placing notes the giver as if she had just put it down herself (put, `by`), also when the owner unpacks it.
		it("2: a present of last week stays when she unpacks it and then ends the invitation", function()
			local h, go = boot()
			local a, b = h:Join(), h:Join()
			local Bag = h:System("Bag")
			go(a, a, 0, 0)
			go(b, a, 0, 20)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			Bag:Add(b, "thing", "toon/sheep", 1, "test")
			local house = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			h:Call(b, "Home.Place", { recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = house, at = "top" })
			h:Advance(7 * 86400)
			local case = h:Call(a, "Home.Away", { slot = house }).case
			h:Advance(1)
			h:Call(a, "Home.Place", { recipe = "toon/cottage", case = case, x = -10, z = -8, turn = 0 })
			h:Advance(1)
			h:Call(a, "Home.Invite", { user = b.UserId, on = false })
			expect({
				stands = (h:System("Home"):Find(a, "toon/sheep")) ~= nil,
				back = Bag:Count(b, "thing", "toon/sheep"),
			}).toEqual({ stands = true, back = 0 })
		end)

		it("3: a visitor that likes it here for the third time does not take its present along", function()
			local h = boot()
			local p = h:Join()
			local save, Bag = h:Section(p, "Home"), h:System("Bag")
			save.guests = {
				g1 = {
					line = "budling",
					stuff = "ink",
					slot = "p1",
					body = 0,
					gift = { kind = "stuff", id = "ink", n = 12 },
				},
			}
			save.likes = { budling = Config.GUESTS.stay - 1 }
			h:System("Home"):Like(p, "g1") -- a party is over, or its wish came true
			local waits = save.guests.g1 ~= nil and save.guests.g1.gift ~= false
			expect(waits or Bag:Count(p, "stuff", "ink") == 12).toBe(true)
		end)

		-- Who arrives is not ready while Home still asks Roblox who her friends are (greets), but her site is told already. The neighbour
		-- asks in that moment and hears "nothing stands there"; his phone takes the rev of the list for it (client init, ask: `else number`).
		it("4: a neighbour who asks while she is still coming in sees her ranch afterwards", function()
			local h = boot()
			local first = h:Join()
			for _ = 1, 4 do
				h:Join()
			end
			local sites, user = h.kernel.State:GlobalRoot("Home").sites, 777
			local function row(): (any, string?)
				for id, one in sites do
					if one and one.user == user then
						return one, id
					end
				end
				return nil, nil
			end
			h.adapters.Players.IsFriendsWith = function()
				if row() then
					coroutine.yield() -- Roblox takes its time
					return false
				end
				return true -- the first one asked is a friend: she lives beside her
			end
			local b
			local thread = coroutine.create(function()
				b = h:Join(user)
			end)
			assert(coroutine.resume(thread))
			expect(b).toBeNil() -- still coming in
			local one, site = row()
			local news = h:Call(first, "Home.Look", { site = site, rev = 0 })
			local known = if news.rev > 0 then news.rev else (one :: any).rev
			local seen = #news.pieces
			while coroutine.status(thread) ~= "dead" do
				assert(coroutine.resume(thread))
			end
			h:Advance(30)
			local now = h:Client(first).global.Home.sites[site].rev
			if now ~= known then
				seen = #h:Call(first, "Home.Look", { site = site, rev = known }).pieces
			end
			expect(seen).toBe(count(h:Section(b, "Home").pieces))
		end)

		it("5: a second one that was asked for again, because the answer got lost, is paid once", function()
			local h, go = boot()
			local a = h:Join()
			local Bag = h:System("Bag")
			go(a, a, 0, 0)
			Bag:Add(a, "star", "all", 100, "test")
			Bag:Add(a, "stuff", "ink", 10, "test")
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			local slot = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			local ask = { slot = slot, user = a.UserId, ask = 1 } -- the same table: that is how Build:_ask sends it up to three times
			local had = Bag:Count(a, "star", "all") -- the cottage has paid Config.KIND, the first of its kind
			h:Call(a, "Home.Copy", ask)
			h:Advance(5)
			h:Call(a, "Home.Copy", ask)
			expect(Bag:Count(a, "star", "all")).toBe(had - Config.COPY.stars)
		end)

		it("6: a flower that opens while its seed is being resized is as large as Big says", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local Big, Home = h:System("Big"), h:System("Home")
			h:System("Bag"):Add(a, "thing", Config.SEED.id, 1, "test")
			local slot = h:Call(a, "Home.Place", { recipe = Config.SEED.id, x = 10, z = 8, turn = 0 }).slot
			local key = Rules.key(a.UserId, slot)
			h:Call(a, "Big.Size", { key = key, size = 2 })
			local piece = Home:Pieces(a)[slot]
			h:Advance(41)
			piece.glow = Config.SEED.hours - 0.001 -- full before the next look at the seeds, every twenty seconds
			h:Advance(5)
			h:Call(a, "Big.Size", { key = key, size = 0 })
			expect(piece.recipe).toBe("home_bloom_toon")
			expect(piece.size).toBe(Big:Size(key))
		end)

		it(
			"7: who helps at five past five with what they did in the night still finds something the next time",
			function()
				local five = 20500 * 86400 + 5 * 3600
				local h, go = boot({ startTime = five - 4000 })
				local a = h:Join()
				go(a, a, 0, 0)
				a = h:Rejoin(a, 3600) -- twenty past four hundred seconds before the day changes
				h:Advance(4)
				local function pranks(): any
					return h:Session(a, "Home").pranks or {}
				end
				expect(#pranks()).toBe(2)
				h:Advance(600) -- five o'clock is over
				for n, one in pranks() do
					go(a, a, one.x, one.z)
					h:Call(a, "Home.Prank", { n = n })
					h:Advance(1)
				end
				a = h:Rejoin(a, 4 * 3600) -- the same day, for the first time after the night
				h:Advance(4)
				expect(#pranks()).toBe(2)
			end
		)

		it("7 control: who does not help them finds something the next time", function()
			local h, go = boot({ startTime = 20500 * 86400 + 5 * 3600 - 4000 })
			local a = h:Join()
			go(a, a, 0, 0)
			a = h:Rejoin(a, 3600)
			h:Advance(604)
			a = h:Rejoin(a, 4 * 3600)
			h:Advance(4)
			expect(#h:Session(a, "Home").pranks).toBe(2)
		end)

		it("8: a gate for friends opens for who became one while both are here", function()
			local h, _, _, at = boot()
			local a, b = h:Join(), h:Join()
			h:Call(a, "Home.Gate", { who = "friends" })
			at[b.UserId] = { x = 0, y = 0, z = 0 }
			local site = h:System("Home"):Site(a).id
			expect(h:Reject(b, "Home.Visit", { site = site })).toBe("The gate is shut just now.")
			h.adapters.friends[a.UserId], h.adapters.friends[b.UserId] =
				{ [b.UserId] = true }, { [a.UserId] = true }
			h:Advance(3600)
			expect(h:Invoke(b, "Home.Visit", { site = site }).ok).toBe(true)
		end)

		it("9: what stands in a house keeps its size when the house is small as she leaves", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local Bag, Big = h:System("Bag"), h:System("Big")
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			Bag:Add(a, "thing", "toon/sheep", 1, "test")
			local house = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			h:Call(a, "Big.Size", { key = Rules.key(a.UserId, house), size = 2 })
			local sheep = h:Call(
				a,
				"Home.Place",
				{ recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = house, at = "heart", n = 1 }
			).slot
			h:Advance(1)
			h:Call(a, "Big.Size", { key = Rules.key(a.UserId, sheep), size = 1 })
			h:Advance(1)
			h:Call(a, "Big.Size", { key = Rules.key(a.UserId, house), size = 0 })
			expect(Big:Size(Rules.key(a.UserId, sheep))).toBe(1) -- as long as she is here it stays
			a = h:Rejoin(a, 3600)
			expect(h:Section(a, "Home").pieces[sheep].size).toBe(1)
		end)

		it("10: a hill that is full takes nothing more, also not from a workplace or a champion", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local Home, save = h:System("Home"), h:Section(a, "Home")
			local most = Config.STEPS[1].pieces
			for _ = count(save.pieces) + 1, most + 5 do
				Home:Add(a, "toon/sheep", 0, -20)
			end
			expect(count(save.pieces)).toBe(most)
		end)

		it("11: taking an invitation back does not empty a suitcase that she has packed herself", function()
			local h, go = boot()
			local a, b = h:Join(), h:Join()
			go(a, a, 0, 0)
			go(b, a, 0, 20)
			local Bag, save = h:System("Bag"), h:Section(a, "Home")
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			Bag:Add(a, "thing", "toon/sheep", 1, "test")
			local house = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			h:Call(a, "Home.Place", { recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = house, at = "top" })
			h:Advance(1)
			local case = h:Call(b, "Home.Away", { slot = house }).case
			local again = h:Call(
				a,
				"Home.Place",
				{ recipe = "toon/cottage", case = case, x = -10, z = 8, turn = 0 }
			).slot
			h:Advance(1)
			expect(h:Call(a, "Home.Away", { slot = again }).case).toBe(case) -- her own wish now
			h:Advance(1)
			h:Call(a, "Home.Invite", { user = b.UserId, on = false })
			expect(save.cases[case] ~= nil).toBe(true)
		end)

		it("13: while a Suction Night runs, ending an invitation moves nothing on the ranch", function()
			local h, go = boot()
			local a, b = h:Join(), h:Join()
			go(a, a, 0, 0)
			go(b, a, 0, 20)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:System("Bag"):Add(b, "thing", "toon/cottage", 1, "test")
			h:Call(b, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 })
			h:System("Home"):Hush(a, true)
			local had = count(h:Section(a, "Home").pieces)
			h:Advance(1)
			h:Call(a, "Home.Invite", { user = b.UserId, on = false })
			expect(count(h:Section(a, "Home").pieces)).toBe(had)
		end)

		it("14: a table can still be stacked when something on it is not in the game any more", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local Bag = h:System("Bag")
			Bag:Add(a, "thing", "toon/cottage", 2, "test")
			local one = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			local two = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = -10, z = 8, turn = 0 }).slot
			h:Section(a, "Home").pieces.p99 =
				{ recipe = "toon/gone_for_good", x = 0, z = 0, turn = 0, size = 0, on = one, at = "top" }
			local answer =
				h:Invoke(a, "Home.Move", { slot = one, x = 0, z = 0, turn = 0, on = two, at = "top" })
			expect(answer.err ~= "Something went wrong. Please try again.").toBe(true)
		end)

		it("12: a tower of a suitcase on top of another one is as high as twelve things, not more", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local Stack, save = t.Shared("Home", "Stack"), h:Section(a, "Home")
			h:System("Bag"):Add(a, "thing", "toon/sheep", 12, "test")
			local function tower(x: number): (string, string)
				local foot, top = nil, nil
				for _ = 1, 6 do
					h:Advance(1)
					local slot = h:Call(a, "Home.Place", {
						recipe = "toon/sheep",
						x = if top then 0 else x,
						z = 0,
						turn = 0,
						on = top,
						at = top and "top",
					}).slot
					foot, top = foot or slot, slot
				end
				return foot, top
			end
			local _, top = tower(10)
			local foot = tower(-10)
			h:Advance(1)
			h:System("Bag"):Add(a, "thing", "toon/sheep", 2, "test")
			for _ = 1, 2 do -- the first one is eight high
				top = h:Call(
					a,
					"Home.Place",
					{ recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = top, at = "top" }
				).slot
			end
			local case = h:Call(a, "Home.Away", { slot = foot }).case
			h:Advance(1)
			h:Invoke(
				a,
				"Home.Place",
				{ recipe = "toon/sheep", case = case, x = 0, z = 0, turn = 0, on = top, at = "top" }
			)
			local most = 0
			for slot in save.pieces do
				local _, below = Stack.root(save.pieces, slot)
				most = math.max(most, below + 1)
			end
			expect(most <= Stack.MOST).toBe(true)
		end)

		-- Measured on this PC: 205 to 223 ms for one no, two of them a second are allowed. While it counts, nobody on the server moves.
		it("15: a no to the four bricks costs the server no more than two frames", function()
			local h, go = boot()
			local a = h:Join()
			go(a, a, 0, 0)
			local save, n = h:Section(a, "Home"), 0
			save.step = 10
			for x = -48, 48, 6 do
				for z = -48, 48, 6 do
					if x * x + z * z < 48 * 48 then
						n += 1
						save.pieces["p" .. 100 + n] =
							{ recipe = "toon_bouncer", x = x, z = z, turn = 0, size = 1 }
					end
				end
			end
			save.bricks = { x = 0, z = 0 }
			local meter = t.Quiet.Meter()
			for _ = 1, 8 do
				h:Advance(1)
				local began = os.clock()
				expect(h:Reject(a, "Home.Unwrap", {})).toBe("They want to stand in a row. Make some room.")
				meter:Add((os.clock() - began) * 1000)
				meter:Look()
			end
			expect(meter:Average() < 33).toBe(true)
		end)

		-- Measured on this PC: 47 to 56 ms, in one frame, every second; 41 of them in Look of Home, which counts the hills among all 290
		-- pieces for each of the 640 things that are not as by nature (Big asks for each of them once a second whether it is dizzy).
		it("16: a second on a server of twenty full ranches costs less than a frame", function()
			local h, go = boot()
			local Big = h:System("Big")
			for _ = 1, 20 do
				local a = h:Join()
				go(a, a, 0, 0)
				local save, n, wanted = h:Section(a, "Home"), 0, {}
				save.step, save.bricks = 10, true
				for x = -46, 46, 4 do
					for z = -46, 46, 4 do
						if n < 290 and x * x + z * z < 48 * 48 then
							n += 1
							save.pieces["p" .. 100 + n] =
								{ recipe = "toon/sheep", x = x, z = z, turn = 0, size = 0 }
							if n <= 32 then
								wanted[Rules.key(a.UserId, "p" .. 100 + n)] = 1
							end
						end
					end
				end
				Big:Sizes(a, wanted)
			end
			-- Milliseconds of this PC when it is quiet (scripts/runtime/Quiet): other sessions run on it. The limit is the same.
			local meter = t.Quiet.Meter()
			for _ = 1, 10 do
				local began = os.clock()
				h.adapters.advance(1)
				h.adapters._step()
				meter:Add((os.clock() - began) * 1000)
				meter:Look()
			end
			expect(meter:Average() < 16).toBe(true)
		end)

		-- The same mistake as in 1, in two other systems: found on the way, held by other sessions.
		it("17: nests hears of the way of the lost egg although Wild begins after it", function()
			local h = t.TestKernel.new({
				systems = { "big", "land", "mount", "friends", "bag", "home", "nests", "wild" },
			})
			local ok = pcall(function()
				h:System("Wild"):RegisterWay("lostEgg", function() end)
			end)
			expect(ok).toBe(false) -- "way registered twice" is what we want to hear
		end)

		it("18: friends begins to look for first times although Land and Mount begin after it", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "mount", "friends" } })
			expect(h.kernel.Bus._signals["Mount.Crossed"] ~= nil).toBe(true) -- Firsts hears it
		end)
	end)
end
