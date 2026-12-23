-- HeroStudio, client: a real flight on both sides; the parcel tumbles out up there and waits at home.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("../../flight/tests/Phone")(t)

	describe("HeroStudio client, a parcel in the sky", function()
		it("it is seen in the flight, once, and lies in the bag after the landing", function()
			local h = t.TestKernel.new({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
			})
			local p = h:Join()
			h:System("Pets"):Welcome(p, "staticat")
			local save = h:Section(p, "HeroStudio")
			save.throws = 1 -- the second throw carries the first one
			p = h:Rejoin(p, 5)
			save = h:Section(p, "HeroStudio")
			local c = t.ClientHarness.new(h, p, {
				clients = { "flight", "hero_studio" },
				viewport = t.Roblox.Vector2.new(568, 320),
			})
			c:Advance(0.5)
			local flight = c.kernel:Get("Flight")
			local plan, ended = phone.launch(h, p, c, flight, { seconds = phone.SHORT })
			phone.answer(c, flight, plan)
			local seen, was = 0, false
			phone.play(c, flight, plan, {
				each = function()
					local now = c.world.workspace:FindFirstChild("toon/studio_parcel", true) ~= nil
					seen += if now and not was then 1 else 0
					was = now
					return 0
				end,
			})
			expect(#ended).toBe(1)
			expect(seen).toBe(1)
			expect(#save.bag).toBe(1)
			expect(c.world.workspace:FindFirstChild("toon/studio_parcel", true)).toBe(nil)
			expect(c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
