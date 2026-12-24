-- How a weather comes into a land: a ring that runs over it in eight seconds.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")
	local Front = t.Shared("Land", "Front")

	describe("The front of a weather", function()
		it("begins where it was wrung out and has passed every corner after eight seconds", function()
			for _, land in Lands.List do
				local front = { x = land.x - 300, z = land.z + 120, at = 1000 }
				expect(Front.over(land.id, front, front.x, front.z, 1000)).toBe(true)
				local half = Lands.SIDE / 2
				for _, sx in { -half, half } do
					for _, sz in { -half, half } do
						expect(Front.over(land.id, front, land.x + sx, land.z + sz, 1001)).toBe(false)
						expect(Front.over(land.id, front, land.x + sx, land.z + sz, 1000 + Front.SECONDS)).toBe(
							true
						)
					end
				end
			end
		end)
		it("halfway, half the meadow has it and half has not", function()
			local front, has = { x = -650, z = 0, at = 0 }, 0
			for i = -6, 6 do
				for k = -6, 6 do
					has += if Front.over("toon", front, i * 100, k * 100, 4) then 1 else 0
				end
			end
			expect(has > 50 and has < 120).toBe(true)
		end)
		it("says when it is there, and its ring is there then", function()
			local front = { x = 40, z = -200, at = 50 }
			local when = Front.reaches("toon", front, 340, 200)
			expect(math.abs(Front.radius("toon", front, when) - 500) < 0.01).toBe(true)
			expect(Front.runs(front, when)).toBe(true)
			expect(Front.runs(front, 50 + Front.SECONDS)).toBe(false)
			expect(Front.runs(nil, 50)).toBe(false)
		end)
		it("the sky's own comes from beyond the edge", function()
			for spell = 0, 20 do
				local own = Front.own("toon", spell * 240)
				expect(math.max(math.abs(own.x), math.abs(own.z)) > 360).toBe(true)
				expect(Front.over("toon", own, 0, 0, spell * 240 + 1)).toBe(false)
			end
		end)
	end)
end
