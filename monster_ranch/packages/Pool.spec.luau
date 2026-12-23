-- Pool: reuses, never passes its cap, frees on destroy.
return function(t)
	local Pool = t.Package("Pool")

	local describe, it, expect = t.describe, t.it, t.expect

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
			local a, b, c = pool:Acquire(), pool:Acquire(), pool:Acquire()
			expect(made).toBe(3)
			expect(pool:Acquire()).toBeNil()
			assert(a and b and c, "acquire returned nil");
			(a :: any).used = true
			pool:Release(a)
			expect(pool:Acquire()).toBe(a)
			expect((a :: any).used).toBe(false)
			expect(pool:Stats()).toEqual({ idle = 0, inUse = 3, max = 3 })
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
			local a = pool:Acquire()
			local b = pool:Acquire()
			assert(a and b, "acquire returned nil")
			pool:Release(a)
			pool:Release(a)
			expect(pool:Stats().idle).toBe(1)
			pool:Destroy()
			expect(freed).toBe(1)
			pool:Release(b) -- released after destroy: freed, not kept
			expect(freed).toBe(2)
		end)
	end)
end
