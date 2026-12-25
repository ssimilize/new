-- What people may do to each other at a ranch (design/wild/PEOPLE.md), what a home pays once, and a question that comes twice.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Guests = t.Shared("Home", "Config"), t.Shared("Home", "Guests")

	local function boot()
		local at, hidden, hear = {}, {}, nil
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Hud = {
					Init = function(ctx)
						hear = ctx
					end,
					Hidden = function(_, a, b)
						return hidden[a.UserId .. "_" .. b.UserId] == true
							or hidden[b.UserId .. "_" .. a.UserId] == true
					end,
				},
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
					Put = function(_, p, x, y, z)
						at[p.UserId] = { x = x, y = y, z = z }
					end,
				},
				Friends = {
					List = function()
						return { "m1", "m2", "m3" }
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
				},
			},
		})
		local a, b = h:Join(), h:Join()
		local Home = h:System("Home")
		local function go(p, owner, x, z)
			local X, Z = Home:Spot(owner, x, z)
			at[p.UserId] = { x = X, y = 0, z = Z }
		end
		go(a, a, 0, 0)
		go(b, a, 0, 40)
		h:Advance(1)
		local function hide(by, who, on)
			hidden[by.UserId .. "_" .. who.UserId] = if on then true else nil
			h.kernel.Bus:Publish("Hud.Hid", { by = by.UserId, who = who.UserId, on = on })
			h:Step()
		end
		local function inside(p, owner)
			local one = at[p.UserId]
			return Home:Owner(one.x, one.z, one.y) == owner
		end
		return h, a, b, go, hide, inside, hear
	end

	describe("Home, people", function()
		it("ends everything between two when one hides the other, and says no more than 'not now'", function()
			local h, a, b, go, hide, inside = boot()
			local Home, Bag = h:System("Home"), h:System("Bag")
			local before = Home:Lights(a)
			h:Section(a, "Home").step = Config.BOX.step
			before = Home:Lights(a)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			go(b, a, 0, 42)
			h:Call(b, "Home.Light", { user = a.UserId, on = true })
			h:Call(b, "Home.Tuck", { user = a.UserId, name = "m2" })
			expect(Home:Lights(a)).toBe(before + 1)
			expect(Home:May(b, a)).toBe(true)
			expect(h:Section(a, "Home").tucks.m2).toEqual({ user = b.UserId }) -- an id, never a name
			h:Advance(1)
			hide(a, b, true)
			expect(Home:May(b, a)).toBe(false)
			expect(h:Section(a, "Home").invited["u" .. b.UserId]).toBeNil()
			expect(h:Section(a, "Home").tucks.m2).toBeNil()
			expect(Home:Lights(a)).toBe(before)
			expect(inside(b, a)).toBe(false)
			Bag:Add(b, "thing", "toon/sheep", 1, "test")
			go(b, a, Config.GATE.x + Config.BOX.x, Config.GATE.z + Config.BOX.z)
			for action, args in
				{
					["Home.Light"] = { user = a.UserId, on = true },
					["Home.Tuck"] = { user = a.UserId, name = "m3" },
					["Home.Post"] = { site = Home:Site(a).id, id = "toon/sheep" },
				}
			do
				h:Advance(1)
				go(b, a, Config.GATE.x + Config.BOX.x, Config.GATE.z + Config.BOX.z)
				expect(h:Reject(b, action, args)).toBe("Not just now.")
			end
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(1)
			h:Advance(1)
			expect(h:Reject(b, "Home.Invite", { user = a.UserId, on = true })).toBe("Not just now.")
			hide(a, b, false)
			expect(Home:Open(b, a)).toBe(true)
			expect(Home:May(b, a)).toBe(false) -- the invitation does not come back by itself
		end)

		it("keeps outside who was walked out, until the next day or an invitation", function()
			local h, a, b, go, _, inside = boot()
			local Home = h:System("Home")
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:Advance(1)
			h:Call(a, "Home.Out", { user = b.UserId })
			expect(inside(b, a)).toBe(false)
			expect(Home:May(b, a)).toBe(false)
			go(b, a, 0, 30)
			h:Advance(4)
			expect(inside(b, a)).toBe(false) -- once more, by herself
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			expect(Home:Open(b, a)).toBe(true)
			h:Advance(1)
			go(b, a, 0, 30)
			h:Call(a, "Home.Out", { user = b.UserId })
			expect(Home:Open(b, a)).toBe(false)
			h:Advance(86400)
			expect(Home:Open(b, a)).toBe(true)
		end)

		it("puts a present into the letterbox once, and only an id with it", function()
			local h, a, b, go = boot()
			local Home, Bag = h:System("Home"), h:System("Bag")
			h:Section(a, "Home").step = Config.BOX.step
			Bag:Add(b, "thing", "toon/sheep", 2, "test")
			go(b, a, Config.GATE.x + Config.BOX.x, Config.GATE.z + Config.BOX.z)
			h:Call(b, "Home.Post", { site = Home:Site(a).id, id = "toon/sheep" })
			h:Step()
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(1)
			local mail = h:Section(a, "Home").mail
			expect(#mail).toBe(1)
			expect(mail[1].user).toBe(b.UserId)
			expect(mail[1].from).toBeNil()
			local got = h:Call(a, "Home.Mail", {}).got
			expect(got[1].from).toBe(b.DisplayName)
			expect(Bag:Count(a, "thing", "toon/sheep")).toBe(1)
		end)
	end)

	describe("Home, what it pays", function()
		it("gives stars for each new kind of thing once for ever, and visitors bring things", function()
			local h, a = boot()
			local Bag = h:System("Bag")
			Bag:Add(a, "thing", "toon/sheep", 3, "test")
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			local stars = Bag:Count(a, "star", "all")
			local function place(recipe, x)
				h:Advance(1)
				return h:Call(a, "Home.Place", { recipe = recipe, x = x, z = 10, turn = 0 }).slot
			end
			local slot = place("toon/sheep", 10)
			expect(Bag:Count(a, "star", "all")).toBe(stars + Config.KIND)
			expect(h:LastEvent(a, "Home.First").payload.slot).toBe(slot)
			place("toon/sheep", 20)
			expect(Bag:Count(a, "star", "all")).toBe(stars + Config.KIND)
			place("toon/cottage", -10)
			expect(Bag:Count(a, "star", "all")).toBe(stars + 2 * Config.KIND)
			h:Advance(1)
			h:Call(a, "Home.Away", { slot = slot })
			place("toon/sheep", 10)
			expect(Bag:Count(a, "star", "all")).toBe(stars + 2 * Config.KIND)
			for period = 1, 200 do
				for _, guest in Guests.pick(h:Section(a, "Home").pieces, {}, a.UserId, period, 2) do
					expect(guest.gift.kind ~= "star").toBe(true)
				end
			end
		end)

		it("does what was asked twice only once", function()
			local h, a = boot()
			local Bag, Home = h:System("Bag"), h:System("Home")
			Bag:Add(a, "thing", "toon/sheep", 3, "test")
			local args = { recipe = "toon/sheep", x = 10, z = 10, turn = 0, ask = 1 }
			local first = h:Call(a, "Home.Place", args).slot
			h:Advance(1)
			expect(h:Call(a, "Home.Place", args).slot).toBe(first)
			expect(Bag:Count(a, "thing", "toon/sheep")).toBe(2)
			h:Advance(1)
			local copy = h:Call(a, "Home.Copy", { slot = first, ask = 2 }).slot
			h:Advance(1)
			expect(h:Call(a, "Home.Copy", { slot = first, ask = 2 }).slot).toBe(copy)
			expect(Bag:Count(a, "thing", "toon/sheep")).toBe(1)
			h:Advance(1)
			h:Call(a, "Home.Away", { slot = copy, ask = 3 })
			h:Advance(1)
			h:Call(a, "Home.Away", { slot = copy, ask = 3 }) -- no "it is not there any more"
			expect(Bag:Count(a, "thing", "toon/sheep")).toBe(2)
			expect(Home:Pieces(a)[copy]).toBeNil()
		end)
	end)

	describe("Home, the one underneath", function()
		it("dreams of a Hill after an hour of play, or by the next day", function()
			for _, seconds in { 3700, 86400 } do
				local h, a, _, go = boot()
				local Home = h:System("Home")
				local save = h:Section(a, "Home").giant
				save.at = 1
				go(a, a, 200, 200) -- not at home
				h:Advance(600)
				expect(Home:Giant(a)).toBe(1)
				h:Advance(seconds)
				expect(Home:Giant(a)).toBe(2)
				go(a, a, 0, 0)
				h:Advance(21)
				expect(Home:Giant(a)).toBe(3)
			end
		end)
	end)
end
