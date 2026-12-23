-- Providers: sums, products and lists of what other systems add; a broken one never counts.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Providers = t.Package("Providers")

	describe("Providers", function()
		it("is neutral with nobody registered", function()
			local p = Providers.new("Test")
			expect(p:Sum(1)).toBe(0)
			expect(p:Product(1)).toBe(1)
			expect(p:List(1)).toEqual({})
		end)

		it("asks everybody with the arguments, in the order of registering", function()
			local p = Providers.new("Test")
			p:Register("A", function(n)
				return n * 2
			end)
			local remove = p:Register("B", function(n)
				return n * 5
			end)
			expect(p:Sum(1)).toBe(7)
			expect(p:Product(1)).toBe(10)
			expect(p:List(1)).toEqual({ 2, 5 })
			remove()
			remove()
			expect(p:List(1)).toEqual({ 2 })
		end)

		it("reports a failing provider once and counts it as neutral", function()
			local p = Providers.new("Test")
			p:Register("Broken", function()
				error("boom")
			end)
			p:Register("NaN", function()
				return 0 / 0
			end)
			p:Register("Good", function()
				return 3
			end)
			expect(p:Sum()).toBe(3)
			expect(p:Product()).toBe(3)
			expect(p:Sum()).toBe(3)
			expect(#t.warnings).toBe(2)
			expect(t.warnings[1]).toContain("Test: provider Broken failed")
		end)

		it("refuses the same name twice", function()
			local p = Providers.new("Test")
			local function fn() end
			p:Register("A", fn)
			expect(function()
				p:Register("A", fn)
			end).toThrow("registered twice")
		end)
	end)
end
