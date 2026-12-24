-- The fetching post and its four works, each used once and each with its cheats: the egg cap, the cart, the great hammock and the
-- island on its rope. The stones that a step of a home takes are here as well.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Work", "Config")
	local Rules = t.Shared("Work", "Fetching")
	local Places = t.Shared("Work", "Places")
	local Works = t.Content("Works")
	local Stack = t.Shared("Home", "Stack")

	local function boot()
		local monsters = {
			m1 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
			m3 = { line = "mudpuff", stuff = "ink", coat = false, hat = false, name = "" },
		}
		local w = { at = {}, team = { "m2", "m1" }, asked = {}, wears = true, afoot = false, ridden = true }
		local posts = {}
		local h
		local function key(user, id)
			return "m_" .. user .. "_" .. string.sub(id, 2)
		end
		local Friends = {
			List = function()
				return { "m1", "m2", "m3" }
			end,
			Families = function()
				return 20
			end,
			Team = function()
				return table.clone(w.team)
			end,
			Get = function(_, _, id)
				return monsters[id]
			end,
			Remember = function()
				return 1
			end,
			Key = function(_, p, id)
				return key(p.UserId, id)
			end,
			Of = function(_, body)
				local user, n = string.match(body, "^m_(%d+)_(%d+)$")
				return tonumber(user), n and "m" .. n
			end,
			RegisterPost = function(_, _, fn)
				table.insert(posts, fn)
			end,
		}
		function Friends:Order(_, ids)
			table.clear(w.team)
			for _, id in ids do
				table.insert(w.team, id)
			end
			return true
		end
		function Friends:Leave(p, id)
			h:System("Big"):SetSize(p, key(p.UserId, id), 0)
			table.remove(w.team, table.find(w.team, id))
			return true
		end
		h = t.TestKernel.new({
			systems = { "big", "bag", "home", "work" },
			stubs = {
				Land = {
					Height = function()
						return 20
					end,
					WeatherAt = function()
						return "clear"
					end,
				},
				Mount = {
					Where = function()
						return w.at.x and w.at or nil
					end,
					Near = function(_, _, x, z, reach)
						return w.at.x ~= nil and (w.at.x - x) ^ 2 + (w.at.z - z) ^ 2 < reach * reach
					end,
					Lead = function(_, p)
						return w.ridden and w.team[1] and key(p.UserId, w.team[1]) or nil
					end,
					Afoot = function()
						return w.afoot
					end,
					Busy = function()
						return w.busy
					end,
				},
				Friends = Friends,
				-- What system nests answers is its own matter (its specs): here it is only asked.
				Nests = {
					Cap = function(_, p, egg)
						table.insert(w.asked, { p.UserId, egg or "back" })
						return w.wears
					end,
				},
			},
		})
		h:System("Big"):RegisterKind("m", {
			Look = function(body)
				local user, id = Friends:Of(body)
				local p = user and h.kernel:PlayerByUserId(user)
				if not p or not monsters[id] then
					return nil
				end
				local home = false
				for _, fn in posts do
					home = home or not table.find(w.team, id) and fn(p, id)
				end
				return {
					natural = 0,
					cap = 3,
					owner = user,
					purse = if home then "home" else "hand",
					may = true,
				}
			end,
		})
		w.h = h
		return w
	end

	-- A player whose fetching post stands, with a mudpuff at it.
	local function posted()
		local w = boot()
		local h = w.h
		local p = h:Join()
		h:System("Bag"):Add(p, "star", "all", 500, "test")
		h:Section(p, "Home").step = 8 -- room for a great one
		h:Advance(1.1)
		h:Call(p, "Work.Build", { place = "fetch", have = 1 })
		h:Section(p, "Work").places.fetch = { id = "m3", size = 0, since = 1, work = 0 }
		h:Section(p, "Work").soon = false
		return w, p
	end

	-- So large is the worker now; a night passes, and what was made is there.
	local function made(w, p, size)
		local h = w.h
		local row = h:Section(p, "Work").places.fetch
		row.size, row.done, row.work, row.on = size, nil, 0.9, nil -- a hill alone would take all of a lamp
		h:System("Work"):_night(p, 9 * 3600)
		h:Advance(1.1)
		return h:Call(p, "Work.Fetch").works
	end

	local function use(w, p, what, egg)
		w.h:Advance(1.1)
		return w.h:Invoke(p, "Work.Use", { what = what, key = egg })
	end

	describe("The fetching post", function()
		it("is open, costs its price, and its four works have their shapes and their parts", function()
			expect({ Config.OPEN.fetch, Config.PRICE.fetch }).toEqual({ true, 200 })
			local Recipes = t.Package("Craft.Recipes")
			local list = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)
			local byName = {}
			for _, entry in list do
				byName[entry.name] = entry
			end
			for size = 0, 3 do
				for _, part in Places.picture(Works.At.fetch[size].id) do
					local entry = byName[part.recipe]
					expect({ part.recipe, entry ~= nil }).toEqual({ part.recipe, true })
					if entry.system == "Made" then
						local result = Recipes.compute(entry)
						expect({ part.recipe, Recipes.judge(result) }).toEqual({ part.recipe, {} })
						if part.recipe == "toon/made_island" then
							expect(result.triangles <= 2500).toBe(true)
						end
					end
				end
			end
		end)

		it("shows a great one and a thought with all their parts", function()
			local function names(id)
				local list = {}
				for _, part in Places.picture(id) do
					table.insert(list, part.recipe)
				end
				return list
			end
			expect(names("cap")).toEqual({ "nest/cap" })
			expect(names("pinwheel")).toEqual({ "toon/made_pinwheel", "toon/made_pinwheel_top" })
			expect(names("invitation")).toEqual({
				"toon/made_invitation",
				"toon/made_invitation_top",
				"toon/made_invitation_top",
			})
			for _, id in { "chest", "dinnerbell", "hammock" } do
				expect({ id, #Places.made(id).parts }).toEqual({ id, 2 })
			end
			expect(Places.made("chest").parts[2][6]).toBe(-30)
			expect(#Places.made("island").parts).toBe(1)
		end)

		it("who runs into the great hammock is in it, who passes or flies over is not", function()
			expect(Rules.hammock(0, 0, 0, 3.25)).toBe(true)
			expect(Rules.hammock(9, 6, 4, 3.25)).toBe(true)
			expect(Rules.hammock(12, 0, 0, 3.25)).toBe(false)
			expect(Rules.hammock(0, 0, 7, 3.25)).toBe(false)
			expect(Rules.hammock(0, 14, 0, 3.25)).toBe(false)
		end)
	end)

	describe("One size, one work", function()
		it("a kitten knits the cap: it goes onto one egg; refused it stays on the line", function()
			local w, p = posted()
			local h = w.h
			expect(made(w, p, 0)).toEqual({ { id = "cap", uses = 1 } })
			w.wears = false -- it wears one already, or lies at home while she is out
			expect(use(w, p, "cap").err).toBe("No egg can wear it just now.")
			expect(h:System("Work"):Line(p).cap).toBe(1)
			w.wears = true
			expect(use(w, p, "cap", "e3").ok).toBe(true)
			expect(w.asked[#w.asked]).toEqual({ p.UserId, "e3" })
			expect(h:System("Work"):Line(p).cap).toBeNil()
			-- twice: nests is not even asked
			local asked = #w.asked
			expect(use(w, p, "cap").err).toBe("Not just now.")
			-- somebody else, who has none
			expect(use(w, h:Join(2002, "Other"), "cap", "e3").err).toBe("Not just now.")
			expect(#w.asked).toBe(asked)
		end)

		it("a horse makes a cart for three rides: three things more while one is hitched", function()
			local w, p = posted()
			local h = w.h
			local Bag, Work = h:System("Bag"), h:System("Work")
			expect(made(w, p, 1)).toEqual({ { id = "cart", uses = 3 } })
			local room, treats = Bag:Room(p, "thing"), Bag:Room(p, "treat")
			w.ridden = false
			expect(use(w, p, "cart").err).toBe("Ride the one who shall pull it.")
			w.ridden, w.afoot = true, true
			expect(use(w, p, "cart").err).toBe("Ride the one who shall pull it.")
			w.afoot = false
			expect({ Work:Line(p).cart, Bag:Room(p, "thing") }).toEqual({ 3, room })
			expect(use(w, p, "cart").ok).toBe(true)
			expect({ Work:Line(p).cart, Bag:Room(p, "thing"), Bag:Room(p, "treat") }).toEqual({
				2,
				room + Config.CART.room,
				treats,
			})
			expect(use(w, p, "cart").err).toBe("It is already hitched.")
			expect(Work:Line(p).cart).toBe(2)
			expect(h:Client(p).global.Work.carts["u" .. p.UserId] ~= nil).toBe(true)
			p = h:Rejoin(p, 60)
			h:Advance(1.1)
			expect(h:Client(p).global.Work.carts["u" .. p.UserId] ~= nil).toBe(true)
			h:Advance(Config.CART.seconds)
			expect(h:Client(p).global.Work.carts["u" .. p.UserId]).toBeNil()
			expect({ Bag:Room(p, "thing"), h:Section(p, "Work").cart }).toEqual({ room })
		end)

		it("a house knots the great hammock, a hill pulls up the island that carries 25 places", function()
			local w, p = posted()
			local h = w.h
			local Home = h:System("Home")
			expect(made(w, p, 2)).toEqual({}) -- a great one does not go onto the line
			local _, hammock = Home:Find(p, "made_hammock")
			expect(hammock and hammock.size).toBe(2)
			made(w, p, 3)
			local slot, island = Home:Find(p, "made_island")
			expect(island and island.size).toBe(3)
			local high, wide = Stack.top("made_island")
			expect({ high, wide }).toEqual({ 8, 4.6 })
			local pieces, free = Home:Pieces(p), 0
			for x = -Stack.EDGE, Stack.EDGE do
				for z = -Stack.EDGE, Stack.EDGE do
					local where = { on = slot, at = "top", x = x, z = z }
					free += if Stack.may(pieces, nil, "made_flower", 0, where) then 1 else 0
				end
			end
			expect(free).toBe(25)
			-- somebody else's ranch has none of it
			local q = h:Join(2002, "Other")
			expect(Home:Find(q, "made_island")).toBeNil()
		end)
	end)

	describe("Stones and a step of the home", function()
		it(
			"the home counts what the press has stacked, takes it for a step, and only what is there",
			function()
				local w, p = posted()
				local h = w.h
				local Work = h:System("Work")
				local save = h:Section(p, "Work")
				save.crate.stone = 5.5
				h:Advance(1.1)
				expect(h:Session(p, "Home").stones).toBe(5)
				-- back to the first step, so that the next one is the cheapest
				h:Section(p, "Home").step = 1
				h:System("Bag"):Add(p, "star", "all", 100, "test")
				h:Advance(1.1)
				expect(h:Reject(p, "Home.Step", { to = 2 })).toBe("Not enough for that yet.") -- 20 units want 7 stones
				expect(Work:Stones(p)).toBe(5)
				save.crate.stone = 9.25
				h:Advance(1.1)
				h:Call(p, "Home.Step", { to = 2 })
				expect({ h:Section(p, "Home").step, Work:Stones(p) }).toEqual({ 2, 2 })
			end
		)
	end)
end
