-- Which place a sunrise dyes, and with what: from the time alone, everybody's turn, nothing twice in a row.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Dyed, Config = t.Shared("Tasks", "Dyed"), t.Shared("Tasks", "Config")
	local Lands, Coats = t.Content("Lands"), t.Content("Coats")

	describe("What the sunrise dyes", function()
		it("changes at six in the morning", function()
			local six = Lands.DAY * (1000 + 6 / 24)
			expect(Dyed.sun(six + 1) - Dyed.sun(six - 1)).toBe(1)
			expect(Dyed.sun(six + Lands.DAY - 2)).toBe(Dyed.sun(six + 1))
		end)
		it(
			"is a place with flags in each open land; all of them and all ten weathers have their turn",
			function()
				for _, land in Lands.List do
					if not Lands.open(land.id) then
						continue
					end
					local places, coats, n, before = {}, {}, 0, { id = "", coat = "" }
					local kinds = {}
					for _, row in Config.PLACES[land.id] do
						kinds[row.id] = Config.KINDS[row.kind]
					end
					for day = 5000, 5059 do
						local one = Dyed.at(land.id, day)
						expect({ land.id, day, one ~= nil }).toEqual({ land.id, day, true })
						expect(one.id ~= before.id and one.coat ~= before.coat).toBe(true)
						expect(kinds[one.id].well ~= nil and kinds[one.id].bodies == nil).toBe(true)
						n += if places[one.id] then 0 else 1
						places[one.id], coats[one.coat], before = true, true, one
					end
					expect(n >= 4).toBe(true)
					for _, coat in Coats.List do
						expect({ coat.id, coats[coat.id] }).toEqual({ coat.id, true })
					end
				end
			end
		)
		it("holds within its circle and nowhere else", function()
			local list = { { x = 100, z = 50, coat = "frost" } }
			expect(Dyed.over(list, 100, 50 + Dyed.R - 1)).toBe("frost")
			expect(Dyed.over(list, 100, 50 + Dyed.R + 1)).toBeNil()
		end)
	end)
end
