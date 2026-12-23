-- The contract of Eggs, loaded through the real registry: what every action takes and what it refuses.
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

	describe("Eggs contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Eggs).toBe(nil)
			expect(contracts.State.Eggs).toEqual({ profile = true, session = false, global = false })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Eggs" then 1 else 0
				end
				return count
			end)()).toBe(1)
		end)

		it("Open: takes nothing, so nobody can ask for a line", function()
			check("Eggs.Open", { {} }, {
				["a line of its own"] = { { line = "cometkit" }, "no payload" },
				["a list"] = { { 1 }, "no payload" },
				["a word"] = { "legendary", "no payload" },
			})
			expect((contracts.Actions["Eggs.Open"].args(nil))).toBe(true)
		end)
	end)
end
