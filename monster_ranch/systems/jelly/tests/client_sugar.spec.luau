-- Sugar for the ants on the real client: it is there, a kitten rolls a crumb to the road, and it is cleared away.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Place, Rules = t.Shared("Jelly", "Place"), t.Shared("Jelly", "Sugar")
	local FRAME = 1 / 60

	describe("Sugar on the screen", function()
		it(
			"a kitten that walks into a crumb rolls it, the ants take it, and all is gone when she is",
			function()
				local h =
					t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
				local p = h:Join()
				local c = t.ClientHarness.new(
					h,
					p,
					{ clients = { "big", "land", "friends", "mount", "hud", "jelly" } }
				)
				c:Advance(0.5)
				local Mount, sugar = c.kernel:Get("Mount"), c.kernel:Get("Jelly")._sugar
				local x, z = Place.X + Rules.X, Place.Z + Rules.Z
				h:System("Mount"):Put(p, x, h:System("Land"):Height(x, z + 18) + 1, z + 18, "test")
				c:Advance(0.5, FRAME)
				expect(Mount:Size()).toBe(0)
				expect(sugar.run ~= nil).toBe(true)
				expect({ #sugar.crumbs, #sugar.ants }).toEqual({ 5, Rules.ANTS })
				-- She stands on the far side of the first one and it gets a push: as with a run.
				local one = sugar.run.crumbs[1]
				one.vz = -11
				c:Advance(3, FRAME)
				expect(one.since ~= nil).toBe(true)
				c:Advance(12, FRAME)
				expect(one.home).toBe(1)
				-- where she stands no crumb can stay
				local two = sugar.run.crumbs[3]
				h:System("Mount")
					:Put(
						p,
						x + two.x,
						h:System("Land"):Height(x + two.x, z + two.z) + 1,
						z + two.z + 1,
						"test"
					)
				c:Advance(0.5, FRAME)
				expect(
					(two.x - (Mount:Place().Position.X - x)) ^ 2 + (two.z - (Mount:Place().Position.Z - z)) ^ 2
						> 8
				).toBe(true)
				h:System("Mount"):Put(p, 0, 30, 900, "test")
				c:Advance(0.5, FRAME)
				expect(sugar.run).toBe(nil)
				expect(#c:Problems()).toBe(0)
			end
		)
	end)
end
