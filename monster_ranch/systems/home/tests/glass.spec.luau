-- What covers her on the way from the eye is seen through, and nothing else.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = t.Roblox.Vector3

	describe("Home, glass", function()
		it("sees through what stands before her, not beside, behind or below her", function()
			local Rules = t.Shared("Home", "Rules")
			local eye, me = Vector3.new(0, 14, 30), Vector3.new(0, 4, 0)
			local function covers(x, z, radius, height)
				return Rules.covers(eye, me, Vector3.new(x, 0, z), radius, height)
			end
			expect(covers(0, 12, 4, 12)).toBe(true)
			expect(covers(0, 12, 4, 3)).toBe(false) -- one looks over it
			expect(covers(9, 12, 4, 12)).toBe(false) -- beside
			expect(covers(0, -8, 4, 12)).toBe(false) -- behind her
			expect(covers(0, 40, 4, 12)).toBe(false) -- behind the eye
			expect(covers(2.5, 26, 3, 20)).toBe(true) -- right before the eye
		end)
	end)
end
