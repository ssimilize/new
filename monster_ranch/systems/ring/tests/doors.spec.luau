-- How a fight begins on the screen: a prompt over the wild one that has bowed, over somebody else's fight, over a friend who asks;
-- and what the ladder says while it lasts.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)

	local function boot(lights: number, line: string?)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = line or "staticat" } }, lights)
		return m, p
	end

	local function phone(m, p)
		local c = t.ClientHarness.new(m.h, p, {
			viewport = t.Roblox.Vector2.new(568, 320),
			clients = { "big", "hud", "ring" },
		})
		c:Advance(0.5)
		-- Where the wild ones stand: a small table instead of the whole client of `wild`.
		c.kernel._systems.Wild = {
			state = "ready",
			module = {
				Name = "Wild",
				Body = function() end,
				At = function(_, key)
					local row = m.wild[key]
					local root = c.character.HumanoidRootPart.Position
					return row and t.Roblox.CFrame.new(root + t.Roblox.Vector3.new(6, 0, 0))
				end,
			},
		}
		return c, c.kernel:Get("Ring")
	end

	local function prompt(c)
		return c.playerGui.Hud.Layer:FindFirstChild("Prompt", true)
	end

	-- Quiet work waits while frames are heavy: at most three seconds.
	local function comes(c, fn): boolean
		for _ = 1, 30 do
			if fn() then
				return true
			end
			c:Advance(0.1)
		end
		return false
	end

	it("one press at the wild one that has bowed begins it, and the prompt goes", function()
		local m, p = boot(4)
		local c, ring = phone(m, p)
		local key = m:Wild({ line = "budling", size = 2 })
		expect(prompt(c)).toBe(nil)
		c.world:Run(function()
			c.kernel
				:_cue("Wild.Bowed")
				:Fire({ key = key, id = "w", line = "budling", stuff = "ink", size = 2 })
		end)
		expect(comes(c, function()
			return prompt(c) ~= nil
		end)).toBe(true)
		c:Press("E")
		c:Press("E") -- a hasty second one asks nothing twice
		c:Advance(0.5)
		expect(ring:Show() ~= nil).toBe(true)
		expect(comes(c, function()
			return prompt(c) == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("a wild one that has lain down again offers nothing", function()
		local m, p = boot(4)
		local c = phone(m, p)
		local key = m:Wild({ line = "budling", size = 2 })
		c.world:Run(function()
			c.kernel
				:_cue("Wild.Bowed")
				:Fire({ key = key, id = "w", line = "budling", stuff = "ink", size = 2 })
			c.kernel:_cue("Wild.Rested"):Fire({ key = key })
		end)
		c:Advance(0.5)
		expect(comes(c, function()
			return prompt(c) == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("two have bowed: when the last one lies down again, the first still waits for her", function()
		local m, p = boot(4)
		local c, ring = phone(m, p)
		local a, b = m:Wild({ line = "budling", size = 1 }), m:Wild({ line = "inklet", size = 2 })
		local function cue(name: string, key: string)
			c.world:Run(function()
				c.kernel:_cue(name):Fire({ key = key, id = "w", line = "budling", stuff = "ink", size = 1 })
			end)
			c:Advance(0.3)
		end
		cue("Wild.Bowed", a)
		cue("Wild.Bowed", b)
		expect(ring:Bows().key).toBe(b)
		cue("Wild.Rested", b)
		expect(ring:Bows().key).toBe(a)
		expect(comes(c, function()
			return prompt(c) ~= nil
		end)).toBe(true)
		cue("Wild.Rested", a)
		expect(ring:Bows()).toBeNil()
	end)

	it("walks into the fight of somebody else with one press", function()
		local m, p = boot(4)
		local friend = m:Join({ { line = "inklet" } }, 4)
		local c, ring = phone(m, p)
		m.h:Call(friend, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
		-- She stands where the fight is.
		local row = m:Row(friend)
		c.world:Run(function()
			c.character:PivotTo(t.Roblox.CFrame.new(row.x, c.character:GetPivot().Position.Y, row.z))
		end)
		c:Advance(0.5)
		expect(prompt(c)).toBeNil() -- nobody I know: I stand at the rope
		m.h:Call(friend, "Ring.Help")

		expect(comes(c, function()
			return prompt(c) ~= nil
		end)).toBe(true)
		c:Press("E")
		c:Advance(0.5)
		local show = ring:Show()
		expect(show ~= nil).toBe(true)
		expect(show.people["u" .. friend.UserId] ~= nil).toBe(true)
		expect(comes(c, function()
			return prompt(c) == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("the ladder says what may be, and in the first fight what wins", function()
		local m, p = boot(1)
		local c, ring = phone(m, p)
		m.Ring:Start(
			{ p },
			{ key = "first", line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
		)
		c:Advance(0.3)
		local show = ring:Show()
		expect(show:State(3)).toBe("no") -- one light does not make a hill
		for _ = 1, 90 do
			c:Advance(1 / 30)
			if show.plans[show.beat] and show.plans[show.beat].turned then
				break
			end
		end
		expect(show:Hint()).toBe(nil) -- she may look at it first
		c:Advance(t.Shared("Ring", "Config").SWELL + 0.1)
		expect(show:Hint()).toBe(m:Right(p))
		expect(show:State(0)).toBe("now")
		expect(show:State(1)).toBe("no") -- in the first beat only what is right is lit
		expect(show:State(2)).toBe("no")
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(show:Hint())
		end)
		expect(show:Hint()).toBe(nil)
		expect(show:State(show.mine)).toBe("now")
		expect(c:Problems()).toEqual({})
	end)
end
