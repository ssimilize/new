-- A tie: nose to nose, a ring closes, one tap. The very first fight, which waits for her. And the heart on the ladder.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config = t.Shared("Ring", "Config")
	local FRAME = 1 / 30

	local function until_(c, seconds: number, fn: () -> boolean): boolean
		for _ = 1, seconds / FRAME do
			if fn() then
				return true
			end
			c:Advance(FRAME)
		end
		return false
	end

	local function phone(m, p, clients: { string }?)
		local c =
			t.ClientHarness.new(m.h, p, { viewport = t.Roblox.Vector2.new(568, 320), clients = clients })
		c:Advance(0.3)
		return c, c.kernel:Get("Ring")
	end

	local function taps(c, size: number)
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(size)
		end)
	end

	-- A show-off: always its biggest body, then a kitten. She is a house as well.
	local function tie(ties: number)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 4)
		m.h:Section(p, "Ring").ties = ties
		local c, ring = phone(m, p)
		m.Ring:Start({ p }, {
			key = m:Wild({ size = 2 }),
			line = "budling",
			stuff = "ink",
			size = 2,
			kind = "wild",
			brain = "giantkitten",
		})
		c:Advance(0.2)
		local show = ring:Show()
		expect(until_(c, 6, function()
			return show:May(show.its) and show.plans[show.beat].turned == true
		end)).toBe(true)
		taps(c, show.its)
		expect(until_(c, 4, function()
			return show.nose.event ~= nil
		end)).toBe(true)
		return m, p, c, show
	end

	local function last(m, p)
		return m.h:LastEvent(p, "Ring.Beat").payload.sides["u" .. p.UserId]
	end

	it("whoever taps as the ring touches pushes the other over", function()
		local m, p, c, show = tie(0)
		local nose = show.nose.event
		expect(nose.long).toBe(Config.SLOW)
		expect(m.h:LastEvent(p, "Ring.Beat")).toBeNil()
		c:Press(t.Roblox.Enum.KeyCode.ButtonA) -- far too early: that was the ladder, it does not count
		expect(show:Nosing()).toBe(true)
		c:Advance(0.3)
		-- A round and no saw: each piece lies along the circle (the clock is a large number, a CFrame a small one).
		local list = show.nose.closing
		for i, part in list do
			local along = (list[i % #list + 1].Position - list[(i - 2) % #list + 1].Position).Unit
			expect(math.abs(along:Dot(part.CFrame.RightVector)) > 0.99).toBe(true)
		end
		until_(c, 3, function()
			return show.now >= nose.at - 0.05
		end)
		c:Press(t.Roblox.Enum.KeyCode.ButtonA)
		expect(show:Nosing()).toBe(false)
		c:Advance(0.2)
		expect(last(m, p).tie).toBe(true)
		expect(last(m, p).won).toBe(1)
		expect(until_(c, 4, function()
			return show.beat == 2
		end)).toBe(true)
		expect(show.stars).toBe(1)
		expect(show.nose.event).toBeNil()
		expect(c:Problems()).toEqual({})
	end)

	it("a letter typed into the chat is no shove", function()
		local _, _, c, show = tie(0)
		local nose = show.nose.event
		c:Advance(0.3)
		until_(c, 3, function()
			return show.now >= nose.at - 0.05
		end)
		local Mock = require("../../../scripts/runtime/RobloxMock")
		local Enum = t.Roblox.Enum
		Mock.fire(
			c.world.game:GetService("UserInputService"),
			"InputBegan",
			Mock.newInput(c.world, {
				KeyCode = Enum.KeyCode.H,
				UserInputType = Enum.UserInputType.Keyboard,
				UserInputState = Enum.UserInputState.Begin,
			}),
			true
		)
		expect(show:Nosing()).toBe(true)
		c:Press(Enum.KeyCode.H)
		expect(show:Nosing()).toBe(false)
	end)

	it("a thumb asks for the way out twice as well: the first tap only pulls the ribbon down", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join(nil, 4)
		local c, ring = phone(m, p, { "big", "hud", "ring" })
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = 2 }) })
		c:Advance(0.4)
		local ribbon = c.kernel:Get("Hud"):Find("wake")
		c:Click(ribbon)
		c:Advance(0.5)
		expect(m:Row(p) ~= nil).toBe(true)
		c:Advance(3) -- it slipped
		c:Click(ribbon)
		c:Advance(0.3)
		expect(m:Row(p) ~= nil).toBe(true)
		c:Click(ribbon)
		expect(until_(c, 3, function()
			return ring:Show() == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("the first two cost nothing, the third does", function()
		for _, ties in { 1, 2 } do
			local m, p, c, show = tie(ties)
			expect(show.nose.event.long).toBe(if ties < Config.KIND then Config.SLOW else Config.RING)
			expect(until_(c, 5, function()
				return show.beat == 2
			end)).toBe(true)
			expect(last(m, p).even == true).toBe(ties < Config.KIND)
			expect(last(m, p).stars).toBe(if ties < Config.KIND then 0 else 1)
			expect(show.stars).toBe(0)
			expect(c:Problems()).toEqual({})
		end
	end)

	it("the first fight waits as long as she likes", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join(nil, 1)
		local c, ring = phone(m, p)
		m.Ring:Start({ p }, {
			key = m:Wild({ size = 2, only = p.UserId }),
			line = "budling",
			stuff = "ink",
			size = 2,
			kind = "wild",
			brain = "first",
		})
		c:Advance(0.2)
		local show = ring:Show()
		expect(show.stars).toBe(1) -- it has bumped its head
		expect(until_(c, 4, function()
			return show.plans[1].turned == true
		end)).toBe(true)
		expect(show:Wants()).toBe(0)
		expect(show:Hint()).toBeNil()
		c:Advance(Config.SWELL + 0.1)
		expect(show:Hint()).toBe(0)
		c:Advance(12)
		expect(m:Row(p).beat).toBe(1)
		expect(show.plans[1].hics >= 7).toBe(true)
		taps(c, 0)
		expect(until_(c, 2, function()
			return show.meeting ~= nil and show.beat == 1 -- and the clash is seen, however long that was
		end)).toBe(true)
		expect(until_(c, 6, function()
			return show.beat == 2
		end)).toBe(true)
		expect(show.max).toBe(1) -- the very first hit pops it
		expect(c:Problems()).toEqual({})
	end)

	it("the first time its habit is told at the end, from then on over its head as it begins", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c, ring = phone(m, p, { "big", "hud", "ring" })
		local Hud, Sound = c.kernel:Get("Hud"), c.kernel.Core.Stage.Sound
		local log, trick, play = {}, Hud.Trick, Sound.Play
		Hud.Trick = function(self, props)
			table.insert(log, props.Stuff .. " " .. props.Mine .. " " .. tostring(props.Over() ~= nil))
			local away = trick(self, props)
			return function()
				table.insert(log, "away")
				away()
			end
		end
		Sound.Play = function(self, name, more)
			if string.sub(name, 1, 6) == "learnt" then
				table.insert(log, name .. " " .. more.count)
			end
			return play(self, name, more)
		end
		-- The bubble hops with the head it hangs over: it never shares the glass with the banner that says who has won.
		local bubbles, banners, both = 0, 0, 0
		local function look()
			local bubble, banner = false, false
			for _, one in c.playerGui:GetDescendants() do
				bubble = bubble or one.Name == "Thought"
				banner = banner or one.Name == "Verdict"
			end
			bubbles += if bubble then 1 else 0
			banners += if banner then 1 else 0
			both += if bubble and banner then 1 else 0
		end
		local function fight(stuff: string)
			m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "inklet", size = 1, stuff = stuff }) })
			c:Advance(0.2)
			expect(until_(c, 30, function()
				local show = ring:Show()
				if show == nil then
					return true
				end
				look()
				local plan = show.plans[show.beat]
				if
					plan
					and plan.turned
					and not show.answer
					and show.phase == "wait"
					and show:May(m:Right(p))
				then
					taps(c, m:Right(p))
				end
				return false
			end)).toBe(true)
		end
		fight("jelly")
		expect(log).toEqual({ "jelly staticat true", "learnt 4", "away" })
		table.clear(log)
		fight("jelly")
		expect(log).toEqual({ "jelly staticat true", "learnt.again 4", "away" })
		expect(bubbles > 0 and banners > 0).toBe(true)
		expect(both <= 2).toBe(true) -- the frame in which the one goes and the other comes, once a fight
		expect(c:Problems()).toEqual({})
	end)

	it("the body it loves wears a heart, and with the pop the heart flies into its chest", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c, ring = phone(m, p, { "big", "hud", "ring" })
		local Hud = c.kernel:Get("Hud")
		local log, heart, love = {}, Hud.Heart, Hud.Love
		Hud.Heart = function(self, size)
			table.insert(log, if size then "on " .. size else "off")
			heart(self, size)
		end
		Hud.Love = function(self, where, done)
			table.insert(log, "flies " .. tostring(where() ~= nil))
			love(self, where, function()
				table.insert(log, "there")
				done()
			end)
		end
		m.Ring:Start({ p }, {
			key = m:Wild({ line = "inklet", size = 1 }),
			line = "inklet",
			stuff = "ink",
			size = 1,
			kind = "wild",
			brain = "giantkitten",
		})
		c:Advance(0.2)
		expect(log).toEqual({ "on 2" })
		expect(until_(c, 30, function()
			local show = ring:Show()
			if show == nil then
				return true
			end
			local plan = show.plans[show.beat]
			if plan and plan.turned and not show.answer and show.phase == "wait" and show:May(m:Right(p)) then
				taps(c, m:Right(p))
			end
			return false
		end)).toBe(true)
		expect(log).toEqual({ "on 2", "flies true", "there", "off", "off" })
		expect(m.log[#m.log].detail.loved).toBe(true)
		expect(c:Problems()).toEqual({})
	end)
end
