-- Somebody asleep under a nightcap, on a phone: the moon is only offered to whoever can wake it, and a snore is seen as well as heard.
-- (A child with one light tapped the moon in her second minute, heard a snore from behind the grass and saw nothing.)
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local FRAME = 1 / 30
	local TASK = "round_dog"

	describe("The moon over a sleeper on a phone", function()
		it("waits until she has the lights for a house, and then the answer rises over the grass", function()
			local servers, clients = table.clone(Real.SERVER), table.clone(Real.CLIENT)
			table.insert(servers, "caps")
			table.insert(clients, "folk")
			table.insert(clients, "caps")
			local h = t.TestKernel.new({ systems = servers })
			local p = h:Join()
			Real.ready(h, p)
			local c =
				t.ClientHarness.new(h, p, { clients = clients, viewport = t.Roblox.Vector2.new(568, 320) })
			c:Advance(1, FRAME)
			local r = Real.new(h, c, p, 1)

			local Hud, Fx = c.kernel:Get("Hud"), c.kernel.Core.Stage.Fx
			local offers, high, offer, burst = {}, {}, Hud.Offer, Fx.Burst
			function Hud:Offer(id: string, row: any)
				local stop = offer(self, id, row)
				offers[id] = row
				return function()
					offers[id] = nil
					stop()
				end
			end
			function Fx:Burst(name: string, at: any, more: any)
				if name == "zzz" and more.size > 2 then
					table.insert(high, at.Y)
				end
				return burst(self, name, at, more)
			end

			local place = r.Tasks:Place(TASK)
			r:Go(place.x + 12, place.z + 12)
			c:Advance(2, FRAME)
			expect(r:View(TASK) ~= nil).toBe(true)
			expect(h:System("Caps"):Awake(p, place.kind)).toBe(false)
			expect(offers["task_" .. TASK]).toBeNil() -- one light: she cannot be a house

			r:Lights(3)
			h:Advance(1)
			c:Advance(1.5, FRAME)
			expect(offers["task_" .. TASK].icon).toBe("moon")
			c.world:Run(offers["task_" .. TASK].fn)
			c:Advance(1.5, FRAME)
			expect(#high >= 3).toBe(true)
			expect(high[#high] - high[1] > 6).toBe(true)
			expect(h:System("Caps"):Awake(p, place.kind)).toBe(false)

			r:Size(2)
			c:Advance(1.5, FRAME)
			c.world:Run(offers["task_" .. TASK].fn)
			c:Advance(2.5, FRAME)
			expect(h:System("Caps"):Awake(p, place.kind)).toBe(true)
			expect(offers["task_" .. TASK].icon ~= "moon").toBe(true)
		end)
	end)
end
