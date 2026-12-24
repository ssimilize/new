-- Dusk on the real client: the four heads lean back one after another and sit straight again; and a tap in sugar drizzle.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Bounce, Clock = t.Shared("Jelly", "Bounce"), t.Shared("Jelly", "Clock")
	local Place, Lands = t.Shared("Jelly", "Place"), t.Content("Lands")

	describe("Dusk in the lagoon", function()
		it("they yawn clockwise, and are where they were afterwards", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5)
			h:System("Mount"):Put(p, Place.X, 60, Place.Z, "test")
			c:Advance(1)
			local Land, heads = c.kernel:Get("Land"), c.kernel:Get("Jelly")._heads
			local rows = heads:_rows()
			expect(#rows).toBe(4)
			expect(heads.hats[rows[3]] ~= nil).toBe(true) -- the puffer and his cherry
			for _ = 1, 60 do
				if Land:RootOf(rows[1]) and Land:RootOf(rows[3]) then
					break
				end
				c:Advance(0.5)
			end
			local stood = Land:RootOf(rows[1]):GetPivot()
			local wait = (Clock.DUSK - Land:Hour()) % 24 / 24 * Lands.DAY
			h:Advance(wait - 2)
			c:Advance(3.9)
			local up = Land:RootOf(rows[1]):GetPivot()
			expect(up.UpVector:Dot(stood.UpVector) < 0.99).toBe(true)
			expect(heads.wide[2] or 0).toBe(0)
			c:Advance(Clock.NEXT)
			expect(heads.wide[1]).toBe(0)
			expect(heads.wide[2] > 0.5).toBe(true)
			expect((Land:RootOf(rows[1]):GetPivot().Position - stood.Position).Magnitude < 0.01).toBe(true)
			c:Advance(Clock.NEXT * 3)
			for n = 1, 4 do
				expect(heads.wide[n]).toBe(0)
			end
			expect(#c:Problems()).toBe(0)
		end)
		it("a tap in sugar drizzle throws half as high again", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5)
			h:System("Mount"):Put(p, Place.X + 30, 60, Place.Z + 30, "test")
			c:Advance(1)
			local bouncer = c.kernel:Get("Jelly")._bouncer
			h:System("Land"):SetWeather("jelly", "clear", 200)
			c:Advance(20) -- the front runs over the land first
			expect(bouncer.host.sweet()).toBe(false)
			h:System("Land"):SetWeather("jelly", "candy", 200)
			c:Advance(20) -- the front runs over the land first
			expect(bouncer.host.sweet()).toBe(true)
			expect(Bounce.next(10, true, Bounce.JELLY, 0, bouncer.host.sweet())).toBe(18.75)
		end)
	end)
end
