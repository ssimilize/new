return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Home, the lawn", function()
		local Lawn, Config = t.Shared("Home", "Lawn"), t.Shared("Home", "Config")

		it("is the same whenever one comes back and another one for everybody else", function()
			local a, b = Lawn.list(11, 34), Lawn.list(12, 34)
			expect(a).toEqual(Lawn.list(11, 34))
			local other = 0
			for index = 1, math.min(#a, #b) do
				if a[index].x ~= b[index].x or a[index].id ~= b[index].id then
					other += 1
				end
			end
			expect(other > #a * 0.9).toBe(true)
			expect(#a >= 90 and #a <= 200).toBe(true)
		end)

		it("stays inside the wreath, off the way from the gate and out of the cradle", function()
			for step = 1, #Config.STEPS do
				local edge = Config.STEPS[step].edge
				for _, one in Lawn.list(step * 7, edge) do
					expect(one.x ^ 2 + one.z ^ 2 <= edge * edge).toBe(true)
					expect(one.z <= 0 or math.abs(one.x) > 5).toBe(true)
					local nest = Config.NEST
					expect((one.x - nest.x) ^ 2 + (one.z - nest.z) ^ 2 >= nest.r ^ 2).toBe(true)
				end
			end
		end)

		it("steps aside for what she puts down, and only there", function()
			local gone, list = 0, Lawn.list(3, 34)
			local pieces = { p1 = { recipe = "toon/cottage", x = 12, z = -8, size = 1 } }
			local Measure = t.Shared("Home", "Measure")
			for _, one in list do
				expect(not Measure[one.id] or Measure[one.id][1] * one.scale < 4).toBe(true) -- a lawn, whatever size the land gives these things
				expect(Lawn.free(one, {})).toBe(true)
				if not Lawn.free(one, pieces) then
					gone += 1
					expect((one.x - 12) ^ 2 + (one.z + 8) ^ 2 < 30 ^ 2).toBe(true)
				end
			end
			expect(gone > 0 and gone < #list / 2).toBe(true)
			pieces.p1.on = "p0" -- what stands on something needs no ground
			for _, one in list do
				expect(Lawn.free(one, pieces)).toBe(true)
			end
		end)
	end)
end
