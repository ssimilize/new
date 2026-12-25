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
			w:Go(idle, place.x - 8, place.z) -- she might hide, and does not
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

		-- p counts at the stump, q may hide.
		local function two(): (any, any, any, any)
			local w = World.new()
			local p, q = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x + 8, place.z)
			w:Go(q, place.x - 8, place.z)
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			return w, p, q, place
		end

		-- She goes where her hint says, in the size it says, and stands still.
		local function hide(w: any, q: any): any
			local spot = w.Tasks:Hint(q, ID)
			w:Size(q, spot.size)
			w:Go(q, spot.x, spot.z)
			w.h:Advance(Plan.STILL + 0.6)
			return w:State(ID).now.hid["u" .. q.UserId]
		end

		local function count(list: any): number
			local n = 0
			for _ in list do
				n += 1
			end
			return n
		end

		it(
			"a player who stands still beside a thing of her size is one of them, and one of the five sits down",
			function()
				local w, p, q, place = two()
				local now = w:State(ID).now
				expect({ now.count, now.may }).toEqual({ Plan.LONG, { ["u" .. q.UserId] = true } })
				local row = hide(w, q)
				expect({ row.mask, row.user, row.x, row.z }).toEqual({
					true,
					q.UserId,
					w.where[q].x,
					w.where[q].z,
				})
				local like = false
				for _, thing in t.Shared("Land", "Things").of(place.land) do
					like = like
						or thing.recipe == row.recipe
							and (thing.x - row.x) ^ 2 + (thing.z - row.z) ^ 2 < 60 ^ 2
				end
				expect(like).toBe(true)
				expect(count(now.found)).toBe(0)
				w.h:Advance(Plan.LONG)
				expect(now.found).toEqual({ ["h" .. Plan.OUT[1]] = 0 })
				-- p finds the four, and then her
				w:Play(p, ID, 60)
				expect({ now.hid["u" .. q.UserId].found, now.who["u" .. p.UserId] }).toEqual({ p.UserId, 5 })
				expect(w.paid.star).toBe(240) -- both have played
			end
		)

		it("is not found by the wrong size, and does not find anybody herself while she hides", function()
			local w, p, q = two()
			local row = hide(w, q)
			w.h:Advance(Plan.LONG)
			w:Size(p, (row.size + 1) % 3)
			w:Go(p, row.x, row.z)
			w.h:Advance(1)
			expect(w:State(ID).now.hid["u" .. q.UserId].found).toBe(false)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.task).toBe(ID)
			local now = w:State(ID).now
			w:Go(p, -900, 900)
			for n, one in Plan.make(now.seed, w.Tasks:Place(ID)) do
				if not now.found["h" .. n] then
					w:Size(q, one.size)
					w:Go(q, one.x, one.z)
					w.h:Advance(0.6)
					expect(now.found["h" .. n]).toBeNil()
					break
				end
			end
		end)

		it("is herself as soon as she moves or changes, and a thing again only twice", function()
			local w, _, q = two()
			local who = "u" .. q.UserId
			local row = hide(w, q)
			w.h:Advance(Plan.LONG)
			local now = w:State(ID).now
			for turn = 1, Plan.TURNS + 1 do
				w:Go(q, row.x + (turn % 2) * (Plan.STEP + 1), row.z)
				w.h:Advance(0.4)
				expect({ turn, now.hid[who].mask }).toEqual({ turn, false })
				w.h:Advance(Plan.STILL + 0.6)
				expect({ turn, now.hid[who].mask }).toEqual({ turn, turn <= Plan.TURNS })
			end
		end)

		it("has won when they look for her in vain, and whoever runs away has not", function()
			local w, p, q, place = two()
			hide(w, q)
			w.h:Advance(Plan.LONG)
			local now = w:State(ID).now
			for n, one in Plan.make(now.seed, place) do
				if not now.found["h" .. n] then
					w:Size(p, one.size)
					w:Go(p, one.x, one.z)
					w.h:Advance(0.6)
				end
			end
			w:Go(p, place.x, place.z)
			expect(w:State(ID).till).toBe(false)
			w.h:Advance(Plan.LAST + 1)
			expect(now.hid["u" .. q.UserId].won).toBe(true)
			expect(w.paid.star).toBe(240)

			local w2, _, q2 = two()
			hide(w2, q2)
			w2.h:Advance(Plan.LONG)
			w2:Go(q2, 5000, 5000)
			w2.h:Advance(1)
			expect(w2:State(ID).now.hid).toEqual({})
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
