-- The contract of Opening, loaded through the real registry.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local replicated = t.Loader.game:GetService("ReplicatedStorage")
	local contracts = t.Package("Contracts").fromFolder(replicated.Systems, replicated.Content)

	local function refuses(action: string, payload: any, why: string)
		local ok, err = contracts.Actions[action].args(payload)
		expect(ok).toBe(false)
		expect(err).toContain(why)
	end

	describe("Opening contract", function()
		it("is accepted by the registry", function()
			expect(contracts.Failed.Opening).toBe(nil)
			expect(contracts.Actions["Opening.Throw"].args({ id = 4 })).toBe(true)
			expect(contracts.Actions["Opening.Seen"].args({ step = "teen" })).toBe(true)
		end)

		it("takes no wishes of its own", function()
			refuses("Opening.Throw", { id = 4, pay = 1e9 }, "unexpected field")
			refuses("Opening.Throw", {}, "expected number")
			refuses("Opening.Seen", { step = "moon" }, "unexpected value")
		end)
	end)
end
