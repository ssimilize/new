-- The goldfish's bubble: when one can get in, that the way up is smooth and ends on the head, and what the look pays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lift, Place = t.Shared("Jelly", "Lift"), t.Shared("Jelly", "Place")

	describe("Lift", function()
		it("a bubble grows, waits and goes, every eight beats", function()
			expect({ Lift.bubble(0) }).toEqual({ 0, false })
			expect({ Lift.bubble(3) }).toEqual({ 1, true })
			expect({ Lift.bubble(8 * 5 + 6.9) }).toEqual({ 1, true })
			expect({ Lift.bubble(7.5) }).toEqual({ 0, false })
			expect(Lift.inside(Lift.SPOT.x + 2, 1, 1)).toBe(true)
			expect(Lift.inside(0, 1, 0)).toBe(false)
		end)
		it("carries her without a jerk, never faster than she can be thrown, over the head", function()
			for _, top in { 120, 146, 170 } do
				local x, y, z = Lift.path(0, top)
				expect((x - Lift.SPOT.x) ^ 2 + (z - Lift.SPOT.z) ^ 2 < 1 and y < 3).toBe(true)
				local fastest = 0
				local n = Lift.RIDE * 30 -- frames: half a second a beat
				for i = 1, n do
					local a, b, c = Lift.path(i / n, top)
					fastest = math.max(fastest, math.sqrt((a - x) ^ 2 + (b - y) ^ 2 + (c - z) ^ 2) * 60)
					x, y, z = a, b, c
				end
				expect(fastest < 70).toBe(true)
				expect(math.abs(x) + math.abs(z) < 0.01).toBe(true)
				expect(math.abs(y - top - Lift.OVER) < 0.01).toBe(true)
			end
		end)
		it("the look pays once a day, and only up there", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local Bag, Mount, spot = h:System("Bag"), h:System("Mount"), Place.AXOLOTL
			local ground = h:System("Land"):Height(spot.x, spot.z)
			expect(h:Reject(p, "Jelly.Look", {})).toBe("Not now.")
			Mount:Put(p, spot.x, ground + 2, spot.z, "test")
			h:Advance(2)
			expect(h:Reject(p, "Jelly.Look", {})).toBe("Not now.")
			local stars = Bag:Count(p, "star", "all")
			for _ = 1, 2 do
				Mount:Put(p, spot.x, ground + 140, spot.z, "test")
				h:Advance(2)
				h:Call(p, "Jelly.Look", {})
				expect(Bag:Count(p, "star", "all")).toBe(stars + Lift.STARS)
			end
		end)
	end)
end
