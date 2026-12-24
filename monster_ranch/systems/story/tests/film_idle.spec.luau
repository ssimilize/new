-- The first minute with idle hands: it plays to its end by itself.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local world, FRAME = Film.world, Film.FRAME

	describe("the first minute", function()
		it(
			"plays to its end with idle hands: she trots there alone, he is quick, and a light comes to who taps none",
			function()
				local w = world()
				expect(w.story:Film()).toBe("wake")
				local time, long = w.until_(nil, 90)
				expect(w.c:Problems()).toEqual({}) -- first: what threw says more than where it stood
				expect(w.story:Film()).toBe(nil)
				expect(time < 74).toBe(true)
				expect(long.wake <= 3.2).toBe(true)
				expect(long.ride > 34 and long.ride < 56.2).toBe(true)
				expect(long.thief + long.pull <= 9).toBe(true) -- the whole Baron
				expect(long.pull < 2.9).toBe(true) -- film_steer holds against it
				expect(long.catch > 3 and long.catch < 3.8).toBe(true)
				expect(long.sneeze + long.flight <= 6).toBe(true)
				w.c:Advance(1, FRAME)
				expect(w.h:System("Story"):Did(w.p, "mama")).toBe(true)
				expect(w.busy[w.p]).toBe(nil)
				w.c:Advance(12, FRAME)
				-- He is gone, his gold is there, the mill is tiny.
				local things = 0
				for _, one in w.c.globals.workspace:FindFirstChild("Story"):GetChildren() do
					things += if one.ClassName == "Folder" then 0 else 1 -- the shelves of the other stories
				end
				expect(things < 26).toBe(true) -- gold, bale, ring, puddle, mill
				expect(w.story:Mill().size.x < 0.05).toBe(true)
				expect(w.story:Mill().pants.x > 0.95).toBe(true)
				expect(w.c:Problems()).toEqual({})
			end
		)
	end)
end
