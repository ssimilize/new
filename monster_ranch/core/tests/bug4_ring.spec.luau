-- Faults of the client halves of ring, hold, powers and leap that somebody else has found by reading
-- (previews/reports/bugs_client_ring.md, 25 Dec). 1 and 5 lie in systems/powers/tests/client_awake,
-- 4 in systems/leap/tests/client_behind. Its number is the one in the report. Each case says what should be true, so it is red until the fault is mended; the ones
-- called "control" are green and show that the case itself is sound. It lies here because the systems were held by other sessions; whoever
-- mends one may move its case to the tests of that system.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Meadow = require("../../systems/ring/tests/Meadow")(t)
	local FRAME = 1 / 30

	local function until_(c, seconds: number, fn: () -> any): boolean
		for _ = 1, seconds / FRAME do
			if fn() then
				return true
			end
			c:Advance(FRAME, FRAME)
		end
		return false
	end

	-- ─── ring ────────────────────────────────────────────────────────────────────────

	local function phone(m, p, clients)
		local c = t.ClientHarness.new(m.h, p, {
			viewport = t.Roblox.Vector2.new(568, 320),
			clients = clients or { "big", "ring", "hud" },
		})
		c:Advance(0.3)
		return c, c.kernel:Get("Ring")
	end
	local function best(c, m, p, show)
		local plan = show.plans[show.beat]
		if plan and plan.turned and not show.answer and show.phase == "wait" and m:Row(p) then
			local size = m:Right(p)
			if show:May(size) then
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(size)
				end)
			end
		end
	end

	-- One beat won; all that the server sends from its close on comes `late` seconds later, in the same order.
	local function stall(late: number)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join(nil, 6)
		local c, ring = phone(m, p, { "big", "ring" })
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
		c:Advance(0.2)
		local show = ring:Show()
		until_(c, 8, function()
			best(c, m, p, show)
			return show.answer ~= nil
		end)
		c:Advance(0.2)
		local wire, open = {}, false
		for _, name in { "Beat", "Row", "Nose" } do
			local real = show[name]
			show[name] = function(self, what)
				if open then
					return real(self, what)
				end
				table.insert(wire, function()
					real(self, what)
				end)
			end
		end
		until_(c, 6, function()
			return #wire > 0
		end)
		c:Advance(late, FRAME)
		open = true
		c.world:Run(function()
			for _, send in wire do
				send()
			end
		end)
		c:Advance(0.5, FRAME)
		until_(c, 3, function()
			return show.phase == "wait"
		end)
		return m, p, c, show
	end

	describe("ring", function()
		for _, late in { 0.5, 3.4 } do
			local name = if late < 1
				then "control: a beat that comes half a second late counts"
				else "2. the star of a beat that comes more than three seconds late is there all the same"
			it(name, function()
				local m, p, c, show = stall(late)
				local row = m:Row(p)
				expect(row.foe.stars > 0).toBe(true)
				expect({ show.beat, show.stars }).toEqual({ row.beat, row.foe.stars })
				expect(c:Problems()).toEqual({})
			end)
		end

		it("3. a swap the server refuses is taken back", function()
			local m = Meadow.new({ systems = { "big", "ring" } })
			local p = m:Join({ { line = "staticat" }, { line = "inklet" }, { line = "budling" } }, 4)
			local c, ring = phone(m, p)
			m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
			c:Advance(0.2)
			local show = ring:Show()
			expect(until_(c, 8, function()
				return show.phase == "wait" and show:MaySwap(2)
			end)).toBe(true)
			c:Advance(0.1)
			-- one after the other, as a child looks who is there: two a second are allowed
			for _ = 1, 3 do
				c:Click(c.kernel:Get("Hud"):Find("ring"):FindFirstChild("Bench1"))
				c:Advance(FRAME, FRAME)
			end
			c:Advance(0.4)
			local uid = "u" .. p.UserId
			expect(m:Row(p).beat).toBe(show.beat)
			expect(show.people[uid].fighter.line).toBe(m:Row(p).sides[uid].line)
		end)

		it("7. nothing of a friend who has gone stays in the ring", function()
			local m = Meadow.new({ systems = { "big", "ring" } })
			local p, q = m:Join(nil, 6), m:Join({ { line = "inklet" } }, 4)
			local c, ring = phone(m, p, { "big", "ring" })
			m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 3 }) })
			c:Advance(0.2)
			m.h:Call(q, "Ring.Join", { fight = m:Row(p).id })
			c:Advance(0.5)
			local show = ring:Show()
			local friend = show.people["u" .. q.UserId].fighter
			c.world:Run(function()
				show.magic:Use("echo", friend, show.it, { won = true })
			end)
			c:Advance(0.5, FRAME)
			expect(show.magic.traps[friend] ~= nil).toBe(true) -- her echo hangs there
			c.world:Run(function()
				for power in t.Shared("Ring", "Tricks").Powers do -- and she goes in the middle of whatever she did
					show.magic:Use(power, friend, show.it, { won = true })
				end
			end)
			c:Advance(0.1, FRAME)
			m.h:Leave(q)
			c:Advance(3, FRAME)
			expect(show.people["u" .. q.UserId]).toBe(nil)
			expect(ring:Show()).toBe(show)
			expect(c:Problems()).toEqual({}) -- control: nothing throws for a body that is gone
			expect(show.magic.traps[friend]).toBe(nil)
		end)

		it("control: after five fights no more stands there than after two", function()
			local m = Meadow.new({ systems = { "big", "ring" } })
			local p = m:Join(nil, 6)
			local c, ring = phone(m, p)
			local count = {}
			for n = 1, 5 do
				m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
				c:Advance(2, FRAME)
				expect(ring:Show() ~= nil).toBe(true)
				c.world:Run(function()
					ring:Leave()
				end)
				until_(c, 10, function()
					return ring:Show() == nil
				end)
				c:Advance(3, FRAME)
				count[n] = #c.world.game:GetDescendants()
			end
			if count[5] > count[2] + 6 then
				error("things: " .. table.concat(count, " "))
			end
		end)

		for _, fails in { false, true } do
			local name = if fails
				then "6. Roblox did not answer once: the door to my friend's fight still opens"
				else "control: the door to my friend's fight opens"
			it(name, function()
				local m = Meadow.new({ systems = { "big", "ring" } })
				local c = phone(m, m:Join(nil, 4), { "big", "ring" })
				local asked, offers = 0, {}
				local function nothing() end
				local fight = {
					kind = "wild",
					owner = "u7",
					x = 0,
					z = 0,
					foe = { body = 2 },
					sides = { u7 = { user = 7 } },
				}
				c.world:Run(function()
					local Ring = c.localPlayer.PlayerScripts.Systems.Ring
					local doors = c:require(Ring.Doors).new({
						Cue = { Subscribe = nothing },
						Player = {
							IsFriendsWith = function()
								asked += 1
								if fails and asked == 1 then
									error("HTTP 429")
								end
								return true
							end,
						},
						Get = function(_, system)
							return if system == "Hud"
								then {
									Offer = function(_, door)
										offers[door] = true
										return nothing
									end,
								}
								else nil
						end,
					}, t.Shared("Ring", "Config"))
					for n = 1, 20 do -- every beat of her fights brings the rows again: one fight, and the next one
						doors:Fights({ [if n < 10 then "f1" else "f2"] = fight }, "u1")
						c.world.sched:wait(1)
					end
				end)
				c:Advance(22)
				expect(asked > 0).toBe(true)
				expect(offers.ring_f2).toBe(true)
			end)
		end
	end)
end
