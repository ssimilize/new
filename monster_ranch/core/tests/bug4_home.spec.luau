-- Faults of the clients of systems/home and systems/night that somebody else has found by reading (previews/reports/bugs_client_home.md,
-- 25 Dec). Each case says what should be true, so it is red until the fault is mended; the ones called "control" are green and show that
-- the case itself is sound. The number over a case is its row in the report. It lies here because home and
-- night were held by other sessions; whoever mends one may move it to its system.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	-- The words of the real mount (systems/mount/src/client/init.luau, Take and Give): one word at a time; the same word again only
	-- replaces whom to tell; another one tells the one before.
	local function mount(c, state)
		local loses
		local stand = {
			Busy = function()
				return state.busy
			end,
			Lead = function() end,
			Body = function() end,
			Size = function()
				return state.size or 0
			end,
			Place = function()
				return c.character.PrimaryPart.CFrame * CFrame.new(0, -3, 0)
			end,
			Take = function(_, why, lost)
				if state.busy == why then
					loses = lost or loses
					return true
				end
				local tell = if state.busy then loses else nil
				state.busy, loses = why, lost
				if tell then
					tell(why)
				end
				return true
			end,
			Give = function(_, why)
				if state.busy == why then
					state.busy, loses = nil, nil
				end
			end,
			Fling = function() end,
			Carry = function() end,
			World = function(_, world)
				state.world = world
			end,
			Solids = function()
				return nil
			end,
			Eye = function()
				return { yaw = 0 }
			end,
		}
		local get = c.kernel.Get
		c.kernel.Get = function(self, name)
			return if name == "Mount" then stand else get(self, name)
		end
	end

	-- before(h, p) stocks bag and ranch. w.home, w.build, w.yard; w.stand(x, z) in the frame of her own ranch.
	local function boot(before)
		local at, state = {}, {}
		local function eight()
			return { "m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8" } -- so many lights of the home
		end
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
					Near = function()
						return true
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
					List = eight,
					Team = eight,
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
		local w: any = { h = h, p = p, at = at, state = state }
		if before then
			w.p = before(h, p, w) or p
			p = w.p
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
		mount(c, state)
		c:Advance(1.2, FRAME)
		w.c, w.home = c, c.kernel:Get("Home")
		w.build = w.home:_parts().build
		w.yard = w.home:Yard()
		function w.put(cframe)
			c.character.PrimaryPart.CFrame = cframe
			c:Advance(0.8, FRAME)
		end
		function w.stand(x, z)
			w.put(Rules.frame(w.home:Mine()) * CFrame.new(x, 3, z))
		end
		function w.inside(fn)
			c.world:Run(fn)
		end
		function w.press(name, seconds)
			c:Click(c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name))
			c:Advance(seconds or 0.6, FRAME)
		end
		function w.ask(action, args)
			w.inside(function()
				local ok, news = c.kernel.Net:Request(action, args)
				assert(ok, tostring(news))
				w.news = news
			end)
			c:Advance(0.6, FRAME)
			c:Advance(0.6, FRAME)
			return w.news
		end
		function w.pieces()
			return h:System("Home"):Pieces(p)
		end
		function w.count(name)
			local n = 0
			for _, one in c.world.workspace:GetDescendants() do
				n += if one.Name == name then 1 else 0
			end
			return n
		end
		return w
	end

	-- A cottage she can walk into, 10 studs before the middle.
	local function house(h, p, w)
		w.slot = h:System("Home"):Add(p, "toon/cottage", 0, 10)
		assert(h:System("Big"):SetSize(p, Rules.key(p.UserId, w.slot), 1), "no light for the house")
	end

	local function indoors(w)
		w.stand(0, 30)
		w.stand(0, 15)
		w.stand(0, 10)
		assert(w.yard.open == w.slot, "she is not in the room")
	end

	local function hidden(piece)
		for _, part in piece.order do
			for _, one in part.list or {} do
				if one.part.LocalTransparencyModifier ~= 0 then
					return true
				end
			end
		end
		return false
	end

	describe("bugs_client home", function()
		-- 7
		it("a toy whose making is answered after the hammer is away stays in the bag", function()
			local w = boot(function(h, p)
				h:System("Bag"):Add(p, "star", "all", 9000, "test")
				h:System("Bag"):Add(p, "stuff", "ink", 900, "test")
			end)
			w.stand(0, 20)
			w.press("HomeBuild") -- an empty bag: it opens on what can be made
			local card
			for _, one in w.c.playerGui:GetDescendants() do
				if one:IsA("GuiButton") and string.sub(one.Name, 1, 6) == "Shelf_" then
					card = card or one
				end
			end
			assert(card, "no toy to make")
			local count = Rules.count(w.pieces())
			w.c.network.lag = 0.8
			w.c:Click(card)
			w.c:Advance(0.1, FRAME)
			w.press("HomeDone", 0.1)
			expect(w.home:Placing()).toBe(false)
			w.c:Advance(4, FRAME)
			expect(w.count("HomeRing")).toBe(0) -- the ring of the hand on a lawn nobody builds on
			expect(Rules.count(w.pieces())).toBe(count)
		end)

		-- 1
		it("a house one has looked into and put away is there again when it comes back", function()
			local w = boot(house)
			w.stand(0, 30)
			w.press("HomeBuild")
			-- Once away and back, so that it is made of a mesh the Kit has already (as every house after the first).
			w.inside(function()
				w.build:Choose(w.slot)
			end)
			w.press("HomeAway", 2)
			w.press("HomeBack", 2)
			w.slot = w.h:System("Home"):Find(w.p, "toon/cottage")
			expect(hidden(w.yard.pieces[w.slot])).toBe(false) -- control
			w.inside(function()
				w.build:Choose(w.slot)
			end)
			w.press("HomeInto")
			expect(w.yard.open).toBe(w.slot)
			-- The Kit hands the same few meshes out in turn, also to the card in the bag: so not the first house after it, but the second.
			for _ = 1, 2 do
				w.press("HomeAway", 2)
				expect(w.yard.pieces[w.slot]).toBeNil()
				w.press("HomeBack", 2)
				w.slot = w.h:System("Home"):Find(w.p, "toon/cottage")
				assert(w.slot and w.yard.pieces[w.slot], "the house did not come back")
				expect(w.yard.open).toBeNil()
				expect(hidden(w.yard.pieces[w.slot])).toBe(false)
				w.inside(function()
					w.build:Choose(w.slot)
				end)
			end
		end)

		-- 2
		it("the arrow back goes on after a thing that was turned and then refused", function()
			local w = boot(house)
			w.stand(0, 30)
			w.press("HomeBuild")
			w.inside(function()
				w.build:Choose(w.slot)
			end)
			w.press("HomeTurn")
			expect(w.pieces()[w.slot].turn).toBe(1)
			w.c.network.lag = 0.6
			w.inside(function()
				w.build:Take("toon/sheep") -- the last one has just gone (a friend builds here too): the server says no
			end)
			w.c:Advance(0.1, FRAME)
			w.press("HomeTurn", 2)
			w.c.network.lag = 0
			expect(w.build.it).toBeNil()
			for _ = 1, 3 do
				w.press("HomeBack", 1)
			end
			expect(w.pieces()[w.slot].turn).toBe(0)
		end)

		-- 6
		it("she can photograph her own room from inside", function()
			local w = boot(house)
			indoors(w)
			w.state.busy = "photo" -- systems/hud, Screens/Photo: Mount:Take("photo")
			w.c:Advance(1, FRAME)
			expect(w.yard.open).toBe(w.slot)
			w.state.busy = nil
			w.c:Advance(2, FRAME)
			expect(w.yard.open).toBe(w.slot) -- and she still stands in it afterwards
		end)

		-- 5
		it("a room goes with its house, or lets her out", function()
			local w = boot(house)
			indoors(w)
			local lamp, piece = w.yard.room.lamp, w.yard.pieces[w.slot]
			local off = (lamp.Position - piece.At.Position).Magnitude
			local stood = piece.At.Position
			w.ask("Home.Move", { slot = w.slot, x = 24, z = 10, turn = 0 }) -- a friend who may build here does it from outside
			w.c:Advance(3, FRAME)
			expect((piece.At.Position - stood).Magnitude > 20).toBe(true) -- control: the house has moved
			local now = (lamp.Position - piece.At.Position).Magnitude
			expect(w.yard.open == nil or math.abs(now - off) < 1).toBe(true)
		end)

		-- 4
		it("the hammer waits until the film of the morning is over, or ends it", function()
			local w = boot(function(h, p, w)
				h:System("Home"):Morning("egg", function(player)
					local x, z = h:System("Home"):Spot(player, -20, -10)
					return { x = x, z = z, act = "rock" }
				end)
				h:Advance(1)
				p = h:Rejoin(p, 16 * 3600)
				w.at[p.UserId] = { x = 0, y = 0, z = 60 }
				h:Advance(3)
				return p
			end)
			w.stand(0, 40)
			local wake = w.yard.extras.wake
			for _ = 1, 40 do
				if wake.On then
					break
				end
				w.c:Advance(0.25, FRAME)
			end
			assert(wake.On, "no morning")
			w.inside(function()
				w.home:Build() -- what the button HomeBuild does; nothing takes it away during the film
			end)
			w.c:Advance(0.2, FRAME)
			expect(wake.On and w.home:Placing()).toBe(false)
			w.c:Advance(12, FRAME)
			expect(wake.On).toBe(false)
			if w.home:Placing() then
				expect(w.state.busy).toBe("home") -- she does not walk about under the hammer
			end
		end)

		-- 10
		it("the second step back puts a lamp onto the table that came back with the first", function()
			local lamp
			local w = boot(function(h, p, w)
				house(h, p, w)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
				lamp = h:Call(
					p,
					"Home.Place",
					{ recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = w.slot, at = "top" }
				).slot
			end)
			w.stand(0, 30)
			w.press("HomeBuild")
			-- Down onto the grass, as a finger does it.
			w.inside(function()
				w.build:Choose(lamp)
				local was = w.build:_state()
				w.build:_aim(-20, -10)
				w.build:_moved(was)
			end)
			w.c:Advance(1, FRAME)
			expect(w.pieces()[lamp].on).toBeNil()
			w.inside(function()
				w.build:Choose(w.slot)
			end)
			w.press("HomeAway", 1.5)
			w.press("HomeBack", 1.5)
			local table_ = w.h:System("Home"):Find(w.p, "toon/cottage")
			assert(table_, "the first step back failed")
			w.press("HomeBack", 1.5)
			expect(w.pieces()[lamp].on).toBe(table_)
		end)

		-- 14
		it("remembers nothing of a thing that was put down and taken back", function()
			local w = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
			end)
			w.stand(0, 20)
			local Big = w.c.kernel:Get("Big")
			local function kept()
				local n = 0
				for _, found in w.yard.touches do
					n += if found.piece.gone then 1 else 0
				end
				return n
			end
			for _ = 1, 12 do
				local answer = w.ask("Home.Place", { recipe = "toon/sheep", x = 8, z = 0, turn = 0 })
				local at = w.yard.pieces[answer.slot].At.Position
				Big:Near(at.X, at.Z, 5) -- a finger, or her own step: every frame
				w.ask("Home.Away", { slot = answer.slot })
			end
			expect(kept()).toBe(0)
		end)

		-- 9
		it("the hammer of a guest closes when the owner takes the invitation back", function()
			local b
			local w = boot(function(h, p)
				b = h:Join()
				h:Call(b, "Home.Invite", { user = p.UserId, on = true })
			end)
			local site = w.h:System("Home"):Site(b)
			w.put(Rules.frame(site) * CFrame.new(0, 3, 20))
			w.c:Advance(3, FRAME)
			w.press("HomeBuild")
			expect(w.home:Placing()).toBe(true)
			w.h:Call(b, "Home.Invite", { user = w.p.UserId, on = false })
			w.c:Advance(8, FRAME)
			expect(w.home:_parts().others[b.UserId].may).toBe(false)
			expect(w.home:Placing()).toBe(false)
		end)

		-- 12
		it("the beads of a string go when somebody puts away what they hang on", function()
			local w = boot(function(h, p, w)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 8, "test")
				w.sheep = h:System("Home"):Add(p, "toon/sheep", -20, 0)
			end)
			w.stand(0, 30)
			w.press("HomeBuild")
			w.inside(function()
				w.build:Choose(w.sheep)
			end)
			w.c:Advance(1, FRAME)
			local camera = w.c.world.workspace.CurrentCamera
			local tail = camera:WorldToScreenPoint(w.build.it.tail.Position)
			local finger = w.c:Finger(Vector2.new(tail.X, tail.Y))
			finger:Move(Vector2.new(tail.X + 60, tail.Y))
			w.c:Advance(0.1, FRAME)
			finger:Move(Vector2.new(tail.X + 150, tail.Y))
			w.c:Advance(0.1, FRAME)
			assert(#w.build.beads > 0, "no bead came out")
			w.ask("Home.Away", { slot = w.sheep }) -- a friend who may build here as well
			expect(w.build.it).toBeNil()
			finger:Up()
			w.c:Advance(3, FRAME)
			expect(next(w.yard.coming)).toBeNil()
		end)

		-- 8
		it("what arrives while a finger pulls another thing stays where it was put", function()
			local w = boot(function(h, p, w)
				house(h, p, w)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
			end)
			w.stand(0, 30)
			w.press("HomeBuild")
			w.inside(function()
				w.build:Choose(w.slot)
			end)
			w.c:Advance(1, FRAME)
			local at = w.c.world.workspace.CurrentCamera:WorldToScreenPoint(w.yard.pieces[w.slot].At.Position)
			local finger = w.c:Finger(Vector2.new(at.X, at.Y))
			finger:Move(Vector2.new(at.X + 40, at.Y))
			w.c:Advance(0.1, FRAME)
			local before = w.build:_state()
			w.inside(function()
				w.build:Take("toon/sheep") -- what make() does when the answer comes
			end)
			local put = w.build:_state()
			finger:Move(Vector2.new(at.X + 200, at.Y))
			w.c:Advance(0.1, FRAME)
			local now = w.build:_state()
			finger:Up()
			w.c:Advance(1.5, FRAME)
			expect(w.pieces()[w.slot].x).toBe(before.x) -- the house stays where the finger had it
			expect(now.x).toBe(put.x)
		end)

		-- 11
		it("two caps of one day never hang on the same peg", function()
			local w = boot()
			local get = w.c.kernel.Get
			w.c.kernel.Get = function(self, name)
				if name == "Caps" then
					return {
						Cap = function()
							return { At = function() end, Destroy = function() end }
						end,
					}
				end
				return get(self, name)
			end
			local line, List = w.yard.extras.line, t.Content("Firsts").List
			local function woken(...)
				local days = {}
				for _, n in { ... } do
					days[List[n].id] = 0 -- all on her first day, as system caps writes it (server, done)
				end
				w.c.kernel.Store:ApplyPatches({ { "profile.Caps", { woken = days } } })
				w.c:Advance(1.2, FRAME)
			end
			w.stand(0, 20)
			woken(1, 3)
			woken(1, 3, 2) -- she wakes the second of the list last
			local pegs, n = {}, 0
			for _, one in line.caps do
				local peg = one.rope .. " " .. one.place
				expect(pegs[peg]).toBeNil()
				pegs[peg] = true
				n += 1
			end
			expect(n).toBe(3)
		end)

		it("control: thirty times hammer and back leave nothing behind", function()
			local w = boot(house)
			w.stand(0, 30)
			local function all()
				local n = 0
				for _, record in w.yard.ctx.World.Kit._put do
					n += if record.entry.name == "toon/cottage" then 1 else 0
				end
				return w.count("HomeRing") + w.count("HomeTail") + n, #w.c.playerGui:GetDescendants()
			end
			local function round()
				w.press("HomeBuild", 0.2)
				w.inside(function()
					w.build:Choose(w.slot)
				end)
				w.c:Advance(0.2, FRAME)
				w.press("HomeDone", 0.8)
			end
			for _ = 1, 3 do
				round()
			end
			w.c:Advance(3, FRAME)
			local world, gui = all()
			for _ = 1, 30 do
				round()
			end
			w.c:Advance(3, FRAME)
			local world2, gui2 = all()
			expect(world2 <= world + 5).toBe(true)
			expect(gui2 <= gui + 5).toBe(true)
			expect(w.state.busy).toBeNil()
		end)
	end)

	describe("bugs_client night", function()
		local function night(seen)
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"home",
					"ring",
					"wild",
					"story",
					"folk",
					"night",
				},
			})
			local p = h:Join()
			h:Section(p, "Home").step = 3
			h.kernel.State:Dirty(p, { "profile", "Home" })
			local c = t.ClientHarness.new(h, p, {
				clients = { "big", "land", "friends", "mount", "hud", "decor", "home", "folk", "night" },
				ground = false,
			})
			local Home, Mount = h:System("Home"), h:System("Mount")
			local Client = c.kernel:Get("Night")
			local request = c.kernel.Net.Request
			c.kernel.Net.Request = function(self, name, args)
				local ok, news = request(self, name, args)
				if name == "Night.Look" and ok and seen then
					seen(news)
				end
				return ok, news
			end
			c:Advance(1)
			return {
				c = c,
				Client = Client,
				-- Whoever has her at the start (the story, the first morning) lets go of her: this is about the bell.
				free = function()
					Mount.Busy = function()
						return nil
					end
				end,
				stand = function(x, z)
					local wx, wz = Home:Spot(p, x, z)
					Mount:Put(p, wx, h:System("Land"):Height(wx, wz), wz, "test")
					c:Advance(1.5)
				end,
				bell = function()
					return t.Shared("Night", "Field").bell(Home:Pieces(p))
				end,
			}
		end

		-- 3
		it("shows the machine to whoever comes while it asks", function()
			local w = night(function(news)
				if news.night then
					news.ask = { 0, 1 } -- the server sends this as long as the machine stands there and asks (server init, look)
				end
			end)
			local x, z = w.bell()
			w.free()
			w.stand(x, z + 5)
			w.c.world:Run(function()
				w.Client:Ring(1)
			end)
			for _ = 1, 20 do
				if w.Client:Show() then
					break
				end
				w.c:Advance(1)
			end
			w.c:Advance(1)
			local show = w.Client:Show()
			assert(show and show.asks, "no night in sight, or it does not ask")
			expect(show.machine ~= nil).toBe(true)
		end)

		-- 13
		it("lets go of the bell when she is far", function()
			local w = night()
			local x, z = w.bell()
			local kit = w.c.kernel:Get("Home"):Yard().ctx.World.Kit
			for _ = 1, 5 do
				w.stand(x, z + 5)
				w.stand(x, z + 500)
			end
			local bells = 0
			for _, record in kit._put do
				bells += if record.entry.name == "night/bell" then 1 else 0
			end
			expect(bells).toBe(0)
		end)
	end)
end
