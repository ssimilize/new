-- The contract of Decor, loaded through the real registry: what every action takes and what it refuses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local replicated = t.Loader.game:GetService("ReplicatedStorage")
	local contracts = t.Package("Contracts").fromFolder(replicated.Systems, replicated.Content)

	-- One good payload, then bad ones with a word of the reason each must give.
	local function check(action: string, good: any, bad: { [string]: { any } })
		local def = contracts.Actions[action]
		expect(def ~= nil).toBe(true)
		local fine, why = def.args(good)
		expect(why).toBe(nil)
		expect(fine).toBe(true)
		for name, row in bad do
			local ok, err = def.args(row[1])
			expect(name .. (if ok then " was accepted" else " refused")).toBe(name .. " refused")
			expect(err).toContain(row[2])
		end
	end

	describe("Decor contract", function()
		it("is accepted by the registry and replicates only its save", function()
			expect(contracts.Failed.Decor).toBe(nil)
			expect(contracts.State.Decor).toEqual({ profile = true, session = false, global = false })
		end)

		it("Buy: a known piece, and never a price", function()
			check("Decor.Buy", { id = "toon_box", have = 0 }, {
				["a price"] = { { id = "toon_box", have = 0, hearts = 0 }, "unexpected field" },
				["many at once"] = { { id = "toon_box", have = 0, count = 9 }, "unexpected field" },
				["an unknown piece"] = { { id = "toon_palace", have = 0 }, "unknown key" },
				["fewer than none"] = { { id = "toon_box", have = -1 }, "below minimum" },
			})
		end)

		it("Place and Move: cells of the grass, eighths of a circle", function()
			check("Decor.Place", { id = "toon_box", x = -28, z = 28, turn = 7 }, {
				["off the ranch"] = { { id = "toon_box", x = 29, z = 0, turn = 0 }, "above maximum" },
				["between two cells"] = { { id = "toon_box", x = 0.5, z = 0, turn = 0 }, "integer" },
				["half a turn too much"] = { { id = "toon_box", x = 0, z = 0, turn = 8 }, "above maximum" },
				["a size"] = { { id = "toon_box", x = 0, z = 0, turn = 0, scale = 9 }, "unexpected field" },
			})
			check("Decor.Move", { slot = "s40", x = 0, z = 0, turn = 0 }, {
				["another piece"] = {
					{ slot = "s1", id = "moon_ufo", x = 0, z = 0, turn = 0 },
					"unexpected field",
				},
				["a long slot"] = { { slot = "s1000000", x = 0, z = 0, turn = 0 }, "long" },
				["no turn"] = { { slot = "s1", x = 0, z = 0 }, "expected number" },
			})
		end)

		it("Away and Treat: one slot, one bite", function()
			check("Decor.Away", { slot = "s1" }, {
				["everybody's"] = { { slot = "s1", player = 5 }, "unexpected field" },
				["a number"] = { { slot = 1 }, "expected string" },
			})
			check("Decor.Treat", { line = "staticat", food = "apple" }, {
				["hearts for it"] = { { line = "staticat", food = "apple", hearts = 99 }, "unexpected field" },
				["a stone"] = { { line = "staticat", food = "stone" }, "unknown key" },
			})
		end)
	end)
end
