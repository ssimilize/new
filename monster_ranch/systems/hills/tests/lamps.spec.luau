-- Lamplight's Hollow as numbers: what stands where, one light for each land.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lamps = t.Shared("Hills", "Lamps")
	local Lands = t.Content("Lands")

	describe("Lamplight's Hollow", function()
		it("has everything inside its walls and out of each other", function()
			local list = { { "way in", 0, 42, 5 }, { "cord", Lamps.CORD.x, Lamps.CORD.z, Lamps.CORD.r } }
			for _, p in Lamps.List do
				table.insert(list, { "lamp of " .. p.land, p.x, p.z, 4 })
			end
			for i, p in Lamps.Throws do
				table.insert(list, { "cushion " .. i, p.x, p.z, p.r })
			end
			for i, p in Lamps.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Lamps.WALL then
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

		it("has one light from each land", function()
			expect(#Lamps.List).toBe(#Lands.List)
			for _, lamp in Lamps.List do
				expect(Lands.ById[lamp.land] ~= nil).toBe(true)
			end
		end)
	end)
end
