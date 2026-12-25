-- The ribbons on the first flag of a line: one for each great weather in which she has won there (profile.Caps.stripes).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("The ribbons on the line of flags", function()
		it("hangs the old ones, lets a new one fly to its place, and takes all of them away", function()
			local Fit = t.Shared("Tasks", "Fit")
			local r, c = phone(1, -330, -440)
			local place = r.Tasks:Place("snore_meadow")
			local function won(bits: number)
				c.kernel.Store:ApplyPatches({ { "profile.Caps.stripes", { snore_meadow = bits } } })
			end
			local function ribbons(): { any }
				local list = {}
				for _, child in c.globals.workspace:GetDescendants() do
					if string.find(child.Name, "task_dyed", 1, true) and child:IsA("BasePart") then
						table.insert(list, child)
					end
				end
				return list
			end
			r:Go(place.x + 600, place.z + 600)
			c:Advance(2, FRAME)
			won(1)
			r:Go(Fit.out(place, 0, 4))
			c:Advance(2, FRAME)
			expect(#ribbons()).toBe(1)
			local first = ribbons()[1]
			expect(first.Transparency < 0.1).toBe(true)

			won(1 + 8)
			c:Advance(1.3, FRAME)
			expect(#ribbons()).toBe(2)
			c:Advance(5, FRAME)
			local two = ribbons()
			local far = (two[1].Position - two[2].Position).Magnitude
			expect(far > 0.8 and far < 1.6).toBe(true) -- three places apart
			for _, one in two do
				expect(one.Transparency < 0.1).toBe(true)
			end
			expect(c:Problems()).toEqual({})

			r:Go(place.x + 600, place.z + 600)
			c:Advance(2, FRAME)
			expect(r:View("snore_meadow")).toBeNil()
			for _, one in ribbons() do
				expect({ one.Name, (one.Position - first.Position).Magnitude > 200 }).toEqual({
					one.Name,
					true,
				})
			end
		end)
	end)
end
