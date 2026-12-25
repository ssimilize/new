-- Visitors: who comes follows from what stands there; a gift once; the third liking makes one stay.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Guests, Kinds = t.Shared("Home", "Guests"), t.Shared("Home", "Kinds")
	local Config = t.Shared("Home", "Config")

	describe("Home, visitors", function()
		it("chooses by what stands there, the same for the same hour", function()
			expect(Kinds.of("toon/cottage")).toBe("house")
			expect(Kinds.of("toon_bouncer")).toBe("bounce")
			expect(Guests.pick({ p1 = { recipe = "work_mill", size = 1 } }, {}, 7, 100, 0)).toEqual({})
			local pieces = {}
			for index = 1, 14 do
				pieces["p" .. index] =
					{ recipe = if index % 2 == 0 then "toon/cottage" else "toon_bouncer", size = index % 4 }
			end
			local first = Guests.pick(pieces, {}, 7, 100, 0)
			expect(#first).toBe(3)
			expect(Guests.pick(pieces, {}, 7, 100, 0)).toEqual(first)
			expect(#Guests.pick(pieces, {}, 7, 100, 1)).toBe(4)
			local kinds, came, bodies = {}, {}, { [0] = 0, [1] = 0, [2] = 0 }
			for period = 1, 300 do
				local seen = {}
				for _, guest in Guests.pick(pieces, {}, 7, period, 0) do
					expect(seen[guest.line]).toBeNil()
					seen[guest.line] = true
					came[guest.line] = (came[guest.line] or 0) + 1
					bodies[guest.body] += 1
					expect(Guests.joy(guest.line, pieces[guest.slot]) > 0).toBe(true)
					kinds[if guest.gift.id == Config.SEED.id then "seed" else guest.gift.kind] = true
				end
			end
			expect(bodies[0] > bodies[1] and bodies[1] > bodies[2] and bodies[2] > 0).toBe(true)
			for _, row in Config.GIFTS do
				expect(kinds[row[1]]).toBe(true)
			end
			local count = 0
			for _ in came do
				count += 1
			end
			expect(count >= 8).toBe(true) -- of the lands that are open, without their legends
			-- Who liked it before comes back sooner.
			local line = first[1].line
			for other, n in came do -- the one that came least: the favourites of this ranch are there nearly always
				if n < came[line] or n == came[line] and other < line then
					line = other
				end
			end
			local again = 0
			for period = 1, 300 do
				for _, guest in Guests.pick(pieces, { [line] = 1 }, 7, period, 0) do
					again += if guest.line == line then 1 else 0
				end
			end
			expect(again > came[line] * 1.3).toBe(true)
		end)

		it("grows a seed as long as a light shines in it", function()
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
							return { "m1" }
						end,
						Team = function()
							return { "m1" }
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
			local Home, Big = h:System("Home"), h:System("Big")
			Home:Add(p, "jelly_carousel", 10, 4)
			local slot = Home:Add(p, Config.SEED.id, 4, 4)
			local key = t.Shared("Home", "Rules").key(p.UserId, slot)
			h:Advance(3 * 3600)
			expect(Home:Pieces(p)[slot].glow).toBeNil() -- in the dark nothing happens, and nothing withers
			expect(Big:SetSize(p, key, 2)).toBe(true)
			h:Advance(10 * 3600)
			expect(Home:Pieces(p)[slot].recipe).toBe(Config.SEED.id)
			p = h:Rejoin(p, 5 * 3600) -- it grows on while she is away
			expect(Home:Pieces(p)[slot].recipe).toBe(Config.SEED.id)
			expect(Big:Size(key)).toBe(2)
			h:Advance(3600 + 60)
			expect(Home:Pieces(p)[slot].recipe).toBe("home_bloom_jelly")
			expect(Home:Pieces(p)[slot].size).toBe(2)
			expect(Big:Free(p, "home")).toBe(Home:Lights(p)) -- its light came back
		end)

		it("gives once, and stays after the third time", function()
			local at, joined = {}, {}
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
							return at.x and at or nil
						end,
						Near = function(_, _, x, z, reach)
							return at.x ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 < reach * reach
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return { "m1" }
						end,
						Team = function()
							return { "m1" }
						end,
						Join = function(_, _, new)
							table.insert(joined, new)
							return "m2"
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
			local Home, Bag = h:System("Home"), h:System("Bag")
			expect(h:Section(p, "Home").guests).toEqual({}) -- nothing to look at yet
			Home:Add(p, "toon/cottage", 10, 10)
			h:Advance(6 * 3600 + 30)
			local save = h:Section(p, "Home")
			expect(save.guests.g1 ~= nil).toBe(true)
			local line = save.guests.g1.line
			expect(h:Reject(p, "Home.Greet", { guest = "g1" })).toBe("It is too far away.")
			local site = Home:Site(p)
			at.x, at.z = site.x, site.z
			h:Advance(1.1)
			local before = Bag:Count(p, "star")
				+ Bag:Count(p, "stuff")
				+ Bag:Count(p, "treat")
				+ Bag:Count(p, "thing")
			local gift = save.guests.g1.gift
			local room = Bag:Room(p, gift.kind)
			if gift.kind == "thing" then -- a bag full of things: it waits with its present
				Bag:Add(p, gift.kind, gift.id, room, "test")
				expect(h:Reject(p, "Home.Greet", { guest = "g1" })).toBe("The bag is full.")
				expect(save.guests.g1.gift).toBe(gift)
				Bag:Take(p, gift.kind, gift.id, room, "test")
				h:Advance(1.1)
			end
			local got = h:Call(p, "Home.Greet", { guest = "g1" })
			expect(got.gift.n > 0 and got.likes == 1).toBe(true)
			h:Advance(1.1)
			expect(h:Call(p, "Home.Greet", { guest = "g1" }).gift).toBeNil()
			local after = Bag:Count(p, "star")
				+ Bag:Count(p, "stuff")
				+ Bag:Count(p, "treat")
				+ Bag:Count(p, "thing")
			expect(after - before).toBe(got.gift.n)
			-- A treat for it: of the kind there is most of, once a visit.
			Bag:Add(p, "treat", "apple", 5, "test")
			local apples = Bag:Count(p, "treat", "apple") -- its present may have been some
			h:Advance(1.1)
			local fed = h:Call(p, "Home.Feed", { guest = "g1" })
			expect(fed.food).toBe("apple")
			expect(fed.likes).toBe(2)
			h:Advance(1.1)
			expect(h:Call(p, "Home.Feed", { guest = "g1" }).likes).toBe(2)
			expect(Bag:Count(p, "treat", "apple")).toBe(apples - 1)
			save.guests.g1.gift = { kind = "star", id = "all", n = 5 }
			h:Advance(1.1)
			expect(h:Call(p, "Home.Greet", { guest = "g1" }).joined).toBe("m2")
			expect(joined[1].line).toBe(line)
			expect(joined[1].way).toBe("visitor")
			expect(h:Section(p, "Home").guests.g1).toBeNil()
			-- Coming in again brings nobody else.
			local was = h:Section(p, "Home").came
			p = h:Rejoin(p, 60)
			expect(h:Section(p, "Home").came).toBe(was)
			-- Every six hours; every three where somebody calls them.
			h:Advance(3 * 3600)
			local slow = h:Section(p, "Home").came
			expect(slow % 2).toBe(0)
			Home:RegisterCalls("test", function()
				return true
			end)
			h:Advance(3 * 3600)
			local quick = h:Section(p, "Home").came
			h:Advance(3 * 3600)
			expect(h:Section(p, "Home").came).toBe(quick + 1)
		end)
	end)
end
