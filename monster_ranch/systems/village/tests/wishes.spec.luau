-- A visitor's wish on real things: it comes, it fits, it pays once, and the hand of a stranger opens for nothing else.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Fits = t.Shared("Home", "Rules"), t.Shared("Village", "Fits")
	local Content = t.Content("Big")

	local function boot(more, others)
		local at = {}
		local stubs: any = {
			Land = {
				Height = function()
					return 0
				end,
			},
			Mount = {
				Where = function(_, player)
					return at[player.UserId]
				end,
				Near = function(_, player, x, z, reach)
					local here = at[player.UserId]
					return here ~= nil and (here.x - x) ^ 2 + (here.z - z) ^ 2 <= reach ^ 2
				end,
				Lead = function(_, player)
					return "m_" .. player.UserId .. "_1"
				end,
			},
			Friends = {
				List = function()
					return { "m1", "m2" }
				end,
				Team = function()
					return { "m1" }
				end,
				Get = function(_, _, id)
					return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
				end,
				Key = function(_, player, id)
					return "m_" .. player.UserId .. "_" .. string.sub(id, 2)
				end,
				Remember = function() end,
			},
		}
		for name, stub in others or {} do
			stubs[name] = stub
		end
		local h = t.TestKernel.new({ systems = { "big", "bag", "home", "village" }, stubs = stubs })
		local p = h:Join()
		local Home = h:System("Home")
		local site = Home:Site(p)
		at[p.UserId] = { x = site.x, z = site.z, r = 0 }
		for _, one in more or { { "toon_fountain", 10, -8 } } do
			Home:Add(p, one[1], one[2], one[3], 0)
		end
		return h, p, at, Home
	end
	local function asks(h, p)
		return h:System("Village"):Asks(p)
	end

	describe("The cloud over a head", function()
		it(
			"never lies under the buttons in the upper corners, and stays where it is anywhere else",
			function()
				local Shown = t.Shared("Village", "Shown")
				expect({ Shown.clear(0, 0, 0.1, 0.12) }).toEqual({ 0, 0 })
				expect({ Shown.clear(-0.9, 0.2, 0.1, 0.12) }).toEqual({ 0, 0 })
				for _, half in { 0.08, 0.2, 0.5, 0.7 } do
					for x = -1, 1, 0.05 do
						for y = -0.9, 1.6, 0.05 do
							local aside, up = Shown.clear(x, y, half, half)
							local atX, atY = x + aside, y + up
							expect(atY + half <= 0.97).toBe(true)
							if atY + half > 0.601 then
								expect(atX - half >= -0.561 and atX + half <= 0.681).toBe(true)
							end
						end
					end
				end
			end
		)
	end)

	describe("A wish at a ranch", function()
		it("is brought by the washer-goose first: a tub one size larger than she is", function()
			local h, p, _, Home = boot()
			local slot = Home:Find(p, "toon_fountain")
			h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 0)
			h:Advance(17)
			local row = asks(h, p).f1
			expect({ row.who, row.wish, row.slot, row.size }).toEqual({ "washer", "tub", slot, 1 })
		end)

		it("is never one for what fits already", function()
			local h, p, _, Home = boot() -- a fountain is as large as a horse by nature
			h:Advance(17)
			local row = asks(h, p).f1
			expect(row.wish ~= "tub").toBe(true)
			expect(Fits.now("tub", 0, Home:Pieces(p), {}).met).toBe(true)
		end)

		it("is met when it has fitted for ten seconds in one piece, and pays once", function()
			local h, p = boot()
			local Big, Bag = h:System("Big"), h:System("Bag")
			local slot = h:System("Home"):Find(p, "toon_fountain")
			local key = Rules.key(p.UserId, slot)
			Big:SetSize(p, key, 0)
			h:Advance(17)
			local row = asks(h, p).f1
			expect({ row.wish, row.slot, row.size }).toEqual({ "tub", slot, 1 })
			Big:SetSize(p, key, 1)
			h:Advance(6)
			expect(asks(h, p).f1.since ~= nil).toBe(true)
			Big:SetSize(p, key, 0) -- it only flashed by
			h:Advance(8)
			expect(asks(h, p).f1.met).toBeNil()
			Big:SetSize(p, key, 1)
			-- What the folk give; a visitor who is content by the way pays with the food of its own land.
			local treats = Bag:Count(p, "treat", "apple")
			h:Advance(12)
			expect(asks(h, p).f1.met ~= nil).toBe(true)
			expect(Bag:Count(p, "treat", "apple")).toBe(treats + 4) -- the first of its kind pays twice
			expect(h:LastEvent(p, "Village.Fitted").payload.wish).toBe("tub")
			h:Advance(30)
			expect(asks(h, p).f1).toBeNil()
			expect(Bag:Count(p, "treat", "apple")).toBe(treats + 4)
			h:Advance(60)
			expect(asks(h, p).f1).toBeNil() -- the next one comes in six hours
			expect(h:Section(p, "Village").thanks.tub).toBe(true)
		end)

		it("of a visitor is one for each visit", function()
			local h, p, _, Home = boot()
			local slot = Home:Find(p, "toon_fountain")
			h:Section(p, "Home").guests.g9 = { line = "budling", stuff = "ink", slot = slot, gift = false }
			h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 0)
			h:Section(p, "Village").asks.g9 = { wish = "tub", g = 0, line = "budling", stuff = "ink" }
			h:Advance(3)
			expect(asks(h, p).g9.size).toBe(1)
			h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 1)
			h:Advance(13)
			expect(asks(h, p).g9.met ~= nil).toBe(true)
			expect(Home:Guests(p).g9.wished).toBe(true)
			h:Advance(60)
			expect(h:Section(p, "Village").asks.g9).toBeNil()
		end)

		it("for another land is asked for when he can walk, and met when he sleeps there", function()
			local walk = { land = "toon", row = nil, on = {} }
			local h, p = boot(nil, {
				Walk = {
					Row = function()
						return walk.row
					end,
					Land = function()
						return walk.land
					end,
					On = function()
						return walk.on
					end,
				},
			})
			local village = h:Section(p, "Village")
			village.asks.f1 = { wish = "sea", g = 0, who = "porter", wants = "jelly" }
			h:Advance(14)
			expect(asks(h, p).f1.wait).toBe("land")
			expect(asks(h, p).f1.wants).toBe("jelly")
			walk.land = "jelly"
			h:Advance(13)
			expect(asks(h, p).f1.met ~= nil).toBe(true)
			-- he sleeps: nobody asks for a ride
			local Config = t.Shared("Village", "Config")
			expect(h:System("Home"):Giant(p) < 3).toBe(true)
			for _ = 1, 12 do
				h:Section(p, "Village").asks.f1 = nil
				h:System("Village"):Call(p)
				local one = h:Section(p, "Village").asks.f1
				expect(one == nil or Config.RIDES[one.wish] == nil).toBe(true)
			end
		end)

		it("a full bag eats nothing: what has no room comes later", function()
			local h, p = boot()
			local Big, Bag = h:System("Big"), h:System("Bag")
			Bag:Add(p, "treat", "berry", 30, "spec")
			local full = Bag:Count(p, "treat")
			expect(Bag:Room(p, "treat")).toBe(0)
			local key = Rules.key(p.UserId, h:System("Home"):Find(p, "toon_fountain"))
			Big:SetSize(p, key, 0)
			h:Advance(17)
			Big:SetSize(p, key, 1)
			h:Advance(13)
			expect(h:LastEvent(p, "Village.Fitted").payload.gives.treat).toBe(4)
			expect(Bag:Count(p, "treat")).toBe(full)
			expect(Bag:Take(p, "treat", "berry", 3, "spec")).toBe(true)
			h:Advance(16)
			expect(Bag:Count(p, "treat")).toBe(full) -- three of four
			Bag:Take(p, "treat", "berry", 5, "spec")
			h:Advance(16)
			expect(Bag:Count(p, "treat")).toBe(full - 4)
			expect(#h:Section(p, "Village").owed).toBe(0)
		end)

		it("waits for ever, also while she is away", function()
			local h, p = boot()
			h:Advance(17)
			local wish = asks(h, p).f1.wish
			p = h:Rejoin(p, 86400 * 3)
			h:Advance(3)
			expect(asks(h, p).f1.wish).toBe(wish)
		end)

		it("never asks for more than she can make, and never says no", function()
			-- A full ranch: four fountains, and of everything that somebody can wish for one piece.
			local Match, Decor = t.Shared("Village", "Match"), t.Content("Decor")
			local all = {
				{ "toon_fountain", 10, -8 },
				{ "toon_fountain", -14, -10 },
				{ "toon_fountain", 22, 8 },
				{ "toon_fountain", -24, 10 },
			}
			for _, wish in t.Shared("Village", "Wishes").List do
				if wish.want and (wish.want.kind or wish.want.words) then
					for _, row in Decor.List do
						if Match.is(row.id, wish.want) then
							table.insert(all, { row.id, (#all * 13) % 60 - 30, (#all * 7) % 50 - 25 })
							break
						end
					end
				end
			end
			local ids = {}
			for id in t.Shared("Village", "Wishes").ById do
				table.insert(ids, id)
			end
			table.sort(ids)
			local shown, borrowed = 0, 0
			for _, lights in { 1, 3, 6, 8, 12 } do
				local h, p, _, Home = boot(all)
				local Big, Village = h:System("Big"), h:Section(p, "Village")
				Big.Pool = function()
					return lights
				end
				Home.Lights = function()
					return 0
				end
				for _, id in ids do
					Village.asks.f1 = { wish = id, g = 0, who = "washer" }
					-- Her lights lie somewhere else: in the first thing that takes them.
					local first = Rules.key(p.UserId, (Home:Find(p, "toon_fountain")))
					for size = 3, 0, -1 do
						if Big:SetSize(p, first, size, true) then
							break
						end
					end
					h:Advance(1.2)
					for _ = 1, 4 do
						local row = asks(h, p).f1
						if not row or row.met or not row.size then
							break
						end
						local cost = Content.cost(row.size)
						if row.pal then
							expect(cost <= lights).toBe(true)
							break
						end
						expect(cost - 1 <= lights).toBe(true) -- a fountain is a horse by nature
						shown += 1
						borrowed += if row.lack then 1 else 0
						expect(h:Call(p, "Village.Fit", { user = p.UserId, name = "f1" }).size).toBe(row.size)
						h:Advance(1.2)
					end
				end
				h:Advance(95)
				expect(Big:Free(p) <= lights and Big:Free(p) >= 0).toBe(true) -- what was lent has gone home
				expect(h:Session(p, "Big").loans).toEqual({})
			end
			expect(shown > 40).toBe(true)
			expect(borrowed > 0).toBe(true)
		end)

		it("what is lent for a thing goes home when the thing is made smaller again", function()
			local h, p, _, Home = boot({ { "toon_fountain", 10, -8 }, { "toon/cottage", -14, 6 } })
			local Big = h:System("Big")
			Big.Pool = function()
				return 8
			end
			Home.Lights = function()
				return 0
			end
			local slot = Home:Find(p, "toon_fountain")
			Big:SetSize(p, Rules.key(p.UserId, (Home:Find(p, "toon/cottage"))), 2) -- her lights lie somewhere else
			h:Section(p, "Village").asks.f1 = { wish = "boat", g = 0, who = "washer" }
			h:Advance(1.2)
			expect(asks(h, p).f1.size).toBe(3)
			for _ = 1, 3 do
				h:Call(p, "Village.Fit", { user = p.UserId, name = "f1" })
				expect(#h:Session(p, "Big").loans > 0).toBe(true)
				Big:SetSize(p, Rules.key(p.UserId, slot), 1)
				expect(h:Session(p, "Big").loans).toEqual({})
				expect(Big:Free(p) <= 8).toBe(true)
				h:Advance(1.2)
			end
		end)

		it("thinks of something else when she has fewer lights than before", function()
			local h, p, _, Home = boot()
			local Big = h:System("Big")
			Home.Lights = function()
				return 0
			end
			Big.Pool = function()
				return 12
			end
			h:Section(p, "Village").asks.f1 = { wish = "boat", g = 0, who = "washer" }
			h:Advance(1.2)
			expect(asks(h, p).f1.size).toBe(3)
			Big.Pool = function()
				return 1
			end
			h:Advance(1.2)
			local row = asks(h, p).f1
			expect(row.wish ~= "boat").toBe(true)
			expect((row.size or 0) < 2).toBe(true)
			expect(h:Section(p, "Village").asks.f1.wish).toBe(row.wish)
		end)

		it("a helper who has too few is lent the rest, and it flies home when the wish is met", function()
			local h, p, at, Home = boot()
			local Big = h:System("Big")
			Big.Pool = function(_, player)
				return if player == p then 12 else 1
			end
			h:Section(p, "Village").asks.f1 = { wish = "boat", g = 0, who = "washer" }
			h:Advance(1.2)
			local q = h:Join()
			local site = Home:Site(p)
			at[q.UserId] = { x = site.x, z = site.z, r = 0 }
			expect(h:Call(q, "Village.Fit", { user = p.UserId, name = "f1" }).size).toBe(3)
			expect(h:LastEvent(q, "Village.Lent").payload.n).toBe(6)
			h:Advance(13)
			expect(asks(h, p).f1.met ~= nil).toBe(true)
			expect(h:LastEvent(q, "Village.Lent").payload.n).toBe(-6)
			expect(Big:Free(q)).toBe(1)
		end)

		it("lets a stranger give exactly the light that is missing, and nothing else", function()
			local h, p, at, Home = boot()
			local Big = h:System("Big")
			local slot = Home:Find(p, "toon_fountain")
			local key = Rules.key(p.UserId, slot)
			Big:Grant(p, "friend")
			h:Advance(17)
			-- She wants to swim: as large as a house, two lights more than the fountain has by nature.
			h:Section(p, "Village").asks.f1.wish = "swim"
			h:Advance(3)
			expect(asks(h, p).f1.size).toBe(2)
			local q = h:Join()
			Big:Grant(q, "friend")
			local site = Home:Site(p)
			at[q.UserId] = { x = site.x + 900, z = site.z, r = 0 }
			expect(h:Reject(q, "Village.Fit", { user = p.UserId, name = "f9" })).toBe(
				"It is not there any more."
			)
			h:Advance(2)
			at[q.UserId] = { x = site.x, z = site.z, r = 0 }
			expect((Big:SetSize(q, key, 3, true))).toBe(false) -- more than was wished
			expect((Big:SetSize(q, Rules.key(p.UserId, "p1"), 1, true))).toBe(false) -- something else
			expect(h:Call(q, "Village.Fit", { user = p.UserId, name = "f1" }).size).toBe(2)
			expect(Big:Free(q)).toBe(Big:Pool(q) - 2)
			h:Advance(13)
			expect(Big:Free(q)).toBe(Big:Pool(q)) -- home again at once
			expect(h:LastEvent(q, "Village.Fitted").payload.helped).toBe(true)
			expect(h:LastEvent(p, "Village.Fitted").payload.helped).toBe(false)
		end)
	end)
end
