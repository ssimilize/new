-- Seesaw, the server: launches with late, early, doubled and missing taps, places and seats. With the real neighbours.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")

	local function start(lines: { string }?)
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight", "seesaw" } })
		local p = h:Join()
		for _, line in lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		return h, p, h:System("Seesaw"), h:System("Pets")
	end

	local function weight(h, p, line: string, kg: number)
		h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(kg)
	end

	local function nextId(h, p): number
		return h:Client(p).session.Flight.next.id
	end

	describe("Seesaw server", function()
		it("39 kg jump to 48 m; a crew of three takes 27% off", function()
			local h, p, seesaw = start({ "staticat", "budling", "inklet", "cometkit" })
			weight(h, p, "staticat", 39)
			expect(seesaw:Ruler(p)).toBeCloseTo(48.75, 9)
			h:Section(p, "Seesaw").seats = 3
			h:Call(p, "Pets.Team", { jump = { "staticat" }, fly = { "budling", "inklet", "cometkit" } })
			expect(seesaw:Ruler(p)).toBeCloseTo(48.75 * 40 / 55, 9)
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			expect(launch.crew).toEqual({ "budling", "inklet", "cometkit" })
			expect(launch.last).toBeCloseTo(2.55, 9)
			h:Advance(2.6)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 200 } })
			expect(answer.grades).toEqual({ 3 })
			expect(answer.flight.base).toBeCloseTo(48.75 * 40 / 55, 2)
			expect(answer.flight.chain).toBe(0)
			expect(#answer.flight.crew).toBe(3)
			expect(answer.flight.crew[3]).toEqual({ line = "cometkit", trick = "comet", strength = 1 })
			expect(h:System("Flight"):Running(p)).toBe("jump")
		end)

		it("a Full Beat: 15% higher, and the chain starts at five", function()
			local h, p = start({ "staticat", "budling" })
			h:Section(p, "Seesaw").places = 2
			h:Call(p, "Pets.Team", { jump = { "budling", "staticat" }, fly = {} })
			local told
			h.kernel.Bus:Subscribe("Seesaw.Launched", function(_, detail)
				told = detail
			end)
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			expect(launch.jumpers[1].line).toBe("budling")
			h:Advance(launch.last + 0.1)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { -70, 12 } })
			expect(answer.full).toBe(true)
			expect(answer.flight.base).toBeCloseTo(50 * 1.15, 2)
			expect(answer.flight.chain).toBe(5)
			expect(told.full).toBe(true)
			expect(told.base).toBe(answer.flight.base)
			-- The next seed was dealt at the button.
			expect(nextId(h, p)).toBe(launch.id + 1)
		end)

		it("the same id twice is one launch and one flight", function()
			local h, p = start()
			local id = nextId(h, p)
			local launch = h:Call(p, "Seesaw.Jump", { id = id })
			h:Advance(1)
			expect(h:Call(p, "Seesaw.Jump", { id = id })).toEqual(launch)
			expect(h:Reject(p, "Seesaw.Jump", { id = id + 1 })).toContain("on their way")
			h:Advance(2)
			local answer = h:Call(p, "Seesaw.Taps", { id = id, taps = { 0 } })
			h:Advance(1)
			expect(h:Call(p, "Seesaw.Taps", { id = id, taps = { 500 } })).toEqual(answer)
			expect(h:Call(p, "Seesaw.Jump", { id = id })).toEqual(launch)
			expect(h:Reject(p, "Seesaw.Jump", { id = id + 1 })).toContain("in the air")
			expect(h:Call(p, "Seesaw.Taps", { id = id + 7, taps = { 0 } }).gone).toBe(true)
		end)

		it("taps before the pets came down are worth nothing, and still she flies", function()
			local h, p = start()
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			h:Advance(launch.last - 0.5)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } })
			expect(answer.grades).toEqual({ 3 })
			expect(answer.flight ~= nil).toBe(true)
		end)

		it("feeding, a swap or a new team on the way change nothing", function()
			local h, p, _, pets = start({ "staticat", "budling" })
			weight(h, p, "staticat", 200)
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			expect(launch.ruler).toBeCloseTo(250, 9)
			pets:AddStars(p, 5000, "test")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 5000 })
			h:Call(p, "Pets.Swap", { a = "staticat", b = "budling" })
			h:Call(p, "Pets.Team", { jump = { "budling" }, fly = {} })
			h:Advance(launch.last)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 300 } })
			expect(answer.flight.base).toBeCloseTo(250, 9)
		end)

		it("ten seconds without a tap end the launch: no flight, no egg, no loss", function()
			local h, p, seesaw = start()
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			h:Advance(launch.last + 9)
			expect(seesaw:Busy(p)).toBe(true)
			h:Advance(3)
			expect(seesaw:Busy(p)).toBe(false)
			expect(h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } }).gone).toBe(true)
			expect(h:Section(p, "Flight").flights).toBe(0)
			expect(h:System("Eggs"):Hatched(p)).toBe(0)
			h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			local again = h:Rejoin(p, 60)
			expect(h:Section(again, "Flight").flights).toBe(0)
			expect(seesaw:Busy(again)).toBe(false)
		end)

		it("a place: too high, too poor, one after the other, and a double tap buys one", function()
			local h, p, seesaw, pets = start({ "staticat", "budling" })
			local bought = 0
			h.kernel.Bus:Subscribe("Seesaw.Bought", function()
				bought += 1
			end)
			pets:AddStars(p, 299, "test")
			expect(h:Reject(p, "Seesaw.Buy", { what = "place", n = 2 })).toContain("higher")
			h:System("Worlds"):Reach(p, 120)
			h:Advance(1)
			expect(h:Reject(p, "Seesaw.Buy", { what = "place", n = 2 })).toContain("Not enough")
			pets:AddStars(p, 400, "test")
			h:Advance(1)
			expect(h:Reject(p, "Seesaw.Buy", { what = "place", n = 3 })).toContain("One after")
			h:Advance(1)
			expect(h:Call(p, "Seesaw.Buy", { what = "place", n = 2 }).places).toBe(2)
			h:Advance(1)
			expect(h:Call(p, "Seesaw.Buy", { what = "place", n = 2 }).places).toBe(2)
			expect(pets:Stars(p)).toBe(399)
			expect(bought).toBe(1)
			expect(h:Client(p).session.Seesaw.places).toBe(2)
			h:Call(p, "Pets.Team", { jump = { "staticat", "budling" }, fly = {} })
			expect(#pets:Team(p).jump).toBe(2)
			expect(seesaw:Places(h:Rejoin(p, 60))).toBe(2)
		end)

		it("the free seat comes with the second pet, the next ones cost stars", function()
			local h, p, seesaw, pets = start()
			expect(h:Client(p).session.Seesaw.seats).toBe(0)
			expect(seesaw:Seats(p)).toBe(0)
			pets:Welcome(p, "budling")
			h:Step()
			expect(h:Client(p).session.Seesaw.seats).toBe(1)
			h:Call(p, "Pets.Team", { jump = { "staticat" }, fly = { "budling" } })
			h:System("Worlds"):Reach(p, 400)
			pets:AddStars(p, 1500, "test")
			expect(h:Call(p, "Seesaw.Buy", { what = "seat", n = 2 }).seats).toBe(2)
			expect(pets:Stars(p)).toBe(0)
			h:Advance(1)
			expect(h:Reject(p, "Seesaw.Buy", { what = "seat", n = 6 })).toContain("One after")
		end)

		it("a guest weighs what the heaviest weighs, jumps last and brings no shine", function()
			local h, p, seesaw = start({ "staticat" })
			weight(h, p, "staticat", 80)
			local guest: any = { line = "yetikit", name = "Mia", userId = 5 }
			seesaw:RegisterGuest("Test", function()
				return guest
			end)
			seesaw:Refresh(p)
			h:Step()
			expect(h:Client(p).session.Seesaw.guest).toEqual({
				name = "Mia",
				line = "yetikit",
				fall = 0.85,
				kg = 80,
			})
			expect(seesaw:Ruler(p)).toBeCloseTo(200, 9)
			local launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			expect(#launch.jumpers).toBe(2)
			expect(launch.jumpers[2].guest).toBe("Mia")
			expect(launch.jumpers[2].kg).toBe(80)
			h:Advance(launch.last)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0, 0 } })
			expect(answer.flight.base).toBeCloseTo(230, 6)
			expect(answer.flight.multiplier).toBeCloseTo(1.02, 9)
			-- Mia left, and the phone has not heard of it yet: nobody jumps in her place.
			h:System("Flight"):Settle(p)
			guest = { line = "yetikit", name = "Leo", userId = 6 }
			launch = h:Call(p, "Seesaw.Jump", { id = nextId(h, p) })
			expect(#launch.jumpers).toBe(1)
		end)

		it("other systems throw with the same code, with a flight or without one", function()
			local h, p, seesaw = start({ "staticat", "budling" })
			local done = {}
			local launch = seesaw:Launch(p, {
				by = "birth",
				jumpers = {
					{ line = "staticat", fall = 0.55, kg = 20 },
					{ line = "budling", fall = 0.6, kg = 20 },
				},
				flight = false,
				done = function(_, beat)
					table.insert(done, beat)
				end,
			})
			h:Advance(launch.last)
			local answer = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0, 100 } })
			expect(answer.flight).toBe(nil)
			expect(done).toEqual({ { grades = { 1, 2 }, beat = answer.beat, full = false } })
			expect(seesaw:Busy(p)).toBe(false)

			launch = seesaw:Launch(p, {
				by = "mama",
				ruler = 410,
				jumpers = { { body = "bigmama", fall = 1.4, kg = 0 } },
				crew = { "budling" },
				flight = { opens = false, egg = { size = 3 } },
			})
			expect(launch.last).toBeCloseTo(3.4, 9)
			h:Advance(launch.last)
			local plan = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0 } }).flight
			expect(plan.by).toBe("mama")
			expect(plan.base).toBeCloseTo(471.5, 6)
			expect(plan.opens).toBe(false)
			expect(select(2, seesaw:Launch(p, { by = "x", jumpers = { { fall = 1, kg = 1 } } }))).toContain(
				"in the air"
			)
			h:System("Flight"):Settle(p)
			expect(select(2, seesaw:Launch(p, { by = "x", jumpers = {} }))).toContain("on the ramp")
		end)
	end)
end
