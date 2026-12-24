-- Two at once: one body is never enough, small and large change places, a friend set down helps as much as a second player.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Pair")
	local Big = t.Content("Big")
	local IDS = { zip = "stuck_zip", mould = "sliding_mould", turnip = "big_turnip" }

	-- What she does with one light too many she cannot: four lights, slid as the hint says.
	local function play(w: any, p: any, id: string): number
		local pal = "m_" .. p.UserId .. "_2"
		w.out[p] = {}
		for seconds = 0, 60, 0.4 do
			if w:State(id).till then
				return seconds
			end
			local hint = w.Tasks:Hint(p, id)
			w:Go(p, hint.x, hint.z)
			if hint.set then
				w.Big:SetSize(p, pal, hint.size)
				w.out[p] = { { key = pal, x = hint.x, z = hint.z } }
			else
				if hint.key then
					w.Big:SetSize(p, hint.key, hint.to)
				end
				w.Big:SetSize(p, "m_" .. p.UserId .. "_1", hint.size)
			end
			w.h:Advance(0.4)
		end
		error(id .. " is not solved in time")
	end

	describe("Two at once", function()
		it("asks for four lights at most, and never twice for the same", function()
			for kind in IDS do
				for seed = 1, 60 do
					local last = {}
					for _, want in Plan.make(seed, kind) do
						expect(Big.cost(want[1]) + Big.cost(want[2]) <= 4).toBe(true)
						expect(want[1] == last[1] and want[2] == last[2]).toBe(false)
						expect((Plan.state(kind, want, { want[1] }, { want[2] }))).toBe(true)
						expect((Plan.state(kind, want, { want[1] }, {}))).toBe(false)
						expect((Plan.state(kind, want, {}, { want[2] }))).toBe(false)
						last = want
					end
				end
			end
		end)

		it("is done by one player with a friend set down, and pays once", function()
			for kind, id in IDS do
				local w = World.new()
				local p, place = w:Join(4), w.Tasks:Place(id)
				w:Go(p, place.x, place.z + 40)
				w.h:Advance(1)
				play(w, p, id)
				expect({ kind, w.paid.star }).toEqual({ kind, t.Shared("Tasks", "Config").KINDS[kind].stars })
			end
		end)

		it("is done by two players, one in each print", function()
			for kind, id in IDS do
				local w = World.new()
				local one, two, place = w:Join(3), w:Join(3), w.Tasks:Place(id)
				local spots = Plan.spots(kind)
				w:Go(one, Fit.out(place, spots[1].x, spots[1].z))
				w:Go(two, Fit.out(place, spots[2].x, spots[2].z))
				w.h:Advance(1)
				for _ = 1, 40 do
					local state = w:State(id)
					if state.till then
						break
					end
					local want = Plan.make(state.now.seed, kind)[state.now.n]
					w:Size(one, want[1])
					w:Size(two, want[2])
					w.h:Advance(0.4)
				end
				expect(w:State(id).till ~= false).toBe(true)
			end
		end)

		it("does nothing for somebody alone who hurries from print to print", function()
			for kind, id in IDS do
				local w = World.new()
				local p, place = w:Join(8), w.Tasks:Place(id)
				for n = 1, 30 do
					local want = Plan.make(w:State(id).now.seed, kind)[1]
					local spot = Plan.spots(kind)[1 + n % 2]
					w:Go(p, Fit.out(place, spot.x, spot.z))
					w:Size(p, want[1 + n % 2])
					w.h:Advance(0.4)
				end
				expect({ w:State(id).now.n, w.paid.star }).toEqual({ 1, 0 })
			end
		end)

		it("is easy in Toon Meadows: a light each is enough", function()
			local w = World.new()
			local one, two, place = w:Join(1), w:Join(1), w.Tasks:Place("big_turnip")
			local spots = Plan.spots("turnip")
			w:Go(one, Fit.out(place, spots[1].x, spots[1].z))
			w:Go(two, Fit.out(place, spots[2].x, spots[2].z))
			for _ = 1, 30 do
				local state = w:State("big_turnip")
				if state.till then
					break
				end
				local want = Plan.make(state.now.seed, "turnip")[state.now.n]
				w:Size(one, want[1])
				w:Size(two, want[2])
				w.h:Advance(0.4)
			end
			expect(w:State("big_turnip").till ~= false).toBe(true)
			expect(w.paid.star).toBe(220)
		end)

		it("are on the map: the games for two of a land", function()
			local ids = {}
			for _, place in t.Shared("Tasks", "Rules").two("toon") do
				ids[place.id] = true
			end
			expect(ids).toEqual({ big_turnip = true, hedge_cart = true })
		end)

		it("lets the pudding slide off when both stand there wrong for long", function()
			local w = World.new()
			local one, two, place = w:Join(3), w:Join(3), w.Tasks:Place("sliding_mould")
			for n, p in { one, two } do
				local spot = Plan.spots("mould")[n]
				w:Go(p, Fit.out(place, spot.x, spot.z))
				w:Size(p, 0)
			end
			w.h:Advance(Plan.LATE + 2)
			expect(w:State("sliding_mould").now.flop).toBe(1)
			expect(w:State("sliding_mould").now.n).toBe(1)
		end)
	end)
end
