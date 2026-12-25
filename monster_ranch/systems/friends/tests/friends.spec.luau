-- The friends of a player: Big Mama from the first minute, the team, names, coats, what each can hold, and what a cheat gets.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Memories, Lines = t.Content("Memories"), t.Content("Lines")
	local Config = t.Shared("Friends", "Config")

	local function world(stubs)
		local h = t.TestKernel.new({ systems = { "big", "friends" }, stubs = stubs })
		local Friends, Big = h:System("Friends"), h:System("Big")
		-- Puts the figure of a player somewhere, as the engine would.
		local function stand(player, x, z)
			local root = { CFrame = t.Roblox.CFrame.new(x, 3, z) }
			player.Character = {
				FindFirstChild = function(_, name)
					return if name == "HumanoidRootPart" then root else nil
				end,
			}
		end
		return h, Friends, Big, stand
	end
	local function wild(line, more)
		local new = { line = line or "budling", stuff = "ink", way = "giveBack", start = 1 }
		for k, v in more or {} do
			new[k] = v
		end
		return new
	end

	describe("Friends", function()
		it("gives everybody Big Mama, once, without a fuss", function()
			local h, Friends, Big = world()
			local p = h:Join()
			expect(Friends:Team(p)).toEqual({ "m1" })
			local mama = Friends:Get(p, "m1")
			expect({ mama.line, mama.stuff, mama.way, mama.start }).toEqual({ "staticat", "ink", "mama", 3 })
			expect(Friends:Holds(p, "m1")).toBe(3)
			expect(#h:Events(p, "Friends.Joined")).toBe(0)
			local key = Friends:Key(p, "m1")
			expect({ Friends:Of(key) }).toEqual({ p.UserId, "m1" })
			h:Call(p, "Big.Size", { key = key, size = 1 })
			expect(Big:Size(key)).toBe(1)
			p = h:Rejoin(p, 100) or p
			expect(Friends:List(p)).toEqual({ "m1" })
		end)

		it("lets a new friend walk along while there is room", function()
			local h, Friends = world()
			local p = h:Join()
			for _ = 1, 3 do
				Friends:Join(p, wild())
			end
			expect(Friends:Team(p)).toEqual({ "m1", "m2", "m3" })
			expect(Friends:List(p)).toEqual({ "m1", "m2", "m3", "m4" })
			expect(h:LastEvent(p, "Friends.Joined").payload.id).toBe("m4")
			expect(h:Client(p).profile.Friends.book.budling_ink).toBe(1)
		end)

		it("rides only friends, each once", function()
			local h, Friends = world()
			local p, q = h:Join(), h:Join()
			Friends:Join(p, wild())
			expect(h:Call(p, "Friends.Team", { ids = { "m2", "m1" } }).team).toEqual({ "m2", "m1" })
			h:Advance(2)
			h:Reject(p, "Friends.Team", { ids = { "m2", "m2" } })
			h:Advance(2)
			h:Reject(p, "Friends.Team", { ids = { "m9" } })
			h:Advance(2)
			h:Reject(q, "Friends.Team", { ids = { "m2" } })
			expect(Friends:Lead(p)).toBe("m2")
			local no = Friends:RegisterBlock("test", function(_, what)
				return what == "team"
			end)
			h:Advance(2)
			h:Reject(p, "Friends.Team", { ids = { "m1" } })
			no()
		end)

		it("grows with what it has seen: three first times a horse, eight a house, twenty a hill", function()
			local h, Friends = world()
			local p = h:Join()
			local id = Friends:Join(p, wild("budling", { start = 0 }))
			local holds = {}
			for n = 1, 20 do
				expect(Friends:Remember(p, Memories.List[n].id, id)).toBe(n)
				holds[n] = Friends:Holds(p, id)
			end
			expect({ holds[2], holds[3], holds[7], holds[8], holds[19], holds[20] }).toEqual({
				0,
				1,
				1,
				2,
				2,
				3,
			})
			expect(Friends:Remember(p, Memories.List[1].id, id)).toBe(20)
			expect(#h:Events(p, "Friends.Remembered")).toBe(20)
			expect(h:LastEvent(p, "Friends.Remembered").payload.grew).toBe(true)
			expect(Friends:Remember(p, "race")).toBe(21) -- the whole team
			expect(Friends:Get(p, "m1").memories.race ~= nil).toBe(true)
		end)

		it("leaves the team, never the last one", function()
			local h, Friends = world()
			local p = h:Join()
			local id = Friends:Join(p, wild())
			expect(Friends:Leave(p, "m9")).toBe(false)
			expect(Friends:Leave(p, "m1")).toBe(true)
			expect(Friends:Team(p)).toEqual({ id })
			expect(Friends:Leave(p, id)).toBe(false)
			expect(#Friends:List(p)).toBe(2)
			local posted = Friends:RegisterPost("test", function(_, one)
				return one == "m1"
			end)
			-- At work it may be large without standing anywhere, but the hand does not pay: nobody has opened a purse "home" here.
			h:Reject(p, "Big.Size", { key = Friends:Key(p, "m1"), size = 1 })
			posted()
		end)

		it("goes over to somebody else whole, in one go, and is never there twice", function()
			local h, Friends = world()
			local p, q = h:Join(), h:Join()
			local id = Friends:Join(p, wild("budling", { start = 0 }))
			Friends:Remember(p, "race", id)
			h:Call(p, "Friends.Name", { id = id, name = "Pip" })
			expect({ Friends:Move(p, "m1", q) }).toEqual({ nil, "mama" })
			expect({ Friends:Move(p, "m7", q) }).toEqual({ nil, "away" })
			expect({ Friends:Move(p, id, p) }).toEqual({ nil, "away" })
			local new = Friends:Move(p, id, q)
			expect(new).toBe("m2")
			expect(Friends:Get(p, id)).toBe(nil)
			expect(Friends:Team(p)).toEqual({ "m1" })
			local got = Friends:Get(q, new)
			expect({ got.name, got.memories.race ~= nil, got.line }).toEqual({ "", true, "budling" }) -- her word stays with her
			expect(Friends:Team(q)).toEqual({ "m1", "m2" })
			expect({ Friends:Move(p, id, q) }).toEqual({ nil, "away" })
			expect(h:Client(p).profile.Friends.monsters[id]).toBe(nil)
			expect(h:Client(q).profile.Friends.monsters[new].name).toBe("")
		end)

		it(
			"writes the page of who was swapped when it has stayed the night, and swaps with nobody in a fight",
			function()
				local busy
				local h, Friends = world({
					Mount = {
						Busy = function(_, who)
							return busy == who and "ring" or nil
						end,
					},
				})
				local p, q = h:Join(), h:Join()
				local id = Friends:Join(p, wild("mossbun"))
				busy = q
				expect({ Friends:MayMove(p, id, q) }).toEqual({ false, "team" })
				expect({ Friends:Move(p, id, q) }).toEqual({ nil, "team" })
				busy = nil
				expect(Friends:MayMove(p, id, q)).toBe(true)
				local new = Friends:Move(p, id, q)
				local page = "mossbun_" .. Friends:Get(q, new).stuff
				expect(h:Client(q).profile.Friends.book[page]).toBe(nil)
				h:Advance(61)
				expect(h:Client(q).profile.Friends.book[page]).toBe(nil)
				h.adapters.setTime(h.adapters.Clock.Unix() + 86400)
				h:Advance(61)
				expect(h:Client(q).profile.Friends.book[page]).toBe(1)
			end
		)

		it("gives the friend whole when its coat is gone, once and in its own colours", function()
			local h, Friends = world()
			local p = h:Join()
			local before = #Friends:List(p)
			local id = Friends:Join(p, wild("budling", { coat = "a_coat_of_old", tell = true }))
			expect({ #Friends:List(p) - before, Friends:Get(p, id).coat }).toEqual({ 1, false })
			expect(h:Section(p, "Friends").wardrobe.coat_a_coat_of_old).toBe(nil)
			expect(h:Section(p, "Friends").book.budling_ink).toBe(1)
		end)

		it("swaps two at once, or neither", function()
			local h, Friends = world()
			local p, q = h:Join(), h:Join()
			local mine, yours = Friends:Join(p, wild("mossbun")), Friends:Join(q, wild("budling"))
			expect({ Friends:Swap(p, mine, q, "m9") }).toEqual({ nil, nil, "away" })
			expect(Friends:Get(p, mine) ~= nil).toBe(true)
			local there, here = Friends:Swap(p, mine, q, yours)
			expect({ Friends:Get(q, there).line, Friends:Get(p, here).line }).toEqual({ "mossbun", "budling" })
			expect({ Friends:Get(p, mine), Friends:Get(q, yours) }).toEqual({})
		end)

		it("lays aside whom this version does not know, and takes them back", function()
			local h, Friends = world()
			local p = h:Join()
			local save = h:Section(p, "Friends")
			local id = Friends:Join(p, wild("staticat"))
			save.monsters[id].line = "unknown"
			Friends.PlayerAdded(p)
			expect({ Friends:Get(p, id), save.lost[id] ~= nil }).toEqual({ nil, true })
			expect(table.find(save.team, id)).toBe(nil)
			save.lost[id].line = "staticat"
			Friends.PlayerAdded(p)
			expect({ Friends:Get(p, id) ~= nil, next(save.lost) }).toEqual({ true, nil })
		end)

		it("sews a new look won in a great weather at the patch of the land, eight times", function()
			local sewn = {}
			local h, Friends = world({
				Mount = {
					Where = function()
						return { x = 0, z = 0, r = 0 }
					end,
				},
				Story = {
					Sewn = function(_, _, land, piece)
						return sewn[land .. piece] == true
					end,
					Sew = function(_, _, land, piece)
						sewn[land .. piece] = true
						return 0
					end,
				},
			})
			local p = h:Join()
			Friends:Join(p, { line = "staticat", stuff = "ink", way = "nest", coat = "frost", start = 0 })
			expect(next(sewn)).toBe(nil) -- out of an egg
			Friends:Join(
				p,
				{ line = "staticat", stuff = "ink", way = "giveBack", coat = "golden", start = 0 }
			)
			expect(sewn).toEqual({ toonrain1 = true })
			Friends:Join(
				p,
				{ line = "staticat", stuff = "jelly", way = "giveBack", coat = "golden", start = 0 }
			)
			expect(sewn).toEqual({ toonrain1 = true }) -- this family has worn it before
			Friends:Join(p, { line = "mossbun", stuff = "ink", way = "giveBack", coat = "golden", start = 0 })
			expect(sewn).toEqual({ toonrain1 = true, toonrain2 = true })
		end)

		it("can be every body from the first minute, and says what it holds for good", function()
			local h, Friends = world()
			local p = h:Join()
			local id = Friends:Join(p, wild("budling", { start = 0 }))
			h:System("Big"):Grant(p, "friend") -- enough for a house
			h:Call(p, "Friends.Team", { ids = { id, "m1" } })
			h:Advance(3)
			h:Call(p, "Big.Size", { key = Friends:Key(p, id), size = 2 })
			expect(h:System("Big"):Size(Friends:Key(p, id))).toBe(2)
			expect(Friends:Holds(p, id)).toBe(0)
			h:Advance(3)
			expect(h:System("Big"):Size(Friends:Key(p, id))).toBe(2)
			h:Advance(12)
			expect(h:System("Big"):Size(Friends:Key(p, id))).toBe(0) -- too dizzy, the lights are back in her hand
		end)

		it("has somebody who notices every one of the first times", function()
			local fs = require("@lune/fs")
			local all = {}
			for _, system in fs.readDir(t.Root .. "/systems") do
				local folder = t.Root .. "/systems/" .. system .. "/src/server"
				if fs.isDir(folder) then
					for _, file in fs.readDir(folder) do
						if string.sub(file, -5) == ".luau" then
							table.insert(all, fs.readFile(folder .. "/" .. file))
						end
					end
				end
			end
			for _, file in { "tasks", "home", "ring" } do -- these name the kind in a table or an argument of their own
				local path = t.Root .. "/systems/" .. file .. "/src/shared/Config.luau"
				if fs.isFile(path) then
					table.insert(all, fs.readFile(path))
				end
			end
			local text, missing = table.concat(all, "\n"), {}
			for _, row in Memories.List do
				local id = '"' .. row.id .. '"'
				local seen = false
				for line in string.gmatch(text, "[^\n]+") do
					if
						string.find(line, id, 1, true)
						and (
							string.find(line, "emember")
							or string.find(line, "lead(", 1, true)
							or string.find(line, "memory", 1, true)
						)
					then
						seen = true
						break
					end
				end
				if not seen then
					table.insert(missing, row.id)
				end
			end
			expect(missing).toEqual({})
		end)

		it("brings a theatre home for all nine tricks, once", function()
			local got = {}
			local h = world({
				Bag = {
					Add = function(_, _, kind, id, n, why)
						table.insert(got, { kind, id, n, why })
						return n
					end,
				},
			})
			local p = h:Join()
			local Stuffs = t.Content("Stuffs")
			for i, stuff in Stuffs.List do
				expect(#got).toBe(0)
				h.kernel.Bus:Publish("Ring.Trick", p, { stuff = stuff.id })
				expect(i <= 9).toBe(true)
			end
			expect(got).toEqual({ { "thing", Config.WISE, 1, "tricks" } })
			expect(t.Content("Decor").ById[Config.WISE] ~= nil).toBe(true)
			h.kernel.Bus:Publish("Ring.Trick", p, { stuff = "ink" })
			h:Rejoin(p, 100)
			expect(#got).toBe(1)
		end)

		it("remembers what one does by simply being out there", function()
			local at = { x = 0, y = 0, z = 0 }
			local sky, hour = "clear", 12
			local h, Friends, Big = world({
				Mount = {
					Where = function()
						return at
					end,
					Busy = function()
						return nil
					end,
				},
				Land = {
					Hour = function()
						return hour
					end,
					Water = function()
						return 0
					end,
					WeatherAt = function()
						return sky
					end,
				},
			})
			local Ground = t.Shared("Land", "Ground")
			local p = h:Join()
			local function had(kind)
				return Friends:Get(p, "m1").memories[kind] ~= nil
			end
			-- Walks from here to there in so many quarter seconds; y = over the ground, or a height of its own.
			local function go(x, z, dx, dz, beats, y)
				for i = 0, beats do
					local px, pz = x + dx * i, z + dz * i
					at = { x = px, z = pz, y = y or Ground.Height(px, pz) }
					h:Advance(0.25)
				end
			end
			local wet, dry
			for x = -900, 900, 12 do
				for z = -900, 900, 12 do
					local floor = Ground.Floor(x, z)
					if not wet and floor < -3 and Ground.Floor(x + 6, z) < -3 then
						wet = { x = x, z = z }
					elseif
						not dry
						and floor > 2
						and Ground.Floor(x + 30, z) > 2
						and Ground.Field(x, z) < 0
					then
						dry = { x = x, z = z }
					end
				end
			end
			assert(wet and dry, "no water or no dry land in Toon")
			go(dry.x, dry.z, 1, 0, 12)
			for _, kind in { "bridge", "swim", "jump", "rain", "night", "view", "grass" } do
				expect({ kind, had(kind) }).toEqual({ kind, false })
			end
			go(wet.x, wet.z, 1, 0, 6, 4) -- level and dry over deep water
			expect({ had("bridge"), had("swim") }).toEqual({ true, false })
			go(wet.x, wet.z, 0.2, 0, 6, -1)
			expect(had("swim")).toBe(true)
			sky = "golden"
			go(dry.x, dry.z, 1, 0, 14)
			expect({ had("rain"), had("night") }).toEqual({ true, false })
			hour = 23
			go(dry.x, dry.z, 1, 0, 22)
			expect(had("night")).toBe(true)
			for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
				Big:Grant(p, reason) -- enough for a hill
			end
			h:Call(p, "Big.Size", { key = Friends:Key(p, "m1"), size = 3 })
			go(dry.x, dry.z, 0, 0, 14)
			expect(had("view")).toBe(true)
			expect(had("jump")).toBe(false)
			h.kernel.Bus:Publish("Mount.Dipped", p, { stuff = "jelly" })
			h.kernel.Bus:Publish("Mount.Crossed", p, { land = "jelly", from = "toon" })
			expect({ had("bath"), had("land") }).toEqual({ true, true })
			expect(Big:Size(Friends:Key(p, "m1"))).toBe(3)
		end)

		it("lets a system say who goes along, and says no without a noise", function()
			local h, Friends = world()
			local p = h:Join()
			local id = Friends:Join(p, wild("budling"))
			expect(Friends:Order(p, { id, "m1" })).toBe(true)
			expect({ Friends:Lead(p), h:Client(p).profile.Friends.team }).toEqual({ id, { id, "m1" } })
			expect(Friends:Order(p, { "m9" })).toBe(false)
			expect(Friends:Order(p, { id, id })).toBe(false)
			expect(Friends:Order(p, {})).toBe(false)
			expect(Friends:Lead(p)).toBe(id)
		end)

		it("sets one down, which keeps its lights until it is whistled for", function()
			local h, Friends, Big, stand = world()
			local p = h:Join()
			Friends:Join(p, wild())
			local key = Friends:Key(p, "m2")
			h:Reject(p, "Big.Size", { key = key, size = 1 }) -- it runs behind her: a kitten
			h:Reject(p, "Friends.Set", { id = "m2" }) -- she stands nowhere yet
			stand(p, 40, -20)
			h:Advance(2)
			h:Call(p, "Friends.Set", { id = "m2" })
			h:Call(p, "Big.Size", { key = key, size = 1 })
			expect(Friends:Out(p)).toEqual({ { id = "m2", key = key, x = 40, z = -20, size = 1 } })
			expect(Friends:By(45, -20, 10)).toEqual({ key })
			expect(h:Client(p).global.Friends.out[key].x).toBe(40)
			expect(Big:Free(p)).toBe(0)
			h:Advance(2)
			h:Call(p, "Friends.Whistle", {})
			expect(Friends:Out(p)).toEqual({})
			expect(Big:Free(p)).toBe(1)
			h:Advance(2)
			h:Reject(p, "Friends.Set", { id = "m1" }) -- she rides this one
			h:Advance(2)
			h:Call(p, "Friends.Set", { id = "m2" })
			stand(p, 400, -20)
			h:Advance(2)
			expect(Friends:Out(p)).toEqual({}) -- too far: it runs after her
		end)

		it("takes the lights home when another one leads", function()
			local h, Friends, Big = world()
			local p = h:Join()
			Friends:Join(p, wild())
			h:Call(p, "Big.Size", { key = Friends:Key(p, "m1"), size = 1 })
			h:Call(p, "Friends.Team", { ids = { "m2", "m1" } })
			expect(Big:Size(Friends:Key(p, "m1"))).toBe(0)
			expect(Big:Free(p)).toBe(1)
		end)

		it("wins a family by hearts, more of them for the rare ones", function()
			local h, Friends = world()
			local p = h:Join()
			for _, line in Lines.List do
				local full = Config.HEARTS[line.rarity]
				for n = 1, full do
					expect({ Friends:Trust(p, line.id, 1) }).toEqual({ n, n == full })
				end
				expect(Friends:Knows(p, line.id)).toBe(true)
				expect((Friends:Trust(p, line.id, 1))).toBe(full)
			end
		end)

		it("wears only what she has", function()
			local h, Friends = world()
			local p = h:Join()
			local coat = next(t.Content("Coats").ById)
			h:Reject(p, "Friends.Dress", { id = "m1", coat = coat })
			Friends:Own(p, "coat", coat)
			h:Advance(1)
			expect(h:Call(p, "Friends.Dress", { id = "m1", coat = coat }).coat).toBe(coat)
			h:Advance(1)
			expect(h:Call(p, "Friends.Dress", { id = "m1", coat = "none" }).coat).toBe(false)
		end)

		it("has a name, if it is a fit one", function()
			local h, Friends = world()
			local p = h:Join()
			h:Call(p, "Friends.Name", { id = "m1", name = "  Lady   Boom " })
			expect(Friends:Get(p, "m1").name).toBe("Lady Boom")
			h:Advance(4)
			h:Call(p, "Friends.Name", { id = "m1", name = "" })
			expect(Friends:Get(p, "m1").name).toBe("")
			h:Advance(4)
			h:Reject(p, "Friends.Name", { id = "m7", name = "Mine" })
		end)

		it(
			"takes one name a minute for all of them, also from who leaves and comes back, and tells it nobody else",
			function()
				local h, Friends = world()
				local p = h:Join()
				local id = Friends:Join(p, wild())
				h:Call(p, "Friends.Name", { id = id, name = "Pip" })
				h:Advance(30)
				h:Reject(p, "Friends.Name", { id = "m1", name = "Boom" })
				for _, row in h:Client(h:Join()).global.Friends.packs["u" .. p.UserId] do
					expect(row.name).toBe(nil)
				end
				p = h:Rejoin(p, 5) or p
				h:Advance(2)
				expect(Friends:Get(p, id).name).toBe("Pip") -- the filter has said yes once more
				h:Reject(p, "Friends.Name", { id = "m1", name = "Boom" })
				h:Advance(30)
				h:Call(p, "Friends.Name", { id = "m1", name = "Boom" })
				expect(Friends:Get(p, "m1").name).toBe("Boom")
			end
		)

		it("shows no stored name the filter has not passed again", function()
			local h, Friends = world()
			local p = h:Join()
			local id = Friends:Join(p, wild())
			Friends:Get(p, "m1").name, Friends:Get(p, id).name = "Pip", "badword"
			local real = h.adapters.Text.Filter
			h.adapters.Text.Filter = function() end -- Roblox does not answer
			p = h:Rejoin(p, 5) or p
			h:Advance(2)
			expect({ Friends:Get(p, "m1").name, Friends:Get(p, id).name }).toEqual({ "", "" })
			h.adapters.Text.Filter = real
			h:Advance(61)
			expect({ Friends:Get(p, "m1").name, Friends:Get(p, id).name }).toEqual({ "Pip", "" })
			expect(Friends:Get(p, id).given).toBe(nil)
		end)

		it(
			"writes a page for each stuff and a look for each coat; twelve families are a light, twelve kin are silver",
			function()
				local h, Friends = world()
				local Lines = t.Content("Lines")
				local Coats = t.Content("Coats")
				local Rules = t.Content("Big")
				local p = h:Join()
				expect({ Friends:Page(p, "budling", "ink") }).toEqual({ true, true })
				expect({ Friends:Page(p, "budling", "ink") }).toEqual({ false, false })
				expect({ Friends:Page(p, "budling", "ink", Coats.List[2].id) }).toEqual({ true, false })
				expect(h:Client(p).profile.Friends.book.budling_ink).toBe(1 + 4)
				-- What the endless row of caps asks: this family, in this stuff, in this look.
				expect(Friends:HasPage(p, "budling", "ink")).toBe(true)
				expect(Friends:HasPage(p, "budling", "ink", Coats.List[2].id)).toBe(true)
				expect(Friends:HasPage(p, "budling", "ink", Coats.List[3].id)).toBe(false)
				expect(Friends:HasPage(p, "budling", "jelly", Coats.List[2].id)).toBe(false)
				local had = Friends:Families(p)
				Friends:Page(p, "budling", "clay")
				expect(Friends:Families(p)).toBe(had) -- another stuff is not another family
				expect(Friends:Kin(p, "clay")).toBe(1)
				local Big = h:System("Big")
				local pool, pages = Big:Pool(p), 0
				for _ in h:Client(p).profile.Friends.book do
					pages += 1
				end
				for _, line in Lines.List do
					if line.id ~= "budling" and pages < Config.PAGES[1] then
						expect(Big:Pool(p)).toBe(pool)
						Friends:Page(p, line.id, "clay")
						pages += 1
					end
				end
				expect(Big:Pool(p)).toBe(pool + (Rules.GRANTS.pages_25 or 0))
			end
		)

		it("keeps the light of a guest from under the cloud at home until its land opens", function()
			local Lands = t.Content("Lands")
			local h, Friends = world()
			local p = h:Join()
			local had = Friends:Families(p)
			Friends:Join(p, { line = "scarabit", stuff = "ink", way = wild().way, start = 0 })
			expect(h:Client(p).profile.Friends.book.scarabit_ink).toBe(1) -- the page at once
			expect(Friends:Families(p)).toBe(had)
			local came
			h.kernel.Bus:Subscribe("Friends.Home", function(who, what)
				came = { who, what }
			end)
			h.kernel.Bus:Publish("Kernel.PlayerReady", p, {})
			expect(came).toBe(nil)
			table.insert(Lands.FIRST, "clay")
			Lands.choose(Lands.FIRST)
			h.kernel.Bus:Publish("Kernel.PlayerReady", p, {})
			table.remove(Lands.FIRST)
			expect(came).toEqual({ p, { families = { "scarabit" } } })
			expect(Friends:Families(p)).toBe(had + 1)
			came = nil
			h.kernel.Bus:Publish("Kernel.PlayerReady", p, {})
			expect(came).toBe(nil) -- once
			Lands.choose(Lands.FIRST)
		end)

		it(
			"lets the others hop into the ring, for the ring alone, and nobody comes or goes meanwhile",
			function()
				local busy
				local h, Friends, Big, stand = world({
					Mount = {
						Busy = function()
							return busy
						end,
					},
				})
				local p = h:Join()
				Friends:Join(p, wild())
				Friends:Join(p, wild("staticat"))
				stand(p, 0, 0)
				local second = Friends:Key(p, "m2")
				expect((Big:SetSize(p, second, 1))).toBe(false) -- it runs behind her
				busy = "ring"
				h:Reject(p, "Big.Size", { key = second, size = 1 })
				expect(Big:Size(second)).toBe(0)
				expect((Big:SetSize(p, second, 1))).toBe(true) -- the ring asks
				expect(Big:Size(second)).toBe(1)
				expect((Big:SetSize(p, second, 3))).toBe(false) -- not bigger than it can hold
				h:Advance(2)
				h:Reject(p, "Friends.Team", { ids = { "m1" } })
				h:Reject(p, "Friends.Set", { id = "m3" })
				busy = nil
				expect((Big:SetSize(p, second, 0))).toBe(true)
				expect(Big:Free(p)).toBe(Big:Pool(p))
			end
		)

		it("keeps four hundred at most", function()
			local h, Friends = world()
			local p = h:Join()
			for _ = 2, Config.MOST do
				Friends:Join(p, wild())
			end
			expect(Friends:Join(p, wild())).toBe(nil)
			expect(#Friends:List(p)).toBe(Config.MOST)
		end)
	end)
end
