-- Pouring before the server has answered: kilograms climb at once, and whatever the net does, what stands on the
-- screen in the end is what the server says, and no star is poured twice.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local Laws = t.Content("Laws")

	local function world(options)
		local h = t.TestKernel.new({ systems = { "pets" } })
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat", false)
		h:System("Pets"):AddStars(p, options.stars or 60, "flight")
		if options.eaten then
			h:Section(p, "Pets").pets.staticat.eaten = options.eaten
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets" },
			viewport = Vector2.new(568, 320),
			network = options.network,
		})
		c:Advance(0.5)
		expect(table.concat(c:Problems(), "\n")).toBe("")
		return h, p, c, c.kernel:Get("Pets")
	end
	local function button(c)
		return c.playerGui:FindFirstChild("Feed", true)
	end
	local function centre(gui)
		return gui.AbsolutePosition + gui.AbsoluteSize / 2
	end
	local function feeds(c): number
		local count = 0
		for _, call in c.requests do
			if (call.action or call.name or call[1]) == "Pets.Feed" then
				count += 1
			end
		end
		return count
	end

	-- Holds the Feed button and checks both ends; returns the server's section.
	local function play(options)
		local h, p, c, Pets = world(options)
		local save = h:Section(p, "Pets")
		local all = save.jar + save.pets.staticat.eaten
		local kg = Pets:Kg("staticat")
		local finger = c:Finger(centre(button(c)))
		c:Advance(0.05, 0.05)
		expect(Pets:Kg("staticat") > kg).toBe(true)
		expect(Pets:Jar() < (options.stars or 60)).toBe(true)
		local last = 0
		for _ = 1, math.floor((options.hold or 1) / 0.05) do
			c:Advance(0.05, 0.05)
			local now = Pets:Kg("staticat")
			expect(now >= last).toBe(true) -- never back while she eats
			last = now
		end
		finger:Up()
		c:Advance(options.settle or 6, 0.1)
		expect(save.jar + save.pets.staticat.eaten).toBe(all)
		expect(math.abs(Pets:Kg("staticat") - Laws.kg(save.pets.staticat.eaten, 0)) < 1e-6).toBe(true)
		expect(Pets:Jar()).toBe(save.jar)
		return save, c, Pets, last
	end

	describe("pouring", function()
		it("climbs in the first frame and ends at the server's number", function()
			local save, c = play({})
			expect(save.pets.staticat.eaten > 10).toBe(true)
			expect(save.jar > 0).toBe(true)
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)

		it("does the same on a slow net", function()
			local save, _, _, last = play({ network = { lag = 0.6 } })
			expect(save.pets.staticat.eaten > 10).toBe(true)
			expect(math.abs(last - Laws.kg(save.pets.staticat.eaten, 0)) < 2.5).toBe(true)
		end)

		it("pours nothing twice and loses nothing when calls and answers get lost", function()
			for seed = 1, 6 do
				local save, _, _, last = play({
					network = { lag = 0.1, loss = 0.45, seed = seed },
					hold = 1.5,
					settle = 30,
				})
				-- All that was seen to be poured has arrived.
				expect(math.abs(last - Laws.kg(save.pets.staticat.eaten, 0)) < 2.5).toBe(true)
			end
		end)

		it("empties the jar in three seconds, and an empty jar pours nothing", function()
			local save, c = play({ stars = 40, hold = 3.6 })
			expect(save.jar).toBe(0)
			expect(save.pets.staticat.eaten).toBe(40)
			local before = feeds(c)
			local finger = c:Finger(centre(button(c)))
			c:Advance(1)
			finger:Up()
			c:Advance(1)
			expect(feeds(c)).toBe(before)
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)

		it("grows into the next form across 100 kg, and goes on under the same thumb", function()
			local h, p, c, Pets = world({ stars = 400, eaten = Laws.eatenFor(90, 0) })
			local evolved = {}
			c.kernel:_cue("Pets.Evolved"):Connect(function(line, from, to, long)
				table.insert(evolved, { line, from, to, long })
			end)
			local body = Pets:Body("staticat")
			expect(body.form).toBe(1)
			local finger = c:Finger(centre(button(c)))
			c:Advance(2)
			expect(body.show ~= nil).toBe(true)
			local kg = Pets:Kg("staticat")
			c:Advance(2)
			expect(Pets:Kg("staticat")).toBe(kg)
			c:Advance(6)
			expect(body.form).toBe(2)
			expect(#evolved).toBe(1)
			expect(evolved[1][4]).toBe(true)
			expect(Pets:Kg("staticat") > kg).toBe(true)
			finger:Up()
			c:Advance(3)
			expect(h:Section(p, "Pets").pets.staticat.shown).toBe(2)
			expect(Pets:Kg("staticat")).toBe(Laws.kg(h:Section(p, "Pets").pets.staticat.eaten, 0))
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)
	end)

	describe("stars on their way", function()
		it("shows them only when they fly in, and rolls to the truth when nobody pays", function()
			local h, p, c, Pets = world({ stars = 100 })
			local pay = Pets:Expect()
			h:System("Pets"):AddStars(p, 50, "flight")
			h:Step()
			c:Advance(2)
			expect(Pets:Jar()).toBe(100)
			pay(Pets:Body("staticat").hit)
			c:Advance(2.8)
			expect(Pets:Jar()).toBe(150)
			Pets:Expect()
			h:System("Pets"):AddStars(p, 7, "flight")
			c:Advance(5)
			expect(Pets:Jar()).toBe(150)
			c:Advance(8)
			expect(Pets:Jar()).toBe(157)
			-- A sum the server does not know yet is on the screen at once.
			local early = Pets:Expect()
			early(Pets:Body("staticat").hit, 20)
			c:Advance(2.2)
			expect(Pets:Jar()).toBe(177)
			h:System("Pets"):AddStars(p, 20, "pile")
			c:Advance(3)
			expect(Pets:Jar()).toBe(177)
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)
	end)
end
