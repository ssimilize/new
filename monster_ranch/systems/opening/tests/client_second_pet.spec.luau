-- From joining to the second pet in one go, on a phone: whoever knows nothing taps what is there, holds what fills, and drags in the air.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local Child = require("./Child")(t)

	describe("Opening client, the whole way", function()
		it("a child who only touches what is shown has two pets, and the second one has her seat", function()
			local me = Child.join()
			local h, p, c = me.h, me.p, me.c
			local Flight = c.kernel:Get("Flight")
			local function there(name: string): any
				for _, button in c:Buttons(c.playerGui) do
					if button.Name == name then
						return button
					end
				end
				return nil
			end
			local function pets(): number
				local count = 0
				for _ in c:Store("profile.Pets.pets") or {} do
					count += 1
				end
				return count
			end
			local finger
			local second: number?
			while me.clock < 260 do
				if not second and pets() >= 2 then
					second = me.clock
				end
				if second and #c:Store("profile.Pets.team").fly >= 1 then
					break
				end
				if Flight:Busy() then
					-- The thumb wanders over the left half.
					if not finger then
						finger = c:Finger(Vector2.new(150, 230))
					end
					finger:Move(Vector2.new(150 + 40 * math.sin(me.clock), 230))
					me.wait(0.1)
				else
					if finger then
						finger:Up()
						finger = nil
					end
					local feed, jump = there("Feed"), there("Jump")
					if there("Wake") then
						c:Click(there("Wake"))
					elseif there("Guide") then
						c:Click(there("Guide"))
					elseif feed and (c:Store("profile.Pets.jar") or 0) >= 60 then
						me.hold("Feed", 1.5)
					elseif jump then
						c:Click(jump)
					else
						c:Finger(Vector2.new(284, 160)):Up()
					end
					me.wait(0.7)
				end
			end
			if finger then
				finger:Up()
			end
			me.log.second_pet = second
			me.log.her_seat = me.clock
			me.note("second_pet")
			expect(second ~= nil).toBe(true)
			expect((second :: number) < 120).toBe(true)
			expect(me.clock < 160).toBe(true)
			expect(#h:Section(p, "Pets").team.fly).toBe(1)
			expect(h:Section(p, "Opening").done).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
