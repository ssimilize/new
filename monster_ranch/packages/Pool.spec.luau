--!strict
local spec = require("@lib/spec")
local Pool = require("./Pool")

local describe, it, expect = spec.describe, spec.it, spec.expect

describe("Pool", function()
	it("prewarms, reuses released objects and never passes the hard cap", function()
		local made = 0
		local pool = Pool.new({
			create = function()
				made += 1
				return { id = made, used = false }
			end,
			reset = function(o)
				o.used = false
			end,
			max = 3,
			prewarm = 2,
		})
		expect(made).toBe(2)
		local a, b, c = pool:acquire(), pool:acquire(), pool:acquire()
		expect(made).toBe(3)
		expect(pool:acquire()).toBeNil()
		assert(a and b and c, "acquire returned nil");
		(a :: any).used = true
		pool:release(a)
		expect(pool:acquire()).toBe(a)
		expect((a :: any).used).toBe(false)
		expect(pool:stats()).toEqual({ idle = 0, inUse = 3, max = 3 })
	end)

	it("ignores double release and frees objects on destroy", function()
		local freed = 0
		local pool = Pool.new({
			create = function()
				return {}
			end,
			free = function()
				freed += 1
			end,
			max = 2,
		})
		local a = pool:acquire()
		local b = pool:acquire()
		assert(a and b, "acquire returned nil")
		pool:release(a)
		pool:release(a)
		expect(pool:stats().idle).toBe(1)
		pool:destroy()
		expect(freed).toBe(1)
		pool:release(b) -- released after destroy: freed, not kept
		expect(freed).toBe(2)
	end)
end)
