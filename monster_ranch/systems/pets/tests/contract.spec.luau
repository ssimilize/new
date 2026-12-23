-- The contract of Pets, loaded through the real registry: what every action takes and what it refuses.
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

	describe("Pets contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Pets).toBe(nil)
			expect(contracts.State.Pets).toEqual({ profile = true, session = false, global = false })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Pets" then 1 else 0
				end
				return count
			end)()).toBe(5)
		end)

		it("Feed: one known pet and a whole number of stars", function()
			check("Pets.Feed", { { line = "staticat", stars = 30 }, { line = "dawnling", stars = 1e200 } }, {
				["a pet nobody knows"] = { { line = "dragon", stars = 30 }, "unknown key" },
				["stars back into the jar"] = { { line = "staticat", stars = -30 }, "below minimum" },
				["endless stars"] = { { line = "staticat", stars = math.huge }, "expected number" },
				["half a star"] = { { line = "staticat", stars = 0.5 }, "below minimum" },
				["a price of its own"] = { { line = "staticat", stars = 30, kg = 9000 }, "unexpected field" },
			})
		end)

		it("Swap: two known pets", function()
			check("Pets.Swap", { { a = "staticat", b = "budling" } }, {
				["one pet alone"] = { { a = "staticat" }, "b: unknown key" },
				["a number"] = { { a = "staticat", b = 2 }, "unknown key" },
				["no payload"] = { nil, "expected table" },
			})
		end)

		it("Team: 1 to 6 jump, 0 to 3 fly along", function()
			check("Pets.Team", {
				{ jump = { "staticat" }, fly = {} },
				{
					jump = { "staticat", "budling", "inklet", "cometkit", "bubblin", "jellow" },
					fly = { "pebblet", "mudpuff", "castlet" },
				},
			}, {
				["nobody jumps"] = { { jump = {}, fly = {} }, "too short" },
				["four fly"] = {
					{ jump = { "staticat" }, fly = { "budling", "inklet", "cometkit", "bubblin" } },
					"too long",
				},
				["a hole in the list"] = {
					{ jump = { [1] = "staticat", [3] = "budling" }, fly = {} },
					"array",
				},
				["an unknown jumper"] = { { jump = { "bigmama" }, fly = {} }, "unknown key" },
			})
		end)

		it("Name: at most 24 bytes", function()
			check("Pets.Name", { { line = "staticat", name = "Mia" }, { line = "staticat", name = "" } }, {
				["a novel"] = { { line = "staticat", name = string.rep("a", 25) }, "too long" },
				["a number"] = { { line = "staticat", name = 5 }, "expected string" },
				["nobody named"] = { { name = "Mia" }, "line: unknown key" },
			})
		end)

		it("Dress: a coat, a gift, or both", function()
			check("Pets.Dress", {
				{ line = "staticat", coat = "thunder" },
				{ line = "staticat", coat = "none", gift = 0 },
				{ line = "staticat", gift = 4 },
			}, {
				["a coat that does not exist"] = { { line = "staticat", coat = "mink" }, "unknown key" },
				["a fifth gift"] = { { line = "staticat", gift = 5 }, "above maximum" },
				["somebody else's pet"] = { { line = "staticat", owner = 7 }, "unexpected field" },
			})
		end)
	end)
end
