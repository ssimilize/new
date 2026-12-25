-- The finger on a thing, with the real land under it: it slides big and small, a no is a no, and the screen does not wait for
-- the server. (tests/big.spec has the ledger, mount/tests the body.)
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V2, Rules = t.Roblox.Vector2, t.Content("Big")

	-- One player beside a thing of the meadow that is `natural` large, looking at it.
	local function game(natural: number, pool: number, options: any?): any
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local Big, Mount = h:System("Big"), h:System("Mount")
		function Big:Pool()
			return pool
		end
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, options)
		c:Advance(0.3)
		local row
		for _, one in t.Shared("Land", "Things").list("toon") do
			-- what lives or is looked for is not always where it is written
			if
				one.natural == natural
				and one.key
				and not (one.on or one.live or one.lost)
				and (one.x ^ 2 + one.z ^ 2) > 200 ^ 2
			then
				row = one
				break
			end
		end
		local far = 10 + row.wide
		Mount:Put(p, row.x, h:System("Land"):Height(row.x, row.z + far), row.z + far, "spec", 0)
		c:Advance(1)
		local w = { h = h, p = p, c = c, key = row.key, natural = natural }
		w.Big, w.Mount = c.kernel:Get("Big"), c.kernel:Get("Mount")
		w.server = Big
		-- Where on the glass it is, as the engine tells a finger (without the bar on top).
		function w.point(): any
			local thing = w.Big:Find(w.key)
			local at = c.world.workspace.CurrentCamera:WorldToViewportPoint(thing.at)
			return V2.new(at.X, at.Y - 58)
		end
		function w.size(): number
			return w.Big:Size(w.key, natural)
		end
		return w
	end

	describe("Touch", function()
		it(
			"a finger on a thing slides it: up is bigger, down is smaller, and the lights are counted at once",
			function()
				local w = game(1, 3)
				local before = w.Big:Free()
				local from = w.point()
				local finger = w.c:Finger(from)
				finger:Move(from + V2.new(0, 60))
				expect(w.size()).toBe(0)
				expect(w.Big:Free()).toBe(before + 1)
				finger:Move(from + V2.new(0, 0))
				finger:Up()
				expect(w.size()).toBe(1)
				w.c:Advance(1)
				expect(w.server:Size(w.key)).toBe(1)
				expect(w.Big:Free()).toBe(before)
				finger = w.c:Finger(w.point())
				finger:Move(w.point() + V2.new(0, 60))
				finger:Up()
				w.c:Advance(1)
				expect(w.server:Size(w.key)).toBe(0)
				expect(w.c:Problems()).toEqual({})
			end
		)

		it("sideways first is looking around: the thing stays, the picture turns", function()
			local w = game(1, 3)
			local eye = w.Mount:Eye()
			local from = w.point()
			local finger = w.c:Finger(from)
			finger:Move(from + V2.new(24, 2))
			local yaw = eye.yaw
			finger:Move(from + V2.new(90, 60))
			finger:Up()
			expect(w.size()).toBe(1)
			if from.X > w.c.world.viewport.X * 0.42 then
				expect(math.abs(eye.yaw - yaw) > 0.1).toBe(true)
			end
		end)

		it("the thumb that walks takes nothing, wherever it comes down", function()
			local w = game(1, 3)
			local eye, screen = w.Mount:Eye(), w.c.world.viewport
			w.c.world:Run(function()
				expect(eye.Walks(V2.new(screen.X * 0.2, screen.Y * 0.7))).toBe(true) -- there is Roblox's stick
				expect(eye.Walks(V2.new(screen.X * 0.6, screen.Y * 0.7))).toBe(false)
				expect(eye.Walks(V2.new(screen.X * 0.2, screen.Y * 0.2))).toBe(false)
			end)
			function eye.Walks()
				return true
			end
			local from = w.point()
			local finger = w.c:Finger(from)
			w.c:Advance(0.5)
			finger:Move(from - V2.new(0, 60))
			finger:Up()
			expect(w.size()).toBe(1)
		end)

		it("over scenery up and down is looking up and down; a longer rest takes it", function()
			local w = game(1, 3)
			local Land = w.c.kernel:Get("Land")
			function Land:Rim()
				return false
			end
			local finger = w.c:Finger(w.point())
			finger:Move(w.point() + V2.new(0, 60))
			finger:Up()
			expect(w.size()).toBe(1)
			local from = w.point()
			finger = w.c:Finger(from)
			w.c:Advance(0.5)
			finger:Move(from + V2.new(0, 60))
			finger:Up()
			expect(w.size()).toBe(0)
		end)

		it("too few lights: it says no in the same moment, and the server is not even asked", function()
			local w = game(1, 1)
			table.clear(w.c.requests)
			local no = 0
			local lacks
			w.c.kernel:_cue("Big.Refused"):Connect(function(_, _, _, few)
				no += 1
				lacks = few
			end)
			local from = w.point()
			local finger = w.c:Finger(from)
			finger:Move(from - V2.new(0, 60))
			expect(no).toBe(1)
			expect(lacks).toBe(1) -- a house takes two more than a horse, and there is one
			expect(w.size()).toBe(1)
			finger:Up()
			w.c:Advance(1)
			expect(table.find(w.c.requests, "Big.Size")).toBe(nil)
		end)
	end)

	it("her lights shine on the grass at night, by day they leave it green", function()
		local w = game(1, 12)
		local Land = w.h:System("Land")
		Land:SetWeather("toon", "clear", 1e5)
		local function shine(hour: number): number
			w.h:Advance((hour - Land:Hour()) % 24 * t.Content("Lands").DAY / 24)
			w.c:Advance(4)
			for _, lamp in w.c.world.workspace.Glow:GetDescendants() do
				if lamp:IsA("PointLight") and lamp.Enabled then
					return lamp.Brightness
				end
			end
			error("no lamp")
		end
		local noon, night = shine(12), shine(23)
		expect(noon < 0.45).toBe(true)
		expect(night > noon * 4).toBe(true)
	end)

	it("a slow line: her body changes at once, and what the server refuses goes back softly", function()
		local w = game(1, 4, { network = { lag = 0.4 } })
		w.c.world:Run(function()
			w.Big:Tap(1)
		end)
		expect(w.Mount:Size()).toBe(1)
		expect(w.Big:Free()).toBe(3)
		w.c:Advance(1.5)
		expect(w.server:Size(w.Mount:Lead())).toBe(1)
		w.server:RegisterBlock("spec", function()
			return true
		end)
		w.c.world:Run(function()
			w.Big:Tap(2)
		end)
		expect(w.Mount:Size()).toBe(2)
		w.c:Advance(1.5)
		expect(w.Mount:Size()).toBe(1)
		expect(w.Big:Free()).toBe(3)
		expect(Rules.cost(w.Mount:Size())).toBe(1)
	end)

	describe("Fill", function()
		it(
			"two friends at one thing: mine fly in at once, his in his own colour, and one sees what is missing",
			function()
				local w = game(0, 4)
				local c, me = w.c, w.p.UserId
				local friend = w.h:Join()
				c:Advance(1)
				local Mount = w.h:System("Mount")
				local at = Mount:Where(w.p)
				Mount:Put(friend, at.x + 6, at.y, at.z, "spec", 0)
				expect({ w.server:SetSize(friend, w.key, 2, true) }).toEqual({ true }) -- he has made a house of it
				c:Advance(1)
				expect(w.size()).toBe(2)
				local fly = w.Big:Lights()
				local flown = {}
				local real = fly.Fly
				function fly:Fly(how)
					table.insert(
						flown,
						{ from = how.from, to = how.to, count = how.count, colour = how.colour }
					)
					return real(self, how)
				end
				c.world:Run(function()
					expect(w.Big:Wish(w.key, 3, 0)).toBe(true) -- eight; he has three in it, I have four
				end)
				expect(w.size()).toBe(2) -- it waits for one more
				expect(w.Big:Free()).toBe(0)
				expect(#flown).toBe(1)
				expect(flown[1].count).toBe(4)
				expect(flown[1].from).toBe(me)
				expect(flown[1].colour ~= false).toBe(true) -- he came first and has gold
				c:Advance(1.5)
				expect(w.server:In(w.key)).toBe(7)
				expect(#flown).toBe(1)
				local ring = fly.rings[w.key]
				expect(#ring.how.colours).toBe(7)
				expect(ring.how.missing).toBe(1)
				expect(#ring.balls).toBe(8)
				w.server:SetSize(friend, w.key, 3, true)
				c:Advance(1.5)
				expect(w.size()).toBe(3)
				expect(#flown).toBe(2)
				expect(flown[2].from).toBe(friend.UserId)
				expect(flown[2].count).toBe(1)
				expect(ring.how.missing).toBe(0)
				-- only mine come out again
				c.world:Run(function()
					expect(w.Big:Wish(w.key, 0, 0)).toBe(true)
				end)
				expect(w.Big:Free()).toBe(4)
				c:Advance(1)
				expect(w.server:In(w.key)).toBe(4)
				expect(w.size()).toBe(2)
				w.h:Leave(friend)
				c:Advance(1)
				expect(w.size()).toBe(0)
				expect(fly.rings[w.key]).toBe(nil)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
