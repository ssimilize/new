--!strict
local spec = require("@lib/spec")
local MemoryBudget = require("./MemoryBudget")

local describe, it, expect = spec.describe, spec.it, spec.expect

describe("MemoryBudget", function()
	it("reports each breach once and re-arms when back under budget", function()
		local seen = {}
		local mb = MemoryBudget.new({
			budgets = { totalMb = 600, luauHeapMb = 40, tags = { GraphicsTexture = 120 } },
			onBreach = function(b)
				table.insert(seen, b.key)
			end,
		})
		mb:check({ totalMb = 500, luauHeapMb = 10, tags = { GraphicsTexture = 50 } })
		expect(#seen).toBe(0)
		mb:check({ totalMb = 700, luauHeapMb = 10, tags = { GraphicsTexture = 130 } })
		mb:check({ totalMb = 710, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
		expect(seen).toEqual({ "total", "tag:GraphicsTexture" })
		mb:check({ totalMb = 590, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
		mb:check({ totalMb = 650, luauHeapMb = 10, tags = { GraphicsTexture = 140 } })
		expect(seen).toEqual({ "total", "tag:GraphicsTexture", "total" })
		local report = mb:report()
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
		local breaches = mb:sampleNow()
		expect(#breaches).toBe(1)
		expect(breaches[1].key).toBe("luauHeap")
	end)
end)
