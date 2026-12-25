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
		it(
			"throws the small one furthest; a hill sits on it, tumbles down before it, and it is the cannon that flies",
			function()
				local last = math.huge
				for size = 0, 2 do
					local flight = Cannon.shot(size, 3, 8, flat)
					local far =
						math.sqrt((flight.bx - Config.CANNON.x) ^ 2 + (flight.bz - Config.CANNON.z) ^ 2)
					expect(far < last).toBe(true)
					last = far
				end
				local plug = Cannon.shot(3, 3, 8, flat)
				local far = math.sqrt((plug.bx - Config.CANNON.x) ^ 2 + (plug.bz - Config.CANNON.z) ^ 2)
				expect(far < last and far > 40).toBe(true) -- beside it, not on it: it comes down again
				local loop, most = Config.CANNON.loop, 0
				for t = 0, loop.seconds - 0.01, 0.05 do
					local _, up = Cannon.loop(t)
					most = math.max(most, up)
				end
				expect(most > 100).toBe(true)
				local back, up, turned = Cannon.loop(loop.seconds - 0.001)
				expect(back < 1 and up < 1).toBe(true)
				expect(math.abs(turned / (2 * math.pi) - loop.turns) < 0.01).toBe(true) -- on its feet
				expect(Cannon.loop(loop.seconds)).toBeNil()
			end
		)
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
		it("bears a house for some seconds, and a hill under a single one not at all", function()
			local _, _, _, house = fly(2, 4)
			expect(house).toBeNil()
			local _, _, _, long = fly(2, 9)
			expect(long).toBe("bang")
			local _, _, _, hill = fly(3, 1)
			expect(hill).toBe("bang")
		end)
		it("needs two for a house and four for a hill, and they burst one after the other", function()
			expect(Balloon.lifts(1, 1) and Balloon.lifts(2, 2) and Balloon.lifts(3, 4)).toBe(true)
			expect(Balloon.lifts(2, 1) or Balloon.lifts(3, 3)).toBe(false)
			for size, held in { [2] = 2, [3] = 4 } do
				local trip, pops, over, y, most = Balloon.new(held), 0, nil, 8, 0
				local t = 0
				while over ~= "bang" and t < 60 do
					local _, vy
					_, vy, _, over = Balloon.step(trip, 0.1, 0, y, 0, size, 0, 0, 8)
					y, t, most = y + vy * 0.1, t + 0.1, math.max(most, y)
					pops += if over == "pop" then 1 else 0
				end
				expect(pops).toBe(held - 1)
				expect(most > 8 + 18 and y < most - 8).toBe(true) -- over the grass, and lower with every one
				expect(math.abs(t - held * Config.POST.holds[size + 1]) < 1).toBe(true)
			end
			-- all four, and then small: higher than anybody
			local _, one = fly(0, 30)
			local _, four = fly(0, 30, Balloon.new(4))
			expect(four > one + 40).toBe(true)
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

	describe("the beanstalk", function()
		local Stalk, S = t.Shared("Toon", "Stalk"), Config.STALK

		it(
			"throws her one leaf higher for every size she loses, one more on the beat, and never past the cloud",
			function()
				local leaves = Stalk.leaves()
				expect(#leaves).toBe(13)
				expect(Stalk.goal(1, 1, 10.4)).toBe(2)
				expect(Stalk.goal(1, 3, 10.4)).toBe(4)
				expect((select(2, Stalk.goal(1, 1, 9.95)))).toBe(true)
				expect((Stalk.goal(1, 1, 9.95))).toBe(3)
				expect((Stalk.goal(12, 3, 10))).toBe(14)
				for n = 1, 13 do
					expect(Stalk.on(Stalk.spot(n))).toBe(n)
					expect(#S.notes >= n).toBe(true)
				end
				expect(Stalk.on(0, 30, 0)).toBeNil()
			end
		)

		it("flies round the stalk and its knots, never through them, and comes down where it says", function()
			for from = 1, 13 do
				for up = 1, 4 do
					local n = math.min(from + up, 14)
					local x, y, z = Stalk.spot(from)
					local flight = Stalk.flight(x, y, z, n)
					expect(flight.round >= -0.5 and flight.round < math.rad(330)).toBe(true)
					local far = 0
					for s = 0, 1, 1 / 60 do
						local fx, fy, fz = Stalk.at(flight, s * flight.seconds)
						expect(math.sqrt((fx - S.x) ^ 2 + (fz - S.z) ^ 2) > (if n == 14 then 30 else 40)).toBe(
							true
						)
						far += math.sqrt((fx - x) ^ 2 + (fz - z) ^ 2)
						x, y, z = fx, fy, fz
					end
					expect(far / flight.seconds < 170).toBe(true) -- what the server lends (server/Sky)
					x, y, z = Stalk.at(flight, flight.seconds)
					local tx, ty, tz = Stalk.spot(n)
					expect(math.abs(x - tx) + math.abs(y - ty) + math.abs(z - tz) < 0.01).toBe(true)
				end
			end
		end)

		it("lets the small cloud rise with kittens, stay with a horse and sink with a house", function()
			expect(Stalk.weigh({ 0 }) > 0 and Stalk.weigh({ 0, 0 }) > 0).toBe(true)
			expect(Stalk.weigh({ 1 })).toBe(0)
			expect(Stalk.weigh({ 0, 2 })).toBe(0) -- a kitten and a house: they hang there and look
			expect(Stalk.weigh({ 3 }) < Stalk.weigh({ 2 }) and Stalk.weigh({ 2 }) < 0).toBe(true)
			expect(Stalk.lift({ y = 100, v = -20, at = 50 }, 52)).toBe(60)
			expect(Stalk.lift({ y = 100, v = -20, at = 50 }, 500)).toBe(S.lift.low)
			local Ground = t.Shared("Land", "Ground")
			local floor = Ground.Floor(S.lift.x, S.lift.z)
			expect(S.lift.low - floor > 2 and S.lift.low - floor < 7).toBe(true) -- a kitten hops up to it
			local gap = math.sqrt((S.lift.x - S.x) ^ 2 + (S.lift.z - S.z) ^ 2) - S.wide - S.lift.wide
			expect(gap < 9).toBe(true) -- and from it onto the large one
		end)
	end)
end
