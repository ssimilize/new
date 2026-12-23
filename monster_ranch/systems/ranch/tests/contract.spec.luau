-- The contract of Ranch, loaded through the real registry: what every action takes and what it refuses.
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

	describe("Ranch contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Ranch).toBe(nil)
			expect(contracts.State.Ranch).toEqual({ profile = true, session = true, global = true })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Ranch" then 1 else 0
				end
				return count
			end)()).toBe(3)
		end)

		it("Collect: takes nothing, so nobody can name a sum", function()
			check("Ranch.Collect", { {} }, {
				["a sum"] = { { stars = 1e9 }, "no payload" },
				["hours away"] = { { hours = 8 }, "no payload" },
				["a number"] = { 5, "no payload" },
			})
		end)

		it("Mama: only the number of the flight", function()
			check("Ranch.Mama", { { id = 2 } }, {
				["nothing"] = { {}, "expected number" },
				["a day of its own"] = { { id = 2, day = 20000 }, "unexpected field" },
				["flight zero"] = { { id = 0 }, "below minimum" },
			})
		end)

		it("Pat: one known pet", function()
			check("Ranch.Pat", { { line = "staticat" } }, {
				["Big Mama"] = { { line = "bigmama" }, "unknown key" },
				["many strokes at once"] = { { line = "staticat", times = 50 }, "unexpected field" },
				["nobody"] = { {}, "unknown key" },
			})
		end)
	end)
end
