-- The steps after the first minute: the second pet and the first place on the plank.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local later = require("./Later")(t)

	local function guide(me): any
		for _, button in me.c:Buttons(me.c.playerGui) do
			if button.Name == "Guide" then
				return button
			end
		end
		return nil
	end
	local function wait(me, most: number, fn: () -> any): boolean
		local at = 0
		while at < most do
			if fn() then
				return true
			end
			me.wait(0.1)
			at += 0.1
		end
		return false
	end

	describe("Opening client, the second pet", function()
		it("asks for the seat, and a touch gives it to her", function()
			local me = later({ pets = { { "staticat", 40 }, { "budling", 20 } } })
			expect(me.phase()).toBe("over")
			expect(wait(me, 12, function()
				return guide(me)
			end)).toBe(true)
			me.c:Click(guide(me))
			me.wait(1)
			expect(guide(me)).toBeNil()
			expect(me.c:Store("profile.Pets.team").fly).toEqual({ "budling" })
			expect(me.c:Store("profile.Opening").seen.friend).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)

		it("takes the seat herself when nobody touches her, and once in a life", function()
			local me = later({ pets = { { "staticat", 40 }, { "budling", 20 } } })
			expect(wait(me, 24, function()
				return #me.c:Store("profile.Pets.team").fly == 1
			end)).toBe(true)
			me.wait(6)
			expect(guide(me)).toBeNil()
			expect(me.c:Problems()).toEqual({})
		end)

		it("is let go in the moment the player jumps", function()
			local me = later({ pets = { { "staticat", 40 }, { "budling", 20 } } })
			wait(me, 12, function()
				return guide(me)
			end)
			me.c:Click(me.button("Jump"))
			me.wait(0.5)
			expect(guide(me)).toBeNil()
			expect(me.c.kernel:Get("Flight"):Busy()).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)

	describe("Opening client, the first place", function()
		it("a pet sits beside it as soon as the jar can pay, and takes it when it is bought", function()
			local me = later({
				pets = { { "staticat", 60 }, { "budling", 20 }, { "cometkit", 30 } },
				fly = { "budling" },
				jar = 320,
				open = 2,
				seen = { friend = true, jelly = true },
			})
			expect(wait(me, 14, function()
				local opening = me.c.kernel:Get("Opening")
				return opening:_beats().guide and opening:_beats().guide.there
			end)).toBe(true)
			expect(me.c.kernel:Get("Opening"):_beats().guide.options.line).toBe("cometkit")
			me.c:Click(me.button("Buy_place"))
			me.wait(1.5)
			expect(me.c:Store("profile.Pets.team").jump).toEqual({ "staticat", "cometkit" })
			expect(me.c:Store("profile.Opening").seen.place).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
