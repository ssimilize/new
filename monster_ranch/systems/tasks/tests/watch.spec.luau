-- Something of every length and mood within sight, always.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Watch = t.Shared("Tasks", "Watch")
	local World = require("./World")(t)

	describe("The watcher", function()
		it("wakes as few as can be, who has slept longest first", function()
			local near = { { length = "short", mood = "calm" } }
			local asleep = {
				{ id = "a", length = "middle", mood = "calm", since = 1 },
				{ id = "b", length = "middle", mood = "wild", since = 9 },
				{ id = "c", length = "short", mood = "wild", since = 0 },
				{ id = "d", length = "middle", mood = "wild", since = 5 },
			}
			expect(Watch.missing(near)).toEqual({ "middle", "long", "wild" })
			expect(Watch.wake(near, asleep)).toEqual({ "d" })
			expect(Watch.wake(near, {})).toEqual({})
			expect(Watch.wake({}, asleep)[1]).toBe("c") -- all are worth the same: the longest sleeper
		end)

		it("lets a race that rests begin again for whoever has no other wild thing near", function()
			local w = World.new()
			local p = w:Join(3)
			w:Go(p, 90, 345)
			w.h:Advance(1)
			local state = w:State("round_dog")
			state.till = w.h.adapters.Clock.Unix() + 1
			w.h:Advance(24)
			expect(w:State("round_dog").till).toBe(false)
		end)
	end)
end
