-- The ranch on the server: pocket, place, sizes, rejoining, guests, steps, and whoever cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = t.Roblox.Vector3
	local Rules, Things, Config =
		t.Shared("Home", "Rules"), t.Shared("Home", "Things"), t.Shared("Home", "Config")

	local function boot()
		local at, friends, families, did = {}, {}, {}, {}
		local things =
			{ t_toon_1 = { key = "t_toon_1", recipe = "toon/cottage", natural = 2, x = 300, z = 40 } }
		local big
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Thing = function(_, key)
						return things[key]
					end,
					Pocket = function(_, key)
						local row = things[key]
						if not row then
							return nil, "It is not there any more."
						elseif big:Size(key) > 0 then
							return nil, "It must be as small as a kitten."
						end
						things[key] = nil
						big:Forget(key)
						return row.recipe
					end,
					Height = function()
						return 20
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
					Fresh = function(_, p)
						local one = at[p.UserId]
						return one ~= nil and one.x == 0 and one.z == 60
					end,
					Put = function(_, p, x, _, z)
						at[p.UserId] = { x = x, z = z }
					end,
				},
				Story = {
					Did = function(_, p, step)
						return did[p.UserId] == step
					end,
				},
				Friends = {
					Families = function(_, p)
						return families[p.UserId] or #(friends[p.UserId] or { "m1" })
					end,
					List = function(_, p)
						return friends[p.UserId] or { "m1" }
					end,
					Team = function()
						return { "m1" }
					end,
					Get = function(_, _, id)
						return {
							line = id,
							stuff = "ink",
							coat = false,
							hat = false,
							id = id,
						}
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		big = h:System("Big")
		big:RegisterKind("t", { -- the meadow: one mushroom house
			Look = function(key)
				local row = things[key]
				return row
					and { natural = row.natural, cap = 3, owner = false, may = true, x = row.x, z = row.z }
			end,
		})
		return h, at, things.t_toon_1, families, did
	end

	describe("Home, server", function()
		it("takes a house home, makes it big with the lights of the home, and keeps it", function()
			local h, at, row = boot()
			local p, Big, Bag = h:Join(), h:System("Big"), h:System("Bag")
			local Home = h:System("Home")
			expect(Home:Site(p).id).toBe("s15") -- nearest to the bridge
			expect(Home:Find(p, "work_mill")).toBe("p1")
			at[p.UserId] = { x = row.x + 5, z = row.z }
			expect(h:Reject(p, "Home.Pocket", { key = row.key })).toBe("It must be as small as a kitten.")
			h:Call(p, "Big.Size", { key = row.key, size = 0 })
			h:Advance(1)
			at[p.UserId].x += 40
			expect(h:Reject(p, "Home.Pocket", { key = row.key })).toBe("It is too far away.")
			h:Advance(1)
			at[p.UserId].x -= 40
			expect(h:Call(p, "Home.Pocket", { key = row.key }).recipe).toBe(row.recipe)
			local slot = h:Call(p, "Home.Place", { recipe = row.recipe, x = 10, z = 8, turn = 3 }).slot
			expect(Bag:Count(p, "thing")).toBe(0)
			local key = Rules.key(p.UserId, slot)
			expect(Big:Size(key)).toBe(0)
			expect(Home:Lights(p)).toBe(3)
			h:Call(p, "Big.Size", { key = key, size = 2 })
			expect(Home:Pieces(p)[slot].size).toBe(2)
			expect(Big:Free(p, "home")).toBe(0)
			h:Advance(1.1)
			expect(h:Client(p).session.Home.free).toBe(0)
			h:Advance(200) -- lights of the home never fly away
			p = h:Rejoin(p, 3600)
			expect(Big:Size(key)).toBe(2)
			expect(Home:Pieces(p)[slot].turn).toBe(3)
			h:Call(p, "Home.Move", { slot = slot, x = -4, z = -20, turn = 0 })
			h:Call(p, "Home.Away", { slot = slot })
			expect(Bag:Count(p, "thing", row.recipe)).toBe(1)
			expect(Big:Free(p, "home")).toBe(3)
		end)

		it("shows neighbours what stands there, and only friends who are invited may touch it", function()
			local h, at = boot()
			local a, b = h:Join(), h:Join()
			local Home, Bag, Big = h:System("Home"), h:System("Bag"), h:System("Big")
			Bag:Add(a, "thing", "toon/cottage", 2, "test")
			Bag:Add(b, "thing", "toon/sheep", 1, "test")
			local slot = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 3 }).slot
			local site = Home:Site(a).id
			local seen = h:Call(b, "Home.Look", { site = site, rev = 0 })
			expect(#seen.pieces).toBe(2)
			expect(h:Call(b, "Home.Look", { site = site, rev = seen.rev }).pieces).toBeNil()
			expect(seen.gone).toBeNil() -- all of it
			-- From then on only what is new since what she has.
			h:Call(a, "Home.Move", { slot = slot, x = 14, z = 8, turn = 3 })
			h:Advance(1)
			local new = h:Call(b, "Home.Look", { site = site, rev = seen.rev })
			expect(#new.pieces).toBe(1)
			expect({ new.pieces[1][1], new.pieces[1][3] }).toEqual({ slot, 14 })
			expect(new.gone).toEqual({})
			h:Call(a, "Home.Away", { slot = slot })
			h:Advance(1)
			local less = h:Call(b, "Home.Look", { site = site, rev = new.rev })
			expect({ less.pieces, less.gone }).toEqual({ {}, { slot } })
			local both = h:Call(b, "Home.Look", { site = site, rev = seen.rev }) -- one who has missed an answer
			expect({ both.pieces, both.gone }).toEqual({ {}, { slot } })
			h:Advance(1)
			slot = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 3 }).slot
			h:Advance(1)
			less = h:Call(b, "Home.Look", { site = site, rev = both.rev })
			expect({ #less.pieces, #less.gone }).toEqual({ 1, 0 })
			h:Call(b, "Home.Visit", { site = site })
			expect(Home:Owner(at[b.UserId].x, at[b.UserId].z)).toBe(a)
			local no = "This is somebody's home. Ask for an invitation."
			expect(h:Reject(b, "Home.Move", { slot = slot, x = 0, z = 0, turn = 0 })).toBe(no)
			expect(h:Reject(b, "Big.Size", { key = Rules.key(a.UserId, slot), size = 1 })).toBe(
				"This one says no."
			)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:Advance(1)
			h:Call(b, "Big.Size", { key = Rules.key(a.UserId, slot), size = 1 })
			expect(Big:Free(a, "home")).toBe(2)
			-- A present of the guest: she may take it back while it stands, nobody loses anything.
			local gift = h:Call(b, "Home.Place", { recipe = "toon/sheep", x = -20, z = -8, turn = 0 }).slot
			expect(Home:Pieces(a)[gift].by).toBe(b.UserId)
			h:Call(b, "Home.Away", { slot = gift })
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(1)
			expect(Bag:Count(a, "thing", "toon/sheep")).toBe(0)
			h:Leave(a)
			expect(h:Call(b, "Home.Look", { site = site, rev = 0 }).pieces).toEqual({})
		end)

		it("goes with the one underneath: who is on it, how far, where a step leads", function()
			local h, at = boot()
			local a, b = h:Join(), h:Join()
			local Home = h:System("Home")
			local home, on = Home:Frame(a)
			expect(on).toBe(false)
			local walks = nil
			Home:RegisterFrame("walk", function(player)
				return if player == a then walks else nil
			end)
			walks = home * t.Roblox.CFrame.new(400, 64, 0)
			local x, z = Home:Spot(a, 0, 10)
			expect(math.abs(x - walks.X) + math.abs(z - walks.Z) < 11).toBe(true)
			expect(Home:Owner(x, z)).toBe(a)
			expect(Home:Owner(x, z, 64)).toBe(a)
			expect(Home:Owner(x, z, 0)).toBeNil() -- under him one is out in the land
			expect(Home:Owner(home.X, home.Z)).toBeNil()
			h:Call(b, "Home.Visit", { site = Home:Site(a).id })
			expect(Home:Owner(at[b.UserId].x, at[b.UserId].z)).toBe(a)
			walks = nil
			expect(Home:Owner(home.X, home.Z)).toBe(a)
		end)

		it("never takes my own things for those of a friend I have left", function()
			local h, at = boot()
			local a, b = h:Join(), h:Join()
			local Home, Bag = h:System("Home"), h:System("Bag")
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			Bag:Add(b, "thing", "toon/cottage", 1, "test")
			local mine = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			local yours = h:Call(b, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			expect(mine).toBe(yours)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:Advance(1)
			h:Call(b, "Home.Visit", { site = Home:Site(a).id })
			local look = h:System("Big"):Look(Rules.key(a.UserId, mine), b)
			expect(look.reach).toBe(math.huge) -- the finger of a guest reaches over the whole lawn
			expect(h:System("Big"):Look(Rules.key(b.UserId, yours), b).reach).toBeNil()
			local args = { slot = mine, x = -10, z = 8, turn = 2, user = a.UserId }
			h:Call(b, "Home.Move", args)
			expect(Home:Pieces(a)[mine].turn).toBe(2)
			h:Advance(1)
			at[b.UserId] = nil
			expect(h:Reject(b, "Home.Move", args)).toBe("It is too far away.")
			expect(h:Reject(b, "Home.Away", { slot = mine, user = a.UserId })).toBe("It is too far away.")
			expect(Home:Pieces(b)[yours].turn).toBe(0)
		end)

		it("comes back as large as the lights of the home make it, when a lent one is gone", function()
			local h, _, _, families = boot()
			local p, Big = h:Join(), h:System("Big")
			local Home = h:System("Home")
			families[p.UserId] = 6
			local slot = Home:Add(p, "toon/cottage", 10, 8)
			local key = Rules.key(p.UserId, slot)
			expect(Big:SetSize(p, key, 3)).toBe(true)
			families[p.UserId] = 1
			p = h:Rejoin(p, 3600)
			expect(Big:Size(key)).toBe(2)
			expect(Home:Pieces(p)[slot].size).toBe(2)
		end)

		it(
			"wakes her at her own gate, wherever he lies, but never out of the first film or from where she went",
			function()
				local h, at, _, _, did = boot()
				local p = h:Join()
				local Home = h:System("Home")
				at[p.UserId] = { x = 0, z = 60 }
				h:Advance(4)
				expect(at[p.UserId].z).toBe(60) -- the film has not been seen yet
				did[p.UserId] = "mama"
				p = h:Rejoin(p, 20 * 3600)
				at[p.UserId] = { x = 0, z = 60 }
				local bed = t.Roblox.CFrame.new(1500, 6, 300)
				local off = Home:RegisterFrame("walk", function()
					return bed
				end)
				h:Advance(4)
				expect(Home:Owner(at[p.UserId].x, at[p.UserId].z)).toBe(p)
				expect(at[p.UserId].x).toBe(1500)
				off()
				at[p.UserId] = { x = 0, z = 60 } -- later she is where she wants to be
				h:Advance(4)
				expect(at[p.UserId].z).toBe(60)
				p = h:Rejoin(p, 3600)
				at[p.UserId] = { x = 90, z = 60 }
				h:Advance(4)
				expect(at[p.UserId].x).toBe(90)
			end
		)

		it("says what happened while she was away, four at most, and not when only the line broke", function()
			local h, at, _, _, did = boot()
			local p = h:Join()
			local Home = h:System("Home")
			did[p.UserId] = "mama"
			for index = 1, 5 do
				Home:Morning("test" .. index, function(player)
					return if index == 2 then nil else { x = index, z = player.UserId, act = "wave" }
				end)
			end
			Home:Morning("broken", function()
				error("no")
			end)
			at[p.UserId] = { x = 40, y = 20, z = -80 }
			h:Advance(21) -- the ground knows where she is
			p = h:Rejoin(p, 120)
			at[p.UserId] = { x = 0, z = 60 }
			h:Advance(4)
			expect(at[p.UserId].x).toBe(40)
			expect(h:Client(p).session.Home.morning).toBeNil()
			p = h:Rejoin(p, 16 * 3600)
			at[p.UserId] = { x = 0, z = 60 }
			h:Advance(4)
			expect(Home:Owner(at[p.UserId].x, at[p.UserId].z)).toBe(p)
			local tells = h:Client(p).session.Home.morning
			expect(#tells <= Config.TELLS).toBe(true)
			local names = {}
			for _, tell in tells do
				names[tell.name] = tell
			end
			expect(names.test1.act).toBe("wave")
			expect(names.test2).toBeNil()
			expect(names.broken).toBeNil()
		end)

		it("lays a present beside the first house, and four bricks hop out once", function()
			local h, at = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			local x, z = Home:Spot(p, 0, 0)
			at[p.UserId] = { x = x, z = z }
			expect(h:Reject(p, "Home.Unwrap", {})).toBe("It is not there any more.")
			Bag:Add(p, "thing", "toon/cottage", 1, "test")
			local slot = h:Call(p, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 3 }).slot
			h:Advance(2)
			expect(h:Client(p).profile.Home.bricks).toBe(false) -- as small as a teacup it is no house yet
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, slot), size = 2 })
			h:Advance(2)
			expect(type(h:Client(p).profile.Home.bricks)).toBe("table")
			p = h:Rejoin(p, 3600)
			at[p.UserId] = { x = x, z = z }
			h:Advance(2)
			local slots = h:Call(p, "Home.Unwrap", {}).slots
			expect(#slots).toBe(4)
			local line = nil
			for _, one in slots do
				local piece = Home:Pieces(p)[one]
				expect(piece.recipe).toBe("home_brick")
				line = line or piece.turn
				expect(piece.turn).toBe(line)
			end
			h:Advance(2)
			expect(h:Reject(p, "Home.Unwrap", {})).toBe("It is not there any more.")
			expect(h:Client(p).profile.Home.bricks).toBe(true)
		end)

		it("lets a thing of a land stand there made of another land's stuff", function()
			local h = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			local plain, jelly = Things.get("toon/cottage"), Things.get("toon/cottage@jelly")
			expect(jelly.radius).toBe(plain.radius)
			expect(jelly.world).toBe("jelly")
			expect(Things.get("toon/cottage@ink")).toBeNil() -- that is what it is made of
			expect(Things.get("toon/cottage@nothing")).toBeNil()
			expect(Things.get("work_mill@jelly")).toBeNil()
			expect(t.Shared("Home", "Stack").hollow("toon/cottage@jelly")).toBe(true)
			Bag:Add(p, "thing", "toon/cottage@jelly", 1, "test")
			local slot =
				h:Call(p, "Home.Place", { recipe = "toon/cottage@jelly", x = 10, z = 8, turn = 3 }).slot
			p = h:Rejoin(p, 3600)
			expect(Home:Pieces(p)[slot].recipe).toBe("toon/cottage@jelly")
			local _, stuff = Rules.again("toon/cottage@jelly")
			expect(stuff).toBe("jelly")
		end)

		it("knows every thing by one name only", function()
			expect(Rules.of("h_7_3")).toBe(7)
			expect(Rules.of("h_7_03")).toBeNil()
			expect(Rules.of("h_07_3")).toBeNil()
			expect(Rules.need(1, 0, 1)).toBe(0) -- itself again costs nothing
			expect(Rules.need(1, 1, 2)).toBe(2)
			expect(Rules.need(0, 2, 0)).toBe(-3)
		end)

		it("gives nothing to whoever makes it up", function()
			local h = boot()
			local p, Bag = h:Join(), h:System("Bag")
			local function no(recipe, x, z)
				h:Advance(1)
				return h:Reject(p, "Home.Place", { recipe = recipe, x = x, z = z, turn = 0 })
			end
			expect(no("toon/cottage", 0, 0)).toBe("It is not in your bag.")
			expect(no("work_oven", 0, 0)).toBe("It is not in your bag.")
			Bag:Add(p, "thing", "toon/cottage", 1, "test")
			expect(no("toon/cottage", 48, 48)).toBe("Something stands there.")
			expect(no("toon/cottage", 0, 44)).toBe("Something stands there.")
			expect(h:Reject(p, "Home.Away", { slot = "p1" })).toBe("It stays. You can move it.")
			expect(h:Reject(p, "Home.Make", { id = "toon_slide", have = 0 })).toBe( -- only the first bouncer is a present
				"Not enough for that yet."
			)
			expect(h:Reject(p, "Home.Step", { to = 9 })).toBe("One step after the other.")
			h:Advance(2)
			expect(h:Reject(p, "Home.Step", { to = 2 })).toBe("Not enough for that yet.")
			expect(Bag:Count(p, "thing", "toon/cottage")).toBe(1)
		end)

		it("counts families and not friends", function()
			local h, _, _, families = boot()
			local p, Home = h:Join(), h:System("Home")
			local base = Home:Lights(p) - 1 -- one friend, one family
			families[p.UserId] = 3 -- which ones count is a matter of friends
			expect(Home:Lights(p)).toBe(base + 3)
			families[p.UserId] = 50
			expect(Home:Lights(p)).toBe(base + Config.FAMILIES)
		end)

		it("lets the one underneath get up once he has seen a Hill do it, and she is there to see", function()
			local h, at, _, families, did = boot()
			local p, Home = h:Join(), h:System("Home")
			local rises = 0
			h.kernel.Bus:Subscribe("Home.Rises", function()
				rises += 1
			end)
			local function hill()
				h.kernel.Bus:Publish("Hills.Up", nil, { key = "g_toon_1", land = "toon", called = false })
			end
			did[p.UserId] = "eye"
			hill() -- but the home has no eight lights
			expect(Home:Giant(p)).toBe(0)
			families[p.UserId] = 6
			hill()
			expect(Home:Giant(p)).toBe(2) -- she is far away: he waits for her
			expect(rises).toBe(0)
			local site = Home:Site(p)
			at[p.UserId] = { x = site.x, z = site.z }
			h:Advance(21)
			expect(Home:Giant(p)).toBe(2) -- not under the film of her morning: she has not taken a step yet
			at[p.UserId] = { x = site.x, z = site.z + 5 }
			h:Advance(21)
			expect(Home:Giant(p)).toBe(3)
			hill()
			h:Advance(41)
			expect(rises).toBe(1)
		end)

		it("lets two friends live side by side, each with a lantern for the other", function()
			local h = boot()
			local a = h:Join(501, "Ann")
			local stranger = h:Join(502, "Bo")
			h.adapters.friends[501], h.adapters.friends[503] = { [503] = true }, { [501] = true }
			local b = h:Join(503, "Cy")
			local Home = h:System("Home")
			local one, two = Home:Site(a), Home:Site(b)
			local taken = Home:Site(stranger)
			for _, site in t.Content("Lands").SITES do -- no free place is nearer to hers
				if site.id ~= one.id and site.id ~= two.id and site.id ~= taken.id then
					local far = (site.x - one.x) ^ 2 + (site.z - one.z) ^ 2
					expect(far >= (two.x - one.x) ^ 2 + (two.z - one.z) ^ 2).toBe(true)
				end
			end
			h:Advance(1)
			expect(h:Client(a).session.Home.friends).toEqual({ u503 = true })
			expect(h:Client(b).session.Home.friends).toEqual({ u501 = true })
			expect(h:Client(stranger).session.Home.friends).toBeNil()
		end)

		it("says once that the ranch sets off", function()
			local h = boot()
			local p, Home = h:Join(), h:System("Home")
			local told, x = 0, 0
			h.kernel.Bus:Subscribe("Home.Moved", function(who)
				told += if who == p then 1 else 0
			end)
			local frame = Home:Frame(p)
			Home:RegisterFrame("test", function()
				return frame + Vector3.new(x, 0, 0)
			end)
			h:Advance(3)
			expect(told).toBe(0)
			for _ = 1, 4 do
				x += 20
				h:Advance(1)
			end
			expect(told).toBe(1)
			h:Advance(3)
			x += 20
			h:Advance(2)
			expect(told).toBe(2)
		end)

		it(
			"gets one piece a week from each guest who is held in the land it visits, sewn from the stuff of that land",
			function()
				local h, at = boot()
				local Calendar, Lands = t.Content("Calendar"), t.Content("Lands")
				local Rules, Things = t.Shared("Home", "Rules"), t.Shared("Home", "Things")
				local p, Bag = h:Join(), h:System("Bag")
				local now = h.kernel.Clock.Now()
				local day, week = Calendar.day(now), Calendar.week(now)
				local line = Calendar.guests(day, "toon")[1]
				local other = Calendar.guests(day, "toon")[2]
				local where = Lands.ById.toon
				local recipe = Rules.brings(week, line, "toon")
				expect(string.match(recipe, "@(%l+)$")).toBe(where.stuff)
				expect(Things.get(recipe).kind).toBe("toy")
				at[p.UserId] = { x = where.x, z = where.z }
				expect(Lands.at(where.x, where.z)).toBe("toon")
				h.kernel.Bus:Publish("Hold.Held", p, { key = "w_1", line = line, right = true })
				expect(Bag:Count(p, "thing", recipe)).toBe(1)
				h.kernel.Bus:Publish("Hold.Held", p, { key = "w_1", line = line, right = true }) -- once a week
				expect(Bag:Count(p, "thing", recipe)).toBe(1)
				h.kernel.Bus:Publish("Hold.Held", p, { key = "w_2", line = other, right = false })
				expect(Bag:Count(p, "thing")).toBe(2)
				-- Next week another one, and every one there can be has a look and a name short enough for the net.
				expect(Rules.brings(week + 1, line, "toon") ~= recipe).toBe(true)
				for n = 1, 200 do
					local one = Rules.brings(week + n, line, "toon")
					expect(#one <= 48 and Things.get(one) ~= nil).toBe(true)
				end
			end
		)

		it("opens its gate for everybody, for friends or for nobody", function()
			local h = boot()
			local a, b = h:Join(), h:Join()
			local Home = h:System("Home")
			local site = Home:Site(a).id
			h:Advance(2)
			h:Call(b, "Home.Visit", { site = site })
			h:Call(a, "Home.Gate", { who = "friends" })
			h:Advance(2)
			expect(h:Reject(b, "Home.Visit", { site = site })).toBe("The gate is shut just now.")
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:Advance(2)
			h:Call(b, "Home.Visit", { site = site })
			h:Call(a, "Home.Gate", { who = "none" })
			expect(Home:Open(b, a)).toBe(false)
			expect(Home:Open(a, a)).toBe(true)
		end)

		it("lets the toys rest for guests while the hammer is out or a night runs", function()
			local h = boot()
			local a = h:Join()
			local Home = h:System("Home")
			local id = Home:Site(a).id
			local function rests(): boolean
				return h:Client(a).global.Home.sites[id].rests == true
			end
			h:Call(a, "Home.Hammer", { on = true })
			h:Advance(1)
			expect(rests()).toBe(true)
			Home:Hush(a, true)
			h:Advance(1)
			h:Call(a, "Home.Hammer", { on = false })
			h:Advance(1)
			expect(rests()).toBe(true)
			Home:Hush(a, false)
			h:Advance(1)
			expect(rests()).toBe(false)
		end)

		it("puts one thing a day into a letterbox, and the owner finds it", function()
			local h, at = boot()
			local a, b = h:Join(), h:Join()
			local Home, Bag = h:System("Home"), h:System("Bag")
			local site = Home:Site(a).id
			local args = { site = site, id = "toon/cottage" }
			Bag:Add(b, "thing", "toon/cottage", 2, "test")
			local x, z = Home:Spot(a, Config.GATE.x + Config.BOX.x, Config.GATE.z + Config.BOX.z)
			at[b.UserId] = { x = x, z = z }
			h:Advance(2)
			expect(h:Reject(b, "Home.Post", args)).toBe("Nobody lives there.") -- the box comes with step 7
			h:Section(a, "Home").step = 7
			h:Advance(2)
			h:Call(b, "Home.Post", args)
			h:Advance(2)
			expect(h:Reject(b, "Home.Post", args)).toBe("One a day for each ranch.")
			expect(Bag:Count(b, "thing", "toon/cottage")).toBe(1)
			expect(h:Client(a).global.Home.sites[site].mail).toBe(true)
			at[a.UserId] = { x = x, z = z }
			h:Advance(1)
			local got = h:Call(a, "Home.Mail", {}).got
			expect(#got).toBe(1)
			expect(Bag:Count(a, "thing", "toon/cottage")).toBe(1)
			expect(h:Client(a).global.Home.sites[site].mail).toBeNil()
		end)

		it("wants to get up only with eight lights, and waits for a Hill", function()
			local h, _, _, families, did = boot()
			local p, Home = h:Join(), h:System("Home")
			families[p.UserId] = 9
			h:Advance(60)
			expect(Home:Giant(p)).toBe(0) -- he has not opened his eye yet
			did[p.UserId] = "eye"
			h:Advance(3600)
			expect(Home:Giant(p)).toBe(1)
		end)

		it("takes the whole sum of a step, spread over the lands that are open", function()
			local Lands = t.Content("Lands")
			local before = {}
			for id in Lands.OPEN do
				table.insert(before, id)
			end
			local function sums(): { number }
				local list = {}
				for step = 2, #Config.STEPS do
					local _, each, kinds = Rules.share(step)
					table.insert(list, each * kinds)
				end
				return list
			end
			Lands.choose()
			expect(sums()).toEqual({ 20, 60, 120, 200, 325, 480, 700, 1000, 1530 })
			Lands.choose({ "toon", "plush", "jelly" })
			local few, whole = sums(), { 20, 60, 120, 200, 325, 480, 700, 1000, 1530 }
			local short = Rules.cost(5, { ink = 60, jelly = 70, plush = 70 })
			local enough = Rules.cost(5, { ink = 67, jelly = 70, plush = 70 })
			local stones = Rules.cost(5, { ink = 60, jelly = 70, plush = 70 }, 3) -- seven units are missing
			local toofew = Rules.cost(5, { ink = 60, jelly = 70, plush = 70 }, 2)
			Lands.choose(before)
			for index, sum in few do
				expect(sum >= whole[index] and sum < whole[index] + 3).toBe(true)
			end
			expect(short).toBeNil()
			expect(enough.stuffs.ink).toBe(67)
			expect(enough.stones).toBe(0)
			expect(stones.stones).toBe(3)
			expect(stones.stuffs.ink).toBe(60)
			expect(toofew).toBeNil()
			for step = 2, #Config.STEPS do
				expect(Config.BRINGS[step] ~= nil).toBe(true)
			end
		end)

		it("lets the stones of a press lie down where stuff is missing", function()
			local h = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			local laid = 5
			Home:RegisterStones("test", function()
				return laid
			end, function(_, n)
				laid -= n
				return true
			end)
			Bag:Add(p, "star", "all", 5000, "test")
			Bag:Add(p, "stuff", "ink", 10, "test") -- twenty are asked: four stones for the other ten
			h:Advance(1)
			expect(h:Client(p).session.Home.stones).toBe(5)
			h:Call(p, "Home.Step", { to = 2 })
			expect(Home:Step(p)).toBe(2)
			expect(laid).toBe(1)
			expect(Bag:Count(p, "stuff", "ink")).toBe(0)
		end)

		it("carries things on an island up in the air", function()
			local Stack = t.Shared("Home", "Stack")
			local high, wide = Stack.top("made_island")
			local pieces = {
				p1 = { recipe = "made_island", x = 0, z = 0, turn = 0, size = 2 },
				p2 = { recipe = "toon/cottage", x = 1, z = 0, turn = 0, size = 1, on = "p1", at = "top" },
			}
			expect(high).toBe(8)
			local scale = Things.scale(Things.get("made_island"), 2)
			expect(wide * scale > 13).toBe(true)
			expect(Stack.spot(pieces, "p2").y > 20).toBe(true)
			expect((Stack.may(pieces, nil, "toon/cottage", 1, { on = "p1", at = "top", x = -1, z = 0 }))).toBe(
				true
			)
		end)

		it("makes a step wait as long as somebody says why", function()
			local h = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			Bag:Add(p, "star", "all", 5000, "test")
			Bag:Add(p, "stuff", "ink", 200, "test")
			Bag:Add(p, "stuff", "jelly", 200, "test")
			local why = "He has not walked yet."
			Home:RegisterStep("spec", function(_, to)
				return if to >= 3 then why else nil
			end)
			h:Call(p, "Home.Step", { to = 2 })
			h:Advance(2)
			expect(h:Session(p, "Home").held).toBe(why)
			expect(h:Reject(p, "Home.Step", { to = 3 })).toBe(why)
			expect(Bag:Count(p, "stuff", "jelly")).toBe(200)
			why = nil
			h:Advance(2)
			expect(h:Session(p, "Home").held).toBe(false)
			expect(h:Call(p, "Home.Step", { to = 3 }).step).toBe(3)
		end)

		it("brings the first visitor as soon as there is something to look at", function()
			local h, at = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			local site = Home:Site(p)
			at[p.UserId] = { x = site.x, z = site.z }
			h:Advance(60)
			expect(next(Home:Guests(p))).toBeNil()
			Bag:Add(p, "thing", "toon/cottage", 1, "test")
			local slot = h:Call(p, "Home.Place", { recipe = "toon/cottage", x = 10, z = 0, turn = 0 }).slot
			h:Advance(21)
			local _, guest = next(Home:Guests(p))
			expect(guest.slot).toBe(slot)
			expect(guest.gift ~= false).toBe(true)
		end)

		it("hands up a light with the third step, once and for ever", function()
			local grants = t.Content("Big").GRANTS
			local was = grants.step_3
			grants.step_3 = 1
			local h = boot()
			local p, Bag, Big = h:Join(), h:System("Bag"), h:System("Big")
			Bag:Add(p, "star", "all", 5000, "test")
			for _, stuff in { "ink", "jelly", "clay" } do
				Bag:Add(p, "stuff", stuff, 200, "test")
			end
			local pool = Big:Pool(p)
			expect(h:Call(p, "Home.Step", { to = 2 }).light).toBeNil()
			expect(Big:Pool(p)).toBe(pool)
			h:Advance(2)
			expect(h:Call(p, "Home.Step", { to = 3 }).light).toBe(true)
			expect(Big:Pool(p)).toBe(pool + 1)
			h:Advance(2)
			p = h:Rejoin(p, 60)
			expect(Big:Pool(p)).toBe(pool + 1)
			grants.step_3 = was
		end)

		it("lets a stranger fill what a visitor wishes for, and only that far", function()
			local h, at = boot()
			local p, b = h:Join(), h:Join()
			local Home, Big = h:System("Home"), h:System("Big")
			local slot = Home:Add(p, "toon/cottage", 10, 8)
			local key, x, z = Rules.key(p.UserId, slot), Home:Spot(p, 10, 8)
			at[p.UserId], at[b.UserId] = { x = x, z = z }, { x = x, z = z }
			h:Reject(b, "Big.Size", { key = key, size = 1 })
			expect(Big:Size(key)).toBe(0)
			local asked
			Home:RegisterHand("spec", function(player, owner, wanted)
				asked = player == b and owner == p
				return if wanted == slot then 1 else nil
			end)
			h:Advance(1)
			h:Call(b, "Big.Size", { key = key, size = 1 })
			expect(asked).toBe(true)
			expect(Big:Size(key)).toBe(1)
			h:Advance(1)
			h:Reject(b, "Big.Size", { key = key, size = 2 })
			expect(Big:Size(key)).toBe(1)
		end)

		it("makes a toy once, also when the answer got lost, and takes a step", function()
			local h = boot()
			local p, Bag, Home = h:Join(), h:System("Bag"), h:System("Home")
			Bag:Add(p, "star", "all", 1000, "test")
			Bag:Add(p, "stuff", "ink", 60, "test")
			expect(h:Call(p, "Home.Make", { id = "toon_fountain", have = 0 }).count).toBe(1)
			expect(h:Call(p, "Home.Make", { id = "toon_fountain", have = 0 }).count).toBe(1)
			expect(Bag:Count(p, "star", "all")).toBe(820)
			expect(Bag:Count(p, "stuff", "ink")).toBe(51)
			local lights = Home:Lights(p)
			h:Call(p, "Home.Step", { to = 2 })
			h:Advance(2)
			h:Call(p, "Home.Step", { to = 2 })
			expect(Home:Step(p)).toBe(2)
			expect(Home:Lights(p)).toBe(lights + 2)
			expect(Bag:Count(p, "stuff", "ink")).toBe(31)
			expect(Bag:Count(p, "star", "all")).toBe(520)
			expect(Bag:Room(p, "thing")).toBe(Config.POCKET[2] - 1)
		end)
	end)

	describe("Home, rules", function()
		it("has a place for what every champion gives away", function()
			for _, id in { "folk/prize_peg", "folk/prize_ticket", "folk/prize_leaf" } do -- Folk's Cast
				expect((Things.get(id) or {}).kind).toBe("land")
				expect((Rules.again(id))).toBeNil() -- there is only this one
			end
		end)

		it("finds a place for every thing in every size, and the gate stays free", function()
			for step = 1, 10, 3 do
				for _, id in { "toon/cottage", "toon_piano", "toon/sheep", "work_oven" } do
					local thing = Things.get(id)
					for size = 0, 3 do
						local x, z = Rules.near({}, step, id, 0, 60, size)
						expect(x ~= nil and Rules.fits({}, step, id, x, z, size)).toBe(true)
						expect(x * x + (z - 46) ^ 2 >= 64).toBe(true)
						if size > 0 and thing.cap == 3 then
							expect(Things.scale(thing, size) > Things.scale(thing, size - 1)).toBe(true)
						end
					end
				end
			end
			expect(Things.get("toon/land")).toBeNil()
			expect(Things.get("toon/decor_piano")).toBeNil()
			expect(Things.get("nobody/knows")).toBeNil()
		end)

		it("looks from every site through the gate to the middle of the land", function()
			for _, site in t.Content("Lands").SITES do
				local gate = (Rules.frame(site) * t.Roblox.CFrame.new(0, 0, 46)).Position
				expect(gate.X ^ 2 + gate.Z ^ 2 < site.x ^ 2 + site.z ^ 2 - 400).toBe(true)
			end
		end)
	end)
end
