return function(t)
	local it, expect = t.it, t.expect

	it("holds what fits, gives only what is there, and keeps it", function()
		local h = t.TestKernel.new({ systems = { "bag" } })
		local Bag, p = h:System("Bag"), h:Join()
		expect(Bag:Add(p, "star", "all", 500, "hill")).toBe(500)
		expect(Bag:Add(p, "thing", "toon/cottage", 9, "pocket")).toBe(9)
		expect(Bag:Add(p, "thing", "toon/mill", 9, "pocket")).toBe(3)
		expect(h:LastEvent(p, "Bag.Got").payload.n).toBe(3)
		Bag:RegisterRoom("Home", function(_, kind)
			return if kind == "thing" then 48 else 0
		end)
		expect(Bag:Room(p, "thing")).toBe(48)
		expect(Bag:Take(p, "star", "all", 501, "dye")).toBe(false)
		expect(Bag:Take(p, "star", "all", 500, "dye")).toBe(true)
		local c = t.ClientHarness.new(h, p)
		c:Advance(0.2)
		expect(c.kernel:Get("Bag"):Count("thing")).toBe(12)
		expect(c.kernel:Get("Bag"):Count("thing", "toon/mill")).toBe(3)
		expect(c.kernel:Get("Bag"):Count("star")).toBe(0)
		expect(c:Problems()).toEqual({})
		p = h:Rejoin(p, 100)
		expect(Bag:Count(p, "thing", "toon/cottage")).toBe(9)
	end)

	it("sends what is too much of treats to the hem, and leaves a thing to who gives it", function()
		local sewn = {}
		local h = t.TestKernel.new({
			systems = { "bag" },
			stubs = {
				Land = {
					Stitch = function(_, _, n, why)
						table.insert(sewn, why .. n)
					end,
				},
			},
		})
		local Bag, p = h:System("Bag"), h:Join()
		expect(Bag:Add(p, "treat", "berry", 32, "work")).toBe(30)
		expect(Bag:Add(p, "thing", "toon/cottage", 20, "pocket")).toBe(12)
		expect(sewn).toEqual({ "work2" })
	end)
end
