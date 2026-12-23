-- Contracts: prefixes, and a clear sentence for every mistake.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Contracts = t.Package("Contracts")

	local function refused(def, sentence: string)
		local contracts = Contracts.new()
		expect(function()
			contracts:Add(
				"Test",
				if type(def) == "table"
					then function()
						return def
					end
					else def
			)
		end).toThrow(sentence)
		expect(contracts.State.Test).toBeNil() -- nothing of a refused contract stays
		expect(next(contracts.Actions)).toBeNil()
	end

	local function any()
		return true
	end

	describe("Contracts", function()
		it("adds the prefix and keeps the owner", function()
			local contracts = Contracts.new({ Worlds = { size = 4 } })
			contracts:Add("Seesaw", function(T, Content)
				return {
					Actions = { Launch = { args = T.integer(0, Content.Worlds.size), rate = 2 } },
					Events = { "Landed" },
					Topics = { "Landed" },
					Cues = { "Started" },
					State = { profile = true },
				}
			end)
			expect(contracts.Actions["Seesaw.Launch"].rate).toBe(2)
			expect(contracts.Actions["Seesaw.Launch"].owner).toBe("Seesaw")
			expect((contracts.Actions["Seesaw.Launch"].args(5))).toBe(false)
			expect(contracts.Events["Seesaw.Landed"]).toBe("Seesaw")
			expect(contracts.Topics["Seesaw.Landed"]).toBe("Seesaw")
			expect(contracts.Cues["Seesaw.Started"]).toBe("Seesaw")
			expect(contracts:Replicates("Seesaw", "profile")).toBe(true)
			expect(contracts:Replicates("Seesaw", "global")).toBe(false)
			expect(contracts:Replicates("Nobody", "profile")).toBe(false)
		end)

		it("has the kernel's own names built in", function()
			local contracts = Contracts.new()
			expect(contracts.Events["Kernel.Notify"]).toBe("Kernel")
			expect(contracts.Topics["Kernel.PlayerReady"]).toBe("Kernel")
			expect(contracts.Topics["Kernel.PlayerLeaving"]).toBe("Kernel")
			expect(function()
				contracts:Add("Kernel", function()
					return {}
				end)
			end).toThrow("engine's own name")
		end)

		it("refuses every mistake with a clear sentence", function()
			refused(
				{ Actions = { launch = { args = any, rate = 1 } } },
				'the action name "launch" must be PascalCase'
			)
			refused({ Events = { "has_landed" } }, 'the event name "has_landed" must be PascalCase')
			refused({ Actions = { Launch = { rate = 1 } } }, "the action Launch has no validator")
			refused({ Actions = { Launch = { args = any } } }, "needs a rate above 0")
			for _, rate in { 0, -1, 0 / 0, math.huge, 1000, "2" } do
				refused({ Actions = { Launch = { args = any, rate = rate } } }, "needs a rate above 0")
			end
			refused({ Topics = { "Landed", "Landed" } }, "the topic Landed is declared twice")
			refused({ Event = { "Landed" } }, 'unknown key "Event" in the contract')
			refused({ Actions = { Launch = { args = any, rate = 1, rat = 2 } } }, 'unknown key "rat"')
			refused({ State = { profil = true } }, 'unknown key "profil" in State')
			refused({ State = { profile = "yes" } }, "State.profile must be true or false")
			refused({ Cues = { Started = true } }, "Cues must be a plain list of names")
			refused({ Actions = "none" }, "Actions must be a table")
			refused("nothing", "must return function(T, Content)")
			refused(function()
				return nil
			end, "must return a table")
		end)

		it("refuses a second contract for the same system and a bad system name", function()
			local contracts = Contracts.new()
			local function empty()
				return {}
			end
			contracts:Add("Test", empty)
			expect(function()
				contracts:Add("Test", empty)
			end).toThrow("added twice")
			expect(function()
				contracts:Add("great_launch", empty)
			end).toThrow("must be PascalCase")
		end)

		it("resolves names, and warns once or fails when one is undeclared", function()
			local contracts = Contracts.new()
			contracts:Add("Seesaw", function()
				return { Topics = { "Landed" } }
			end)
			expect(contracts:Name("Topics", "Seesaw", "Landed")).toBe("Seesaw.Landed")
			expect(contracts:Name("Topics", "Pets", "Seesaw.Landed")).toBe("Seesaw.Landed")
			expect(function()
				contracts:Name("Topics", "Pets", "Seesaw.Landed", true)
			end).toThrow("belongs to Seesaw")
			expect(contracts:Name("Topics", "Seesaw", "Landedd")).toBeNil()
			expect(contracts:Name("Topics", "Seesaw", "Landedd")).toBeNil()
			expect(#t.warnings).toBe(1)
			contracts.Strict = true
			expect(function()
				contracts:Name("Topics", "Seesaw", "Landedd")
			end).toThrow("the topic Seesaw.Landedd is not declared")
		end)
	end)
end
