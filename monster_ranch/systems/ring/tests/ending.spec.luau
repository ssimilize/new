-- How a fight ends: one picture and one label that say who has won, then what follows from it.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config, Places = t.Shared("Ring", "Config"), t.Shared("Ring", "Places")
	local FRAME = 1 / 30

	-- wants: which of the four she takes when it has turned; nil = nothing at all
	local function fight(options: any)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat", stuff = "ink", start = 3 } }, options.lights or 12)
		local c = t.ClientHarness.new(
			m.h,
			p,
			{ viewport = t.Roblox.Vector2.new(568, 320), clients = { "big", "hud", "ring" } }
		)
		c:Advance(0.3)
		local key = m:Wild({ line = "budling", stuff = "ink", size = options.size or 1, x = 20, z = 0 })
		m.h:Call(p, "Ring.Challenge", { key = key })
		c:Advance(0.2)
		local ring = c.kernel:Get("Ring")
		local show = ring:Show()
		local function to(seconds: number, fn: () -> boolean): boolean
			for _ = 1, seconds / FRAME do
				if fn() then
					return true
				end
				local plan = show.plans[show.beat]
				if options.wants and plan and plan.turned and not show.answer and show.phase == "wait" then
					local size = options.wants(m, p, show)
					if show:May(size) then
						c.world:Run(function()
							c.kernel:Get("Big"):Tap(size)
						end)
					end
				end
				c:Advance(FRAME)
			end
			return false
		end
		return { m = m, p = p, c = c, ring = ring, show = show, key = key, to = to }
	end

	-- What loses, as often as she may.
	local function wrong(_, _, show): number
		local worst, value = 0, 9
		local Rules = t.Shared("Ring", "Rules")
		for size = 0, 3 do
			local worth = Rules.beats(show.law, size, show.its)
			if show:May(size) and worth < value then
				worst, value = size, worth
			end
		end
		return worst
	end

	local function right(m, p): number
		return m:Right(p)
	end

	local function texts(c): string
		return table.concat(c:Texts(), "|")
	end

	-- How high its feet are over the ground.
	local function over(show, fighter): number
		return fighter.body.place.Position.Y - show.stand:World(fighter.home).Y
	end

	it("won: mine stands high, the arrow points at it, the label says so and what comes next", function()
		local w = fight({ wants = right })
		local show = w.show
		expect(w.to(90, function()
			return show.over ~= nil
		end)).toBe(true)
		expect(show.how).toBe("won")
		local since, high, there = show.now, 0, false
		w.to(9, function()
			high = math.max(high, over(show, show:_me().fighter))
			there = there or string.find(texts(w.c), "You win!", 1, true) ~= nil
			return w.ring:Show() ~= show
		end)
		expect(there).toBe(true)
		expect(high > 0.25 * Places.studs(show.mine)).toBe(true)
		expect(show.now - since > 2 and show.now - since < 3.6).toBe(true)
		expect(w.c.world.errors).toEqual({})
		expect(w.c:Problems()).toEqual({})
	end)

	it("lost: it says who has won, and one press begins it again", function()
		local w = fight({ wants = wrong })
		local show = w.show
		expect(w.to(120, function()
			return show.over ~= nil
		end)).toBe(true)
		expect(show.how).toBe("lost")
		expect(show.row.again).toBe(true)
		for _ = 1, 24 do
			w.c:Advance(FRAME)
		end
		expect(string.find(texts(w.c), "wins!", 1, true) ~= nil).toBe(true)
		expect(over(show, show.it) > 0.25 * show.it.tall).toBe(true)
		expect(over(show, show:_me().fighter) < 0.1 * show:_me().fighter.tall).toBe(true)
		-- The two are of one kind here as in a meadow: the word says which. It is small and has beaten somebody large: two drums.
		expect(string.find(texts(w.c), "The wild", 1, true) ~= nil).toBe(true)
		local larger = show:_me().fighter.tall > show.it.tall * 1.15
		expect(#show.podium.drums).toBe(if larger then 2 else 1)
		local Hud, quiet = w.c.kernel:Get("Hud"), {}
		local say = Hud.Quiet
		Hud.Quiet = function(self, why, on)
			quiet[why] = on
			return say(self, why, on)
		end
		w.c:Click(w.c:Button("Again"))
		expect(w.to(12, function()
			local now = w.ring:Show()
			return now ~= nil and now ~= show
		end)).toBe(true)
		expect(w.ring:Fight().foe.key).toBe(w.key)
		expect(quiet.held).toBe(false) -- the ladder is there again for the next one
		expect(w.c.world.errors).toEqual({})
		expect(w.c:Problems()).toEqual({})
	end)

	it("lost, and nobody presses: for a while the wild one offers it once more", function()
		local w = fight({ wants = wrong })
		local show = w.show
		w.to(120, function()
			return show.over ~= nil
		end)
		w.to(9, function()
			return w.ring:Show() == nil
		end)
		w.c:Advance(0.5)
		expect(w.ring:Show()).toBeNil()
		expect(w.c.world.errors).toEqual({})
		expect(w.c:Problems()).toEqual({})
	end)

	it("it waits 90 seconds: yawns, sits down, and says why it leaves", function()
		local w = fight({ size = 2, lights = 1 })
		local show = w.show
		expect(w.to(80, function()
			return w.ring:Show() ~= show
		end)).toBe(false) -- it is still there
		local why = false
		expect(w.to(30, function()
			why = why or string.find(texts(w.c), "gone off to play", 1, true) ~= nil
			return w.ring:Show() == nil
		end)).toBe(true)
		expect(why).toBe(true)
		expect(show.how).toBe("bored")
		expect(Config.SITS < Config.GONE).toBe(true)
		expect(w.c.world.errors).toEqual({})
		expect(w.c:Problems()).toEqual({})
	end)

	it(
		"the finger comes twice for a few seconds, only at what she can take now, and then never again",
		function()
			local w = fight({ size = 2, lights = 1 })
			local show = w.show
			local Hud = w.c.kernel:Get("Hud")
			local real, on, ups, wrongs = Hud.Finger, nil, 0, 0
			Hud.Finger = function(self, kind, size, ...)
				ups += 1
				on = size
				local back = real(self, kind, size, ...)
				return function()
					on = nil
					back()
				end
			end
			local longest, since = 0, 0
			w.to(70, function()
				since = if on then since + FRAME else 0
				longest = math.max(longest, since)
				if on and not show:May(on) then
					wrongs += 1
				end
				return false
			end)
			Hud.Finger = real
			expect(ups).toBe(2)
			expect(wrongs).toBe(0)
			expect(longest < Config.POINTS + 0.2).toBe(true)
			expect(w.c.world.errors).toEqual({})
		end
	)

	for n, who in { "the one who asked", "the one who was asked" } do
		it("a duel: " .. who .. " leaves, and whoever stays sees it, a moment before it is over", function()
			local m = Meadow.new({ systems = { "big", "ring" } })
			local a = m:Join({ { line = "staticat" } }, 5)
			local b = m:Join({ { line = "inklet" } }, 5)
			local gone, stays = if n == 1 then a else b, if n == 1 then b else a
			local c = t.ClientHarness.new(m.h, stays, { clients = { "big", "hud", "ring" } })
			c:Advance(0.3)
			local id = m.Ring:Duel(a, b, 3)
			expect(id ~= nil).toBe(true)
			c:Advance(3)
			local ring = c.kernel:Get("Ring")
			local show = ring:Show()
			expect(show.it.line).toBe(if n == 1 then "staticat" else "inklet")
			m.h:Call(gone, "Ring.Flee", { fight = id })
			for _ = 1, 24 do
				c:Advance(FRAME)
			end
			expect(ring:Show()).toBe(show)
			expect(show.how).toBe("gone")
			expect(show.it.line).toBe(if n == 1 then "staticat" else "inklet")
			expect(string.find(texts(c), "has left", 1, true) ~= nil).toBe(true)
			c:Advance(Config.TROT + 1)
			expect(ring:Show()).toBeNil()
			expect(c.world.errors).toEqual({})
		end)
	end

	it("only the wild one has a leaf in its fur, and it goes with its body", function()
		local w = fight({})
		local Fighter = getmetatable(w.show.it)
		local told = {}
		local ctx = setmetatable({
			Get = function(_, name)
				if name ~= "Wild" then
					return w.show.ctx:Get(name)
				end
				return {
					Wear = function(_, critter, stuff)
						table.insert(told, stuff)
						return function(shake)
							table.insert(told, if critter.gone then "too late" else tostring(shake))
						end
					end,
				}
			end,
		}, { __index = w.show.ctx })
		w.c.world:Run(function()
			local row = { line = "budling", stuff = "ink", folder = w.show.folder }
			local foe = Fighter.new(ctx, w.show.stand, row)
			foe:Wear({ line = "staticat", stuff = "plush" })
			foe:Destroy()
			row.ribbon = t.Roblox.Color3.new(1, 0, 0.5)
			Fighter.new(ctx, w.show.stand, row):Destroy()
		end)
		expect(told).toEqual({ "ink", "nil", "plush", "nil" })
		expect(w.c.world.errors).toEqual({})
	end)

	it("the ribbon is hers in both rings, and never golden", function()
		local w = fight({})
		local mine = w.show:_me().fighter
		expect(mine.ribbon ~= nil).toBe(true)
		expect(mine.body.outfit.scarf).toBe(mine.ribbon)
		expect(w.show.it.ribbon).toBeNil()
		local h, s = mine.ribbon:ToHSV()
		expect(s > 0.25 and (h < 0.1 or h > 0.17)).toBe(true)
	end)
end
