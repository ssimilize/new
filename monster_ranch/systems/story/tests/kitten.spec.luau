-- The film is over and she walks off as a kitten, without touching the horse the hand shows her (first play in Studio: 85 seconds without an aim).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30

	describe("Who walks off as a kitten", function()
		it("has an aim at once, and the light flies ahead to it again and again", function()
			local Config = t.Shared("Story", "Config")
			local phone = require("./Phone").start(t, { fresh = true, all = true })
			local c, story = phone.c, phone.story
			c:KeyDown("Backspace")
			c:Advance(1, FRAME)
			c:KeyUp("Backspace")
			expect(phone:Until(6, function()
				return story:Did("mama") and not phone.mount:Busy() and not story:Film()
			end)).toBeTruthy()

			local spark, Hud = story:Guide().spark, c.kernel:Get("Hud")
			local fly, point = spark.Lead, Hud.Goal
			local flights, aim = 0, nil :: any
			spark.Lead = function(self, x, z, y)
				local ok = fly(self, x, z, y)
				if ok then
					expect({ x, z }).toEqual({ Config.BRIDGE.x, Config.BRIDGE.z })
					flights += 1
				end
				return ok
			end
			Hud.Goal = function(self, goal)
				aim = goal
				point(self, goal)
			end
			c:Advance(2, FRAME)
			expect(aim).toBe(nil) -- where the film has ended there is only one thing: the hand
			expect(flights).toBe(0)

			phone:Go(Config.SNEEZE.x + 10, Config.SNEEZE.z + 45)
			c:Advance(3, FRAME)
			expect(aim and aim.id).toBe("bridge")
			c:Advance(19, FRAME)
			expect(flights >= 2).toBe(true)
			expect(story:Step()).toBe("horse") -- she may still do it on the way
			expect(c:Problems()).toEqual({})
		end)
	end)
end
