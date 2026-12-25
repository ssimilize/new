-- The herds on the server: they live, they are told in eight bytes, nobody can ask them for anything.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Herd, Config = t.Shared("Wild", "Herd"), t.Shared("Wild", "Config")
	local Lands, Calendar = t.Content("Lands"), t.Content("Calendar")
	local CODE = Herd.CODE

	-- With all nine lands, or only with some of them (content/Lands.choose).
	local function world(more, lands)
		Lands.choose(lands)
		t.Shared("Land", "Ground").Forget()
		local at = {} -- [player] = { x, z, r, size, stuff }
		local Mount = {
			Where = function(_, player)
				return at[player]
			end,
			Lead = function(_, player)
				return at[player] and "x_" .. player.UserId
			end,
			Noticed = function(_, player)
				return if at[player] and at[player].stuff == "fluff" then 0.25 else 1
			end,
			Busy = function()
				return nil
			end,
			Within = function(_, x, z, reach)
				local list = {}
				for player, place in at do
					if (place.x - x) ^ 2 + (place.z - z) ^ 2 < reach * reach then
						table.insert(list, player)
					end
				end
				return list
			end,
		}
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends", "wild" },
			stubs = { Mount = Mount, Home = more and more.Home },
			startTime = 1_800_000_720,
		})
		h:System("Big"):RegisterKind("x", {
			Look = function(key)
				for player, place in at do
					if key == "x_" .. player.UserId then
						return { natural = place.size or 0, cap = 3, owner = false, may = false }
					end
				end
				return nil
			end,
		})
		local Wild = h:System("Wild")
		-- To an hour of the day.
		local function hour(want)
			local now = h:System("Land"):Hour()
			h:Advance(((want - now) % 24) * Lands.DAY / 24)
		end
		return h, Wild, at, hour
	end

	-- Advance goes a second at a time; who turns, walks or answers needs the beat of a real server.
	local function live(h, seconds)
		for _ = 1, math.ceil(seconds * 30) do
			h:Advance(1 / 30)
		end
	end

	local function rows(h, player)
		local got = h.adapters.log.streams[player]
		local packet = got and got["Wild.Herd"]
		local list = {}
		if packet then
			for i = 4, buffer.len(packet.packet) - Herd.ROW, Herd.ROW do
				local id, x, z, r, size, act = Herd.read(packet.packet, i)
				list[id] = { id = id, x = x, z = z, r = r, size = size, act = act }
			end
		end
		return list, packet
	end

	-- A quiet kitten-sized one alone on level ground near the middle of Toon.
	local function one(h, Wild, more)
		local row = { line = "staticat", stuff = "ink", size = 1, x = 300, z = 10 }
		for k, v in more or {} do
			row[k] = v
		end
		local key = Wild:Spawn(row)
		h:Advance(0.2)
		return key
	end

	describe("Wild", function()
		it("has about six hundred, each family at home in its land", function()
			local _, Wild = world()
			local stats = Wild:Stats()
			expect(stats.all > 450 and stats.all < 800).toBe(true)
			for _, row in Wild:Near(0, 0, 5000) do
				expect(Lands.at(row.x, row.z) == row.land).toBe(true)
			end
		end)

		it("has two families visiting every land, and lets them go when their three days are over", function()
			local h, Wild = world()
			local function guests()
				local seen, count = {}, 0
				for _, land in Lands.List do
					for _, row in Wild:Near(land.x, land.z, Lands.SIDE) do
						if row.guest and row.land == land.id then
							seen[row.line] = land.id
							count += 1
							expect(row.stuff).toBe(land.stuff)
						end
					end
				end
				return seen, count
			end
			local function check()
				local day = Calendar.day(h.adapters.Clock.Now())
				local seen = guests()
				for _, land in Lands.List do
					for _, line in Calendar.guests(day, land.id) do
						expect(seen[line]).toBe(land.id)
						seen[line] = nil
					end
				end
				expect(next(seen)).toBe(nil) -- nobody has stayed too long
				return day
			end
			local day = check()
			local n = Config.GUESTS.n
			expect(select(2, guests())).toBe(18 * (n[1] + n[2] + n[3] + n[4]))
			h.adapters.setTime(h.adapters.Clock.Unix() + 86400)
			h:Advance(75) -- the new day is seen within a minute, a sleeping herd is looked at every fifth second
			expect(check()).toBe(day + 1)
		end)

		it("lives only in the lands that are open", function()
			local h, Wild = world(nil, Lands.FIRST)
			local open, guests = {}, {}
			for _, row in Wild:Near(0, 0, 5000) do
				expect(Lands.open(row.land)).toBe(true)
				open[row.land] = true
				if row.guest then
					guests[row.line] = true
				end
			end
			for _, land in Lands.FIRST do
				expect(open[land]).toBe(true)
			end
			local n = 0
			for _ in guests do
				n += 1
			end
			expect(n).toBe(18) -- nine from under the cloud, nine of the open lands visit each other
			-- Whoever has none of its family sees the cloud on its head.
			local p = h:Join()
			local function cloud(key)
				return h:Call(p, "Wild.Who", { ids = { tonumber(string.match(key, "%d+")) } }).rows[1].cloud
			end
			local guest, resident
			for _, row in Wild:Near(0, 0, 5000) do
				guest = guest or row.guest and Calendar.creeps(row.line) and row
				resident = resident or not row.guest and row
			end
			expect(cloud(guest.key)).toBe(true)
			expect(cloud(resident.key)).toBe(nil)
			h:System("Friends"):Page(p, guest.line, guest.stuff)
			h:Advance(2)
			expect(cloud(guest.key)).toBe(nil)
			for line in guests do
				expect(Lands.open(t.Content("Lines").ById[line].world)).toBe(Calendar.creeps(line) == nil)
			end
		end)

		it("sleeps where nobody is", function()
			local h, Wild, at = world()
			local p = h:Join()
			h:Advance(1)
			expect(Wild:Stats().awake).toBe(0)
			expect((rows(h, p))).toEqual({})
			at[p] = { x = 335, z = 330, r = 0 }
			h:Advance(5) -- the herds take turns, one a step
			expect(Wild:Stats().awake > 0).toBe(true)
			expect(next((rows(h, p))) ~= nil).toBe(true)
		end)

		it("tells a player only of those near him, whole again in half a second", function()
			local h, Wild, at, hour = world()
			local p = h:Join()
			hour(12)
			at[p] = { x = 250, z = 250, r = 0 }
			h:Advance(2)
			local told = {}
			for _ = 1, 6 do
				h:Advance(0.1)
				for id, row in rows(h, p) do
					told[id] = row
				end
			end
			local all = 0
			for _, row in Wild:Near(250, 250, Config.SEEN[1] - 6) do
				all += 1
				expect(told[row.id] ~= nil).toBe(true)
				expect(math.abs(told[row.id].x - row.x) < 8).toBe(true)
			end
			expect(all > 5).toBe(true)
			for _, row in told do
				expect((row.x - 250) ^ 2 + (row.z - 250) ^ 2 < (Config.SEEN[row.size + 1] + 6) ^ 2).toBe(true)
			end
		end)

		it("stands still in a fight, for one at a time", function()
			local h, Wild, at = world()
			local p = h:Join()
			at[p] = { x = 300, z = 40, r = 0 }
			local key = one(h, Wild)
			expect(Wild:Hold(key, "ring")).toBe(true)
			expect(Wild:Hold(key, "hold")).toBe(false)
			local x = Wild:Get(key).x
			h:Advance(20)
			expect(Wild:Get(key).x).toBe(x)
			expect(Wild:Get(key).act).toBe("held")
			Wild:Free(key)
			h:Advance(1)
			expect(Wild:Hold(key, "ring")).toBe(true)
		end)

		it("is met once a day, also by who leaves and comes back", function()
			local h, Wild = world()
			local p = h:Join()
			local key = one(h, Wild)
			expect(Wild:Meet(p, key)).toBe(true)
			expect(Wild:Meet(p, key)).toBe(false)
			p = h:Rejoin(p, 60) or p
			expect(Wild:Meet(p, key)).toBe(false)
			h:Advance(86400)
			expect(Wild:Meet(p, key)).toBe(true)
		end)

		it("says who they are, but not of one that came for somebody else", function()
			local h, Wild = world()
			local p, q = h:Join(), h:Join()
			local mine = Wild:Get(one(h, Wild, { only = p.UserId, way = "hiccups" }))
			expect(h:Call(p, "Wild.Who", { ids = { mine.id } }).rows).toEqual({
				{ id = mine.id, line = "staticat", stuff = "ink", coat = false, way = "hiccups" },
			})
			expect(h:Call(q, "Wild.Who", { ids = { mine.id } }).rows).toEqual({})
			h:Leave(p)
			expect(Wild:Get(mine.key)).toBe(nil)
		end)

		it("goes when its time is over and nobody looks", function()
			local h, Wild, at = world()
			local p = h:Join()
			at[p] = { x = 300, z = 40, r = 0 }
			local key = one(h, Wild, { life = 5 })
			local id = Wild:Get(key).id
			h:Advance(7)
			expect(Wild:Get(key) ~= nil).toBe(true) -- before her eyes nobody vanishes
			at[p].x = 1500
			h:Advance(3)
			expect(Wild:Get(key)).toBe(nil)
			expect(Wild:Stats().all > 0 and id > 0).toBe(true)
		end)

		it("gives its lights away only in its sleep", function()
			local h, Wild, at, hour = world()
			local Big = h:System("Big")
			local p = h:Join()
			hour(12)
			at[p] = { x = 335, z = 330, r = 0 }
			h:Advance(1)
			local big
			for _, row in Wild:Near(335, 330, 90) do
				big = big or row.line == "budling" and row.size == 1 and row or nil
			end
			expect((Big:May(p, big.key, 0, true))).toBe(false)
			hour(23)
			h:Advance(30)
			expect((Big:May(p, big.key, 0, true))).toBe(true)
			Big:SetSize(p, big.key, 0, true)
			expect(Wild:Get(big.key).size).toBe(0)
			h:Advance(120)
			expect(Wild:Get(big.key).size).toBe(1)
		end)

		it("grows a new one when nobody looks", function()
			local h, Wild, at = world()
			local p = h:Join()
			local before = Wild:Stats().all
			at[p] = { x = 335, z = 330, r = 0 }
			h:Advance(1)
			Wild:Remove(Wild:Near(335, 330, 200)[1].key, "friend")
			h:Advance(Config.GROW + 5)
			expect(Wild:Stats().all).toBe(before - 1)
			at[p] = { x = -600, z = -600, r = 0 }
			h:Advance(5)
			expect(Wild:Stats().all).toBe(before)
		end)

		it("wears the weather its front has brought, and takes it into a fight", function()
			local h, Wild = world()
			local Land = h:System("Land")
			h:Join()
			local near = Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = 0, z = 0 })
			local far = Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = 500, z = 0 })
			local own =
				Wild:Spawn({ line = "staticat", stuff = "ink", coat = "frost", size = 1, x = 6, z = 0 })
			Land:SetWeather("toon", "clear", 60)
			h:Advance(1)
			expect(Wild:Get(near).coat).toBe(false)
			Land:SetWeather("toon", "golden", 60, { x = 0, z = 0 })
			h:Advance(2)
			expect({ Wild:Get(near).coat, Wild:Get(far).coat, Wild:Get(own).coat }).toEqual({
				"golden",
				false,
				"frost",
			})
			h:Advance(10)
			expect(Wild:Get(far).coat).toBe("golden")
			Wild:Hold(near, "ring")
			Land:SetWeather("toon", "clear", 60)
			h:Advance(1)
			expect({ Wild:Get(near).coat, Wild:Get(far).coat }).toEqual({ "golden", false })
			Wild:Free(near)
			expect(Wild:Get(near).coat).toBe(false)
		end)

		it("brings those of the night out at noon under a shadow", function()
			local h, Wild, at, hour = world()
			local p = h:Join()
			at[p] = { x = -330, z = -300, r = 0 } -- the inklets, up from 18 to 6
			hour(12)
			h:Advance(3)
			local function awake()
				local n = 0
				for _, row in Wild:Near(-330, -300, 120) do
					if row.line == "inklet" and row.act ~= "sleep" and row.act ~= "sit" then
						n += 1
					end
				end
				return n
			end
			expect(awake()).toBe(0)
			local Land = h:System("Land")
			local real = Land.WeatherAt
			Land.WeatherAt = function()
				return "shadow"
			end
			live(h, 20)
			expect(awake() > 0).toBe(true)
			Land.WeatherAt = real
			h:Advance(3)
			live(h, 55)
			expect(awake()).toBe(0)
		end)

		it(
			"hangs wet socks on the roofs at night, and one drops down before whoever stands under it",
			function()
				local h, Wild, at, hour = world(nil, Lands.FIRST)
				local p = h:Join()
				at[p] = { x = -330, z = -200, r = 0, land = "toon" }
				hour(22)
				live(h, 4)
				local function hanging()
					local found = {}
					for _, row in Wild:Near(-330, -300, 140) do
						if row.line == "inklet" and row.act == "hang" then
							table.insert(found, row)
						end
					end
					return found
				end
				local up = hanging()
				for _ = 1, 9 do -- they may be out for a walk or a drink just then: a minute and a half at the most
					local small = false
					for _, row in up do
						small = small or row.size == 1
					end
					if #up >= 3 and small then
						break
					end
					live(h, 10)
					up = hanging()
				end
				expect(#up >= 3).toBe(true)
				local Land = h:System("Land")
				for i, row in up do
					-- At a cottage each, and no two in one place.
					local near = 1e9
					for _, thing in Land:Things(row.x, row.z, 24) do
						if thing.recipe == "toon/cottage" then
							near = math.min(near, math.sqrt((thing.x - row.x) ^ 2 + (thing.z - row.z) ^ 2))
						end
					end
					expect(near < 13).toBe(true)
					for k = i + 1, #up do
						expect(math.abs(up[k].x - row.x) + math.abs(up[k].z - row.z) > 3).toBe(true)
					end
				end
				local one
				for _, row in up do
					one = one or row.size == 1 and row
				end
				at[p].x, at[p].z = one.x - math.sin(one.r) * 5, one.z - math.cos(one.r) * 5
				local came = false
				for _ = 1, 16 do
					live(h, 0.5)
					came = came or Wild:Get(one.key).act ~= "hang"
				end
				expect(came).toBe(true)
			end
		)

		it(
			"lets the cometkits sleep in the lamps of the beanstalk and fall down as stars at night",
			function()
				local h, Wild, at, hour = world(nil, Lands.FIRST)
				local p = h:Join()
				at[p] = { x = 0, z = -205, r = 0, land = "toon" }
				hour(12)
				live(h, 4)
				local function acts()
					local found = {}
					for _, row in Wild:Near(-200, -140, 420) do
						if row.line == "cometkit" and row.size == 1 then
							found[row.act] = (found[row.act] or 0) + 1
						end
					end
					return found
				end
				expect(acts()).toEqual({ lamp = 4 })
				hour(21)
				-- They fall one after the other into the clearing of their herd, where one sees them best (Glade), and stay together there.
				local fell, down = 0, 0
				for _ = 1, 60 do
					live(h, 0.5)
					fell = math.max(fell, acts().comet or 0)
					local n = 0
					for _, row in Wild:Near(0, -205, 80) do
						n += if row.line == "cometkit"
								and row.act ~= "comet"
								and row.act ~= "lamp"
							then 1
							else 0
					end
					down = math.max(down, n)
				end
				expect(fell > 0).toBe(true)
				expect(acts().lamp).toBe(nil)
				expect(down >= 3).toBe(true)
			end
		)

		it(
			"brings the tempestrays in from the sea when it thunders, also when they slept, and lets them go after",
			function()
				local h, Wild, at, hour = world(nil, Lands.FIRST)
				local home, Land = Lands.ById.jelly, h:System("Land")
				local p = h:Join()
				at[p] = { x = home.x + 60, z = home.z + 330, r = 0, land = "jelly" }
				hour(3)
				live(h, 3)
				local function skims(): (number, number)
					local n, far = 0, 0
					for _, row in Wild:Near(home.x + 60, home.z + 400, 340) do
						if row.line == "tempestray" and row.size == 1 and row.act == "skim" then
							n += 1
							far = math.max(far, row.z - home.z)
						end
					end
					return n, far
				end
				expect((skims())).toBe(0)
				Land:SetWeather("jelly", "thunder", 60)
				local most, out = 0, 0
				for _ = 1, 40 do
					live(h, 1)
					local n, far = skims()
					most, out = math.max(most, n), math.max(out, far)
				end
				expect(most >= 12).toBe(true)
				expect(out > 420).toBe(true) -- they were out where it is deep
				Land:SetWeather("jelly", "clear", 60)
				live(h, 6)
				expect((skims())).toBe(0)
			end
		)

		it("sleeps under the grass of a hill until a kitten has walked about on it", function()
			local h, Wild, at, hour = world(nil, Lands.FIRST)
			local Land = h:System("Land")
			local p = h:Join()
			at[p] = { x = 430, z = 300, r = 0, land = "toon" }
			hour(12)
			live(h, 3)
			local function sleeper(): any
				for _, row in Wild:Near(430, 430, 9) do
					if row.size == 3 then
						return row
					end
				end
				return nil
			end
			expect(sleeper().act).toBe("sleep")
			expect(Land:Height(430, 430) - Land:Floor(430, 430) > 40).toBe(true)
			at[p].size = 1
			at[p].x, at[p].z = 432, 440
			live(h, 9)
			expect(sleeper().act).toBe("sleep") -- a horse it does not even feel
			-- Before its face one eye opens, and closes when she goes.
			at[p].x, at[p].z = 430 - 80 * math.sin(math.rad(135)), 430 - 80 * math.cos(math.rad(135))
			live(h, 2)
			expect(sleeper().act).toBe("doze")
			at[p].x, at[p].z = 432, 440
			live(h, 4)
			expect(sleeper().act).toBe("sleep")
			at[p].size = 0
			local seen = {}
			for _ = 1, 40 do
				live(h, 0.5)
				seen[sleeper().act] = true
			end
			expect(seen).toEqual({ sleep = true, doze = true, sneeze = true, lie = true })
			expect(sleeper().act).toBe("sleep")
		end)

		it("keeps the mochibuns in their pockets, and ties the drizzlets to strings", function()
			local h, Wild, at, hour = world(nil, Lands.FIRST)
			local home = Lands.ById.plush
			local p = h:Join()
			local function count(line, act, x, z)
				at[p] = { x = home.x + x, z = home.z + z + 60, r = 0, land = "plush" }
				live(h, 4)
				local n = 0
				for _, row in Wild:Near(home.x + x, home.z + z, 110) do
					n += if row.line == line and row.act == act then 1 else 0
				end
				return n
			end
			hour(12)
			-- Noon: both herds sleep, whoever finds room in a pocket sleeps in it.
			expect(count("mochibun", "tuck", -120, 150) >= 7).toBe(true)
			expect(count("mochibun", "tuck", -100, -170) >= 3).toBe(true)
			expect(count("mochibun", "pocket", -100, -170)).toBe(0)
			hour(16)
			expect(count("drizzlet", "float", -60, 400) >= 5).toBe(true)
			-- In the evening the horses are up and look out of them.
			hour(20)
			local out = 0
			for _ = 1, 12 do
				out = math.max(out, count("mochibun", "pocket", -100, -170))
			end
			expect(out >= 2).toBe(true)
		end)

		it("sends somebody new running to her in her first great weather", function()
			local h, Wild, at = world()
			local Land, Friends = h:System("Land"), h:System("Friends")
			local p = h:Join()
			at[p] = { x = 0, z = 0, r = 0, size = 0, land = "toon" }
			Wild:Spawn({ line = "mochibun", stuff = "ink", size = 0, x = 60, z = 0 })
			Land:SetWeather("toon", "clear", 60)
			h:Advance(3)
			local was = {}
			for _, row in Wild:Near(0, 0, 25) do
				was[row.key] = true
			end
			-- Who asks her now, of those who were not beside her before?
			local function asks(seconds)
				for _ = 1, seconds * 30 do
					h:Advance(1 / 30)
					for _, row in Wild:Near(0, 0, 14) do
						if row.act == "bow" and not was[row.key] then
							return row
						end
					end
				end
				return nil
			end
			Land:SetWeather("toon", "golden", 120, { x = 0, z = 0 })
			local one = asks(25)
			expect(one ~= nil).toBe(true)
			expect({ one.coat, one.size, Friends:Has(p, one.line) }).toEqual({ "golden", 0, false })
			expect(Friends:Looks(p)).toEqual({})
			Friends:Page(p, one.line, "ink", "golden")
			expect(Friends:Looks(p)).toEqual({ golden = true })
			expect(Friends:Has(p, one.line)).toBe(true)
		end)

		it("knows one body by one key, and pays a meeting once a game day, on every server", function()
			local h, Wild = world()
			local p = h:Join()
			local key = Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = 0, z = 0 })
			expect(Wild:Get((string.gsub(key, "w_", "w_00")))).toBe(nil)
			expect({ Wild:Meet(p, key), Wild:Meet(p, key) }).toEqual({ true, false })
			local more = 0
			for _ = 1, 12 do
				local one = Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = 0, z = 0 })
				more += if Wild:Meet(p, one) then 1 else 0
			end
			expect(more).toBe(Config.MEETS - 1)
			h:Advance(Lands.DAY)
			expect(Wild:Meet(p, key)).toBe(true)
		end)

		it("loses a baby near who can be a hill, and it finds its herd behind her", function()
			local h, Wild, at, hour = world()
			local Big, Friends = h:System("Big"), h:System("Friends")
			local p = h:Join()
			hour(10)
			at[p] = { x = 0, z = 0, r = 0, size = 0, land = "toon" }
			local function baby()
				for _, row in Wild:Near(at[p].x, at[p].z, 420) do
					if row.way == "lostBaby" then
						return row
					end
				end
				return nil
			end
			h:Advance(30)
			expect(baby()).toBe(nil) -- three lights are no hill yet
			for _, reason in { "friend", "jelly", "clay", "plush", "foil", "painted" } do
				Big:Grant(p, reason)
			end
			-- Others of its family may live or visit here: its own herd are those who come with it.
			local before = {}
			for _, row in Wild:Near(0, 0, 3000) do
				before[row.key] = true
			end
			h:Advance(60)
			local one = baby()
			expect(one ~= nil).toBe(true)
			expect((one.x ^ 2 + one.z ^ 2) > Config.SEEN[1] ^ 2).toBe(true) -- nobody sees it come
			local mother
			for _, row in Wild:Near(one.x, one.z, 480) do
				if row.line == one.line and row.size == 2 and not before[row.key] and not mother then
					mother = row
				end
			end
			expect(mother ~= nil).toBe(true)

			-- As a kitten one is nobody.
			at[p].x, at[p].z = one.x + 20, one.z
			h:Advance(20)
			local was = Wild:Get(one.key)
			expect((was.x - one.x) ^ 2 + (was.z - one.z) ^ 2 < 90 ^ 2).toBe(true)
			expect(#Friends:List(p)).toBe(1)

			-- As a hill one is its mother. She goes to the herd, not faster than small feet.
			at[p].size = 3
			-- At the true beat of the server: in a long step it ticks only once, and small feet would hardly move.
			local beat = 1 / (Config.RATE * Config.PARTS)
			for _ = 1, 120 / beat do
				local dx, dz = mother.x - at[p].x, mother.z - at[p].z
				local d = math.sqrt(dx * dx + dz * dz)
				if d > 4 then
					at[p].x += dx / d * 8 * beat
					at[p].z += dz / d * 8 * beat
				end
				h:Advance(beat)
				if #Friends:List(p) > 1 then
					break
				end
			end
			local got = Friends:Get(p, "m2")
			expect(got ~= nil).toBe(true)
			expect({ got.line, got.way, got.stuff, got.start }).toEqual({ one.line, "lostBaby", "ink", 0 })
			expect(Friends:Knows(p, one.line)).toBe(true)
			expect(Wild:Get(one.key)).toBe(nil)
			expect(Wild:Ready(p, "lostBaby")).toBe(false)
			h:Advance(60)
			expect(baby()).toBe(nil) -- it rests
		end)

		it("has a bowl at the gate: lights in, two hours away, and somebody sits in it", function()
			local tells = {}
			local h, Wild, at = world({
				Home = {
					Morning = function(_, name, fn)
						tells[name] = fn
					end,
					Spot = function(_, _player, x, z)
						return x, z
					end,
				},
			})
			local Friends, Big = h:System("Friends"), h:System("Big")
			local p = h:Join()
			at[p] = { x = 0, z = 30, r = 0, land = "toon" }
			h:Reject(p, "Wild.Bowl", { lights = 1 }) -- the first evening is not over
			h:Advance(Config.BOWL.after + 5)
			h:Reject(p, "Wild.Bowl", { lights = 3 }) -- she has only one
			h:Advance(2)
			h:Reject(p, "Wild.Bowl", { lights = 2 })
			h:Advance(2)
			at[p].z = -40
			h:Reject(p, "Wild.Bowl", { lights = 1 }) -- from afar
			at[p].z = 40
			h:Advance(2)
			h:Call(p, "Wild.Bowl", { lights = 1 })
			expect(Big:Free(p)).toBe(1) -- lent only while she is away
			h:Advance(30)
			expect(#Friends:List(p)).toBe(1)
			at[p] = nil
			local was = p
			p = h:Rejoin(p, 600) or p
			at[was], at[p] = nil, { x = 0, z = -40, r = 0, land = "toon" }
			h:Advance(5)
			expect(#Wild:Near(9, 48, 30)).toBe(0) -- too early
			expect(tells.bowl(p)).toBe(nil)
			at[p] = nil
			was = p
			p = h:Rejoin(p, Config.BOWL.away) or p
			at[was], at[p] = nil, { x = 0, z = 38, r = 0, land = "toon" }
			h:Advance(5)
			local there = Wild:Near(9, 48, 20)[1]
			expect({ there.way, there.size, there.line, there.only }).toEqual({
				"puddle",
				1,
				"twinklet",
				p.UserId,
			})
			expect(tells.bowl(p)).toEqual({ x = 9, z = 48, act = "hop" }) -- in the morning it says so
			expect(Wild:Get(there.key).act).toBe("curl") -- she wakes beside it: it waits for her first step
			at[p].z = 42
			live(h, 3)
			expect(Wild:Get(there.key).act).toBe("wave") -- its moment
			expect(Friends:Get(p, "m2")).toBe(nil)
			h:Advance(Config.BOWL.moment + 1)
			local got = Friends:Get(p, "m2")
			expect(got ~= nil).toBe(true)
			expect({ got.line, got.way, got.start }).toEqual({ "twinklet", "puddle", 1 })
			h:Reject(p, "Wild.Bowl", { lights = 1 }) -- it is still warm
		end)

		it("leaves one that came with a way alone: it never asks to play by itself", function()
			local h, Wild, at, hour = world()
			local p = h:Join()
			hour(12)
			at[p] = { x = 30, z = 30, r = 0, land = "toon" }
			local key =
				Wild:Spawn({ line = "mossbun", stuff = "ink", size = 0, x = 34, z = 30, way = "hiccups" })
			for _ = 1, 40 do
				h:Advance(1)
				local act = Wild:Get(key).act
				expect(act ~= "bow" and act ~= "boop").toBe(true)
			end
		end)

		it(
			"lets nine families creep out early, one every second day of her own, from under a blanket",
			function()
				local h, Wild, at = world(nil, Lands.FIRST)
				local Friends = h:System("Friends")
				local p = h:Join()
				at[p] = { x = 0, z = 0, r = 0, land = "toon" }
				h:Advance(3)
				local function blankets()
					return h:Client(p).session.Wild.blankets
				end
				local knots = {}
				for line, one in blankets() do
					expect(Calendar.creeps(line) ~= nil).toBe(true)
					table.insert(knots, one.knots)
				end
				table.sort(knots)
				expect(knots).toEqual({ 0, 2, 4, 6, 8, 10, 12, 14, 16 })
				local first, second
				for line, one in blankets() do
					if one.knots == 0 then
						first = line
					elseif one.knots == 2 then
						second = line
					end
				end
				local function one(line, reach): any
					for _, row in Wild:Near(blankets()[line].x, blankets()[line].z, reach) do
						if row.line == line and row.guest then
							return row
						end
					end
					return nil
				end
				-- One of that family that came for its own reasons does not lie under any blanket.
				local own = Wild:Spawn({ line = second, stuff = "ink", size = 0, x = 60, z = 60 })
				expect(Wild:Waits(p, own)).toBe(false)
				Wild:Remove(own, "time")
				-- Not due: it takes no notice of her, whatever she does, and nobody may start anything with it.
				at[p].x, at[p].z = blankets()[second].x, blankets()[second].z
				for _ = 1, 40 do
					h:Advance(0.5)
					for _, row in Wild:Near(at[p].x, at[p].z, 80) do
						if row.line == second and row.guest then
							expect(Wild:Waits(p, row.key)).toBe(true)
						end
					end
				end
				expect(blankets()[second].knots).toBe(2)
				expect(h:LastEvent(p, "Wild.Woke")).toBe(nil)
				-- Due: it comes out when she is there, and not before.
				local x, z = blankets()[first].x, blankets()[first].z
				local key = one(first, 120).key
				expect(Wild:Waits(p, key)).toBe(true)
				at[p].x, at[p].z = x, z
				live(h, 5)
				expect(h:LastEvent(p, "Wild.Woke").payload.line).toBe(first)
				expect(blankets()[first]).toBe(nil)
				expect(Wild:Waits(p, key)).toBe(false)
				local asked = false
				for _ = 1, 60 do
					live(h, 0.5)
					for _, row in Wild:Near(x, z, 40) do
						asked = asked or row.line == first and row.act == "bow"
					end
				end
				expect(asked).toBe(true)
				-- Two days later the next one is due, and whoever is in her book is under none.
				h.adapters.setTime(h.adapters.Clock.Unix() + 2 * 86400)
				at[p].x, at[p].z = 0, 0
				h:Advance(62)
				expect(blankets()[second].knots).toBe(0)
				Friends:Page(p, second, "ink")
				h:Advance(2)
				expect(blankets()[second]).toBe(nil)
				expect(blankets()[first]).toBe(nil)
			end
		)

		it("keeps three marks, and no more", function()
			local h, Wild = world()
			local p = h:Join()
			for i = 1, 3 do
				expect(Wild:Mark(p, "bowl", i, 0)).toBe(true)
			end
			expect(Wild:Mark(p, "bowl", 4, 0)).toBe(false)
			p = h:Rejoin(p, 100) or p
			expect(#Wild:Marks(p)).toBe(3)
			Wild:Unmark(p, Wild:Marks(p)[1])
			expect(Wild:Marks(p)[1].x).toBe(2)
			expect(Wild:Marks(p)[1].land).toBe("toon")
		end)
	end)

	describe("Herd", function()
		it("says one monster in eight bytes", function()
			local data = buffer.create(8)
			Herd.write(data, 0, 65535, -1949.94, 1200.06, 3.1, 3, CODE.arrive)
			local id, x, z, r, size, act = Herd.read(data, 0)
			expect({ id, size, act }).toEqual({ 65535, 3, CODE.arrive })
			expect(math.abs(x + 1949.94) < 0.04 and math.abs(z - 1200.06) < 0.04).toBe(true)
			expect(math.abs(r - 3.1) < 0.02).toBe(true)
		end)
	end)
end
