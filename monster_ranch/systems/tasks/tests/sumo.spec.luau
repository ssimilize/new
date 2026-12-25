-- Pancake sumo: whom he meets in which size, that a nudge wins it, and that nobody is paid for standing beside the pan.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Sumo")
	local ID = "big_pan"

	-- She stands still at x, z of the pan in this size until he has begun to lean back with this size himself.
	local function ready(his: number): any
		for _ = 1, 40 do
			local w = World.new()
			local p = w:Join(8)
			local place = w.Tasks:Place(ID)
			local now = w:State(ID).now
			-- another day, another order
			for _ = 1, 40 do
				if Plan.make(now.seed).sizes[1] == his and #Plan.make(now.seed).berries == 0 then
					break
				end
				now.seed += 1
			end
			w:Go(p, place.x + 14, place.z)
			w.h:Advance(2.4)
			if now.n == 1 and now.size == his then
				return w, p, place, now
			end
		end
		error("he never came")
	end

	describe("Pancake sumo", function()
		it("is another one each time, and he always gets somewhere", function()
			local seen, n = {}, 0
			for seed = 1, 60 do
				local plan = Plan.make(seed)
				local words = plan.line .. #plan.berries .. table.concat(plan.sizes)
				n += if seen[words] then 0 else 1
				seen[words] = true
				for a = 0, 6 do
					for round = 1, 3 do
						local far = Plan.far(plan, 0, 0, math.sin(a), math.cos(a), Plan.wide(round))
						expect({ seed, a, far > 2 and far <= Plan.wide(round) }).toEqual({ seed, a, true })
					end
				end
			end
			expect(n > 55).toBe(true)
		end)

		it("he sleeps in the middle until somebody steps onto the pancake", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x + 60, place.z)
			w.h:Advance(8)
			expect(w:State(ID).now.n).toBe(0)
			w:Go(p, place.x + 20, place.z)
			w.h:Advance(3)
			expect(w:State(ID).now.n > 0).toBe(true)
		end)

		it("one smaller flies, two smaller is slid over, the same bounces, larger is a wall", function()
			for _, row in { { 1, "flies" }, { 0, "under" }, { 2, "bump" }, { 3, "wall" } } do
				local w, p, _, now = ready(2)
				w:Size(p, row[1])
				for _ = 1, 30 do
					w.h:Advance(0.1)
					if w.h:LastEvent(p, "Tasks.Oops") then
						break
					end
				end
				local news = w.h:LastEvent(p, "Tasks.Oops")
				expect({ row[1], news and news.payload.what }).toEqual({ row[1], row[2] })
				expect({ row[1], now.lost, w.lent[p] ~= nil }).toEqual({
					row[1],
					if row[2] == "flies" then 1 else 0,
					row[2] == "flies",
				})
			end
		end)

		it("a kitten that lets him slide over her nudges him off the rim", function()
			local w, p, place, now = ready(2)
			w:Size(p, 0)
			for _ = 1, 40 do
				w.h:Advance(0.1)
				local x, z, phase = Plan.at(now, w.h.adapters.Clock.Unix())
				if phase == "dizzy" then
					w:Go(p, place.x + x, place.z + z)
				end
				if now.won > 0 then
					break
				end
			end
			expect(now.won).toBe(1)
		end)

		it("is won in three rounds at most and pays once", function()
			local w = World.new()
			local p, idle = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(idle, place.x + 80, place.z)
			local seconds = w:Play(p, ID, 90)
			expect(w:State(ID).now.won).toBe(Plan.WIN)
			expect(seconds > 6).toBe(true)
			expect(w.paid.star).toBe(90)
			expect(#w.paid.sewn).toBe(0) -- not the game that only this land has
		end)

		it("whoever flies twice begins again and has lost nothing", function()
			local w = World.new()
			local p = w:Join(3)
			local place, now = w.Tasks:Place(ID), w:State(ID).now
			local most = 0
			for _ = 1, 600 do
				w:Go(p, place.x + 16, place.z)
				w:Size(p, math.max(0, now.size - 1))
				w.h:Advance(0.1)
				most = math.max(most, now.lost)
				if most == 1 and now.lost == 0 then
					break
				end
			end
			expect({ most, now.lost, now.won, w.paid.star }).toEqual({ 1, 0, 0, 0 })
			expect(w:State(ID).till).toBe(false)
		end)

		it("runs over nobody any more once he stands at the rim with his head turning", function()
			local w, p, place, now = ready(1)
			-- she waits behind him, where he does not go
			w:Size(p, 0)
			w:Go(p, place.x + now.x - now.dx * 12, place.z + now.z - now.dz * 12)
			local seconds = 0
			while select(3, Plan.at(now, w.h.adapters.Clock.Unix())) ~= "dizzy" and seconds < 8 do
				w.h:Advance(0.2)
				seconds += 0.2
			end
			w.h:Advance(0.2)
			local lost, n = now.lost, now.n
			-- and walks onto his track as the size he would have knocked away
			w:Go(p, place.x + now.x + now.dx * 2, place.z + now.z + now.dz * 2)
			w.h:Advance(0.4)
			expect({ now.lost, now.n }).toEqual({ lost, n })
		end)

		it("forgets a match when they have all gone", function()
			local w, p, place, now = ready(1)
			now.won = 1
			w:Go(p, place.x + 80, place.z)
			w.h:Advance(25)
			expect({ now.won, now.lost, next(now.who) }).toEqual({ 0, 0, nil })
		end)
	end)
end
