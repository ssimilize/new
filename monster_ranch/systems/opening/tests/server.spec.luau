-- Opening, the server: one throw in a life, whatever the phone does, and nobody is left without a kitten.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Opening", "Config")

	local DAY = 86400
	local ALL = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" }
	local function start(systems: { string }?)
		-- Ten minutes before midnight: who comes back finds another day.
		local h = t.TestKernel.new({ systems = systems or ALL, startTime = DAY * 20001 - 600 })
		return h, h:Join()
	end
	local function nextId(h, p): number
		return h:Client(p).session.Flight.next.id
	end
	local function up(h, p): any
		local launch = h:Call(p, "Opening.Throw", { id = nextId(h, p) })
		h:Advance(launch.last + 0.1)
		return launch, h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 999 } })
	end

	describe("Opening server", function()
		it("to the Moon and back: 240 stars, Big Mama's kitten, no world opened", function()
			local h, p = start()
			expect(h:Client(p).profile.Opening).toEqual({ thrown = false, done = false, seen = {} })
			local _, answer = up(h, p)
			local plan = answer.flight
			expect(plan.top).toBe(8)
			expect(plan.climb).toBe(Config.SECONDS.climb)
			expect(plan.by).toBe("opening")
			expect(plan.opens).toBe(false)
			h:Advance(plan.climb)
			local top = h:Call(p, "Flight.Top", { id = plan.id, t = plan.climb * 100, way = {}, caught = {} })
			expect(top.place).toBe(9)
			expect(top.record).toBe(false)
			local pick = h:Call(p, "Flight.Pick", { id = plan.id, nest = 9 })
			expect(pick.seconds).toBe(Config.SECONDS.dive)
			h:Advance(pick.seconds)
			local result = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {} })
			expect(result.stars).toBe(240)
			expect(result.egg.line).toBe("staticat")
			expect(result.egg.new).toBe(true)
			local mine = h:Client(p).profile
			expect(mine.Opening.thrown).toBe(true)
			expect(mine.Opening.done).toBe(false)
			expect(mine.Pets.jar).toBe(240)
			expect(mine.Worlds.open).toBe(1)
			expect(h:Client(p).session.Ranch.mama).toBe(false) -- that was her jump of the day
			-- The kitten eats and has just the weight for the fence.
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 240 })
			expect(math.floor(h:System("Pets"):Kg(p, "staticat") + 0.5)).toBe(40)
			expect(h:System("Opening"):Thrown(p)).toBe(true)
			expect(h:System("Opening"):Done(p)).toBe(false)
		end)

		it("nobody is thrown twice: not at once, not in the air, not later, not another day", function()
			local h, p = start()
			local launch = h:Call(p, "Opening.Throw", { id = nextId(h, p) })
			h:Advance(1)
			expect(h:Call(p, "Opening.Throw", { id = launch.id })).toEqual(launch) -- the call was only lost
			h:Advance(1)
			expect(h:Reject(p, "Opening.Throw", { id = nextId(h, p) })).toContain("on their way")
			h:Advance(launch.last)
			h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } })
			h:Advance(1)
			expect(h:Reject(p, "Opening.Throw", { id = nextId(h, p) })).toContain("in the air")
			h:System("Flight"):Settle(p)
			h:Advance(1)
			expect(h:Reject(p, "Opening.Throw", { id = nextId(h, p) })).toContain("asleep")
			p = h:Rejoin(p, 1200)
			expect(h:Reject(p, "Opening.Throw", { id = nextId(h, p) })).toContain("asleep")
			expect(h:Client(p).profile.Pets.jar).toBe(240)
			expect(h:System("Eggs"):Hatched(p)).toBe(1)
		end)

		it(
			"leaves on the plank: starts from the beginning. Leaves in the air: the egg waits at home",
			function()
				local h, p = start()
				h:Call(p, "Opening.Throw", { id = nextId(h, p) })
				h:Advance(1)
				p = h:Rejoin(p, 60)
				expect(h:Client(p).profile.Opening.thrown).toBe(false)
				expect(h:Client(p).profile.Pets.jar).toBe(0)
				local _, answer = up(h, p)
				h:Advance(5)
				p = h:Rejoin(p, 60)
				local mine = h:Client(p).profile
				expect(answer.flight ~= nil).toBe(true)
				expect(mine.Opening.thrown).toBe(true)
				expect(mine.Pets.jar).toBe(240)
				expect(mine.Eggs.shell.line).toBe("staticat")
			end
		)

		it("done with the first jump of the own pet; steps are remembered once", function()
			local h, p = start()
			h:Call(p, "Opening.Seen", { step = "friend" })
			h:Step()
			expect(h:Client(p).profile.Opening.seen).toEqual({}) -- nothing to see before the beginning
			up(h, p)
			h:System("Flight"):Settle(p)
			h:Advance(1)
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			h:Advance(launch.last)
			h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } })
			h:System("Flight"):Settle(p)
			h:Advance(1)
			h:Call(p, "Opening.Seen", { step = "friend" })
			h:Advance(1)
			expect(h:Client(p).profile.Opening).toEqual({
				thrown = true,
				done = true,
				seen = { friend = true },
			})
		end)

		it("works without a ranch, and leaves an old ranch alone", function()
			local h, p = start({ "pets", "worlds", "eggs", "flight", "seesaw", "opening" })
			up(h, p)
			h:System("Flight"):Settle(p)
			h:Step()
			expect(h:Client(p).profile.Opening.thrown).toBe(true)
			-- Somebody lived here before this system came: no beginning.
			local save = h:Section(p, "Opening")
			save.thrown, save.done = false, false
			p = h:Rejoin(p, 60)
			expect(h:Client(p).profile.Opening.thrown).toBe(true)
		end)
	end)
end
