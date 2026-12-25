-- Two friends on two phones: her face on the map and one tap to her, the wave that calls, the card that says "Come!".
return function(t)
	local it, expect = t.it, t.expect
	local FRAME = 1 / 30
	local V2 = t.Roblox.Vector2

	local function boot(how)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "mount", "home", "hud", "hero" },
		})
		h.adapters.friends[601], h.adapters.friends[602] = { [602] = true }, { [601] = true }
		local a, b = h:Join(601, "Ann"), h:Join(602, "Bo")
		h:Advance(4)
		local Mount, Land = h:System("Mount"), h:System("Land")
		local function put(p, x, z)
			Mount:Put(p, x, Land:Height(x, z), z, "test", 0)
			h:Advance(1.2)
		end
		put(a, -200, 60)
		put(b, 560, 200)
		how = how or {}
		how.set, how.clients = "wild", { "hud" }
		how.viewport = how.viewport or V2.new(568, 320)
		local c = t.ClientHarness.new(h, a, how)
		c:Advance(0.5, FRAME)
		return h, c, a, b, put
	end
	local function find(root, name)
		return root and root:FindFirstChild(name, true)
	end
	local function layer(c)
		return c.playerGui.Hud
	end
	-- All cards that are waiting: each one stays a while.
	local function past(c)
		c:Advance(24, FRAME)
	end

	it("has her face on the map where she is, and a tap goes there", function()
		local h, c, a, b, put = boot({ touch = true })
		expect(find(find(layer(c), "Map"), "Pal1") ~= nil).toBe(true) -- already on the small one
		c.kernel.Router:Open("Hud.Map")
		c:Advance(1, FRAME)
		local map = find(c.playerGui.Screens, "Map")
		local at, beside = find(map, "PalAt1"), find(map, "Pal1")
		local before = at.Position.X.Offset
		put(b, -560, 200)
		c:Advance(0.5, FRAME)
		expect(at.Position.X.Offset < before).toBe(true) -- she moves on the open map
		expect(beside.AbsoluteSize.X >= 44).toBe(true)
		expect(find(map, "Call") ~= nil).toBe(true)
		c:Click(beside)
		c:Advance(1, FRAME)
		expect(c.kernel.Router:Current()).toBeNil()
		local one, two = h:System("Mount"):Where(a), h:System("Mount"):Where(b)
		expect(math.abs(one.x - two.x) + math.abs(one.z - two.z) < 60).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("shows who calls, one tap goes there; the star says yes", function()
		local h, c, a, b, put = boot({ touch = true })
		expect(find(layer(c), "Pal") ~= nil).toBe(true) -- "I am here!": Bo has begun to play
		past(c)
		expect(find(layer(c), "Pal")).toBeNil()
		h:Call(b, "Hud.Call", {})
		c:Advance(1, FRAME)
		expect(c:HasText("Come", layer(c))).toBe(true)
		c:Click(find(layer(c), "PalYes"))
		c:Advance(1.5, FRAME)
		expect(h:LastEvent(b, "Hud.Pal").payload.kind).toBe("yes")
		expect(find(layer(c), "Pal")).toBeNil()
		h:Advance(14)
		h:Call(b, "Hud.Call", {})
		c:Advance(1, FRAME)
		c:Click(find(layer(c), "PalGo"))
		c:Advance(1, FRAME)
		local one, two = h:System("Mount"):Where(a), h:System("Mount"):Where(b)
		expect(math.abs(one.x - two.x) + math.abs(one.z - two.z) < 60).toBe(true)
		expect(h:LastEvent(b, "Hud.Pal").payload.kind).toBe("here")
		put(a, -200, 60)
		expect(c:Problems()).toEqual({})
	end)

	it("goes with E, waits for the end of a fight, and is silent for whoever wants no questions", function()
		local h, c, a, b, put = boot()
		past(c)
		c.kernel:Get("Hud"):Quiet("fight", true)
		h:Call(b, "Hud.Call", {})
		c:Advance(2, FRAME)
		expect(find(layer(c), "Pal")).toBeNil()
		c.kernel:Get("Hud"):Quiet("fight", false)
		c:Advance(1.5, FRAME)
		expect(find(layer(c), "Pal") ~= nil).toBe(true)
		c:Press("E")
		c:Advance(1, FRAME)
		local one, two = h:System("Mount"):Where(a), h:System("Mount"):Where(b)
		expect(math.abs(one.x - two.x) + math.abs(one.z - two.z) < 60).toBe(true)
		put(a, -200, 60)
		past(c)
		c.kernel.Store:ApplyPatches({ { "profile.Folk", { asks = "none" } } })
		h:Call(b, "Hud.Call", {})
		c:Advance(1.5, FRAME)
		expect(find(layer(c), "Pal")).toBeNil()
		expect(c:Problems()).toEqual({})
	end)

	it("calls with a wave, and a cheer says yes to who has called", function()
		local h, c, a, b = boot()
		c.kernel:_cue("Hero.Felt"):Fire(a.UserId, "wave")
		c:Advance(0.5, FRAME)
		expect(h:LastEvent(b, "Hud.Pal").payload.kind).toBe("come")
		h:Call(b, "Hud.Call", {})
		c:Advance(t.Shared("Hud", "Pals").CLOCK, FRAME) -- her own call was one card: the next waits its ten seconds
		c.kernel:_cue("Hero.Felt"):Fire(a.UserId, "cheer")
		c:Advance(0.5, FRAME)
		expect(h:LastEvent(b, "Hud.Pal").payload.kind).toBe("yes")
		-- far away, and her body is not here: the lantern still knows the way
		local at = c.kernel:Get("Hud"):Pal(b.UserId)
		expect(math.abs(at.X - 560) < 2).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("keeps clear of the flags of the team, and goes when she is beside me already", function()
		local h, c, a, b, put = boot({ touch = true })
		past(c)
		local Hud = c.kernel:Get("Hud")
		for count = 1, 3 do -- one flag leaves room beside it, three do not
			local take = Hud:Put("team", function()
				return Hud.Kit.Team({
					Rows = function()
						return table.move({
							{ id = "a", line = "cometkit", size = 0 },
							{ id = "b", line = "bubblin", size = 0 },
							{ id = "c", line = "dawnling", size = 0 },
						}, 1, count, 1, {})
					end,
				})
			end)
			c:Advance(2, FRAME)
			put(a, -200, 60)
			c.character.PrimaryPart.CFrame = t.Roblox.CFrame.new(-200, 0, 60)
			h:Advance(14)
			h:Call(b, "Hud.Call", {})
			c:Advance(2, FRAME)
			local card, flags = find(layer(c), "Pal"), 0
			expect(card ~= nil and find(card, "PalYes") ~= nil).toBe(true)
			local at, size = card.AbsolutePosition, card.AbsoluteSize
			for _, flag in Hud:Find("team"):GetDescendants() do
				if flag:IsA("GuiButton") and flag.Visible then
					flags += 1
					local corner = flag.AbsolutePosition + flag.AbsoluteSize
					expect(at.X >= corner.X or at.Y >= corner.Y).toBe(true)
				end
			end
			expect(flags >= count).toBe(true)
			expect(at.X >= 0 and at.X + size.X <= 568).toBe(true)
			Hud:Go(b.UserId) -- by another way than the card
			local there = h:System("Mount"):Where(b)
			c.character.PrimaryPart.CFrame = t.Roblox.CFrame.new(there.x, there.y, there.z) -- the client of mount is not here
			c:Advance(2, FRAME)
			expect(find(layer(c), "Pal")).toBeNil()
			take()
			c:Advance(1, FRAME)
			h:Call(a, "Hud.Yes", { user = b.UserId }) -- or three calls without an answer would be enough
		end
		expect(c:Problems()).toEqual({})
	end)
end
