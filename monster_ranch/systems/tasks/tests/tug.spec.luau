-- First times: who of the team has never done what is open near here, and that it says so in the real game.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local FRAME = 1 / 30

	describe("Tug: the rule", function()
		local pick = t.Shared("Tasks", "Tug").pick
		local new, old = { id = "m1", memories = {} }, { id = "m2", memories = { race = "toon 1 1" } }

		it("asks for the nearest thing somebody has never done", function()
			local friend, place = pick({ old, new }, {
				{ id = "far", memory = "hole", far = 200 },
				{ id = "near", memory = "race", far = 90 },
			})
			expect(friend.id).toBe("m1")
			expect(place.id).toBe("near")
		end)

		it("says nothing about what everybody knows, what is here, or what is a journey away", function()
			expect(pick({ old }, { { id = "a", memory = "race", far = 90 } })).toBe(nil)
			expect(pick({ new }, { { id = "a", memory = "race", far = 10 } })).toBe(nil)
			expect(pick({ new }, { { id = "a", memory = "race", far = 900 } })).toBe(nil)
			expect(pick({ new }, { { id = "a", far = 90 } })).toBe(nil)
			expect(pick({}, { { id = "a", memory = "race", far = 90 } })).toBe(nil)
		end)
	end)

	describe("Tug: on a phone", function()
		it("shows it, puts it away by itself and leaves me in peace after that", function()
			local h = t.TestKernel.new({ systems = Real.SERVER })
			local p = h:Join()
			Real.ready(h, p)
			local c = t.ClientHarness.new(h, p, {
				clients = Real.CLIENT,
				viewport = t.Roblox.Vector2.new(568, 320),
			})
			c:Advance(1, FRAME)
			local r = Real.new(h, c, p, 1)
			r:Go(90, 420)
			local Tug = c:require(c.systems:FindFirstChild("Tasks").Tug)
			Tug.Soon(1)
			local times = 0
			local before = nil
			for _ = 1, 30 do -- the bubble stands for 7 seconds
				c:Advance(0.5, 1 / 6)
				local now = Tug.Now()
				if now and now ~= before then
					times += 1
					before = now
				end
			end
			expect(times).toBe(1)
			expect(before.bubble).toBe(nil) -- it has gone by itself
			expect(c:Problems()).toEqual({})
		end)
	end)
end
