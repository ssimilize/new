-- Aunt Pancake's Hollow as numbers: what stands where, and that every guest has a weather.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Airs = t.Shared("Hills", "Airs")

	describe("Aunt Pancake's Hollow", function()
		it("has everything inside its walls and out of each other", function()
			local list = { { "way in", 0, 42, 5 } }
			for i, p in Airs.PADS do
				table.insert(list, { "pad " .. i, p.x, p.z, Airs.PAD.r })
			end
			for i, p in Airs.GUESTS do
				table.insert(list, { "guest " .. i, p.x, p.z, 4.6 })
			end
			for i, p in Airs.Throws do
				table.insert(list, { "parachute " .. i, p.x, p.z, p.r })
			end
			for i, p in Airs.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Airs.WALL then
					error(a[1] .. " stands in the wall")
				end
				for k = i + 1, #list do
					local b = list[k]
					if math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) < (a[4] + b[4]) * 0.95 then
						error(a[1] .. " stands in " .. b[1])
					end
				end
			end
		end)

		it("has one weather for each guest", function()
			local wants = {}
			for _, guest in Airs.GUESTS do
				wants[guest.want] = true
			end
			expect(#wants).toBe(#Airs.PADS)
			for i, pad in Airs.PADS do
				expect(pad.kind).toBe(Airs.KINDS[i])
				expect(Airs.height(pad.x, pad.z)).toBe(Airs.PAD.high)
			end
		end)
	end)
end
