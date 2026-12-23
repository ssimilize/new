-- The contract of Seesaw, loaded through the real registry: what every action takes and what it refuses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local replicated = t.Loader.game:GetService("ReplicatedStorage")
	local contracts = t.Package("Contracts").fromFolder(replicated.Systems, replicated.Content)

	-- One good payload, then bad ones with a word of the reason each must give.
	local function check(action: string, good: { any }, bad: { [string]: { any } })
		local def = contracts.Actions[action]
		expect(def ~= nil).toBe(true)
		for _, payload in good do
			local ok, err = def.args(payload)
			expect(err).toBe(nil)
			expect(ok).toBe(true)
		end
		local count = 0
		for name, row in bad do
			count += 1
			local ok, err = def.args(row[1])
			expect(name .. (if ok then " was accepted" else " refused")).toBe(name .. " refused")
			expect(err).toContain(row[2])
		end
		expect(count >= 3).toBe(true)
	end

	describe("Seesaw contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Seesaw).toBe(nil)
			expect(contracts.State.Seesaw).toEqual({ profile = true, session = true, global = false })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Seesaw" then 1 else 0
				end
				return count
			end)()).toBe(3)
		end)

		it("Jump: only the number of the flight", function()
			check("Seesaw.Jump", { { id = 1 } }, {
				["no number"] = { {}, "expected number" },
				["a height of its own"] = { { id = 1, metres = 400000 }, "unexpected field" },
				["a broken number"] = { { id = 0 / 0 }, "expected number" },
			})
		end)

		it("Taps: whole milliseconds, one for each jumper", function()
			check("Seesaw.Taps", { { id = 3, taps = { 12, -70, 999 } } }, {
				["no landing"] = { { id = 3, taps = {} }, "too short" },
				["nine landings"] = { { id = 3, taps = table.create(9, 0) }, "too long" },
				["grades instead of taps"] = { { id = 3, taps = { "perfect" } }, "expected number" },
				["a grade beside it"] = { { id = 3, taps = { 0 }, beat = 1.15 }, "unexpected field" },
				["half a millisecond"] = { { id = 3, taps = { 0.5 } }, "expected integer" },
			})
		end)

		it("Buy: a place or a seat and which one", function()
			check("Seesaw.Buy", { { what = "place", n = 2 }, { what = "seat", n = 3 } }, {
				["something else"] = { { what = "star", n = 2 }, "unexpected value" },
				["the place everybody has"] = { { what = "place", n = 1 }, "below minimum" },
				["a seventh place"] = { { what = "place", n = 7 }, "above maximum" },
				["a price of its own"] = { { what = "place", n = 2, price = 0 }, "unexpected field" },
			})
		end)
	end)
end
