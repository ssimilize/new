-- What a guest can leave behind at a friend's ranch, and what goes back when an invitation ends.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Undo, Config =
		t.Shared("Home", "Rules"), t.Shared("Home", "Undo"), t.Shared("Home", "Config")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot()
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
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
		return h, a, b, go
	end

	describe("Home, the book of what a guest did", function()
		it("gives back the last ten minutes, the newest first, and only once", function()
			local book = Undo.new()
			book:Note(1, 2, { how = "move", slot = "p1" }, 0)
			book:Note(1, 2, { how = "move", slot = "p2" }, 500)
			book:Note(1, 2, { how = "move", slot = "p3" }, 590)
			book:Note(1, 3, { how = "move", slot = "p4" }, 590)
			local list = book:Take(1, 2, 650)
			expect(#list).toBe(2)
			expect(list[1].slot).toBe("p3")
			expect(#book:Take(1, 2, 650)).toBe(0)
			expect(#book:Take(1, 3, 650)).toBe(1)
			for index = 1, Undo.MOST + 50 do
				book:Note(1, 2, { how = "move", slot = "p" .. index }, 700)
			end
			expect(#book:Take(1, 2, 700)).toBe(Undo.MOST)
		end)
	end)

	describe("Home, a light at a friend's gate", function()
		it("makes the home one light richer till the morning, and both are thanked once", function()
			local h, a, b, go = boot()
			local Home, Bag = h:System("Home"), h:System("Bag")
			local before = Home:Lights(a)
			go(b, a, 0, 0)
			expect(h:Reject(b, "Home.Light", { user = a.UserId, on = true })).toBe("It is too far away.")
			go(b, a, 0, 42)
			h:Advance(1)
			h:Call(b, "Home.Light", { user = a.UserId, on = true })
			expect(Home:Lights(a)).toBe(before + 1)
			h:Advance(1)
			h:Call(b, "Home.Light", { user = a.UserId, on = true }) -- the answer got lost: still one
			expect(Home:Lights(a)).toBe(before + 1)
			local site = Home:Site(a).id
			expect(#h:Client(a).global.Home.sites[site].left).toBe(1)
			local function treats(p)
				return Bag:Count(p, "treat")
			end
			local mine, hers = treats(a), treats(b)
			h:Advance(1)
			expect(h:Call(a, "Home.Found", { user = b.UserId }).n > 0).toBe(true)
			expect(h:Section(a, "Home").gave.got["light_" .. b.UserId]).toBe(true) -- in the save, so another server knows
			expect(treats(a) > mine and treats(b) > hers).toBe(true)
			expect(h:LastEvent(b, "Home.Found") ~= nil).toBe(true)
			mine = treats(a)
			h:Advance(1)
			expect(h:Call(a, "Home.Found", { user = b.UserId }).n).toBe(0)
			expect(treats(a)).toBe(mine)
			-- What was made large with it sinks back when it flies home.
			Bag:Add(a, "thing", "toon/cottage", 1, "test")
			local slot = h:Call(a, "Home.Place", { recipe = "toon/cottage", x = 10, z = 8, turn = 0 }).slot
			local Big = h:System("Big")
			while Big:Free(a, "home") > 0 do
				local spare = Big:Free(a, "home")
				for other, piece in Home:Pieces(a) do
					if
						spare > 0
						and piece.size < 2
						and Big:SetSize(a, Rules.key(a.UserId, other), piece.size + 1)
					then
						break
					end
				end
				if Big:Free(a, "home") == spare then
					break
				end
			end
			expect(Home:Pieces(a)[slot] ~= nil).toBe(true)
			h:Advance(1700) -- a day of the land and a little
			expect(Home:Lights(a)).toBe(before)
			expect(Big:Free(a, "home") >= 0).toBe(true)
			expect(h:Client(a).global.Home.sites[site].left).toBeNil()
		end)

		it("burns at one gate at a time, three at most, and she may take it home", function()
			local h, a, b, go = boot()
			local Home = h:System("Home")
			local before = Home:Lights(a)
			h:Call(b, "Home.Light", { user = a.UserId, on = true })
			h:Advance(1)
			h:Call(b, "Home.Light", { user = a.UserId, on = false })
			expect(Home:Lights(a)).toBe(before)
			for index = 1, Config.LIGHT.most + 1 do
				local p = h:Join()
				go(p, a, 0, 42)
				h:Advance(1)
				if index > Config.LIGHT.most then
					expect(h:Reject(p, "Home.Light", { user = a.UserId, on = true })).toBe(
						"Three lights burn here already."
					)
				else
					h:Call(p, "Home.Light", { user = a.UserId, on = true })
				end
			end
			h:Leave(a) -- all of them fly home, nobody's light is gone
			h:Advance(2)
			expect(Home:Lights(b)).toBe(before)
		end)
	end)

	describe("Home, a first hill by a friend's light", function()
		it(
			"hangs a picture with the other face on both walls, once, and none for a hill alone or in a round",
			function()
				local h, a, b = boot()
				local Big = h:System("Big")
				local key = "m_" .. a.UserId .. "_1"
				local givers: any = nil
				Big.Givers = function()
					return givers
				end
				local function hill(p, which)
					h.kernel.Bus:Publish("Big.Sized", p, { key = which, size = 3, was = 2 })
					h:Advance(1)
				end
				hill(a, key) -- a round
				expect(h:Section(a, "Home").hill).toBe(false)
				givers = { b.UserId }
				hill(a, "m_" .. b.UserId .. "_1") -- not hers
				expect(h:Section(a, "Home").hill).toBe(false)
				hill(a, key)
				hill(a, key)
				expect(h:Section(a, "Home").pairs).toEqual({ b.UserId })
				expect(h:Section(b, "Home").pairs).toEqual({ a.UserId })
				expect(h:LastEvent(a, "Home.Picture").payload.user).toBe(b.UserId)
				expect(h:LastEvent(b, "Home.Picture").payload.user).toBe(a.UserId)
				givers = {}
				hill(b, "m_" .. b.UserId .. "_1") -- by herself
				expect(h:Section(b, "Home").hill).toBe(true)
				expect(#h:Section(b, "Home").pairs).toBe(1)
				a = h:Rejoin(a, 60)
				expect(h:Section(a, "Home").pairs).toEqual({ b.UserId })
			end
		)
	end)

	describe("Home, the second step", function()
		it("is not offered before she has been under a Hill", function()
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
							return {}
						end,
						Team = function()
							return {}
						end,
						Get = function()
							return nil
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. id
						end,
					},
					Hills = {},
				},
			})
			local p = h:Join()
			h:Advance(1.1)
			local why = "First look under a Hill."
			expect(h:Session(p, "Home").held).toBe(why)
			expect(h:Reject(p, "Home.Step", { to = 2 })).toBe(why)
			h.kernel.Bus:Publish("Friends.Remembered", p, { id = "m1", kind = "hollow" })
			h:Advance(1.1)
			expect(h:Session(p, "Home").held).toBe(false)
			p = h:Rejoin(p, 60)
			h:Advance(1.1)
			expect(h:Session(p, "Home").held).toBe(false)
		end)
	end)

	describe("Home, tucked in", function()
		it("keeps the blanket until the owner takes it off, also over night, and says who it was", function()
			local h, a, b = boot()
			local Home = h:System("Home")
			expect(h:Reject(b, "Home.Tuck", { user = a.UserId, name = "m1" })).toBe(
				"It is not there any more."
			) -- walks with her
			h:Advance(1)
			h:Call(b, "Home.Tuck", { user = a.UserId, name = "m2" })
			a = h:Rejoin(a, 3600)
			h:Advance(1)
			local site = Home:Site(a).id
			expect(h:Client(a).global.Home.sites[site].tucks.m2).toBe(b.UserId)
			for _, one in h:Session(a, "Home").pranks or {} do
				expect(table.find(one.who, "m2")).toBeNil() -- it sleeps
			end
			local X, Z = Home:Spot(a, 0, 0)
			h:System("Mount"):Put(a, X, 0, Z)
			local news = h:Call(a, "Home.Tuck", { user = a.UserId, name = "m2" })
			expect(news.from).toBe(b.DisplayName)
			h:Advance(1)
			expect(h:Client(a).global.Home.sites[site].tucks).toBeNil()
		end)
	end)

	describe("Home, an invitation taken back", function()
		it("sets back what the guest has moved, put down, put away and resized", function()
			local h, a, b, go = boot()
			local Home, Bag, Big = h:System("Home"), h:System("Bag"), h:System("Big")
			Home:RegisterLights("spec", function()
				return 20
			end)
			local moved = Home:Add(a, "toon/cottage", 10, 8)
			local away = Home:Add(a, "toon/sunflower", -20, 8)
			local again = Home:Add(a, "toon/sheep", -20, -20)
			expect(Big:SetSize(a, Rules.key(a.UserId, away), 1)).toBe(true)
			local was = table.clone(Home:Pieces(a)[moved])
			local old = table.clone(Home:Pieces(a)[away])
			Bag:Add(b, "thing", "toon/sheep", 1, "test")
			go(b, a, 0, 0)
			h:Call(a, "Home.Invite", { user = b.UserId, on = true })
			h:Advance(1)
			local x, z = Rules.near(Home:Pieces(a), Home:Step(a), "toon/cottage", 16, -8, was.size, moved)
			h:Call(b, "Home.Move", { slot = moved, x = x, z = z, turn = 5 })
			h:Call(b, "Home.Away", { slot = away })
			x, z = Rules.near(Home:Pieces(a), Home:Step(a), "toon/sheep", 0, -20, 0)
			local gift = h:Call(b, "Home.Place", { recipe = "toon/sheep", x = x, z = z, turn = 0 }).slot
			x, z = Rules.near(Home:Pieces(a), Home:Step(a), "toon/sheep", -24, -10, 0, again)
			h:Call(b, "Home.Move", { slot = again, x = x, z = z, turn = 0 })
			h:Advance(2)
			x, z = Rules.near(Home:Pieces(a), Home:Step(a), "toon/sheep", -14, 14, 0, again)
			h:Call(a, "Home.Move", { slot = again, x = x, z = z, turn = 0 }) -- the owner likes it better here
			h:Call(b, "Big.Size", { key = Rules.key(a.UserId, moved), size = 1 })
			h:Advance(2)
			local news = h:Call(a, "Home.Invite", { user = b.UserId, on = false })
			expect(news.back).toBe(4)
			local pieces = Home:Pieces(a)
			expect(pieces[moved].x).toBe(was.x)
			expect(pieces[moved].z).toBe(was.z)
			expect(pieces[moved].turn).toBe(was.turn)
			expect(pieces[moved].size).toBe(was.size)
			expect(pieces[gift]).toBeNil()
			expect(Bag:Count(b, "thing", "toon/sheep")).toBe(1)
			expect(pieces[again].x).toBe(x)
			local _, back = Home:Find(a, "toon/sunflower")
			expect(back.x).toBe(old.x)
			expect(back.z).toBe(old.z)
			expect(back.size).toBe(1)
			expect(Bag:Count(a, "thing", "toon/sunflower")).toBe(0)
		end)
	end)

	describe("Home, on a guest's phone", function()
		it("shows the lantern with a face, and a blanket under which one sleeps on", function()
			local h, a, b = boot()
			local c = t.ClientHarness.new(h, b)
			local home = c.kernel:Get("Home")
			c:Advance(0.5, FRAME)
			c.character.PrimaryPart.CFrame = Rules.frame(h:System("Home"):Site(a)) * CFrame.new(0, 3, 40)
			c:Advance(4, FRAME)
			local yard = home:Yard(a.UserId)
			expect(yard ~= nil).toBe(true)
			local left, tuck = yard.extras.left, yard.extras.tuck
			local function inside(fn)
				local got
				c.world:Run(function()
					got = fn()
				end)
				return got
			end
			local toast = yard.ctx.UI.Toast
			local said = {}
			yard.ctx.UI.Toast = function(what)
				table.insert(said, tostring(what.Text))
				return toast(what)
			end
			if not inside(function()
				return left:Light(true)
			end) then
				error("no light: " .. table.concat(said, " / "))
			end
			c:Advance(1.5, FRAME)
			expect(left.all[b.UserId] ~= nil).toBe(true)
			expect(yard.extras.folk.all.m2 ~= nil).toBe(true)
			inside(function()
				tuck:Do("m2")
			end)
			c:Advance(1.5, FRAME)
			expect(tuck.all.m2 ~= nil).toBe(true)
			expect(yard.extras.folk.all.m2.asleep).toBe(true)
			c:Advance(6, FRAME)
			expect(yard.extras.folk.all.m2.asleep).toBe(true)
			h:Advance(1)
			expect(inside(function()
				return left:Light(false)
			end)).toBe(true)
			c:Advance(1.5, FRAME)
			expect(left.all[b.UserId]).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
