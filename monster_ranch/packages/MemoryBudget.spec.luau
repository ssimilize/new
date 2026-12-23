-- MemoryBudget: reports a breach once and re-arms.
return function(t)
	local MemoryBudget = t.Package("MemoryBudget")

	local describe, it, expect = t.describe, t.it, t.expect

	describe("MemoryBudget", function()
		it("reports each breach once and re-arms when back under budget", function()
			local seen = {}
			local mb = MemoryBudget.new({
				budgets = { totalMb = 600, luauHeapMb = 40, tags = { GraphicsTexture = 120 } },
				onBreach = function(b)
					table.insert(seen, b.key)
				end,
			})
			mb:Check({ totalMb = 500, luauHeapMb = 10, tags = { GraphicsTexture = 50 } })
			expect(#seen).toBe(0)
			mb:Check({ totalMb = 700, luauHeapMb = 10, tags = { GraphicsTexture = 130 } })
			mb:Check({ totalMb = 710, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
			expect(seen).toEqual({ "total", "tag:GraphicsTexture" })
			mb:Check({ totalMb = 590, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
			mb:Check({ totalMb = 650, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
			expect(seen).toEqual({ "total", "tag:GraphicsTexture", "total" })
			local report = mb:Report()
			expect(report.samples).toBe(5)
			expect(report.breaches).toBe(3)
			expect(report.over).toEqual({ total = true, ["tag:GraphicsTexture"] = true })
		end)

		it("samples through an injected sampler and skips missing values", function()
			local mb = MemoryBudget.new({
				budgets = { luauHeapMb = 1, tags = { Instances = 5 } },
				sampler = function()
					return { luauHeapMb = 2, tags = {} }
				end,
				onBreach = function() end,
			})
			local breaches = mb:SampleNow()
			expect(#breaches).toBe(1)
			expect(breaches[1].key).toBe("luauHeap")
		end)
	end)
end
