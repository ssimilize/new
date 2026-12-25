-- A night on the screen, on the real ground: the bell, a light pulled with a finger, somebody who laughs, a neighbour who watches, morning.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Field = t.Shared("Night", "Config"), t.Shared("Night", "Field")

	local function boot(options)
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
		h:Section(p, "Story").seen.mama = true -- the first film is long over
		h:System("Mount"):Give(p, "film")
		h:Section(p, "Home").step = 3 -- from here on there is a bell
		h.kernel.State:Dirty(p, { "profile", "Home" })
		local w: any = { h = h, p = p }
		local Home, Mount = h:System("Home"), h:System("Mount")
		function w.harness(player)
			return t.ClientHarness.new(h, player, {
				clients = { "big", "land", "friends", "mount", "hud", "decor", "home", "folk", "night" },
				ground = false,
				touch = options and options.touch,
			})
		end
		local c = w.harness(p)
		w.c, w.Client = c, c.kernel:Get("Night")
		-- One Advance is one step of the server, however long it is; the night has ten in a second.
		function w.go(seconds, dt)
			for _ = 1, math.max(1, math.floor(seconds * 10 + 0.5)) do
				c:Advance(0.1, dt)
			end
		end
		function w.stand(player, x, z)
			local wx, wz = Home:Spot(p, x, z)
			Mount:Put(player, wx, h:System("Land"):Height(wx, wz), wz, "test")
			w.go(1.5)
		end
		function w.ring(bell)
			local x, z = Field.bell(Home:Pieces(p))
			w.stand(p, x, z + 5)
			c.world:Run(function()
				w.Client:Ring(bell or 1)
			end)
			w.go(2.5)
		end
		function w.row()
			return h:Client(p).global.Night.open["u" .. p.UserId]
		end
		-- Where a thing of the night, or I, is on the glass.
		function w.point(id)
			local show, camera = w.Client:Show(), c.world.workspace.CurrentCamera
			local at = if id == "me"
				then c.kernel:Get("Mount"):Place().Position + c.globals.Vector3.new(0, 1.2, 0)
				else show:Where(id) + c.globals.Vector3.new(0, 1.5, 0)
			local seen, on = camera:WorldToViewportPoint(at)
			-- a finger is told without the bar on top
			local bar = c.world.game:GetService("GuiService"):GetGuiInset()
			return c.globals.Vector2.new(seen.X, seen.Y) - bar, on
		end
		c:Advance(1)
		return w
	end

	describe("Night on the screen", function()
		it("hangs a bell in the yard by day, and it trembles until it is rung for the first time", function()
			local w = boot()
			local x, z = Field.bell(w.h:System("Home"):Pieces(w.p))
			w.stand(w.p, x, z + 5)
			local bell
			for _, thing in w.c.world.workspace:GetDescendants() do
				bell = bell or thing.Name == "night/bell" and thing
			end
			assert(bell, "no bell")
			local least = 1
			for _ = 1, 60 do
				w.c:Advance(0.1)
				least = math.min(least, bell:GetPivot().UpVector.Y)
			end
			expect(least < 0.9999).toBe(true)
			w.ring()
			expect(bell.Parent).toBe(nil) -- now it is the one of the night
			expect(w.c:Problems()).toEqual({})
		end)

		it(
			"the evening before: his hat hangs there, he comes for it at dusk, her own thing is his joke, and he is gone",
			function()
				local w = boot()
				local x, z = Field.bell(w.h:System("Home"):Pieces(w.p))
				local Land, hour = w.c.kernel:Get("Land"), 14
				Land.Hour = function()
					return hour
				end
				w.stand(w.p, x + 24, z + 24)
				local function named(name)
					local list = {}
					for _, thing in w.c.world.workspace:GetDescendants() do
						if thing.Name == name then
							table.insert(list, thing)
						end
					end
					return list
				end
				w.c:Advance(5)
				expect(#named("night/hat_nib")).toBe(1)
				expect(#named("NightEarly")).toBe(0) -- by day nobody comes
				local stars = w.h:Client(w.p).profile.Night
				hour = 20.5
				w.c:Advance(5)
				local folder = named("NightEarly")[1]
				assert(folder, "nobody comes")
				w.c:Advance(4)
				expect(#folder:GetChildren() > 0).toBe(true)
				for _ = 1, 70 do
					w.c:Advance(1, 1 / 20)
					if not folder.Parent then
						break
					end
				end
				expect(folder.Parent).toBe(nil)
				w.c:Advance(10)
				expect(#named("NightEarly")).toBe(0) -- once a night
				expect(#named("night/hat_nib")).toBe(1) -- it still hangs there
				expect(w.h:Client(w.p).profile.Night.count).toBe(stars.count)
				expect(w.c:Problems()).toEqual({})
			end
		)

		it("rings, shows the ways and the table, and a finger pours light into a thing", function()
			local w = boot()
			w.ring()
			expect(w.row().night).toBe(1)
			local show = w.Client:Show()
			assert(show, "nothing to be seen of it")
			expect(w.Client:Mine()).toBe(true)
			expect(#show.stitches > 10).toBe(true)
			w.go(2) -- she stands, the picture rises
			local me = w.p.UserId
			local hand = show.hands[me]
			-- The table is set already: one goes back into the hand, then into another thing.
			local from, to
			local eye = w.c.kernel:Get("Mount"):Eye()
			for id, thing in show.things do
				local at, on = w.point(id)
				on = on and not eye.Walks(at) -- on a phone that corner is the thumb that walks
				if on and thing.lights > 0 then
					from = from or id
				elseif on and thing.lights + thing.coming == 0 then
					to = to or id
				end
			end
			assert(from, "nothing is awake")
			local finger = w.c:Finger((w.point(from)))
			finger:Move((w.point("me")))
			w.go(0.2)
			finger:Up()
			w.go(1)
			expect(show.things[from].lights).toBe(0)
			expect(show.hands[me] > hand).toBe(true)
			if to then
				finger = w.c:Finger((w.point("me")))
				finger:Move((w.point(to)))
				w.go(0.2)
				finger:Up()
				w.go(2)
				expect(show.things[to].lights > 0).toBe(true)
			end
			expect(w.c:Problems()).toEqual({})
		end)

		it("plays to the morning: they come, laugh, roll away, and nothing stays behind", function()
			local w = boot()
			w.ring()
			local most, laughed = 0, false
			for _ = 1, 170 do
				w.go(1)
				local show = w.Client:Show()
				if not show then
					break
				end
				local count = 0
				for _, head in show.heads do
					count += 1
					laughed = laughed or head.rolls ~= nil
				end
				most = math.max(most, count)
				if w.row() and w.row().phase == "dawn" then
					break
				end
			end
			expect(most > 0).toBe(true)
			expect(laughed).toBe(true)
			expect(w.row().won).toBe(true)
			w.go(Config.DAWN + 3)
			expect(w.Client:Show()).toBe(nil)
			expect(w.c.world.workspace:FindFirstChild("Night")).toBe(nil)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
