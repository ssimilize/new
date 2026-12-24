return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local FRAME = 1 / 30

	-- A phone in a fight against a wild one of this size.
	local function phone(size: number, lights: number, options: any?)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat", stuff = "ink", start = 3 } }, lights)
		local c = t.ClientHarness.new(m.h, p)
		c:Advance(0.3)
		local key = m:Wild({ line = "budling", stuff = "ink", size = size, x = 20, z = 0 })
		local ring = c.kernel:Get("Ring")
		if not (options and options.later) then
			m.h:Call(p, "Ring.Challenge", { key = key })
			c:Advance(0.2)
		end
		return m, p, c, ring, key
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

	-- Taps what beats the foe as soon as it has changed.
	local function player(m, p, c, ring)
		local show = ring:Show()
		local plan = show and show.plans[show.beat]
		if plan and plan.turned and not show.answer and show.phase == "wait" then
			local best = m:Right(p)
			if show:May(best) then
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(best)
				end)
			end
		end
	end

	it("answers my thumb in the same frame, and the server agrees", function()
		local m, p, c, ring = phone(2, 1)
		expect(ring:Fight() ~= nil).toBe(true)
		expect(until_(c, 5, function()
			return ring:Show().plans[1].turned == true
		end)).toBe(true)
		local show = ring:Show()
		expect(show.its).toBe(m:Row(p).foe.body)
		expect(show:May(0)).toBe(true)
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(0)
		end)
		expect(show.mine).toBe(0)
		expect(show.people["u" .. p.UserId].fighter.pop ~= nil).toBe(true)
		-- once a beat, however fast the thumb is
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(1)
		end)
		expect(show.mine).toBe(0)
		c:Advance(0.2)
		expect(m:Row(p).beat).toBe(2) -- all have answered: the server knows what comes of it before it is seen
		expect(show.beat).toBe(1)
		expect(show.stars).toBe(0)
		expect(until_(c, 3, function()
			return show.beat == 2
		end)).toBe(true)
		expect(show.stars).toBe(1)
		expect(c:Problems()).toEqual({})
	end)

	it("plays a whole fight to the lights in my hand, and leaves nothing behind", function()
		local m, p, c, ring = phone(2, 4)
		local shrunk = 0
		local last = 2
		local seen = {}
		expect(until_(c, 60, function()
			local show = ring:Show()
			if show then
				player(m, p, c, ring)
				seen[show.phase] = true
				if show.max < last then
					shrunk += last - show.max
					last = show.max
				end
			end
			return show == nil
		end)).toBe(true)
		expect(shrunk).toBe(2)
		expect(seen.over).toBe(true)
		expect(m.log[#m.log].detail.won).toBe(true)
		c:Advance(1)
		expect(c.world.workspace:FindFirstChild("Ring")).toBe(nil)
		expect(ring:Fight()).toBe(nil)
		expect(c:Problems()).toEqual({})
	end)

	it("comes back in the middle of a fight", function()
		local m, p, c, ring, key = phone(3, 12, { later = true })
		m.h:Call(p, "Ring.Challenge", { key = key })
		-- The phone was away for three beats: only now does it look at the fight.
		m.h:Advance(6.3)
		c:Advance(0.1)
		local show = ring:Show()
		expect(show ~= nil).toBe(true)
		expect(until_(c, 4, function()
			return show.plans[show.beat] ~= nil and show.plans[show.beat].turned == true
		end)).toBe(true)
		expect(show.beat).toBe(m:Row(p).beat)
		player(m, p, c, ring)
		c:Advance(0.2)
		expect(show.answer ~= nil).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("chooses by itself when I do not, and the server counts that as silence", function()
		local m, p, c, ring = phone(2, 1)
		expect(until_(c, 30, function()
			return ring:Show() == nil
		end)).toBe(true)
		expect(m.log[#m.log].topic).toBe("Over")
		expect(m.log[#m.log].detail.won).toBe(false)
		expect(m.log[#m.log].detail.beats <= 6).toBe(true)
		expect(c:Problems()).toEqual({})
	end)
end
