-- TableUtil: paths, and bringing an old save up to its defaults.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TableUtil = t.Package("TableUtil")

	describe("TableUtil", function()
		it("reads and writes by path", function()
			local root = {}
			TableUtil.setPath(root, TableUtil.splitPath("a.b.c"), 5)
			expect(root).toEqual({ a = { b = { c = 5 } } })
			expect(TableUtil.getPath(root, { "a", "b", "c" })).toBe(5)
			expect(TableUtil.getPath(root, { "a", "x", "c" })).toBeNil()
			expect(TableUtil.joinPath({ "a", "b", 3 })).toBe("a.b.3")
			expect(TableUtil.splitPath("a.b.3")).toEqual({ "a", "b", 3 })
		end)
		it("adds missing defaults and keeps what is there", function()
			local section = { coins = 5, settings = { music = false } }
			local defaults = { coins = 0, gems = 1, settings = { music = true, sfx = true } }
			TableUtil.reconcile(section, defaults)
			expect(section).toEqual({ coins = 5, gems = 1, settings = { music = false, sfx = true } })
		end)
		it("copies deeply", function()
			local a = { list = { { n = 1 } } }
			local b = TableUtil.deepCopy(a)
			b.list[1].n = 2
			expect(a.list[1].n).toBe(1)
		end)
	end)
end
