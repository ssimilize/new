-- Breakfast on a small phone, from the thought over its head to the last bite, with a real thumb.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Breakfast on a phone", function()
		it("is played from the first berry to the last bite", function()
			local w = require("./Phone")(t)
			local seen = {}
			local bed = w.c.kernel:Get("Hills"):Bed(w.key)
			local took = w.Follow(300, function()
				local view = w.View()
				local play = w.See().play
				if view and view.built then
					seen[play.step] = true
					seen[bed.face] = true
					seen.cake = seen.cake or view.kind.cake ~= nil
					seen.film = seen.film or view.s.camera ~= nil
					seen.berry = seen.berry or next(view.kind.carried) ~= nil
					seen.mouth = seen.mouth or view.kind.mouth ~= nil
				end
				return false
			end)
			print("alone", took, w.See().play.step, w.See().play.flops)
			expect(took ~= nil).toBe(true)
			for _, what in
				{
					"mix",
					"dough",
					"turn",
					"fly",
					"eat",
					"cake",
					"film",
					"berry",
					"mouth",
					"asleep",
					"peek",
					"awake",
				}
			do
				expect({ what, seen[what] == true }).toEqual({ what, true })
			end
			w.Live(2)
			expect(w.View().s.camera).toBeNil()
			expect(w.c:Problems()).toEqual({})
			-- far away nothing of it is left
			w.Mount:Put(w.p, -900, 0, -900, "spec")
			w.Live(1)
			expect(w.View() ~= nil).toBe(true)
			w.c:Advance(62, 0.2)
			expect(w.View()).toBeNil()
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
