-- The shelf and the first kinds on the server: solved as a player solves them, and tried by one who cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")

	describe("The shelf", function()
		it("has something of every place open, on dry ground, and no two on one spot", function()
			local w = World.new()
			local open = w.Tasks:Open("toon")
			local ready = 0
			for _, row in Config.PLACES.toon do
				ready += if row.later then 0 else 1
			end
			expect(#open).toBe(ready)
			for index, one in open do
				for other = index + 1, #open do
					local two = open[other]
					local far = math.sqrt((one.x - two.x) ^ 2 + (one.z - two.z) ^ 2)
					expect({ one.id, two.id, far >= 30 }).toEqual({ one.id, two.id, true })
				end
			end
		end)

		it("has none of them in the dog", function()
			local Dog = t.Shared("Land", "Dog")
			for _, row in Config.PLACES.toon do
				if row.hill then
					continue -- his own nose
				end
				local n = 0
				for a = 0, 5.5, 0.5 do
					n += if Dog.top(row.x + math.sin(a) * 13, row.z + math.cos(a) * 13) then 1 else 0
				end
				expect({ row.id, n }).toEqual({ row.id, 0 })
			end
		end)

		it("pays a place once a game day, and lets the next one happen after its rest", function()
			local w = World.new()
			local p = w:Join(3)
			local before = w:State("west_bridge").seed
			w:Go(p, -303, 115)
			w:Size(p, 2)
			w.h:Call(p, "Tasks.Begin", { task = "west_bridge" })
			w:Play(p, "west_bridge")
			expect({ w.paid.star, w.paid.sewn, w.paid.memories.gap }).toEqual({ 100, { "toon wrong1" }, 1 })
			expect(w.h:LastEvent(p, "Tasks.Solved").payload.stars).toBe(100)
			expect(w.h:Reject(p, "Tasks.Begin", { task = "west_bridge" })).toBe("Just a moment.")
			w.h:Advance(Config.FEAST + Config.KINDS.bridge.rest + 1)
			expect(w:State("west_bridge").seed ~= before).toBe(true)
			w.h:Call(p, "Tasks.Begin", { task = "west_bridge" })
			w:Play(p, "west_bridge")
			expect(w.paid.star).toBe(100) -- for fun
			expect(w.h:LastEvent(p, "Tasks.Solved").payload.stars).toBe(0)
			w.h:Advance(t.Content("Lands").DAY)
			w.h:Call(p, "Tasks.Begin", { task = "west_bridge" })
			w:Play(p, "west_bridge")
			expect(w.paid.star).toBe(200)
		end)

		it("does not rest before the eyes of somebody who has not done it today", function()
			local w = World.new()
			local p, other = w:Join(3), w:Join(3)
			for _, one in { p, other } do
				w:Go(one, -303, 115)
				w:Size(one, 2)
			end
			w.h:Call(p, "Tasks.Begin", { task = "west_bridge" })
			w:Play(p, "west_bridge")
			expect(w.Tasks:Hint(other, "west_bridge")).toBeNil() -- nothing to do in the middle of a feast
			w.h:Advance(Config.FEAST + 1)
			w.h:Call(other, "Tasks.Begin", { task = "west_bridge" })
			w:Play(other, "west_bridge")
			expect(w.paid.star).toBe(200)
			w.h:Advance(Config.FEAST + 5) -- now both have
			expect(w:State("west_bridge").till ~= false).toBe(true)
		end)
	end)

	describe("The game only this land has", function()
		it("sews its piece of the patch, and no other game does", function()
			local w = World.new()
			local p = w:Join(3)
			w.Tasks:Finish(p, "round_dog")
			w.Tasks:Finish(p, "warm_basket")
			expect(w.paid.sewn).toEqual({ "plush game" })
			w.Tasks:Finish(p, "pudding_pond") -- Jelly has one as well
			expect(w.paid.sewn).toEqual({ "plush game" })
			w.Tasks:Finish(p, "third_stone")
			expect(w.paid.sewn).toEqual({ "plush game", "toon game" })
			for land, kinds in Config.OWN do
				for kind in kinds do
					local here = {}
					for name, list in Config.PLACES do
						for _, row in list do
							here[name] = here[name] or row.kind == kind or nil
						end
					end
					expect({ kind, here }).toEqual({ kind, { [land] = true } })
				end
			end
		end)
	end)

	describe("The dew", function()
		it("is shaken off by the first of each kind, and pays no stars", function()
			local w = World.make()
			w:Use(t.TestKernel.new({ systems = { "big", "land", "dew", "tasks" }, stubs = w.stubs }))
			local p = w:Join(3)
			w.Tasks:Finish(p, "west_bridge")
			expect(w.paid.star).toBe(100)
			expect(w.h:System("Dew"):Fresh(p, "bridge")).toBe(false)
			w.Tasks:Finish(p, "west_bridge")
			expect(w.paid.star).toBe(100) -- the same place in the same game day pays nothing
			w.h:Advance(t.Content("Lands").DAY)
			w.Tasks:Finish(p, "west_bridge")
			expect(w.paid.star).toBe(200)
			expect(w.h:LastEvent(p, "Tasks.Solved").payload.stars).toBe(100)
		end)
	end)

	describe("The living bridge", function()
		it("drops a kitten and a horse into the water, and a house holds", function()
			local w = World.new()
			local p = w:Join(3)
			w:Go(p, -130, 340)
			for size = 0, 1 do
				w:Size(p, size)
				expect(w.h:Call(p, "Tasks.Begin", { task = "sheep_bridge" }).fit).toBe("short")
				expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("splash")
				w.h:Advance(1)
			end
			w:Size(p, 2)
			expect(w.h:Call(p, "Tasks.Begin", { task = "sheep_bridge" }).fit).toBe("fits")
			expect(w.taken[p]).toBe("task")
			w:Play(p, "sheep_bridge")
			expect(w.taken[p]).toBeNil()
		end)

		it("lets nobody lie there from afar, for somebody else, or without holding", function()
			local w = World.new()
			local a, b = w:Join(3), w:Join(3)
			w:Size(a, 2)
			w:Size(b, 2)
			expect(w.h:Reject(a, "Tasks.Begin", { task = "sheep_bridge" })).toBe("Go a little closer.")
			expect(w.h:Reject(a, "Tasks.Act", { task = "sheep_bridge", what = "hold" })).toBe("Not just now.")
			w:Go(a, -130, 340)
			w:Go(b, -130, 340)
			w.h:Advance(1)
			w.h:Call(a, "Tasks.Begin", { task = "sheep_bridge" })
			expect(w.h:Reject(b, "Tasks.Begin", { task = "sheep_bridge" })).toBe(
				"Somebody lies there already."
			)
			expect(w.h:Reject(b, "Tasks.Act", { task = "sheep_bridge", what = "hold" })).toBe("Not just now.")
			w.h:Advance(40)
			expect(w:State("sheep_bridge").till).toBe(false)
			expect(w.paid.star).toBe(0)
		end)

		it("is free again when she grows small, walks off or leaves the game", function()
			local w = World.new()
			local p = w:Join(3)
			w:Go(p, -130, 340)
			w:Size(p, 2)
			w.h:Call(p, "Tasks.Begin", { task = "sheep_bridge" })
			w:Size(p, 1)
			w.h:Advance(1)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("splash")
			expect({ w.taken[p], w:State("sheep_bridge").now.by }).toEqual({ nil, false })
			w:Size(p, 2)
			w.h:Call(p, "Tasks.Begin", { task = "sheep_bridge" })
			w.h:Call(p, "Tasks.Leave")
			expect(w:State("sheep_bridge").now.by).toBe(false)
			w.h:Advance(2)
			w.h:Call(p, "Tasks.Begin", { task = "sheep_bridge" })
			w.h:Leave(p)
			expect(w:State("sheep_bridge").now.by).toBe(false)
			w.h:Advance(1)
		end)
	end)

	describe("Something in the wrong size", function()
		it("is right as soon as the right body stands there, and pays whoever is near", function()
			local w = World.new()
			local a, b = w:Join(3), w:Join()
			w:Go(a, 300, 372)
			w:Go(b, 340, 372)
			w:Size(a, 1)
			w.h:Advance(4)
			expect(w:State("bale_cork").till).toBe(false)
			expect(w:State("bale_cork").now.shares).toEqual({ 0.5 })
			w:Size(a, 2)
			w.h:Advance(4)
			expect(w:State("bale_cork").till ~= false).toBe(true)
			expect({ w.paid.star, w.paid.sewn }).toEqual({ 80, { "toon wrong1", "toon wrong2" } })
		end)
	end)

	describe("A race", function()
		it("counts the gates in their order and in their size only", function()
			local w = World.new()
			local p = w:Join(3)
			local gates = w:State("round_dog").now.gates
			w:Go(p, 90, 345)
			w.h:Call(p, "Tasks.Begin", { task = "round_dog" })
			-- another gate, the nearest one: whoever rides to the other end of the land has left the race
			local other, least = gates[2], math.huge
			for n = 2, #gates do
				local far = (gates[n].x - gates[1].x) ^ 2 + (gates[n].z - gates[1].z) ^ 2
				if far < least then
					other, least = gates[n], far
				end
			end
			w:Size(p, other.size)
			w:Go(p, other.x, other.z)
			w.h:Advance(1)
			w:Size(p, (gates[1].size + 1) % 3)
			w:Go(p, gates[1].x, gates[1].z)
			w.h:Advance(1)
			expect(w.h:Session(p, "Tasks").now.gate).toBe(1)
			for _, gate in gates do
				w:Go(p, gate.x, gate.z)
				w:Size(p, gate.size)
				w.h:Advance(1)
			end
			expect(w.h:Session(p, "Tasks").now).toBe(false)
			expect({ w.paid.star, w.paid.memories.race }).toEqual({ 135, 1 })
			expect(w:State("round_dog").now.best.name).toBe(p.DisplayName)
		end)

		it("has another course every game day, and each can be run with three lights", function()
			local Course, seen = t.Shared("Tasks", "Kinds.Race"), {}
			local place = World.new().Tasks:Place("round_dog")
			for seed = 1, 60 do
				local gates, last, words = Course.make(seed, place), 1, ""
				expect(#gates).toBe(Course.GATES)
				for _, gate in gates do
					expect(gate.size ~= last and gate.size <= 2).toBe(true)
					last = gate.size
					words ..= gate.x .. gate.size
				end
				seen[words] = true
			end
			local n = 0
			for _ in seen do
				n += 1
			end
			expect(n > 50).toBe(true)
		end)
	end)
end
