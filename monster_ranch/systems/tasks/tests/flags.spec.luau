-- Three flags at a place with a clock: done, quick, without one bump. They stay, they never go back, and they pay nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")

	local function stand(): (any, any, any)
		local w = World.new()
		local p, place = w:Join(3), w.Tasks:Place("round_dog")
		w:Go(p, place.x, place.z)
		w:Size(p, 0)
		w.h:Advance(1)
		return w, p, place
	end
	local function flags(w: any, p: any): any
		return w.h:Section(p, "Tasks").flags.round_dog
	end
	local function race(w: any, p: any, place: any)
		w:Go(p, place.x, place.z)
		w.h:Advance(1)
		w.h:Call(p, "Tasks.Begin", { task = "round_dog" }) -- an error if it does not begin
	end

	describe("Three flags", function()
		it("all three for whoever is quick and clean", function()
			local w, p, place = stand()
			race(w, p, place)
			w:Play(p, "round_dog", 60)
			expect(flags(w, p).won).toBe(7)
			local news = w.h:LastEvent(p, "Tasks.Solved").payload.flags
			expect(news.new).toBe(7)
			expect(w.h.kernel.State:GlobalRoot("Tasks").quick.round_dog.user).toBe(p.UserId)
		end)

		it(
			"one for whoever is slow and stands in a gate in the wrong body, the others later, and stars only once",
			function()
				local w, p, place = stand()
				race(w, p, place)
				local gate = w:State("round_dog").now.gates[1]
				w:Go(p, gate.x, gate.z)
				w:Size(p, (gate.size + 1) % 3)
				w.h:Advance(60)
				w:Play(p, "round_dog", 60)
				expect(flags(w, p).won).toBe(1)
				local slow = flags(w, p).s
				race(w, p, place)
				w:Play(p, "round_dog", 60)
				expect(flags(w, p).won).toBe(7)
				expect(w.h:LastEvent(p, "Tasks.Solved").payload.flags.new).toBe(6)
				expect(flags(w, p).s < slow).toBe(true)
				expect(w.paid.star).toBe(Config.KINDS.race.stars)
			end
		)

		it("does not take a flag down again", function()
			local w, p, place = stand()
			race(w, p, place)
			w:Play(p, "round_dog", 60)
			race(w, p, place)
			w.h:Advance(60)
			w:Play(p, "round_dog", 60)
			expect(flags(w, p).won).toBe(7)
			expect(w.h:LastEvent(p, "Tasks.Solved").payload.flags.new).toBe(0)
		end)

		it("has none where nothing is measured", function()
			local w = World.new()
			local p = w:Join(3)
			w.Tasks:Finish(p, "west_bridge")
			expect(w.h:Section(p, "Tasks").flags.west_bridge).toBeNil()
		end)
	end)
end
