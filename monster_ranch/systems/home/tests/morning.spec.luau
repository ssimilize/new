-- The server's half of her morning (previews/reports/away.md, points 5 to 8): who is told first, whether she was missed, what somebody has
-- kept for her, and the flower that opened while she was away.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Pranks = t.Shared("Home", "Config"), t.Shared("Home", "Pranks")
	local DAY = 86400

	local function boot(friends: number?)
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
					Families = function()
						return 20
					end,
					List = function()
						return table.move({ "m1", "m2", "m3", "m4", "m5" }, 1, 1 + (friends or 4), 1, {})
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
		local Home = h:System("Home")
		local p = h:Join()
		at[p.UserId] = { x = 0, y = 0, z = 0 }
		h:Advance(3)
		local function back(seconds: number)
			p = h:Rejoin(p, seconds)
			at[p.UserId] = { x = 0, y = 0, z = 0 }
			h:Advance(3)
			return p
		end
		local function names(): { string }
			local list = {}
			for n, one in h:Session(p, "Home").morning or {} do
				list[n] = one.name
			end
			return list
		end
		return h, Home, back, names, at
	end

	local function says(Home, name: string)
		Home:Morning(name, function(player)
			local x, z = Home:Spot(player, 0, 0)
			return { x = x, z = z, act = "hop" }
		end)
	end

	describe("Home, the morning", function()
		it(
			"is told in the order of the list, a stranger after the village, the scenes last, four at most",
			function()
				local _, Home, back, names = boot()
				says(Home, "village")
				says(Home, "stranger")
				back(16 * 3600)
				local list = names()
				expect({ list[1], list[2] }).toEqual({ "village", "stranger" })
				expect({ string.match(list[3], "^prank"), string.match(list[4], "^prank") }).toEqual({
					"prank",
					"prank",
				})
				says(Home, "nests")
				says(Home, "sack")
				says(Home, "bowl")
				back(16 * 3600)
				expect(names()).toEqual({ "bowl", "sack", "nests", "village" })
				expect(#names()).toBe(Config.TELLS)
			end
		)

		it("counts how much she was missed, also beyond the seven days of the kernel", function()
			local h, _, back = boot()
			for seconds, missed in
				{ [16 * 3600] = 0, [3 * DAY] = 1, [13 * DAY] = 1, [14 * DAY] = 2, [90 * DAY] = 2 }
			do
				local p = back(seconds)
				expect({ seconds, h:Session(p, "Home").missed }).toEqual({ seconds, missed })
			end
		end)

		it(
			"when she was missed they dance round the one they have built, and that is told before all",
			function()
				for friends = 1, 4, 3 do
					local h, Home, back, names = boot(friends)
					says(Home, "bowl")
					for days = 3, 6 do
						local p = back(days * DAY)
						local first = h:Session(p, "Home").morning[1]
						expect(first.act).toBe("doll")
						expect(names()[2]).toBe("bowl")
					end
				end
			end
		)

		it("picks the one that is wished for, and nobody twice", function()
			for day = 1, 40 do
				local list = Pranks.pick(day, 7, { "m1", "m2", "m3", "m4" }, "doll")
				expect({ #list, list[1].id, Pranks.ById[list[2].id].kind }).toEqual({ 2, "doll", "needs" })
				local seen = {}
				for _, one in list do
					for _, name in one.who do
						expect(seen[name]).toBeNil()
						seen[name] = true
					end
				end
			end
			expect(#Pranks.pick(1, 7, {}, "doll")).toBe(0)
		end)

		it("a flower that opened while she was away says a word where it stands, once", function()
			local h, Home, back, names = boot()
			local p = back(1)
			local save = h:Section(p, "Home")
			save.pieces.p50 =
				{ recipe = Config.SEED.id, x = 10, z = 8, turn = 0, size = 0, glow = Config.SEED.hours }
			p = back(16 * 3600)
			local at = table.find(names(), "bloom")
			expect(at ~= nil).toBe(true)
			local tell = h:Session(p, "Home").morning[at]
			local x, z = Home:Spot(p, 10, 8)
			expect({ tell.x, tell.z, tell.act }).toEqual({ x, z, "bloom" })
			back(16 * 3600)
			expect(table.find(names(), "bloom")).toBeNil()
		end)
	end)

	describe("Home, what somebody has kept for her", function()
		it("waits for ever, never two, and is given once at home", function()
			local h, Home, back, _, at = boot()
			local Bag = h:System("Bag")
			local p = back(13 * DAY)
			expect(h:Section(p, "Home").kept).toBe(false)
			expect(h:Reject(p, "Home.Kept", {})).toBe("Not just now.")
			p = back(14 * DAY)
			local gift = table.clone(h:Section(p, "Home").kept)
			expect({ gift.kind, gift.n }).toEqual({ "thing", 1 })
			expect(h:Section(p, "Home").kinds[gift.id]).toBeNil()
			local land = t.Content("Decor").ById[gift.id].world
			expect(t.Content("Lands").open(land)).toBe(true)
			p = back(60 * DAY)
			expect(h:Section(p, "Home").kept).toEqual(gift)
			at[p.UserId] = { x = 0, y = 0, z = 0 }
			expect(h:Reject(p, "Home.Kept", {})).toBe("It is too far away.")
			local x, z = Home:Spot(p, 0, 0)
			at[p.UserId] = { x = x, y = 0, z = z }
			h:Advance(1)
			expect(h:Call(p, "Home.Kept", {}).gift).toEqual(gift)
			expect(Bag:Count(p, "thing", gift.id)).toBe(1)
			h:Advance(1)
			expect(h:Reject(p, "Home.Kept", {})).toBe("Not just now.")
			expect(Bag:Count(p, "thing", gift.id)).toBe(1)
			p = back(16 * 3600)
			expect(h:Section(p, "Home").kept).toBe(false)
		end)

		it("stays when the bag is full", function()
			local h, Home, back, _, at = boot()
			local p = back(20 * DAY)
			local Bag = h:System("Bag")
			Bag:Add(p, "thing", "toon/sheep", Bag:Room(p, "thing"), "test")
			local x, z = Home:Spot(p, 0, 0)
			at[p.UserId] = { x = x, y = 0, z = z }
			expect(h:Reject(p, "Home.Kept", {})).toBe("The bag is full.")
			expect(h:Section(p, "Home").kept ~= false).toBe(true)
		end)
	end)
end
