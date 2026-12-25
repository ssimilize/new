-- What a changed client may send, and what it gets for it (previews/reports/cheats.md, 3, 7 and 8).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Mount and a cheat", function()
		it("nobody is carried off who has not asked to ride", function()
			-- The real Folk is there: it holds the questions, and there is none.
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"ring",
					"folk",
				},
			})
			local Mount, Big, Folk = h:System("Mount"), h:System("Big"), h:System("Folk")
			expect(Folk ~= nil).toBe(true)
			function Big:Pool()
				return 12
			end
			local cheat, victim = h:Join(), h:Join()
			h:Advance(1)
			h:Call(cheat, "Big.Size", { key = Mount:Lead(cheat), size = 2 })
			h:Call(victim, "Big.Size", { key = Mount:Lead(victim), size = 1 })
			h:Advance(1)
			local at = Mount:Where(cheat)
			Mount:Put(victim, at.x + 6, at.y, at.z, "test")
			for _, one in { cheat, victim } do -- the film of the first evening is over
				if Mount:Busy(one) then
					Mount:Give(one, Mount:Busy(one))
				end
			end
			h:Advance(1)
			local function lift(): boolean
				local answer = h:Invoke(cheat, "Mount.Lift", { user = victim.UserId })
				h:Advance(1)
				return answer.ok
			end
			-- One request, and no question from her before it.
			expect(lift()).toBe(false)
			expect(Mount:Behind(victim)).toBe(nil)
			expect(Big:Size(Mount:Lead(victim))).toBe(1)
			-- She asks: up with her. She gets off: he cannot take her again, not at once and not later.
			function Folk:MayAsk()
				return true
			end
			expect(h:Invoke(victim, "Mount.Climb", { user = cheat.UserId }).data.asked).toBe(true)
			expect(lift()).toBe(true)
			expect(Mount:Behind(victim)).toBe(cheat)
			h:Call(victim, "Mount.Off")
			expect(Mount:Behind(victim)).toBe(nil)
			expect(lift()).toBe(false)
			h:Advance(60)
			expect(lift()).toBe(false)
			expect(Mount:Behind(victim)).toBe(nil)
			-- A question that nobody has answered is over after a while.
			local third = h:Join()
			h:Advance(1)
			Mount:Put(third, Mount:Where(cheat).x + 6, at.y, Mount:Where(cheat).z, "test")
			if Mount:Busy(third) then
				Mount:Give(third, Mount:Busy(third))
			end
			expect(h:Invoke(third, "Mount.Climb", { user = cheat.UserId }).data.asked).toBe(true)
			h:Advance(25)
			expect(h:Invoke(cheat, "Mount.Lift", { user = third.UserId }).ok).toBe(false)
			expect(Mount:Behind(third)).toBe(nil)
		end)

		it("a height is believed as fast as somebody gets up there, and never deep in the ground", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local Mount, Land, Rise = h:System("Mount"), h:System("Land"), t.Shared("Mount", "Config").RISE
			local p = h:Join()
			h:Advance(1)
			local at = Mount:Where(p)
			local x, z = at.x, at.z
			local ground = Land:Floor(x, z)
			local function walk(y: number, seconds: number): number
				h:Advance(seconds)
				h:Call(p, "Mount.Walk", { x = x, y = y, z = z, r = 0 })
				return Mount:Where(p).y - ground
			end
			expect(walk(ground + 90, 0.2) > 89).toBe(true) -- thrown up by a trampoline
			expect(walk(ground, 1)).toBeCloseTo(0, 0.01)
			local up = 0
			for _ = 1, 5 do
				up = walk(4000, 0.2)
			end
			expect(up < Rise.once + Rise.second * 1.3).toBe(true)
			for _ = 1, 40 do
				up = walk(4000, 1)
			end
			expect(up <= Rise.most).toBe(true)
			expect(walk(-500, 1)).toBeCloseTo(-Rise.under, 0.01)
			Mount:Put(p, x, -240, z, "hole") -- a system knows what it does
			expect(walk(-238, 1)).toBeCloseTo(-238 - ground, 0.01)
			expect(t.warnings).toEqual({})
		end)
	end)
end
