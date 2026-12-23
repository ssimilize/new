-- The steps after the first minute: growing up, the rain from the second world, and what is over is over.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local later = require("./Later")(t)

	describe("Opening client, growing up", function()
		it("she shivers close to it; when she has grown it is seen", function()
			local me = later({
				pets = { { "staticat", 90 } },
				jar = 4000,
				seen = { friend = true, place = true, jelly = true },
			})
			local shivers = 0
			for _ = 1, 100 do
				me.wait(0.1)
				local body = me.c.kernel:Get("Pets"):Body("staticat")
				shivers += if body and body:Doing() == "shiver" then 1 else 0
			end
			expect(shivers > 0).toBe(true)
			me.hold("Feed", 6)
			me.wait(8)
			expect(me.h:System("Pets"):Form(me.p, "staticat") >= 2).toBe(true)
			expect(me.c:Store("profile.Opening").seen.teen).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)

	describe("Opening client, the second world", function()
		it("rains jelly once, for a while, and leaves nothing behind", function()
			local me = later({
				pets = { { "staticat", 60 } },
				open = 2,
				seen = { friend = true, place = true, teen = true, trick = true },
			})
			local function rain(): any
				return me.c.world.workspace:FindFirstChild("JellyRain")
			end
			me.wait(4)
			expect(rain() ~= nil).toBe(true)
			expect(#rain():GetChildren()).toBe(44)
			me.wait(27)
			expect(rain()).toBeNil()
			expect(me.c:Store("profile.Opening").seen.jelly).toBe(true)
			expect(me.c.kernel:Get("Opening"):_beats().Done).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)

		it("somebody who has been here for long sees none of it", function()
			local me = later({
				pets = { { "staticat", 1500 }, { "budling", 200 } },
				fly = { "budling" },
				open = 4,
				places = 2,
			})
			me.wait(12)
			local seen = me.c:Store("profile.Opening").seen
			expect({ seen.friend, seen.place, seen.teen, seen.jelly }).toEqual({ true, true, true, true })
			expect(me.c.world.workspace:FindFirstChild("JellyRain")).toBeNil()
			expect(me.c.kernel:Get("Opening"):_beats().guide).toBeNil()
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
