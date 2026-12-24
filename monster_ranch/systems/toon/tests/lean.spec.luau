-- A house leans on the dog of Toon Meadows, and he rolls away from her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Toon", "Config")

	-- A place outside of him, west, from which she can push.
	local function beside(Dog)
		for far = Dog.RADIUS + 90, Dog.RADIUS, -2 do
			if Dog.lying(Dog.X - far + Config.LEAN.reach, Dog.Z, true) then
				return Dog.X - far, Dog.Z
			end
		end
		error("no dog in the west")
	end

	describe("Who leans on the dog", function()
		it(
			"lifts that side of him softly, leaves the other on the ground, and he comes down again",
			function()
				local Dog, Ground = t.Shared("Land", "Dog"), t.Shared("Land", "Ground")
				t.Shared("Land", "Things")
				local R = Dog.ROLL
				local x, _, z = Dog.skin(0.5, 0.5)
				local far = math.sqrt((x - Dog.X) ^ 2 + (z - Dog.Z) ^ 2)
				local lies = Ground.Height(x, z)
				Dog.Leant = { at = 1000, x = (x - Dog.X) / far, z = (z - Dog.Z) / far }
				local ok, why = pcall(function()
					local last, high = 0, 0
					for s = -1, R.up + R.long + R.down + 1, 0.05 do
						Dog.set(1000 + s)
						local now = Dog.rolled(1000 + s)
						expect(math.abs(now - last) < 0.12).toBe(true)
						last, high = now, math.max(high, now)
						expect(Dog.At.lift >= 0).toBe(true)
					end
					expect(last).toBe(0)
					expect(high >= 1 and high <= 1.1).toBe(true)

					Dog.set(1000 + R.up + 3)
					expect(Dog.At.leant).toBe(true)
					expect(Dog.sinks(1000 + R.up + 3)).toBe(false)
					local _, belly = Dog.top(x, z)
					expect(belly - Ground.Floor(x, z) > 26 + 5).toBe(true) -- a house has room
					expect(Ground.Height(x, z, Ground.Floor(x, z) + 6)).toBe(Ground.Floor(x, z)) -- under him
					expect(Ground.Height(x, z, lies + R.high) > lies + 30).toBe(true) -- on his back
					local _, other = Dog.top(2 * Dog.X - x, 2 * Dog.Z - z)
					expect(other == nil or math.abs(other) < 12).toBe(true)
					expect(Dog.sinks(1000 + R.up + R.long + 0.5)).toBe(true)
				end)
				Dog.Leant = nil
				Dog.set(5000)
				assert(ok, why)
				expect(Dog.At.lift == 0 and Dog.At.side == 0 and Dog.At.tilt == 0 and not Dog.At.leant).toBe(
					true
				)
				expect(Ground.Height(x, z)).toBe(lies)
			end
		)

		it("asks the server: only a house, only beside him, not twice, and stars once a day", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "toon" } })
			local p = h:Join()
			local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				Big:Grant(p, land)
			end
			local Dog, L = t.Shared("Land", "Dog"), Config.LEAN
			local x, z = beside(Dog)
			local function lean(size, px, pz)
				Big:SetSize(p, Mount:Lead(p), size)
				Mount:Put(p, px, Land:Height(px, pz), pz, "test")
				h:Advance(2)
				return (h:Call(p, "Toon.Lean", {})).ok
			end
			expect(lean(0, x, z)).toBe(false)
			expect(lean(2, x - 200, z)).toBe(false)
			expect(lean(2, Dog.X, Dog.Z)).toBe(false)
			expect(lean(2, x, z)).toBe(true)
			expect(lean(2, x, z)).toBe(false)
			local function stars()
				return h:System("Bag"):Count(p, "star")
			end
			local before = stars()
			local function in_()
				Big:SetSize(p, Mount:Lead(p), 0)
				Mount:Put(p, x + L.reach + 24, Land:Floor(x + L.reach + 24, z), z, "test")
				h:Advance(1)
			end
			in_()
			expect(stars() - before).toBe(L.stars)
			h:Advance(L.rests)
			expect(Dog.At.lift).toBe(0)
			expect(lean(2, x, z)).toBe(true)
			in_()
			expect(stars() - before).toBe(L.stars)
			h:Advance(L.rests)
		end)

		it("is felt on the phone: she pushes, he gives in, and nobody is left under him", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "toon" } })
			local p = h:Join()
			local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				Big:Grant(p, land)
			end
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "toon" }, ground = false }
			)
			c:Advance(1)
			local Dog = t.Shared("Land", "Dog")
			local x, z = beside(Dog)
			local Toon, Me = c.kernel:Get("Toon"), c.kernel:Get("Mount")
			expect((Big:SetSize(p, Mount:Lead(p), 2))).toBe(true)
			Mount:Put(p, x, Land:Height(x, z), z, "test")
			c:Advance(1)
			local push = 0
			Toon._lean.stick = function()
				return push, 0
			end
			c:Advance(1.5)
			expect(Dog.At.leant).toBe(false)
			push = 1
			c:Advance(1.2)
			push = 0
			c:Advance(1.6)
			expect(Dog.At.leant and Dog.At.lift > 20).toBe(true)
			local dx = Dog.X - Dog.RADIUS
			Mount:Put(p, dx, Land:Floor(dx, z), z, "test")
			c:Advance(1)
			expect(Me:Place().Position.Y < Land:Floor(dx, z) + 8).toBe(true)
			c:Advance(14)
			local at = Me:Place().Position
			expect(Dog.At.lift).toBe(0)
			expect(Dog.lying(at.X, at.Z, true) == nil or at.Y > 40).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
