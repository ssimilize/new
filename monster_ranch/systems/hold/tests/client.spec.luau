-- Holding it on a phone: a real finger on the real client, all the way from the end of a fight to a friend.
return function(t)
	local it, expect = t.it, t.expect
	local Touch, Config = t.Shared("Hold", "Touch"), t.Shared("Hold", "Config")
	local FRAME = 1 / 30

	local function phone(row: any, treats: any?)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "friends", "hold" },
			stubs = {
				Mount = {
					Take = function()
						return true
					end,
					Give = function() end,
					Where = function()
						return { x = 0, z = 0, land = "toon" }
					end,
				},
			},
		})
		local p = h:Join()
		for food, n in treats or {} do
			h:System("Bag"):Add(p, "treat", food, n, "test")
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "bag", "friends", "hud", "hold" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(0.3)
		local lights = row.lights or 0
		expect(h:System("Hold"):Offer(p, row)).toBe(true)
		h:System("Hold"):Now(p).lights = lights
		c:Advance(0.2)
		return h, p, c, c.kernel:Get("Hold")
	end

	local function until_(c, seconds: number, fn: () -> boolean): boolean
		for _ = 1, seconds / FRAME do
			if fn() then
				return true
			end
			c:Advance(FRAME)
		end
		return false
	end

	-- A finger that does what its body asks.
	local function plays(c, hold)
		local lap, finger = hold:Lap(), nil
		expect(until_(c, 5, function()
			return lap.phase == "play"
		end)).toBe(true)
		local camera = c.world.game:GetService("Workspace").CurrentCamera
		local V3 = t.Roblox.Vector3.new
		local done = until_(c, 25, function()
			if lap.phase ~= "play" then
				return true
			end
			local want = Touch.auto(lap.touch)
			local at = lap.base * (lap.MIDDLE + V3(want.x, want.y, 0))
			local point = camera:WorldToViewportPoint(at)
			local place = t.Roblox.Vector2.new(point.X, point.Y - 58) -- as the engine says it: without the bar on top
			if want.down and not finger then
				finger = c:Finger(place)
			elseif want.down then
				finger:Move(place)
			elseif finger then
				finger:Up()
				finger = nil
			end
			return false
		end)
		if finger then
			finger:Up()
		end
		expect(done).toBe(true)
		return lap
	end

	for game, lines in Config.GAMES do
		it("a finger can play " .. game, function()
			local _, p, c, hold = phone({ line = lines[1], stuff = "ink", size = 0, way = "giveBack" })
			local lap = plays(c, hold)
			expect(Touch.share(lap.touch) >= 60).toBe(true)
			expect(lap.touch.t < 14).toBe(true)
			expect(until_(c, 5, function()
				return hold:Lap() == nil
			end)).toBe(true)
			expect(hold:Now()).toBeNil()
			expect(c:Store("profile.Friends.trust." .. lines[1])).toBe(1)
			expect(c:Problems()).toEqual({})
			expect(p ~= nil).toBe(true)
		end)
	end

	it("two pictures: it gets its Big back and comes along", function()
		local food = Config.favourite("inklet")
		local h, p, c, hold = phone(
			{ line = "inklet", stuff = "ink", size = 2, way = "giveBack", lights = 3 },
			{ [food] = 1 }
		)
		local lap = plays(c, hold)
		expect(#lap.lights).toBe(3)
		c:Advance(2)
		local root = c.kernel:Get("Hud"):Find("ring")
		for _, name in { "Keep", "Treat", "Back" } do
			local button = root:FindFirstChild(name)
			expect(button.AbsoluteSize.X >= 44).toBe(true)
			expect(c:IsShown(button)).toBe(true)
			expect(button.AbsolutePosition.X >= 0).toBe(true)
			expect(button.AbsolutePosition.Y + button.AbsoluteSize.Y <= 320).toBe(true)
		end
		c:Click(root:FindFirstChild("Treat"))
		c:Advance(2.5)
		expect(c:Store("profile.Friends.trust.inklet")).toBe(2)
		root = c.kernel:Get("Hud"):Find("ring")
		expect(root:FindFirstChild("Treat")).toBeNil()
		c:Click(root:FindFirstChild("Back"))
		expect(until_(c, 8, function()
			return hold:Lap() == nil
		end)).toBe(true)
		local Friends = h:System("Friends")
		expect(#Friends:List(p)).toBe(2)
		expect(c:Problems()).toEqual({})
	end)

	it("a lost word is said again", function()
		local h, p, c, hold =
			phone({ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		local lap = hold:Lap()
		c:Advance(0.8)
		lap.touch.good, lap.touch.full = 0.99, 0.999 -- sooner than the server believes, and then the answer gets lost
		c.network = { lag = 0.1, loss = 0, order = { "fine", "answer", "fine" } }
		plays(c, hold)
		expect(until_(c, 12, function()
			local root = c.kernel:Get("Hud"):Find("ring")
			return root ~= nil and root:FindFirstChild("Back") ~= nil
		end)).toBe(true)
		c:Advance(0.5)
		c:Click(c.kernel:Get("Hud"):Find("ring"):FindFirstChild("Back"))
		expect(until_(c, 12, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(#h:System("Friends"):List(p)).toBe(2)
	end)

	it("nobody has to: it hops down by itself, and the server ends what never ends", function()
		local h, p, c, hold =
			phone({ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		local lap = hold:Lap()
		expect(until_(c, Touch.MOST + 5, function()
			return lap.phase ~= "play" and lap.phase ~= "sit"
		end)).toBe(true)
		expect(Touch.share(lap.touch)).toBe(0)
		expect(until_(c, Config.MOST, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(c:Store("profile.Friends.trust.budling") or 0).toBe(0)
		expect(#h:System("Friends"):List(p)).toBe(1)
		c:Advance(1)
		for _, thing in c.world.game:GetService("Workspace"):GetChildren() do
			expect(string.match(thing.Name, "^Light%d") == nil).toBe(true)
		end
		expect(c:Problems()).toEqual({})
	end)
end
