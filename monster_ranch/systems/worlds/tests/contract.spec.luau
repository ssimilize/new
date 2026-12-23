-- The contract of Worlds, loaded through the real registry: what every action takes and what it refuses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local replicated = t.Loader.game:GetService("ReplicatedStorage")
	local contracts = t.Package("Contracts").fromFolder(replicated.Systems, replicated.Content)

	describe("Worlds contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Worlds).toBe(nil)
			expect(contracts.State.Worlds).toEqual({ profile = true, session = false, global = false })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Worlds" then 1 else 0
				end
				return count
			end)()).toBe(0)
		end)

		it("tells others what opened, and nobody can ask for it", function()
			for _, topic in { "Opened", "Record", "PageDone", "Medal" } do
				expect(contracts.Topics["Worlds." .. topic]).toBe("Worlds")
			end
			for _, event in { "PageDone", "Medal" } do
				expect(contracts.Events["Worlds." .. event]).toBe("Worlds")
			end
			expect(contracts.Cues["Worlds.Entered"]).toBe("Worlds")
			for name in contracts.Actions do
				expect(string.sub(name, 1, 7) == "Worlds.").toBe(false)
			end
		end)
	end)
end
