-- Wet run: the water drips by size, a shake reaches whoever has the own size, a chick dries again; run by its hints, and what does not work.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config, Rules = t.Shared("Tasks", "Config"), t.Shared("Tasks", "Rules")
	local Plan = t.Shared("Tasks", "Kinds.WetRun")
	local Spots = t.Shared("Land", "Spots")
	local Big = t.Content("Big")
	local ID = "ink_run"

	local function runs()
		local list = {}
		for _, place in Rules.places() do
			if place.kind == "wetrun" then
				table.insert(list, place)
			end
		end
		return list
	end

	describe("The way", function()
		it("begins at the bath that lies there, and stays where the server looks", function()
			expect(#runs()).toBe(3)
			for _, place in runs() do
				local x, z, r, stuff = Plan.bath(place)
				local found = false
				for _, bath in Spots.of(place.land, "bath") do
					found = found
						or bath.x == x
							and bath.z == z
							and bath.r == r
							and (bath.stuff or bath.id) == stuff
				end
				expect({ place.id, found }).toEqual({ place.id, true })
				for _, spot in place.way do
					local far = math.sqrt((spot[1] - place.x) ^ 2 + (spot[2] - place.z) ^ 2)
					expect({ place.id, far < Config.LOOK }).toEqual({ place.id, true })
				end
				expect(math.sqrt((x - place.x) ^ 2 + (z - place.z) ^ 2) + r < Config.LOOK).toBe(true)
			end
		end)

		it("has every size, one house, no two alike in a row, and is another one the next time", function()
			local place, different = runs()[1], {}
			for seed = 1, 60 do
				local chicks, count, name = Plan.make(seed, place), { 0, 0, 0 }, ""
				expect(#chicks).toBe(Plan.COUNT)
				for n, chick in chicks do
					count[chick.size + 1] += 1
					name ..= chick.size .. ":" .. chick.x .. " "
					expect(n == 1 or chicks[n - 1].size ~= chick.size).toBe(true)
				end
				expect({ chicks[1].size < 2, count[3], count[1] >= 1, count[2] >= 1 }).toEqual({
					true,
					1,
					true,
					true,
				})
				different[name] = true
			end
			local n = 0
			for _ in different do
				n += 1
			end
			expect(n > 15).toBe(true)
		end)

		it("can be run with water to spare as a horse, and not as a kitten or a house", function()
			for _, place in runs() do
				for seed = 1, 40 do
					local chicks = Plan.make(seed, place)
					local x, z = Plan.bath(place)
					local far = 0
					for _, chick in chicks do
						far += math.sqrt((chick.x - x) ^ 2 + (chick.z - z) ^ 2)
						x, z = chick.x, chick.z
					end
					-- she steers round things, and brakes: a third more; at each chick one shake there and one back
					local function left(size)
						return Plan.FULL
							- Plan.drip(size, far * 1.35 / Big.SIZES[size + 1].speed)
							- Plan.SHAKE * 7
					end
					expect({ place.id, seed, left(1) > 5, left(0) > 0 and left(2) > 0 }).toEqual({
						place.id,
						seed,
						true,
						false,
					})
				end
			end
		end)
	end)

	describe("A shake", function()
		local chicks = { { x = 0, z = 0, size = 0 }, { x = 0, z = 60, size = 2 } }

		it("reaches the one of the same size, as far as that size throws", function()
			expect({ Plan.hit(chicks, 6, 0, 0) }).toEqual({ 1 })
			expect({ Plan.hit(chicks, 30, 60, 2) }).toEqual({ 2 })
			expect({ Plan.hit(chicks, 30, 0, 0) }).toEqual({})
		end)

		it("of another size is only a wet foot", function()
			local n, wrong = Plan.hit(chicks, 6, 0, 1)
			expect({ n == nil, wrong }).toEqual({ true, 1 })
		end)
	end)

	describe("The run", function()
		it("is run by its hints, alone with three lights, and pays", function()
			for _, place in runs() do
				local w = World.new()
				local p = w:Join(3)
				w:Go(p, place.x, place.z)
				w.h:Advance(0.4)
				w:Play(p, place.id, 40)
				expect(w.paid.star).toBe(Config.KINDS.wetrun.stars)
				expect(w.paid.treat).toBe(1)
			end
		end)

		it("does nothing for somebody dry, or far beside", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			for size = 0, 2 do
				w:Go(p, place.x + 4, place.z)
				w:Size(p, size)
				w.h:Advance(0.4)
			end
			expect(w:State(ID).now.wet).toEqual({ false, false, false, false })
			local x, z = Plan.bath(place)
			w:Go(p, x, z)
			w.h:Advance(0.4)
			expect(w:State(ID).now.drops["u" .. p.UserId]).toBe(Plan.DROPS)
			w:Go(p, x + 40, z)
			w:Size(p, 0)
			w.h:Advance(0.4)
			expect(w:State(ID).now.wet).toEqual({ false, false, false, false })
		end)

		it("ends for whoever waits: the water is gone, and what has drunk is thirsty again", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			local first = w:State(ID).now.chicks[1]
			w:Go(p, Plan.bath(place))
			w:Size(p, 1 - first.size)
			w.h:Advance(0.4)
			w:Go(p, first.x + 3, first.z)
			w.h:Advance(0.2)
			w:Size(p, first.size)
			w.h:Advance(0.4)
			expect(w:State(ID).now.wet[1] ~= false).toBe(true)
			w.h:Advance(Plan.DRY + 1)
			expect(w:State(ID).now.wet[1]).toBe(false)
			expect(w:State(ID).now.drops["u" .. p.UserId]).toBe(0)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("dry")
			expect(w.paid.star).toBe(0)
		end)

		it("forgets whoever rides away", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, Plan.bath(place))
			w.h:Advance(0.4)
			w:Go(p, place.x + 900, place.z)
			w.h:Advance(8)
			expect(w:State(ID).now.drops).toEqual({})
		end)
	end)
end
