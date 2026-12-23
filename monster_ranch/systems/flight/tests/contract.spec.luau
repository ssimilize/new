-- The contract of Flight, loaded through the real registry: what every action takes and what it refuses.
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

	describe("Flight contract", function()
		it("is accepted by the registry and replicates only its own roots", function()
			expect(contracts.Failed.Flight).toBe(nil)
			expect(contracts.State.Flight).toEqual({ profile = true, session = true, global = true })
			expect((function()
				local count = 0
				for _, action in contracts.Actions do
					count += if action.owner == "Flight" then 1 else 0
				end
				return count
			end)()).toBe(4)
		end)

		it("Report: way, catches, hits and tricks of one leg", function()
			local many = {}
			for i = 1, 101 do
				table.insert(many, i)
				table.insert(many, 0)
				table.insert(many, 0)
			end
			check("Flight.Report", {
				{ id = 5, leg = 1, way = {}, caught = {} },
				{
					id = 5,
					leg = 1,
					way = { 120, -35, 10, 140, -20, 12 },
					caught = { 4, 5, 9 },
					hit = { 7 },
					used = { { slot = 1, t = 131 } },
				},
			}, {
				["half a sample"] = { { id = 5, leg = 1, way = { 120, 0 }, caught = {} }, "t, x, y" },
				["time running back"] = {
					{ id = 5, leg = 1, way = { 140, 0, 0, 120, 0, 0 }, caught = {} },
					"back in time",
				},
				["a place outside the window"] = {
					{ id = 5, leg = 1, way = { 120, 9000, 0 }, caught = {} },
					"outside",
				},
				["more samples than a call holds"] = {
					{ id = 5, leg = 1, way = many, caught = {} },
					"too long",
				},
				["a third leg"] = { { id = 5, leg = 3, way = {}, caught = {} }, "above maximum" },
				["a fourth crew pet"] = {
					{ id = 5, leg = 1, way = {}, caught = {}, used = { { slot = 4, t = 1 } } },
					"above maximum",
				},
				["stars instead of items"] = {
					{ id = 5, leg = 1, way = {}, caught = {}, stars = 1e6 },
					"unexpected field",
				},
			})
		end)

		it("Top: the last piece of the climb and when it ended", function()
			check("Flight.Top", { { id = 5, t = 1350, way = { 1350, 0, 0 }, caught = { 60 } } }, {
				["no end"] = { { id = 5, way = {}, caught = {} }, "expected number" },
				["a height of its own"] = {
					{ id = 5, t = 1350, way = {}, caught = {}, metres = 400000 },
					"unexpected field",
				},
				["an item that is no number"] = {
					{ id = 5, t = 1350, way = {}, caught = { "all" } },
					"expected number",
				},
			})
		end)

		it("Pick: one of nine nests", function()
			check("Flight.Pick", { { id = 5, nest = 1 }, { id = 5, nest = 9, coat = "frost" } }, {
				["a tenth nest"] = { { id = 5, nest = 10 }, "above maximum" },
				["weather nobody knows"] = { { id = 5, nest = 1, coat = "hail" }, "unknown key" },
				["an egg of its own"] = { { id = 5, nest = 1, line = "cometkit" }, "unexpected field" },
			})
		end)

		it("Land: the last piece of the dive, with or without a tap", function()
			check("Flight.Land", {
				{ id = 5, way = {}, caught = {} },
				{ id = 5, way = { 800, 0, 0 }, caught = { 1, 2 }, tap = -90 },
			}, {
				["a Bullseye instead of a tap"] = {
					{ id = 5, way = {}, caught = {}, tap = true },
					"expected number",
				},
				["a tap from another day"] = {
					{ id = 5, way = {}, caught = {}, tap = 5000 },
					"above maximum",
				},
				["no flight"] = { { way = {}, caught = {} }, "expected number" },
			})
		end)
	end)
end
