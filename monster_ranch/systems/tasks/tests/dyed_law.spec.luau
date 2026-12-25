-- The law of a dyed place on a server that runs: under its cloud, and not one step beside it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Rules = t.Shared("Tasks", "Dyed")

	describe("A dyed place on the server", function()
		it("has its own weather within its circle, another place at the next sunrise", function()
			local w = World.new()
			local Land = w.h:System("Land")
			w.h:Advance(2)
			local list = table.clone(w.Tasks:Dyed())
			expect(#list > 0).toBe(true)
			for _, one in list do
				local place = w.Tasks:Place(one.id)
				expect({ one.id, one.x, one.z }).toEqual({ one.id, place.x, place.z })
				expect({ one.id, Land:WeatherAt(one.x, one.z) }).toEqual({ one.id, one.coat })
				expect({ one.id, Land:WeatherAt(one.x + Rules.R - 1, one.z) }).toEqual({ one.id, one.coat })
				expect(Rules.over(list, one.x + Rules.R + 1, one.z)).toBeNil()
			end
			w.h:Advance(t.Content("Lands").DAY + 2)
			for n, one in w.Tasks:Dyed() do
				expect(one.id ~= list[n].id and one.coat ~= list[n].coat).toBe(true)
			end
		end)
	end)
end
