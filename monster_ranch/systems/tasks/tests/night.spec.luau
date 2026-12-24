-- The night light: three lights are enough for whoever moves them, never for whoever leaves them where they are, and nobody loses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Night")
	local Big = t.Content("Big")
	local ID = "warm_basket"

	-- Somebody with so many lights, one slide in `hand` seconds: how often one gets into the nest, and is it over in the end?
	local function hands(seed: number, lights: number, hand: number): (number, boolean)
		local plan, now = Plan.make(seed), { at = 0, wave = {}, yawn = {}, sleep = {} } :: any
		local sizes, wait, slips = { 0, 0, 0, 0, 0 }, 0, 0
		for tick = 1, 1500 do
			local time = tick * 0.1
			wait -= 0.1
			if wait <= 0 then
				local want, used, did = Plan.wants(plan, now, time - 0.3, lights), 0, false
				for _, size in sizes do
					used += Big.cost(size)
				end
				for pass = 1, 2 do
					for n = 1, 5 do
						local fits = used - Big.cost(sizes[n]) + Big.cost(want[n]) <= lights
						if not did and fits and sizes[n] ~= want[n] and (pass == 2 or sizes[n] > want[n]) then
							sizes[n], did, wait = want[n], true, hand
						end
					end
				end
			end
			local _, more, awake = Plan.look(plan, now, time, sizes)
			slips += more
			if awake == 0 then
				return slips, true
			end
		end
		return slips, false
	end

	describe("The night light", function()
		it("can be clean with three lights, and is over with one", function()
			for seed = 1, 60 do
				local slips, over = hands(seed, 3, 0.7)
				expect({ seed, slips, over }).toEqual({ seed, 0, true })
				local _, slow = hands(seed, 1, 1.2)
				expect({ seed, slow }).toEqual({ seed, true })
			end
		end)

		it("begins with the first light, not before", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z - 12)
			w.h:Advance(5)
			expect(w:State(ID).now.at).toBe(false)
			local hint = w.Tasks:Hint(p, ID)
			expect((w.h:Call(p, "Big.Size", { key = hint.key, size = hint.to }))).toBe(true)
			w.h:Advance(1)
			expect(w:State(ID).now.at ~= false).toBe(true)
		end)

		it("is played by its hints and pays once", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z - 12)
			w.h:Advance(1)
			w:Play(p, ID, 90)
			expect(w:State(ID).now.slips).toBe(0)
			expect(w.paid.star).toBe(t.Shared("Tasks", "Config").KINDS.night.stars)
		end)

		it("does nothing for whoever leaves one light where it is", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z - 12)
			w.h:Advance(1)
			w.h:Call(p, "Big.Size", { key = w:State(ID).now.keys[1], size = 1 })
			w.h:Advance(70)
			expect(w:State(ID).till).toBe(false)
			expect(w:State(ID).now.slips > 3).toBe(true)
			expect(w.paid.star).toBe(0)
		end)
	end)
end
