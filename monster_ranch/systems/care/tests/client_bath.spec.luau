-- The bath on a small phone, from the first foam to the sigh, with a real thumb.
return function(t)
	t.describe("The bath on a phone", function()
		t.it("is played from the first foam to the sigh", function()
			local w = require("./Phone")(t, { kind = "bath" })
			local seen = {}
			for _, spot in w.See().play.spots do
				spot.tickle = true -- whichever she comes to first
			end
			local took = w.Follow(420, function()
				local view, play = w.View(), w.See().play
				if view and view.built then
					seen[play.step] = true
					for _, one in view.kind.spots do
						seen.white = seen.white or one.white ~= nil
					end
					seen.wet = seen.wet or next(play.wet) ~= nil
				end
				return false
			end)
			print("bath alone", took, #w.See().play.spots)
			t.expect(took ~= nil).toBe(true)
			w.Live(2.5)
			local view = w.View()
			for _, what in { "scrub", "shake", "turn", "white", "wet" } do
				t.expect({ what, seen[what] == true }).toEqual({ what, true })
			end
			t.expect(view.kind.pretty).toBe(true)
			for _, one in view.kind.spots do
				t.expect(one.mud).toBeNil()
				t.expect(one.white).toBeNil()
			end
			t.expect(w.c:Problems()).toEqual({})
		end)
	end)
end
