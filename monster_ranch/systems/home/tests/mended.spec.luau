-- What came with the cure of the faults in previews/reports/bugs_server_home.md and has no case in core/tests/bug3_home.spec.luau: old
-- saves, the suitcase with a small house, what a guest gave and somebody else has touched, the asked guest (Expect), "she is up" (Up).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Shared("Home", "Config"), t.Shared("Home", "Rules")

	local function boot(more: any?)
		local at, state = {}, { memories = nil, busy = nil }
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			startTime = more and more.startTime,
			stubs = {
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
						return state.busy
					end,
					Fresh = function()
						return true
					end,
					Put = function(_, p, x, y, z)
						at[p.UserId] = { x = x, y = y, z = z }
					end,
				},
				Hills = {},
				Story = {
					Did = function(_, _, step)
						return step == "mama"
					end,
				},
				Friends = {
					Families = function()
						return 30
					end,
					List = function()
						return { "m1", "m2", "m3", "m4" }
					end,
					Team = function()
						return { "m1" }
					end,
					Get = function()
						return {
							line = "budling",
							stuff = "ink",
							coat = false,
							hat = false,
							memories = state.memories,
						}
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		local Home = h:System("Home")
		local function go(p, owner, x, z)
			local X, Z = Home:Spot(owner, x, z)
			at[p.UserId] = { x = X, y = 0, z = Z }
		end
		return h, go, state, at
	end

	local function give(h, p, recipe, n)
		h:System("Bag"):Add(p, "thing", recipe, n or 1, "test")
	end

	local function place(h, p, args)
		h:Advance(1)
		args.turn = args.turn or 0
		return h:Call(p, "Home.Place", args).slot
	end

	describe("Home, old saves", function()
		it("who has been under a Hill before there was `down` does not wait for ever", function()
			local h, _, state = boot()
			local p = h:Join()
			h:Advance(2)
			expect(h:Session(p, "Home").held).toBe("First look under a Hill.")
			state.memories = { hollow = "toon 1 20000" }
			p = h:Rejoin(p, 60)
			h:Advance(2)
			expect(h:Session(p, "Home").held).toBe(false)
			expect(h:Section(p, "Home").down).toBe(true)
		end)
	end)

	describe("Home, building", function()
		it("the four bricks stand where cell by cell would have put them", function()
			local function slow(pieces, step, X, Z)
				local best, near, edge = nil, math.huge, Config.STEPS[step].edge
				for turn = 0, 6, 2 do
					local a = math.rad(turn * 45)
					local u, v = math.round(math.sin(a)), math.round(math.cos(a))
					for x = -edge // 2 * 2, edge, 2 do
						for z = -edge // 2 * 2, edge, 2 do
							local far, fine = (x - X) ^ 2 + (z - Z) ^ 2, true
							for _, one in if far < near then Config.BRICKS else {} do
								fine = fine
									and Rules.fits(
										pieces,
										step,
										"home_brick",
										x + u * one[1],
										z + v * one[1],
										one[2]
									)
							end
							if fine and far < near then
								best, near = { x = x, z = z, turn = turn }, far
							end
						end
					end
				end
				return best
			end
			local state = 7
			local function roll(most)
				state = (state * 16807 + 11) % 2147483647
				return state // 127 % most
			end
			local none = 0
			for round = 1, 8 do
				local pieces = {}
				for n = 1, round * round * 6 do
					pieces["p" .. n] = {
						recipe = if n % 2 == 0 then "toon_bouncer" else "toon/cottage",
						x = roll(96) - 48,
						z = roll(96) - 48,
						turn = 0,
						size = roll(3),
						on = if n % 11 == 0 then "p1" else nil,
					}
				end
				local step, X, Z = roll(10) + 1, roll(60) - 30, roll(60) - 30
				local want, row = slow(pieces, step, X, Z), Rules.bricks(pieces, step, X, Z)
				none += if want then 0 else 1
				expect(row and { x = row[1].x, z = row[1].z, turn = row[1].turn }).toEqual(want)
			end
			expect(none > 0 and none < 8).toBe(true)
		end)

		it("a small house comes out of its suitcase with a sheep as large as it was", function()
			local h, go = boot()
			local p = h:Join()
			go(p, p, 0, 0)
			give(h, p, "toon/cottage")
			give(h, p, "toon/sheep")
			local house = place(h, p, { recipe = "toon/cottage", x = 10, z = 8 })
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, house), size = 2 })
			local sheep =
				place(h, p, { recipe = "toon/sheep", x = 0, z = 0, on = house, at = "heart", n = 1 })
			h:Advance(1)
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, sheep), size = 1 })
			h:Advance(1)
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, house), size = 0 })
			local case = h:Call(p, "Home.Away", { slot = house }).case
			place(h, p, { recipe = "toon/cottage", case = case, x = -10, z = 8 })
			local slot, piece = h:System("Home"):Find(p, "toon/sheep")
			expect(piece.size).toBe(1)
			expect(h:System("Big"):Size(Rules.key(p.UserId, slot))).toBe(1)
		end)

		it("the fourth hill is refused, and allowed again when one of them is smaller", function()
			local h, go = boot()
			local p = h:Join()
			go(p, p, 0, 0)
			give(h, p, "toon/sheep", 4)
			local keys = {}
			for n = 1, 4 do
				keys[n] =
					Rules.key(p.UserId, place(h, p, { recipe = "toon/sheep", x = n * 12 - 30, z = -14 }))
			end
			local function size(n, to)
				h:Advance(1)
				return h:Invoke(p, "Big.Size", { key = keys[n], size = to }).ok
			end
			expect({ size(1, 3), size(2, 3), size(3, 3), size(4, 3) }).toEqual({ true, true, true, false })
			expect({ size(1, 2), size(4, 3), size(1, 3) }).toEqual({ true, true, false })
		end)
	end)

	describe("Home, what a guest did", function()
		local function two()
			local h, go = boot()
			local a, b = h:Join(), h:Join()
			go(a, a, 0, 0)
			go(b, a, 0, 20)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			return h, a, b
		end
		local function over(h, a, b)
			h:Advance(1)
			h:Call(a, "Home.Invite", { user = b.UserId, on = false })
		end

		it("goes back when nobody has touched it, also when she has moved it herself", function()
			local h, a, b = two()
			give(h, b, "toon/sheep")
			local slot = place(h, b, { recipe = "toon/sheep", x = 10, z = 8 })
			h:Call(b, "Home.Move", { slot = slot, x = -10, z = 8, turn = 2 })
			over(h, a, b)
			expect(h:System("Bag"):Count(b, "thing", "toon/sheep")).toBe(1)
			expect(h:Section(a, "Home").pieces[slot]).toBeNil()
		end)

		it("goes back as well when its first place is taken", function()
			local h, a, b = two()
			give(h, b, "toon/sheep")
			give(h, a, "toon/cottage")
			local slot = place(h, b, { recipe = "toon/sheep", x = 10, z = 8 })
			h:Call(b, "Home.Move", { slot = slot, x = -10, z = 8, turn = 2 })
			place(h, a, { recipe = "toon/cottage", x = 10, z = 8 })
			over(h, a, b)
			expect(h:System("Bag"):Count(b, "thing", "toon/sheep")).toBe(1)
		end)

		it("stays when the owner has moved it or made it larger", function()
			for _, how in { "move", "size" } do
				local h, a, b = two()
				give(h, b, "toon/sheep")
				local slot = place(h, b, { recipe = "toon/sheep", x = 10, z = 8 })
				if how == "move" then
					h:Call(a, "Home.Move", { slot = slot, x = -10, z = 8, turn = 2 })
				else
					h:Call(a, "Big.Size", { key = Rules.key(a.UserId, slot), size = 2 })
				end
				over(h, a, b)
				expect(h:Section(a, "Home").pieces[slot] ~= nil).toBe(true)
				expect(h:System("Bag"):Count(b, "thing", "toon/sheep")).toBe(0)
			end
		end)

		it("goes back only when the night on the ranch is over", function()
			local h, a, b = two()
			give(h, b, "toon/sheep")
			local slot = place(h, b, { recipe = "toon/sheep", x = 10, z = 8 })
			local Home, Bag = h:System("Home"), h:System("Bag")
			Home:Hush(a, true)
			over(h, a, b)
			expect(Home:May(b, a)).toBe(false)
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(0)
			h:Advance(700) -- longer than what a guest did is remembered
			Home:Hush(a, false)
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(1)
			expect(Home:Pieces(a)[slot]).toBeNil()
		end)

		it("a light that is found while she is away pays her when she is back", function()
			local h, go, _, at = boot()
			local a, b = h:Join(), h:Join()
			at[b.UserId] = { x = 0, y = 0, z = 0 }
			go(b, a, Config.GATE.x, Config.GATE.z)
			h:Call(b, "Home.Light", { user = a.UserId, on = true })
			h:Leave(b)
			h:Advance(1)
			local n = h:Call(a, "Home.Found", { user = b.UserId }).n
			expect(n > 0).toBe(true)
			b = h:Rejoin(b, 60)
			h:Advance(3)
			expect(h:System("Bag"):Count(b, "treat")).toBe(n)
			expect(h:LastEvent(b, "Home.Found").payload.user).toBe(a.UserId)
			b = h:Rejoin(b, 60)
			h:Advance(3)
			expect(h:System("Bag"):Count(b, "treat")).toBe(n)
		end)
	end)

	describe("Home, the asked guest", function()
		local function ranch()
			local h, go = boot()
			local p = h:Join()
			go(p, p, 0, 0)
			give(h, p, "toon/cottage")
			return h, p, h:System("Home")
		end
		local gift = { kind = "stuff", id = "ink", n = 12 }

		it("comes with the next ones, once, also after she was away", function()
			local h, p, Home = ranch()
			expect(Home:Expect(p, "budling", "ink")).toBe(true) -- only a workplace stands here: who is asked comes all the same
			h:Section(p, "Home").asked = false
			place(h, p, { recipe = "toon/cottage", x = 10, z = 8 })
			expect(Home:Expect(p, "nobody", "ink")).toBe(false)
			expect(Home:Expect(p, "budling", "nothing")).toBe(false)
			expect(Home:Expect(p, "cometkit", "ink")).toBe(false) -- a legend is met out there
			h:Section(p, "Home").guests = {}
			expect(Home:Expect(p, "budling", "ink")).toBe(true)
			expect(Home:Expect(p, "inklet", "ink")).toBe(false) -- one at a time
			p = h:Rejoin(p, 7 * 3600)
			local n = 0
			for _, guest in Home:Guests(p) do
				n += if guest.line == "budling" and guest.stuff == "ink" and guest.gift then 1 else 0
			end
			expect(n).toBe(1)
			expect(h:Section(p, "Home").asked).toBe(false)
			expect(Home:Expect(p, "budling", "ink")).toBe(false) -- it is here, with its present
		end)

		it("pushes out nobody who still holds a present", function()
			local h, p, Home = ranch()
			place(h, p, { recipe = "toon/cottage", x = 10, z = 8 })
			local save = h:Section(p, "Home")
			save.guests = {}
			for n, line in { "inklet", "staticat", "scribblet" } do
				save.guests["g" .. n] = { line = line, stuff = "ink", slot = "p2", body = 0, gift = gift }
			end
			expect(Home:Expect(p, "budling", "ink")).toBe(true)
			Home:Call(p)
			local lines = {}
			for _, guest in Home:Guests(p) do
				lines[guest.line] = true
			end
			expect({ lines.inklet, lines.staticat, lines.scribblet, lines.budling }).toEqual({
				true,
				true,
				true,
				true,
			})
		end)
	end)

	describe("Home, she is up", function()
		local function listen(h)
			local ups = {}
			h.kernel.Bus:Subscribe("Home.Up", function(player, news)
				table.insert(ups, { player.UserId, news })
			end)
			return ups
		end

		it("with her first step of her own, once each time she comes in", function()
			local h, go, _, at = boot()
			local ups, p = listen(h), nil
			p = h:Join()
			at[p.UserId] = { x = 0, y = 0, z = 60 } -- where everybody comes in
			h:Advance(10)
			expect({ #ups, h:Session(p, "Home").up }).toEqual({ 0 })
			go(p, p, 0, 30) -- from where she was put, at z 36
			h:Advance(1)
			expect(#ups).toBe(1)
			expect(ups[1][2]).toEqual({ site = h:System("Home"):Site(p).id, woke = true })
			expect(h:Session(p, "Home").up).toBe(true)
			go(p, p, 0, 0)
			h:Advance(60)
			expect(#ups).toBe(1)
			p = h:Rejoin(p, 60)
			expect(h:Session(p, "Home").up).toBeNil()
			h:Advance(40)
			expect(#ups).toBe(2)
		end)

		it("or after 25 seconds; what somebody else does with her is no step", function()
			local h, go, state = boot()
			local ups = listen(h)
			local p = h:Join()
			h:Advance(4)
			state.busy = "work"
			go(p, p, 0, 0)
			h:Advance(2)
			state.busy = nil
			h:Advance(17)
			expect(#ups).toBe(0)
			h:Advance(8)
			expect(#ups).toBe(1)
		end)
	end)

	it("the very first toy is a present, the second one costs", function()
		local h = boot()
		local p, Bag, id = h:Join(), h:System("Bag"), Config.FIRST_TOY
		expect(h:Call(p, "Home.Make", { id = id, have = 0 }).count).toBe(1)
		h:Advance(1)
		expect(h:Call(p, "Home.Make", { id = id, have = 0 }).count).toBe(1) -- the answer got lost
		expect(Bag:Count(p, "thing", id)).toBe(1)
		h:Advance(1)
		expect(h:Reject(p, "Home.Make", { id = id, have = 1 })).toBe("Not enough for that yet.")
		local stars, stuff, n = Rules.price(id)
		Bag:Add(p, "star", "all", stars, "test")
		Bag:Add(p, "stuff", stuff, n, "test")
		h:Advance(1)
		expect(h:Call(p, "Home.Make", { id = id, have = 1 }).count).toBe(2)
		expect({ Bag:Count(p, "star", "all"), Bag:Count(p, "stuff", stuff) }).toEqual({ 0, 0 })
	end)

	it("knows the cheapest toy she could make right now and has never had here", function()
		local h = boot()
		local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
		expect(Home:Unbuilt(p)).toBe(Config.FIRST_TOY) -- the present
		h:Section(p, "Home").toy = true
		expect(Home:Unbuilt(p)).toBeNil()
		Bag:Add(p, "star", "all", 5000, "test")
		Bag:Add(p, "stuff", "ink", 200, "test")
		local one = Home:Unbuilt(p)
		expect(one ~= nil).toBe(true)
		h:Section(p, "Home").kinds[one] = true
		local two = Home:Unbuilt(p)
		expect(two ~= nil and two ~= one and Rules.price(two) >= Rules.price(one)).toBe(true)
		h:Session(p, "Home").hammer = true
		expect(Home:Unbuilt(p)).toBeNil() -- not while she builds
	end)

	it("Home and Bag say what has left the bag", function()
		local h = boot()
		local p, spent = h:Join(), {}
		h.kernel.Bus:Subscribe("Bag.Spent", function(player, news)
			table.insert(spent, { player == p, news.kind, news.id, news.n, news.why })
		end)
		local Bag = h:System("Bag")
		Bag:Add(p, "star", "all", 5, "test")
		Bag:Take(p, "star", "all", 9, "dye")
		Bag:Take(p, "star", "all", 0, "dye")
		expect(spent).toEqual({})
		Bag:Take(p, "star", "all", 3, "dye")
		expect(spent).toEqual({ { true, "star", "all", 3, "dye" } })
	end)
end
