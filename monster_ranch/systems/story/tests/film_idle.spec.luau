-- The first minute with idle hands: it plays to its end by itself.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local world, FRAME = Film.world, Film.FRAME

	describe("the first minute", function()
		it(
			"plays to its end with idle hands, in under a minute, and never takes the hands for more than six seconds",
			function()
				local w = world()
				expect(w.story:Film()).toBe("wake")
				local time, long = w.until_(nil, 90)
				expect(w.c:Problems()).toEqual({}) -- first: what threw says more than where it stood
				expect(w.story:Film()).toBe(nil)
				expect(time < 62).toBe(true)
				expect(long.wake <= 3.2).toBe(true)
				expect(long.ride > 18 and long.ride < 34).toBe(true)
				expect(long.thief <= 6).toBe(true)
				expect(long.pull > 3 and long.pull < 9).toBe(true)
				expect(long.sneeze + long.flight <= 6).toBe(true)
				w.c:Advance(1, FRAME)
				expect(w.h:System("Story"):Did(w.p, "mama")).toBe(true)
				expect(w.busy[w.p]).toBe(nil)
				w.c:Advance(12, FRAME)
				-- He is gone, his gold is there, the mill is tiny.
				expect(#w.c.globals.workspace:FindFirstChild("Story"):GetChildren() < 24).toBe(true)
				expect(w.story:Mill().size.x < 0.05).toBe(true)
				expect(w.story:Mill().pants.x > 0.95).toBe(true)
				expect(w.c:Problems()).toEqual({})
			end
		)
	end)
end
