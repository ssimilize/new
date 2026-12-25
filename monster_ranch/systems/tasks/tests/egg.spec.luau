-- The lost egg of the day: in one of the six holes of each land, another one each day, and it goes along once a real day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Calendar = t.Content("Calendar")
	local Lands = t.Content("Lands")
	local Rules = t.Shared("Tasks", "Rules")
	local DAY = 86400

	describe("The lost egg", function()
		it("lies in every hole of a land now and then, and all day in the same one", function()
			for _, land in { "toon", "plush", "jelly" } do
				local seen, n = {}, 0
				for day = 1, 60 do
					local now = day * DAY + 18000
					local id = Rules.egg(land, now)
					expect(Rules.egg(land, now + DAY - 1)).toBe(id)
					n += if seen[id] then 0 else 1
					seen[id] = true
				end
				expect({ land, n }).toEqual({ land, 6 })
			end
			expect(Rules.egg("nowhere", 0)).toBeNil()
		end)

		it(
			"hops out after whoever has been there, once a day in each land, and out of no other hole",
			function()
				local World = require("./World")(t)
				local w, given = World.make(), {}
				w.stubs.Nests = {
					Give = function(_, _, egg)
						table.insert(given, egg)
						return "e" .. #given
					end,
				}
				w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
				local p, now = w:Join(1), w.h.adapters.Clock.Unix()
				local id = Rules.egg("toon", now)
				w.Tasks:Finish(p, if id == "drain" then "tail_hole" else "drain")
				w.Tasks:Finish(p, "round_dog")
				expect(#given).toBe(0)
				w.Tasks:Finish(p, id)
				w.Tasks:Finish(p, id)
				expect(#given).toBe(1)
				expect(given[1].way).toBe("lostEgg")
				expect(table.find(Lands.ById.toon.homes, given[1].line) ~= nil).toBe(true)
				expect(w.h:Section(p, "Tasks").eggs.toon).toBe(Calendar.day(now))
				w.Tasks:Finish(p, Rules.egg("plush", now))
				expect(#given).toBe(2)
			end
		)
	end)
end
