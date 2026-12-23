-- T: what a cheater sends is refused.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local T = t.Package("T")

	describe("T", function()
		it("refuses numbers that are not finite, whole or in range", function()
			local amount = T.integer(1, 10)
			expect((amount(3))).toBe(true)
			for _, bad in { 0, 11, 2.5, 0 / 0, math.huge, -math.huge, "3", {}, false } do
				expect((amount(bad))).toBe(false)
			end
			expect((amount(nil))).toBe(false)
		end)
		it("refuses missing, wrong and extra fields", function()
			local schema = T.struct({ id = T.id, note = T.optional(T.string(5)) })
			expect((schema({ id = "m12" }))).toBe(true)
			expect((schema({ id = "m12", note = "hi" }))).toBe(true)
			for _, bad in
				{ {}, { id = "" }, { id = "a b" }, { id = "a", note = "too long" }, { id = "a", x = 1 }, 5 }
			do
				expect((schema(bad))).toBe(false)
			end
		end)
		it("refuses lists with holes, foreign keys and too many items", function()
			local list = T.array(T.integer(), 3)
			local mixed: any = { 1 }
			mixed.x = 2
			expect((list({ 1, 2, 3 }))).toBe(true)
			for _, bad in { { 1, 2, 3, 4 }, { 1, nil, 3 }, mixed, { "1" } } do
				expect((list(bad))).toBe(false)
			end
		end)
		it("accepts nothing, or an empty table, as no payload", function()
			expect((T.none(nil))).toBe(true)
			expect((T.none({}))).toBe(true)
			expect((T.none({ 1 }))).toBe(false)
		end)
	end)
end
