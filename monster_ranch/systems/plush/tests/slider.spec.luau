-- The mouse on the zip: what he does follows from the zip, and he never jumps from one pose into another within it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Slider = t.Shared("Plush", "Slider")

	describe("The mouse on the zip", function()
		it("tries alone, pulls with whoever has the cord, is proud at the end, and is taken home", function()
			expect(Slider.what(0, 0, false)).toBe("tries")
			expect(Slider.what(0.2, 0.3, true)).toBe("pulls")
			expect(Slider.what(1, 0, true)).toBe("proud")
			expect(Slider.what(0.5, 0, true)).toBe("proud") -- as far as a house comes
			expect(Slider.what(0.03, 0, true)).toBe("pulls") -- a horse that only shakes it
			expect(Slider.what(0.6, -0.01, false)).toBe("slides")
		end)

		it("moves softly within each of them", function()
			for _, what in { "tries", "pulls", "proud", "slides" } do
				local last = Slider.pose(what, 0)
				for i = 1, 60 * 6 do
					local pose = Slider.pose(what, i / 60)
					expect(math.abs(pose.lean - last.lean) < 0.12).toBe(true)
					expect(math.abs(pose.up - last.up) < 0.06).toBe(true)
					last = pose
				end
			end
		end)
	end)
end
