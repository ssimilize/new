-- Hide and seek: where they hide, who finds them, and that standing at the stump finds nobody.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Seek")
	local Rules = t.Shared("Tasks", "Rules")
	local ID = "stump_count"

	describe("Hide and seek", function()
		it(
			"in every land five hide beside a thing like themselves, on dry ground, apart, in three sizes",
			function()
				local Ground, Things = t.Shared("Land", "Ground"), t.Shared("Land", "Things")
				local places = 0
				for _, place in Rules.places() do
					if place.kind ~= "seek" then
						continue
					end
					places += 1
					local seen, other = {}, 0
					for seed = 1, 25 do
						local rows, sizes, words = Plan.make(seed, place), { 0, 0, 0 }, ""
						for n, row in rows do
							sizes[row.size + 1] += 1
							words ..= row.recipe .. math.floor(row.x / 20)
							expect({ place.id, seed, n, Ground.Fine(row.x, row.z) > 1 }).toEqual({
								place.id,
								seed,
								n,
								true,
							})
							local twin = false
							for _, thing in Things.of(place.land) do
								local far = math.sqrt((thing.x - row.x) ^ 2 + (thing.z - row.z) ^ 2)
								twin = twin or thing.recipe == row.recipe and far < 60
							end
							expect({ place.id, seed, row.recipe, twin }).toEqual({
								place.id,
								seed,
								row.recipe,
								true,
							})
						end
						expect({ place.id, seed, sizes }).toEqual({ place.id, seed, Plan.WANT })
						other += if seen[words] then 0 else 1
						seen[words] = true
					end
					expect(other > 22).toBe(true)
				end
				expect(places).toBe(3)
			end
		)

		it("is played by finding each in its own size, and pays whoever sought", function()
			local w = World.new()
			local p, idle = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x + 8, place.z)
			w:Go(idle, place.x - 8, place.z)
			w.h:Advance(2)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			expect(w.h:Reject(p, "Tasks.Begin", { task = ID })).toBe("They hide already.")
			local seconds = w:Play(p, ID, 60)
			expect(seconds >= Plan.COUNT).toBe(true) -- nobody is found while one counts
			expect(w.paid.star).toBe(120) -- one of the two
		end)

		it("laughs at the wrong size, says so once, and stays where it is", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x + 8, place.z)
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w.h:Advance(Plan.COUNT + 0.5)
			local now = w:State(ID).now
			local row = Plan.make(now.seed, place)[1] -- a small one
			w:Size(p, 2)
			w:Go(p, row.x, row.z)
			w.h:Advance(2)
			expect(next(now.found)).toBeNil()
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("large")
			w:Size(p, row.size)
			w.h:Advance(1)
			expect(now.found.h1).toBe(p.UserId)
		end)

		it("comes out by itself when nobody finds it, and begins anew when all have gone", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x + 8, place.z)
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			local seed = w:State(ID).now.seed
			w.h:Advance(Plan.COUNT + Plan.TIME + 2)
			expect({ w:State(ID).now.at, w:State(ID).now.seed ~= seed, w.paid.star }).toEqual({ 0, true, 0 })
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w:Go(p, -900, 900)
			w.h:Advance(2)
			expect(w:State(ID).now.at).toBe(0)
		end)
	end)
end
