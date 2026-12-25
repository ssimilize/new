-- Thrown as far as the body is large, over two lands by a Hill; nobody is paid twice, early or for more than hung there.
local Vector3 = require("@lune/roblox").Vector3

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("../../powers/tests/World")
	local Rules, Lands = t.Shared("Leap", "Rules"), t.Content("Lands")
	local GROUND = {
		Height = function()
			return 0
		end,
		free = function()
			return true
		end,
	}
	local function seesaw(land, to, x, z)
		return { x = x, y = 0, z = z, seam = "s", to = to, land = land }
	end
	local NORTH = seesaw("toon", "fluff", 28, -600)
	local function all(fn: () -> ()): () -> () -- with all nine lands, not only those of the first release
		return function()
			Lands.choose()
			local ok, problem = pcall(fn)
			Lands.choose(Lands.FIRST)
			t.Shared("Land", "Ground").Forget()
			if not ok then
				error(problem, 0)
			end
		end
	end

	local function world(start)
		local bag = { stars = 0 }
		function bag.Add(_, _, _, _, n)
			bag.stars += n
			return n
		end
		local w = World.new(t, { systems = { "big", "leap" }, Bag = bag, startTime = start })
		return w, bag
	end

	describe("Leap", function()
		it(
			"flies further the larger she is, for eight to twelve seconds",
			all(function()
				local far = 0
				for size = 0, 3 do
					local flight =
						Rules.flight({ seesaw = NORTH, size = size, off = 0, seed = 5, ground = GROUND })
					local studs = -600 - flight.tz
					expect(studs > far).toBe(true)
					far = studs
					expect(flight.land).toBe("fluff")
					expect(flight.seconds >= 8 and flight.seconds <= 12).toBe(true)
					expect((Rules.at(flight, 0, 9) - Vector3.new(28, 0, -600)).Magnitude < 0.01).toBe(true)
					expect((Rules.at(flight, 99, 9) - Vector3.new(flight.tx, 0, flight.tz)).Magnitude < 0.01).toBe(
						true
					)
				end
			end)
		)

		it(
			"a Hill goes over the next land into the one behind, or to the side she looks",
			all(function()
				local function goal(board, aim)
					return Rules.flight({
						seesaw = board,
						size = 3,
						off = 0,
						aim = aim,
						seed = 1,
						ground = GROUND,
					}).land
				end
				expect(goal(seesaw("fluff", "toon", 28, -700))).toBe("jelly")
				expect(goal(seesaw("plush", "toon", -700, 0))).toBe("painted")
				expect(goal(NORTH)).toBe("fluff") -- the map ends behind it
				expect(goal(NORTH, "right")).toBe("moon")
				expect(goal(NORTH, "left")).toBe("foil")
				expect(goal(seesaw("toon", "painted", 600, 0), "right")).toBe("film")
			end)
		)

		it("never ends in a land that is still folded", function()
			for _, near in Lands.FIRST do
				local at = Lands.ById[near].at
				for _, far in Lands.List do
					if math.abs(far.at[1] - at[1]) + math.abs(far.at[2] - at[2]) == 1 then
						local x = Lands.ById[near].x + (far.at[1] - at[1]) * 600
						local z = Lands.ById[near].z + (far.at[2] - at[2]) * 600
						for size = 0, 3 do
							for _, aim in { "left", "right", "on" } do
								local flight = Rules.flight({
									seesaw = seesaw(near, far.id, x, z),
									size = size,
									off = 0,
									aim = aim,
									seed = 3,
									ground = GROUND,
								})
								expect(Lands.open(flight.land)).toBe(true)
								expect(Lands.at(flight.tx, flight.tz)).toBe(flight.land)
								expect((flight.tx - x) ^ 2 + (flight.tz - z) ^ 2 > 200 ^ 2).toBe(true)
								if Lands.open(far.id) and size < 3 then
									expect(flight.land).toBe(far.id)
								end
							end
						end
					end
				end
			end
		end)

		it(
			"ends level and fast: she lands at a run",
			all(function()
				for size = 0, 3 do
					local flight =
						Rules.flight({ seesaw = NORTH, size = size, off = 0, seed = 5, ground = GROUND })
					local step = Rules.at(flight, flight.seconds, 0)
						- Rules.at(flight, flight.seconds - 0.1, 0)
					expect(-step.Y < 1.5).toBe(true)
					expect(-step.Z / 0.1 > 20).toBe(true)
				end
			end)
		)

		it(
			"hangs 60 stars for the perfect tap, every one within reach",
			all(function()
				for seed = 1, 60 do
					for quality, off in { 0, 200, 999 } do
						local flight = Rules.flight({
							seesaw = NORTH,
							size = seed % 4,
							off = off,
							seed = seed,
							ground = GROUND,
						})
						local stars, before = Rules.stars(flight), 0
						expect(#stars).toBe(Rules.STARS[quality])
						for _, star in stars do
							expect(star.t >= before and star.t < flight.seconds * 0.9).toBe(true)
							expect(math.abs(star.aside) <= Rules.SIDE).toBe(true)
							before = star.t
						end
					end
				end
			end)
		)

		it(
			"comes down where it is clear",
			all(function()
				local flight = Rules.flight({
					seesaw = NORTH,
					size = 1,
					off = 0,
					seed = 5,
					ground = {
						Height = GROUND.Height,
						free = function(_, z)
							return z < -1090
						end,
					},
				})
				expect(flight.tz < -1090).toBe(true)
				expect(Lands.at(flight.tx, flight.tz)).toBe("fluff")
			end)
		)

		it(
			"throws, holds her in the air, puts her down there and pays once",
			all(function()
				local w, bag = world()
				local p = w:Join({ line = "staticat", size = 1, x = 28, z = -590 })
				local flight = w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 0 }).flight
				expect(w.riders[p].busy).toBe("leap")
				expect(w.remembered.seesaw).toBe(p)
				w.h:Advance(3)
				expect(w.h:Reject(p, "Leap.Land", { flight = flight.id, stars = 60 })).toBe("Not now.")
				w.h:Advance(6)
				expect(w.h:Call(p, "Leap.Land", { flight = flight.id, stars = 36 }).stars).toBe(60)
				expect(w.riders[p].busy).toBe(nil)
				expect(Lands.at(w.riders[p].x, w.riders[p].z)).toBe("fluff")
				w.h:Advance(2)
				expect(w.h:Reject(p, "Leap.Land", { flight = flight.id, stars = 60 })).toBe("Not now.")
				expect(bag.stars).toBe(60)
			end)
		)

		it(
			"pays no more than hung there and the throw, and lands whoever forgets to",
			all(function()
				local w, bag = world()
				local p = w:Join({ line = "staticat", size = 0, x = 28, z = -590 })
				local flight = w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 999 }).flight
				w.h:Advance(8.5)
				expect(w.h:Call(p, "Leap.Land", { flight = flight.id, stars = 60 }).stars).toBe(44)
				w.riders[p].x, w.riders[p].z = 28, -590
				w.h:Advance(2)
				w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 0 })
				w.h:Advance(20)
				expect(w.riders[p].busy).toBe(nil)
				expect(bag.stars).toBe(44)
			end)
		)

		it(
			"pays ten flights a day in full, and a tenth after them",
			all(function()
				local w, bag = world()
				local p = w:Join({ line = "staticat", size = 1, x = 28, z = -590 })
				for n = 1, 11 do
					w.riders[p].x, w.riders[p].z = 28, -590
					w.h:Advance(2)
					local flight = w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 0 }).flight
					w.h:Advance(9)
					local got = w.h:Call(p, "Leap.Land", { flight = flight.id, stars = 60 }).stars
					expect(got).toBe(if n > 10 then 9 else 84)
				end
				expect(bag.stars).toBe(849)
			end)
		)

		it(
			"takes only a landing of its own way, and thirty a real day pay",
			all(function()
				local w, bag = world(86400 * 20000) -- at midnight: the 60 flights are over by three
				local p = w:Join({ line = "staticat", size = 1, x = 28, z = -590 })
				local function fly(elsewhere)
					w.riders[p].x, w.riders[p].z = 28, -590
					w.h:Advance(2)
					local flight = w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 0 }).flight
					w.h:Advance(flight.seconds - 1)
					expect(w.h:Reject(p, "Leap.Land", { flight = flight.id, stars = 60 })).toBe("Not now.")
					if elsewhere then
						w.riders[p].x, w.riders[p].z = 900, 40
					end
					w.h:Advance(1.2)
					return w.h:Call(p, "Leap.Land", { flight = flight.id, stars = 60 }).stars
				end
				-- Taken home on the way: she stays there, and it pays nothing.
				expect(fly(true)).toBe(0)
				expect({ w.riders[p].x, w.riders[p].z, w.riders[p].busy or "free" }).toEqual({
					900,
					40,
					"free",
				})
				expect(bag.stars).toBe(0)
				-- A machine that lands perfectly the whole day, in every game day of it.
				local paid = 0
				for _ = 1, 60 do
					paid += if fly(false) > 0 then 1 else 0
					w.h:Advance(120)
				end
				expect(paid).toBe(30)
				w.h:Advance(86400)
				expect(fly(false)).toBe(84)
			end)
		)

		it(
			"begins to pay again at five in the morning with the rest of the game, not at midnight",
			all(function()
				local w = world(86400 * 20000 - 3600)
				local p = w:Join({ line = "staticat", size = 1, x = 28, z = -590 })
				local function fly()
					w.riders[p].x, w.riders[p].z = 28, -590
					w.h:Advance(2)
					local flight = w.h:Call(p, "Leap.Jump", { seam = "fluff_toon", off = 0 }).flight
					w.h:Advance(flight.seconds + 0.2)
					return w.h:Call(p, "Leap.Land", { flight = flight.id, stars = 60 }).stars
				end
				for _ = 1, 30 do
					expect(fly() > 0).toBe(true)
				end
				expect(fly()).toBe(0)
				w.h:Advance(5400)
				expect(fly()).toBe(0)
				w.h:Advance(4.5 * 3600)
				expect(fly()).toBe(84)
			end)
		)

		it(
			"needs the seesaw, and nobody who has her",
			all(function()
				local w = world()
				local p = w:Join({ line = "staticat", size = 1, x = 300, z = 0 })
				expect(w.h:Reject(p, "Leap.Jump", { seam = "fluff_toon", off = 0 })).toBe("Too far away.")
				w.riders[p].x, w.riders[p].z, w.riders[p].busy = 28, -590, "ring"
				w.h:Advance(2)
				expect(w.h:Reject(p, "Leap.Jump", { seam = "fluff_toon", off = 0 })).toBe("Not now.")
				expect(w.riders[p].busy).toBe("ring")
			end)
		)

		it(
			"a friend's Hill throws a kitten as far as itself, through the same stars",
			all(function()
				local w = world()
				local a = w:Join({ line = "staticat", size = 3, x = 28, z = -590 })
				local b = w:Join({ line = "staticat", size = 0, x = 28, z = -590 })
				local first = w.h:Call(a, "Leap.Jump", { seam = "fluff_toon", off = 0, aim = "right" }).flight
				w.h:Advance(3)
				local second =
					w.h:Call(b, "Leap.Jump", { seam = "fluff_toon", off = 0, aim = "right" }).flight
				expect(second.land).toBe("moon")
				expect(second.seed).toBe(first.seed)
			end)
		)
	end)
end
