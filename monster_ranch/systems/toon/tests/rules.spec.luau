-- The toys of Toon Meadows as rules: no place, no phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Dents = t.Shared("Toon", "Config"), t.Shared("Toon", "Dents")
	local Cannon, Balloon = t.Shared("Toon", "Cannon"), t.Shared("Toon", "Balloon")

	local function body(who, n, size)
		return { who = who, x = Config.DENTS[n].x, z = Config.DENTS[n].z, size = size or n - 1 }
	end

	describe("Four dents", function()
		it("each wants its own size", function()
			for n = 1, 4 do
				for size = 0, 3 do
					local dent = Config.DENTS[n]
					expect(Dents.fits(dent.x, dent.z, size)).toBe(if size == n - 1 then n else nil)
				end
			end
		end)
		it("one alone makes the chord by pouring herself through all four within the time", function()
			local state, now = Dents.new(), 100
			for n = 1, 3 do
				local changed, all = Dents.step(state, now, { body("a", n) })
				expect(changed).toBe(true)
				expect(all).toBeNil()
				now += 6
			end
			local _, all = Dents.step(state, now, { body("a", 4) })
			expect(all).toEqual({ "a" })
			-- it rests, then it begins again
			local _, again =
				Dents.step(state, now + 1, { body("a", 1), body("b", 2), body("c", 3), body("d", 4) })
			expect(again).toBeNil()
			local _, friends = Dents.step(
				state,
				now + Config.RESTS + 1,
				{ body("a", 1), body("b", 2), body("c", 3), body("d", 4) }
			)
			expect(#friends).toBe(4)
		end)
		it("forgets a print after a while, and says so once", function()
			local state = Dents.new()
			Dents.step(state, 0, { body("a", 2) })
			expect((Dents.step(state, Config.HUMS - 1, {}))).toBe(false)
			expect((Dents.step(state, Config.HUMS + 1, {}))).toBe(true)
			expect((Dents.step(state, Config.HUMS + 2, {}))).toBe(false)
		end)
	end)

	describe("The hat cannon", function()
		local function flat()
			return 8
		end
		it("throws the small one furthest, and a hill does not fit", function()
			local last = math.huge
			for size = 0, 2 do
				local flight = Cannon.shot(size, 3, 8, flat)
				local far = math.sqrt((flight.bx - Config.CANNON.x) ^ 2 + (flight.bz - Config.CANNON.z) ^ 2)
				expect(far < last).toBe(true)
				last = far
			end
			expect(Cannon.shot(3, 3, 8, flat)).toBeNil()
		end)
		it("begins at the lip, ends on the ground and stays in the land, wherever it looks", function()
			for beat = 0, 15 do
				for size = 0, 2 do
					local flight = Cannon.shot(size, beat, 8, flat)
					local x, y, z = Cannon.at(flight, 0)
					local mx, my, mz = Cannon.muzzle(beat, 8)
					expect(math.abs(x - mx) + math.abs(y - my) + math.abs(z - mz) < 0.01).toBe(true)
					local ex, ey, ez = Cannon.at(flight, flight.seconds)
					expect(math.abs(ey - 8) < 0.01).toBe(true)
					expect(math.max(math.abs(ex), math.abs(ez)) < 640).toBe(true)
				end
			end
		end)
		it("no faster than the server lends", function()
			for size = 0, 2 do
				local flight = Cannon.shot(size, 0, 8, flat)
				local far = math.sqrt((flight.bx - flight.ax) ^ 2 + (flight.bz - flight.az) ^ 2)
				expect(far / flight.seconds < Config.CANNON.lend).toBe(true)
			end
		end)
		it("goes off on a beat: the next one after a press, or when the fuse is down", function()
			expect(Cannon.goes(10.3, 12.1)).toBeNil()
			expect(Cannon.goes(10.3, 12.1, 11.4)).toBe(12)
			expect(Cannon.goes(10.3, 15.01)).toBe(15)
		end)
	end)

	describe("The balloon", function()
		local function fly(size, seconds, trip)
			local x, y, z, over = Config.POST.x, 8, Config.POST.z, nil
			trip = trip or Balloon.new()
			for _ = 1, seconds * 10 do
				local vx, vy, vz
				vx, vy, vz, over = Balloon.step(trip, 0.1, x, y, z, size, 0, 0, 8)
				if over then
					break
				end
				x, y, z = x + vx * 0.1, y + vy * 0.1, z + vz * 0.1
			end
			return x, y, z, over
		end
		it("lifts a kitten higher than a horse, and carries both into the land", function()
			local kx, kitten, kz = fly(0, 30)
			local _, horse = fly(1, 30)
			expect(kitten > horse + 30).toBe(true)
			expect(math.max(math.abs(kx), math.abs(kz)) < 450).toBe(true)
		end)
		it("bears a house for some seconds and a hill not at all", function()
			local _, _, _, house = fly(2, 4)
			expect(house).toBeNil()
			local _, _, _, long = fly(2, 9)
			expect(long).toBe("bang")
			local _, _, _, hill = fly(3, 1)
			expect(hill).toBe("bang")
		end)
		it("ends by itself, and is never faster than what is lent", function()
			local _, _, _, over = fly(0, Config.POST.seconds + 2)
			expect(over).toBe("landed")
			local trip = Balloon.new()
			trip.t = 20
			local vx, _, vz = Balloon.step(trip, 0.1, 0, 100, 0, 0, -0.7, -0.7, 8)
			expect(math.sqrt(vx * vx + vz * vz) < Config.POST.lend).toBe(true)
		end)
	end)

	describe("the dog turns round", function()
		it("carries whoever is on his back, only while he turns, and says nothing where he is not", function()
			local Dog, Round = t.Shared("Land", "Dog"), t.Shared("Toon", "Round")
			local Wonders, at = t.Content("Wonders"), 86400 * 20000
			Wonders.Force("toon", at)
			for _, s in { -5, 60, 640, Dog.TURNS[2] + 1, 719 } do
				expect(Round.where(at + s)).toBeNil()
			end
			local middle = Round.where(at + (Dog.TURNS[1] + Dog.TURNS[2]) / 2) :: any
			expect(math.abs(middle.Y - Dog.LIFT) < 0.01).toBe(true)
			local x, y, z = Dog.skin(0.5, 0.5)
			local top = Round.room.ground(x - Dog.X, z - Dog.Z) :: any
			expect(math.abs(top - y) < 3).toBe(true)
			expect(Round.room.ground(0, 0)).toBeNil()
			Wonders.Force()
			expect(Round.where(at + (Dog.TURNS[1] + Dog.TURNS[2]) / 2)).toBeNil()
		end)
	end)
end
