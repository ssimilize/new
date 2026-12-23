-- The server hands out things by name to the one who asks, and takes them back. The kit behind it: core/tests/Kit.spec
-- and core/tests/KitWorlds.spec.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function world()
		local h = t.TestKernel.new({ systems = { "things" } })
		local log = {}
		h.kernel._systems.Things.module.Kit = {
			Give = function(player, names)
				table.insert(log, { "give", player, table.concat(names, " ") })
				return { "shrine/gate" }, true
			end,
			Take = function(player, names)
				table.insert(log, { "take", player, table.concat(names, " ") })
			end,
		}
		return h, log
	end

	describe("Things", function()
		it("takes back first, then gives, to the one who asked", function()
			local h, log = world()
			local _, b = h:Join(), h:Join()
			local answer =
				h:Call(b, "Things.Get", { names = { "toon/tree", "shrine/gate" }, back = { "toon/tree" } })
			expect(answer.never).toEqual({ "shrine/gate" })
			expect(answer.done).toBe(true)
			expect(#log).toBe(2)
			expect(log[1][1]).toBe("take")
			expect(log[2][1]).toBe("give")
			expect(log[1][2] == b and log[2][2] == b).toBe(true)
			expect(log[2][3]).toBe("toon/tree shrine/gate")
		end)

		it("refuses what is no question, and too many of them", function()
			local h, log = world()
			local p = h:Join()
			local many = table.create(65, "toon/tree")
			for _, args in
				{
					{ names = many, back = {} },
					{ names = { "toon/tree" } },
					{ names = { 7 }, back = {} },
					{ names = { string.rep("x", 65) }, back = {} },
					{ names = { "" }, back = {} },
				}
			do
				h:Advance(1)
				expect(h:Reject(p, "Things.Get", args)).toBe("BadRequest")
			end
			expect(#log).toBe(0)
			h:Advance(5)
			for _ = 1, 30 do
				h:Call(p, "Things.Get", { names = {}, back = {} })
			end
			expect(h:Reject(p, "Things.Get", { names = {}, back = {} })).toBe("TooFast")
		end)

		it("without an engine the kit has nothing, and says so", function()
			local h = t.TestKernel.new({ systems = { "things" } })
			local answer = h:Call(h:Join(), "Things.Get", { names = { "toon/tree" }, back = { "toon/tree" } })
			expect(answer.never).toEqual({ "toon/tree" })
		end)
	end)
end
