-- What stays in Whale Bay for ever, a visitor sees none of it, and it is there again after a journey.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").JELLY
	local start = require("./Shore")(t)
	local FRAME = 1 / 30

	describe("What stays in Whale Bay", function()
		it(
			"is sand for a visitor, and dry; for who has done it a sea with a boat, after a journey as well",
			function()
				local me = start(false)
				local bounced = 0
				me.c.kernel:_cue("Jelly.Bounced"):Connect(function()
					bounced += 1
				end)
				me.go(C.BAY.x + 40, C.BAY.z - 40)
				expect(me.count("bay_bed", "bay_finds", "bay_hole", "sea_tub", "whale", "whale_path", "rib")).toBe(
					"1 1 1 1 1 0 0"
				)
				expect(me.phone.mount:Deck()).toBe(nil)
				me.phone.mount:Fling(80)
				me.c:Advance(2, FRAME)
				expect(bounced).toBe(0)
				expect(math.abs(me.at().Y - C.BAY.up) < 7).toBe(true) -- she stands on it

				me.phone.h:System("Story"):Turn(me.phone.p, "jelly", 1)
				me.c:Advance(6, FRAME)
				for _ = 1, 2 do
					me.go(C.BAY.x - 60, C.BAY.z - 150)
					expect(
						me.count(
							"bay_bed",
							"bay_finds",
							"bay_hole",
							"bay_water",
							"sea_tub",
							"whale",
							"whale_path"
						)
					).toBe("0 0 0 0 1 1 1")
					expect(me.count("rib", "rib_lit", "foam_puff")).toBe("12 0 18")
					me.go(0, 0) -- another land
				end
				expect(me.count("whale", "rib", "foam_puff")).toBe("0 0 0")
				expect(me.c:Problems()).toEqual({})
			end
		)
	end)
end
