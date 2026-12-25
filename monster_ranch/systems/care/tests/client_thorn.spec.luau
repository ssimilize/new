-- The thorn on a small phone: into the gap, out with it, through the air, and up to its eye.
return function(t)
	t.describe("The thorn on a phone", function()
		t.it("is played from the first paw to its eye", function()
			local w = require("./Phone")(t, { kind = "thorn" })
			local seen, high = {}, 0
			local took = w.Follow(420, function()
				local view, play = w.View(), w.See().play
				if view and view.built then
					seen[play.step] = true
					seen.hangs = seen.hangs or view.kind.held == true
					seen.film = seen.film or view.s.camera ~= nil
					if view.kind.held then
						high = math.max(high, w.client:Place().Position.Y)
					end
				end
				return false
			end)
			print("thorn alone", took, high)
			t.expect(took ~= nil).toBe(true)
			for _, what in { "wedge", "fly", "ease", "thanks", "hangs" } do
				t.expect({ what, seen[what] == true }).toEqual({ what, true })
			end
			w.Live(1)
			-- nobody is kept: neither here nor there
			t.expect(w.client:Busy()).toBeNil()
			t.expect(w.Mount:Busy(w.p) or nil).toBeNil()
			t.expect(w.View().s.camera).toBeNil()
			t.expect(w.c:Problems()).toEqual({})
		end)
	end)
end
