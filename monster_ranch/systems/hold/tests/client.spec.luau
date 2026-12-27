-- Holding it on a phone: a real finger on the real client, all the way from the end of a fight to a friend.
return function(t)
	local it, expect = t.it, t.expect
	local Touch, Config = t.Shared("Hold", "Touch"), t.Shared("Hold", "Config")
	local FRAME = 1 / 30

	local function need(line: string): number
		return t.Shared("Friends", "Config").HEARTS[t.Content("Lines").ById[line].rarity]
	end

	-- lacks: she has met this family before, so many hearts are missing until it comes along.
	local function phone(row: any, treats: any?, lacks: number?, motion: boolean?)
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
		if lacks then
			h:System("Friends"):Trust(p, row.line, need(row.line) - lacks)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "bag", "friends", "hud", "hold" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(0.3)
		if motion == false then
			c.kernel.Prefs.Motion(false)
		end
		c.kernel.Core.Critters.Floor(function()
			return 0
		end)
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

	it("whichever hand strokes is no longer under it as well", function()
		local _, _, c, hold =
			phone({ line = "staticat", stuff = "ink", size = 0, lights = 0, way = "giveBack" })
		local lap = hold:Lap()
		expect(until_(c, 5, function()
			return lap.phase == "play"
		end)).toBe(true)
		local function near(hand): boolean
			return (hand.cup:GetPivot().Position - lap.base.Position).Magnitude < 50
		end
		expect(near(lap.hands[1]) and near(lap.hands[-1])).toBe(true)
		local both, gone = false, false
		expect(until_(c, 12, function() -- without a finger a hand shows her how
			for _, hand in lap.hands do
				if hand.out > 0.96 then
					gone = gone or not near(hand)
					both = both or near(hand)
				end
			end
			return gone
		end)).toBe(true)
		expect(both).toBe(false) -- not even for a frame
	end)

	it("two pictures: it gets its Big back and comes along", function()
		local food = Config.favourite("floelet")
		local h, p, c, hold = phone(
			{ line = "floelet", stuff = "ink", size = 2, way = "giveBack", lights = 3 },
			{ [food] = 1 },
			3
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
		expect(c:Store("profile.Friends.trust.floelet")).toBe(need("floelet") - 1)
		root = c.kernel:Get("Hud"):Find("ring")
		expect(root:FindFirstChild("Treat")).toBeNil()
		c:Click(root:FindFirstChild("Back"))
		local eyes = require("../../../core/tests/BlindHelp")(c)
		expect(until_(c, 8, function()
			eyes.look(FRAME)
			return hold:Lap() == nil
		end)).toBe(true)
		eyes.good()

		local Friends = h:System("Friends")
		expect(#Friends:List(p)).toBe(2)
		expect(c:Problems()).toEqual({})
	end)

	it("won is won: it says how it wants to be held, stays by itself, and is called hers", function()
		local h, p, c, hold =
			phone({ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		c:Advance(0.5)
		expect(c:HasText("Rub its belly")).toBe(true)
		plays(c, hold)
		c:Advance(1)
		expect(c.kernel:Get("Hud"):Find("ring")).toBeNil() -- nothing to choose
		expect(c:HasText("Tulibun is yours!")).toBe(true)
		local word = c.kernel:Get("Hud"):Find("toast"):FindFirstChild("Word", true)
		expect(word.AbsolutePosition.X >= 0 and word.AbsolutePosition.X + word.AbsoluteSize.X <= 568).toBe(
			true
		)
		expect(until_(c, 6, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(#h:System("Friends"):List(p)).toBe(2)
		expect(c:Problems()).toEqual({})
	end)

	it("the first friend: stroked, hic, and it stays, with no picture to choose", function()
		local _, p, c, hold = phone({
			line = "budling",
			stuff = "ink",
			size = 2,
			way = "giveBack",
			lights = 3,
			own = true,
			hearts = true,
		})
		local lap = plays(c, hold)
		c:Advance(0.5)
		expect(lap.phase).toBe("stay")
		expect(c:HasText("?")).toBe(false)
		expect(until_(c, 6, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(#c:Store("profile.Friends.team")).toBe(2)
		expect(p ~= nil).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("who was beaten as it loves jumps into the hands by itself, half content", function()
		local _, _, c, hold = phone({
			line = "budling",
			stuff = "ink",
			size = 2,
			way = "giveBack",
			lights = 3,
			loves = 2,
			eager = true,
		})
		local lap = hold:Lap()
		expect(lap.touch.full).toBe(0.5)
		plays(c, hold)
		c:Advance(1)
		expect(c:Problems()).toEqual({})
	end)

	it(
		"with reduced motion the lens cuts twice when a house gets its Big back, and nobody stands in its way",
		function()
			local _, _, c, hold = phone(
				{ line = "inklet", stuff = "ink", size = 2, way = "giveBack", lights = 3 },
				nil,
				2,
				false
			)
			local lap = plays(c, hold)
			local V = t.Roblox.Vector3.new
			expect(lap:Passes(lap.base * V(0, 0, 20), 8)).toBe(true) -- where the lens goes back to
			expect(lap:Passes(lap.base * V(12, 0, 60), 26)).toBe(false)
			expect(lap:Passes(lap.base * V(0, 0, -30), 26)).toBe(false) -- before it: that is the picture
			c:Advance(2)
			c:Click(c.kernel:Get("Hud"):Find("ring"):FindFirstChild("Back"))
			local jumps, was = 0, lap:Eye()
			until_(c, 9, function()
				local eye = lap:Eye()
				if (eye.Position - was.Position).Magnitude > 0.01 then
					jumps += 1
				end
				was = eye
				return hold:Lap() == nil
			end)
			expect(jumps).toBe(2)
			expect(c:Problems()).toEqual({})
		end
	)

	it("a pad that is pulled out lets go, and a letter for the chat is no hand", function()
		local _, _, c, hold =
			phone({ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		local lap = hold:Lap()
		local touched
		local step = lap.Step
		lap.Step = function(self, dt, finger)
			touched = finger and finger.down or false
			return step(self, dt, finger)
		end
		until_(c, 4, function()
			return lap.phase == "play"
		end)
		local Mock, Enum = require("../../../scripts/runtime/RobloxMock"), t.Roblox.Enum
		Mock.fire(
			c.world.game:GetService("UserInputService"),
			"InputBegan",
			Mock.newInput(c.world, {
				KeyCode = Enum.KeyCode.Space,
				UserInputType = Enum.UserInputType.Keyboard,
				UserInputState = Enum.UserInputState.Begin,
			}),
			true
		)
		c:Advance(0.1)
		expect(touched).toBe(false)
		c:UseGamepad(true)
		c:Stick(1, 0)
		c:KeyDown("ButtonA")
		c:Advance(0.1)
		expect(touched).toBe(true)
		c:UseGamepad(false)
		c:Advance(0.1)
		expect(touched).toBe(false)
		expect(c:Problems()).toEqual({})
	end)

	it("a lost word is said again", function()
		local h, p, c, hold =
			phone({ line = "inklet", stuff = "ink", size = 2, way = "giveBack", lights = 3 }, nil, 2)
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

	it("the ribbon of the hands works on a pad", function()
		local _, _, c, hold =
			phone({ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		c:Advance(1)
		c:Press("ButtonB") -- the first one only takes the ribbon into the hand
		c:Advance(0.3)
		expect(hold:Lap() ~= nil).toBe(true)
		c:Press("ButtonB")
		expect(until_(c, 5, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("let go early it hops down, and the bowl of the album feeds a friend", function()
		local h, p, c, hold = phone(
			{ line = "budling", stuff = "ink", size = 2, way = "giveBack", lights = 3 },
			{ berry = 1 }
		)
		c:Advance(1)
		expect(c.kernel:Get("Hud"):Find("wake") ~= nil).toBe(true)
		c.world:Run(function()
			hold:Go()
		end)
		expect(until_(c, 5, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(c.kernel:Get("Hud"):Find("wake")).toBeNil()
		expect(#h:System("Friends"):List(p)).toBe(2) -- won is won
		local ok, got = nil, nil
		c.world:Run(function()
			ok, got = hold:Treat("berry", h:System("Friends"):List(p)[1])
		end)
		c:Advance(0.5)
		expect(ok).toBe(true)
		expect(type(got.love)).toBe("boolean")
		expect(c:Problems()).toEqual({})
	end)

	it(
		"its hands are still being made: nothing stands in for them, it waits in the grass and is lifted when they come",
		function()
			local _, _, c, hold =
				phone({ line = "staticat", stuff = "ink", size = 1, key = "w_1", way = "ring" })
			local first = hold:Lap()
			local Lap, ctx, now = getmetatable(first), first.ctx, first.now
			local kit = ctx.World.Kit
			local real, come = kit.Expect, false
			kit.Expect = function(...)
				return come and real(...)
			end
			local lap
			c.world:Run(function()
				lap = Lap.new(ctx, now, { x = 60, z = 0, y = 0 })
			end)
			local function step(seconds: number)
				for _ = 1, seconds / FRAME do
					c.world:Run(function()
						lap:Step(FRAME)
					end)
					c:Advance(FRAME) -- its body is on its way
				end
			end
			step(1.5)
			expect(lap.phase).toBe("sit")
			expect(math.abs(lap.put.Position.Y) < 0.3).toBe(true) -- its feet are on the ground
			expect(lap:Eye().Position.Y < 2).toBe(true)
			for _, hand in lap.hands do
				expect(hand.cup:GetPivot().Position.Y < -1000).toBe(true)
				expect(hand.stroke:GetPivot().Position.Y < -1000).toBe(true)
			end
			come = true
			step(0.8)
			expect(lap.phase).toBe("play")
			expect(lap.put.Position.Y > 3).toBe(true)
			expect((lap.hands[1].cup:GetPivot().Position - lap.put.Position).Magnitude < 4).toBe(true)
			-- They never come: she plays down there, and nothing of her plays on for ever.
			come = false
			lap:Destroy()
			c.world:Run(function()
				lap = Lap.new(ctx, now, { x = 60, z = 0, y = 0 })
			end)
			step(7)
			expect(lap.phase).toBe("play")
			expect(math.abs(lap.put.Position.Y) < 0.6).toBe(true)
			lap:Destroy()
		end
	)

	it("a wild one has its leaf on, and shakes it off in the moment it becomes a friend", function()
		local _, _, c, hold = phone({ line = "staticat", stuff = "ink", size = 1, key = "w_1", way = "ring" })
		local first = hold:Lap()
		local Lap = getmetatable(first)
		local told = {}
		local Wild = {
			Wear = function(_, critter, stuff)
				table.insert(told, { "on", critter.line == "staticat", stuff })
				return function(shake)
					table.insert(told, { if shake then "flies" else "off" })
				end
			end,
		}
		local ctx = setmetatable({
			Get = function(_, name)
				return if name == "Wild" then Wild else first.ctx:Get(name)
			end,
		}, { __index = first.ctx })
		for _, how in { "friend", "goes", "egg" } do
			local now = table.clone(first.now)
			now.key = if how == "egg" then false else "w_1"
			told = {}
			local lap
			c.world:Run(function()
				lap = Lap.new(ctx, now, { x = 60, z = 0, y = 0 })
				lap:Keep(how == "friend")
			end)
			for _ = 1, 1 / FRAME do
				c.world:Run(function()
					lap:Step(FRAME)
				end)
				c:Advance(FRAME)
			end
			c.world:Run(function()
				lap:Destroy()
			end)
			local list = {}
			for i, one in told do
				list[i] = one[1]
			end
			expect(list).toEqual(
				if how == "friend" then { "on", "flies" } elseif how == "goes" then { "on", "off" } else {}
			)
		end
		expect(c.world.errors).toEqual({})
	end)

	it(
		"with a hero they are her own hands: they carry, one strokes under the finger, the chalk shows how",
		function()
			local _, _, c, hold =
				phone({ line = "staticat", stuff = "ink", size = 1, key = "w_1", way = "ring" })
			local first = hold:Lap()
			local Lap, now = getmetatable(first), table.clone(first.now)
			now.game = "rub"
			local Near = c:require(c.core.Hero).Near
			local colours = { skin = 0xFFD9BE, hand = 0xFFD9BE, sleeve = 0xFF6F91 }
			local own
			local Hero = {
				Mine = function()
					return true
				end,
				Hands = function(_, soon)
					if soon then
						return Near.Soon(colours)
					end
					own = Near.New({ colours = colours })
					return own
				end,
			}
			local ctx = setmetatable({
				Get = function(_, name)
					return if name == "Hero" then Hero else first.ctx:Get(name)
				end,
			}, { __index = first.ctx })
			local lap, finger
			c.world:Run(function()
				lap = Lap.new(ctx, now, { x = 60, z = 0, y = 0 })
			end)
			function lap.On() -- where on its body the finger lies
				return 0.1, -0.1
			end
			local function step(seconds: number, each: (() -> boolean?)?)
				for _ = 1, seconds / FRAME do
					c.world:Run(function()
						lap:Step(FRAME, finger)
					end)
					c:Advance(FRAME)
					if each and each() then
						return true
					end
				end
				return false
			end
			expect(step(40, function()
				return lap.phase == "play" and lap.low <= 0
			end)).toBe(true)
			expect(lap.hands[1].cup).toBe(false)
			step(0.6)
			local function palm(side: number): number
				return (own.sides[side].place.Position - lap.put.Position).Magnitude
			end
			expect(palm(1) < 3 and palm(-1) < 3).toBe(true)

			finger = { x = 0, y = 0, down = true }
			step(0.6)
			local side = lap.side
			expect(own.sides[side].name).toBe("stroke")
			expect(own.sides[-side].name).toBe("cup")
			expect((own:Tip(side) - lap.base * lap.hands[side].at).Magnitude < 0.5).toBe(true)
			expect(lap.hands[side].show:GetPivot().Position.Y < -1000).toBe(true)

			-- The finger has gone: her hand goes back under it, and after a while the mitten of chalk does it.
			finger = nil
			local seen = false
			step(6, function()
				for _, hand in lap.hands do
					if hand.show:GetPivot().Position.Y > -1000 then
						seen = true
						if own.sides[1].name ~= "cup" or own.sides[-1].name ~= "cup" then
							error("her hand and the chalk stroke at once")
						end
					end
				end
				return seen
			end)
			expect(seen).toBe(true)
			local model = own.Model
			lap:Destroy()
			expect(model.Parent).toBeNil()
			expect(c:Problems()).toEqual({})
		end
	)

	it("nobody has to: it hops down by itself, and the server ends what never ends", function()
		local h, p, c, hold =
			phone({ line = "floelet", stuff = "ink", size = 2, way = "giveBack", lights = 3 })
		local lap = hold:Lap()
		expect(until_(c, Touch.MOST + 5, function()
			return lap.phase ~= "play" and lap.phase ~= "sit"
		end)).toBe(true)
		expect(Touch.share(lap.touch)).toBe(0)
		expect(until_(c, Config.MOST, function()
			return hold:Lap() == nil
		end)).toBe(true)
		expect(c:Store("profile.Friends.trust.floelet") or 0).toBe(0)
		expect(#h:System("Friends"):List(p)).toBe(1)
		c:Advance(1)
		for _, thing in c.world.game:GetService("Workspace"):GetChildren() do
			expect(string.match(thing.Name, "^Light%d") == nil).toBe(true)
		end
		expect(c:Problems()).toEqual({})
	end)

	it("two fingers never lie on its eyes or its mouth", function()
		for _, line in { "budling", "staticat", "inklet", "cometkit" } do
			local _, _, c, hold =
				phone({ line = line, stuff = "ink", size = 0, lights = 0, way = "giveBack" })
			local lap = hold:Lap()
			expect(until_(c, 5, function()
				return lap.phase == "play"
			end)).toBe(true)
			local seat = lap.base * t.Roblox.CFrame.new(lap.MIDDLE)
			local function mark(name: string)
				return seat:PointToObjectSpace(lap.put * lap.body:Local(name).Position)
			end
			local mouth, crown = mark("mouth"), mark("head")
			local eyes = mouth.Y + (crown.Y - mouth.Y) * 0.4
			for side = -1, 1, 2 do
				for x = -1.4, 1.4, 0.1 do
					for y = -1.2, 1.4, 0.1 do
						local at = lap:_skin(x, y, side)
						local Y = at.Y - (lap.MIDDLE.Y - 3.42)
						for _, face in { { 0, mouth.Y }, { -0.3, eyes }, { 0.3, eyes } } do
							-- They reach from their tips to her side, sinking by half a stud a stud, 0.2 studs up and down.
							local ahead = (mouth.X + face[1] - at.X) * side
							local over = ahead > 0 and math.abs(Y - 0.53 * ahead - face[2]) < 0.2
							expect(over).toBe(false)
						end
					end
				end
			end
		end
	end)

	it("hearts fly from its head into the next heart of the row, and stay on the glass", function()
		local _, _, c, hold =
			phone({ line = "budling", stuff = "ink", size = 0, lights = 0, way = "giveBack" })
		local lap = hold:Lap()
		c:Advance(0.8)
		local row = c.kernel:Get("Hud"):Find("toast")
		local seen, last = 0, nil
		c.world:Run(function()
			lap.Heart(lap.base * (lap.MIDDLE + t.Roblox.Vector3.new(0, 0.6, 0.4)), 3)
		end)
		for _ = 1, 1.2 / FRAME do
			c:Advance(FRAME)
			local flyer = row:FindFirstChild("Flyer1")
			if flyer.Visible then
				seen += 1
				last = flyer.Position
				-- 58: the bar of the phone, above which places begin to count
				expect(row.AbsolutePosition.Y + 58 + flyer.Position.Y.Offset > 14).toBe(true)
			end
		end
		expect(seen > 10).toBe(true)
		expect(math.abs(last.X.Offset - 18) < 12).toBe(true)
		expect(math.abs(last.Y.Offset - 18) < 12).toBe(true)
		expect(row:FindFirstChild("Flyer1").Visible).toBe(false)
		expect(c:Problems()).toEqual({})
	end)
end
