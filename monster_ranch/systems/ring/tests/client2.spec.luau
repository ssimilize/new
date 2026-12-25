-- The rest of a fight on the screen: how it begins and ends, a team, a friend beside me, two people against each other.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local FRAME = 1 / 30
	local Rules = t.Shared("Ring", "Rules")

	local function until_(c, seconds: number, fn: () -> boolean): boolean
		for _ = 1, seconds / FRAME do
			if fn() then
				return true
			end
			c:Advance(FRAME)
		end
		return false
	end

	local function phone(m, p)
		local c = t.ClientHarness.new(m.h, p, { viewport = t.Roblox.Vector2.new(568, 320) })
		c:Advance(0.3)
		return c, c.kernel:Get("Ring")
	end

	local function taps(c, size: number)
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(size)
		end)
	end

	-- Answers as soon as the foe has changed: with what wins, or with what loses.
	local function answers(c, ring, wins: boolean)
		local show = ring:Show()
		local plan = show and show.plans[show.beat]
		if not plan or show.answer or show.phase ~= "wait" or not (plan.turned or show.row.foe.user) then
			return
		end
		local best, value = nil, -9
		for size = 0, 3 do
			local worth = Rules.clash(size, show.its) * (if wins then 1 else -1)
			if show:May(size) and worth > value then
				best, value = size, worth
			end
		end
		if best then
			taps(c, best)
		end
	end

	it("a rival's second monster hops in when the first sits down", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c, ring = phone(m, p)
		local id = m.Ring:Start({ p }, {
			key = "f_pip",
			line = "budling",
			stuff = "ink",
			size = 2,
			kind = "rival",
			brain = "first",
			cup = 3,
			team = { { line = "budling" }, { line = "inklet" } },
		})
		expect(id ~= nil).toBe(true)
		c:Advance(0.2)
		local show = ring:Show()
		expect(show.it.line).toBe("budling")
		local rested = false
		expect(until_(c, 40, function()
			answers(c, ring, true)
			rested = rested or show.rested
			return show.it.line == "inklet"
		end)).toBe(true)
		expect(rested).toBe(true)
		expect(show.stars).toBe(0)
		expect(until_(c, 40, function()
			answers(c, ring, true)
			return ring:Show() == nil
		end)).toBe(true)
		expect(m.log[#m.log].detail.won).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("the next one of my three stands there when one has sat down", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" }, { line = "inklet" } }, 4)
		local c, ring = phone(m, p)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 3 }) })
		c:Advance(0.2)
		local show = ring:Show()
		local me = show.people["u" .. p.UserId]
		expect(me.fighter.line).toBe("staticat")
		expect(until_(c, 60, function()
			answers(c, ring, false)
			return me.fighter.line == "inklet"
		end)).toBe(true)
		expect(me.stars).toBe(0)
		expect(until_(c, 8, function()
			return show.phase == "wait" and show:State(0) ~= "no"
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("two people: both hide it, both change on the beat", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local a, b = m:Join({ { line = "staticat" } }, 1), m:Join({ { line = "inklet" } }, 1)
		local c, ring = phone(m, b) -- the one who was asked
		m.Ring:Duel(a, b, 3)
		c:Advance(0.2)
		local show = ring:Show()
		expect(show.it.line).toBe("staticat")
		expect(show.people["u" .. b.UserId].fighter.line).toBe("inklet")
		local row = m:Row(b)
		local beat = row.beat
		m.h:Call(a, "Ring.Answer", { fight = row.id, beat = beat, size = 2 })
		local before = show.its
		taps(c, 0)
		expect(show.mine).toBe(0)
		c:Advance(0.1)
		expect(show.its).toBe(before) -- nothing is given away
		expect(until_(c, 5, function()
			return show.beat == beat + 1
		end)).toBe(true)
		expect(show.its).toBe(2)
		expect(show.stars).toBe(1) -- a kitten tickles a house
		expect(c:Problems()).toEqual({})
	end)

	it("under a sky of shadow the wild one hides it as well, until both change on the beat", function()
		local m = Meadow.new({ systems = { "big", "ring" }, weather = "shadow" })
		local p = m:Join(nil, 12)
		local c, ring = phone(m, p)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = 2 }) })
		c:Advance(0.2)
		local show = ring:Show()
		expect(show.row.law).toBe("shadow")
		for beat = 1, 3 do
			local before = show.its
			expect(until_(c, 12, function()
				m:Shoves()
				if show.beat > beat or show.over then
					return true
				end
				local open = not (show.clashes[beat] or show.noses[beat])
				if open and show.its ~= before then
					error("it has shown what it becomes")
				end
				for size = 0, 3 do
					if open and not show.answer and show:May(size) then
						taps(c, size)
					end
				end
				return false
			end)).toBe(true)
			if show.over then
				break
			end
		end
		expect(#m.h:Events(p, "Ring.Beat") > 1).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("under a prism the last bodies stand there as glass, and what hits is the one that is seen", function()
		local m = Meadow.new({ systems = { "big", "ring" }, weather = "prism" })
		local p = m:Join(nil, 12)
		local c, ring = phone(m, p)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = 2 }) })
		c:Advance(0.2)
		local show = ring:Show()
		expect(show.row.law).toBe("prism")
		local me = show.people[show.uid]
		local seen, hits, checked = 0, 0, 0
		until_(c, 60, function()
			m:Shoves()
			if show.over then
				return true
			end
			local event = show.clashes[show.beat]
			if event and event.beat > checked and not event.spelled and show.phase ~= "over" then
				checked = event.beat
				for _, row in { { event.sides[show.uid].sprung, me.fighter }, { event.sprung, show.it } } do
					if row[1] then
						hits += 1
						expect(show.glass:Has(row[2])).toBe(row[1])
					end
				end
			end
			if show.phase == "wait" and not show.answer then
				local size = (show.beat * 2 + 1) % 4
				if show:May(size) then
					taps(c, size)
				end
			end
			seen = math.max(
				seen,
				(if show.glass:Has(me.fighter) then 1 else 0) + (if show.glass:Has(show.it) then 1 else 0)
			)
			return false
		end)
		expect(seen).toBe(2)
		expect(hits > 0).toBe(true)
		m.h:Call(p, "Ring.Flee", { fight = show.row.id })
		c:Advance(4)
		expect(next(show.glass.all)).toBeNil()
		expect(c:Problems()).toEqual({})
	end)

	it("where Big gets used up the lights round both and the ladder show what is left", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" }, { line = "budling" } }, 12)
		local c, ring = phone(m, p)
		m.Ring:Start({ p }, {
			key = "f_pip",
			line = "budling",
			stuff = "ink",
			size = 2,
			kind = "rival",
			brain = "timetable",
			cup = 8,
			law = 11,
			team = { { line = "budling" }, { line = "inklet" } },
		})
		c:Advance(0.2)
		local seen, less = {}, 0
		until_(c, 30, function()
			local show = ring:Show()
			if not show or show.row.over then
				return show == nil
			end
			answers(c, ring, true)
			local side = show:Side()
			if
				show.phase == "wait"
				and show.dressed == show.beat
				and not show.answer
				and not seen[show.beat]
			then
				seen[show.beat] = true
				local mine = side.team[math.max(1, side.stands)].lights
				local its = show.row.foe.team[show.row.foe.act].lights
				expect({ show.beat, show:_me().fighter.lightCount, show.it.lightCount }).toEqual({
					show.beat,
					mine,
					its,
				})
				less += if mine < 8 or its < 8 then 1 else 0
				for size = 0, 3 do -- what is gone asks for nothing on the ladder
					local cost = ({ 0, 1, 3, 8 })[size + 1]
					expect(cost > mine and show:May(size)).toBe(false)
				end
			end
			return #seen >= 5
		end)
		expect(#seen >= 3).toBe(true)
		expect(less > 0).toBe(true)
	end)

	it("a tap that comes too late on a slow line: I see what has really fought", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join(nil, 12)
		local c, ring = phone(m, p)
		m.h:Section(p, "Ring").fights = 99 -- nobody waits for her any more
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = 3 }) })
		c:Advance(0.2)
		local show = ring:Show()
		show.far = 0 -- as if nobody had measured the line
		c.network = { lag = 0.7 }
		expect(until_(c, 10, function()
			local plan = show.plans[show.beat]
			return plan ~= nil and plan.turned and show.t > -0.27 and show:May(3)
		end)).toBe(true)
		local beat = show.beat
		taps(c, 3)
		expect(show:_me().size).toBe(3)
		expect(until_(c, 5, function()
			return show.beat > beat
		end)).toBe(true)
		local told = m.h:LastEvent(p, "Ring.Beat").payload.sides["u" .. p.UserId]
		expect(told.body ~= 3).toBe(true)
		expect(show:_me().size).toBe(told.body)
		-- Whoever has such a line is asked a little earlier.
		show.far, show.phase, show.t = 0.2, "wait", -0.3
		expect(show:_open()).toBe(false)
		expect(c:Problems()).toEqual({})
	end)

	it("on a pad the first B pulls at the ribbon, the second one leaves", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join(nil, 4)
		local c, ring = phone(m, p)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = 2 }) })
		c:Advance(0.4)
		c:Press("ButtonB")
		c:Advance(0.5)
		expect(m:Row(p) ~= nil).toBe(true)
		c:Advance(3) -- she has thought better of it
		c:Press("ButtonB")
		c:Advance(0.5)
		expect(m:Row(p) ~= nil).toBe(true)
		c:Press("ButtonB")
		expect(until_(c, 3, function()
			return ring:Show() == nil
		end)).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("a friend fights beside me, and the way out is one call", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p, friend = m:Join({ { line = "staticat" } }, 4), m:Join({ { line = "inklet" } }, 4)
		local c, ring = phone(m, p)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
		c:Advance(0.2)
		m.h:Call(friend, "Ring.Join", { fight = m:Row(p).id })
		c:Advance(0.1)
		local show = ring:Show()
		local other = show.people["u" .. friend.UserId]
		expect(other ~= nil).toBe(true)
		local jumped = false
		expect(until_(c, 20, function()
			answers(c, ring, true)
			local row = m:Row(friend)
			local side = row and row.sides["u" .. friend.UserId]
			if side and not side.answered and row.foe.turn == row.beat and row.beat > 0 then
				m.h:Invoke(friend, "Ring.Answer", {
					fight = row.id,
					beat = row.beat,
					size = m:Right(friend),
				})
			end
			jumped = jumped or other.beside ~= nil and other.beside.t > 0.1
			return show.max < 2
		end)).toBe(true)
		expect(jumped).toBe(true)
		c.world:Run(function()
			ring:Leave()
		end)
		expect(until_(c, 3, function()
			return ring:Show() == nil
		end)).toBe(true)
		expect(m:Row(friend) ~= nil).toBe(true) -- she goes on alone
		expect(c:Problems()).toEqual({})
	end)

	it("mine has sat down: a slide up on my friend's monster is a light for her", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local owner, p = m:Join({ { line = "staticat" } }, 1), m:Join({ { line = "inklet" } }, 4)
		local c, ring = phone(m, p)
		m.h:Call(owner, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
		c:Advance(0.2)
		m.h:Call(p, "Ring.Join", { fight = m:Row(owner).id })
		c:Advance(0.1)
		local show = ring:Show()
		local hers = show.people["u" .. owner.UserId]
		local function answer()
			local row = m:Row(owner)
			local side = row and row.sides["u" .. owner.UserId]
			if side and not side.answered and row.foe.turn == row.beat and row.beat > 0 then
				m.h:Invoke(owner, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(owner) })
			end
		end
		expect(#show:Friends()).toBe(0) -- mine still stands
		expect(until_(c, 40, function()
			answer()
			answers(c, ring, false)
			return #show:Friends() == 1
		end)).toBe(true)
		expect(until_(c, 4, function()
			answer()
			local pour = nil
			c.world:Run(function()
				pour = m.Big:Free(p) > 0
			end)
			return pour == true
		end)).toBe(true)

		local free, had = m.Big:Free(p), m.Big:Free(owner)
		local at = nil
		c.world:Run(function()
			local camera = c.world.workspace.CurrentCamera
			local mid = hers.fighter.at + t.Roblox.Vector3.new(0, hers.fighter.tall * 0.5, 0)
			at = camera:WorldToScreenPoint(show.stand:World(mid))
		end)
		local finger = c:Finger(t.Roblox.Vector2.new(at.X, at.Y))
		finger:Move(t.Roblox.Vector2.new(at.X + 3, at.Y - 40))
		finger:Up()
		c:Advance(0.2)
		expect(m.Big:Free(p)).toBe(free - 1)
		expect(m.Big:Free(owner)).toBe(had + 1)
		expect(#show.ribbon.flying).toBe(1) -- and it is seen to fly
		c:Advance(1.2)
		expect(#show.ribbon.flying).toBe(0)
		expect(c:Problems()).toEqual({})
	end)

	it(
		"beside a friend in her very first fight I am a kitten, and nothing there asks for my thumb",
		function()
			local m = Meadow.new({ systems = { "big", "ring" } })
			local owner, p = m:Join({ { line = "staticat" } }, 1), m:Join({ { line = "inklet" } }, 6)
			local c, ring = phone(m, p)
			local key = m:Wild({ line = "budling", size = 2, only = owner.UserId })
			m.Ring:Start({ owner }, {
				key = key,
				line = "budling",
				stuff = "ink",
				size = 2,
				kind = "wild",
				brain = "first",
			})
			c:Advance(0.2)
			m.h:Call(p, "Ring.Join", { fight = m:Row(owner).id })
			c:Advance(4)
			local show = ring:Show()
			expect(show.beat).toBe(1) -- it waits for her
			expect(show:Wants()).toBeNil()
			expect(show:Hint()).toBeNil()
			expect(show:May(0)).toBe(true)
			for size = 1, 3 do
				expect(show:May(size)).toBe(false)
			end
			taps(c, 0)
			c:Advance(1)
			expect(show.beat).toBe(1)
			expect(until_(c, 40, function()
				answers(c, ring, true)
				local row = m:Row(owner)
				local side = row and row.sides["u" .. owner.UserId]
				if side and not side.answered and row.foe.turn == row.beat and row.beat > 0 then
					m.h:Invoke(
						owner,
						"Ring.Answer",
						{ fight = row.id, beat = row.beat, size = m:Right(owner) }
					)
				end
				return ring:Show() == nil
			end)).toBe(true)
			expect(c:Problems()).toEqual({})
		end
	)

	it("against a wild house I send a friend in, and think better of it", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" }, { line = "inklet" } }, 4)
		local c = t.ClientHarness.new(m.h, p, {
			viewport = t.Roblox.Vector2.new(568, 320),
			clients = { "big", "ring", "hud" },
		})
		c:Advance(0.3)
		local ring = c.kernel:Get("Ring")
		local function bench()
			c:Click(c.kernel:Get("Hud"):Find("ring"):FindFirstChild("Bench1"))
		end
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
		c:Advance(0.2)
		local show = ring:Show()
		local me = show.people["u" .. p.UserId]
		expect(until_(c, 8, function()
			return show.phase == "wait" and show:MaySwap(2)
		end)).toBe(true)
		c:Advance(0.1)
		bench()
		expect(me.fighter.line).toBe("inklet")
		expect(show:May(1)).toBe(false)
		c:Advance(0.3)
		expect(show.mine).toBe(0) -- she hops in as a kitten, and that is the answer
		expect(m:Row(p).sides["u" .. p.UserId].line).toBe("inklet")
		c:Press("Z") -- she who stood there, by her key
		expect(me.fighter.line).toBe("staticat")

		expect(show:May(1)).toBe(true)
		c:Advance(0.3)
		expect(show.answer).toBe(nil)
		taps(c, 1)
		expect(show.mine).toBe(1)
		c:Advance(0.2)
		expect(m:Row(p).sides["u" .. p.UserId].body).toBe(1)
		expect(c:Problems()).toEqual({})
	end)
end
