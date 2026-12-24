-- From the end of the film to the first friend, in the real game on a phone: one tap, a ride, the written fight, the hands.
-- Whoever knows the film skips it. Nobody is told anything, and nothing here may take longer than a new player has patience.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Big = t.Content("Big")
	local Config = t.Shared("Story", "Config")
	local FRAME = 1 / 30

	-- What beats the foe, as soon as one sees what it has become.
	local function answer(phone, ring)
		local show = ring:Show()
		local plan = show and show.plans[show.beat]
		if plan and plan.turned and not show.answer and show.phase == "wait" then
			for size = 0, 3 do
				if Big.clash(size, show.its) == 1 and show:May(size) then
					phone:Be(size)
					return
				end
			end
		end
	end

	describe("The first minutes on a phone", function()
		it("goes from the film to the first friend and three lights", function()
			local phone = Phone.start(t, { fresh = true, all = true })
			local c, h, p, story = phone.c, phone.h, phone.p, phone.story
			local Story = h:System("Story")
			expect(story:Film()).toBeTruthy()
			c:KeyDown("Backspace")
			c:Advance(1, FRAME)
			c:KeyUp("Backspace")
			expect(phone:Until(6, function()
				return Story:Did(p, "mama") and not phone.mount:Busy() and not story:Film()
			end)).toBeTruthy()

			-- One light, and a silhouette of a horse. After a while a white hand shows it.
			c:Advance(Config.ById.horse.help + 2, FRAME)
			expect(story:Step()).toBe("horse")
			phone:Be(1)
			c:Advance(1.5, FRAME)
			expect(phone.mount:Size()).toBe(1)
			expect(Story:Did(p, "horse")).toBe(true)

			phone:Go(Config.BRIDGE.x + 26, Config.BRIDGE.z + 6)
			local ring = c.kernel:Get("Ring")
			expect(phone:Until(8, function()
				return ring:Fight()
			end)).toBeTruthy()
			local fight = phone:Until(45, function()
				answer(phone, ring)
				return not ring:Fight()
			end)
			expect(fight ~= nil).toBe(true)
			expect(Story:Did(p, "bridge")).toBe(true)

			-- It sits in her hands. Even who does nothing at all has a friend before long.
			local held = phone:Until(60, function()
				return Story:Did(p, "friend")
			end)
			expect(held ~= nil).toBe(true)
			c:Advance(3, FRAME)
			expect(h:System("Big"):Pool(p)).toBe(3)
			expect(#h:System("Friends"):Team(p)).toBe(2)
			expect((fight or 99) + (held or 99) < 75).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
