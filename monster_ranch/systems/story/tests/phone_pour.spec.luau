-- All her light into the first new friend, as a finger does it: the real client from the finger of light to the kitten on its head.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Config = t.Shared("Story", "Config")

	describe("The sentence of the game on a phone", function()
		it("Mama grows by herself, one tap on the small one, and it carries her", function()
			local phone = Phone.start(t, { x = Config.BANK.x, z = Config.BANK.z, friend = true, pour = true })
			local h, p, c = phone.h, phone.p, phone.c
			local Friends, Big = h:System("Friends"), h:System("Big")
			local mama, new = Friends:Key(p, "m1"), Friends:Key(p, "m2")
			expect(phone:Until(8, function()
				return Big:Size(mama) == 2
			end) ~= nil).toBe(true)
			c:Advance(2.4, 1 / 30)
			expect(Friends:Lead(p)).toBe("m1") -- it waits for the finger
			local pal = c.kernel:Get("Friends"):Body(new)
			local seen = c.globals.workspace.CurrentCamera:WorldToScreenPoint(
				pal.place.Position + t.Roblox.Vector3.new(0, 1, 0)
			)
			local finger = c:Finger(t.Roblox.Vector2.new(seen.X, seen.Y))
			c:Advance(0.1, 1 / 30)
			finger:Up()
			expect(phone:Until(1.5, function()
				return Friends:Lead(p) == "m2"
			end) ~= nil).toBe(true)
			expect(Big:Size(new)).toBe(2)
			local Mount, up = phone.mount, 0
			for _ = 1, 3 * 30 do
				c:Advance(1 / 30, 1 / 30)
				local body, kitten = Mount:Body(), c.kernel:Get("Friends"):Body(mama)
				if body and body.place and kitten and kitten.place then
					local over = kitten.place.Position.Y - body.place.Position.Y
					up += if over > 0.6 * (body.height or 26) then 1 / 30 else 0
				end
			end
			expect(up > 1.2).toBe(true) -- she sits up there while one looks
			c:Advance(1.8, 1 / 30)
			expect(Mount:Busy()).toBe(nil) -- the hands are hers again
			expect(c:Problems()).toEqual({})
		end)

		it("does it by itself for who taps nothing", function()
			local phone = Phone.start(t, { x = Config.BANK.x, z = Config.BANK.z, friend = true, pour = true })
			expect(phone:Until(22, function()
				return phone.h:System("Friends"):Lead(phone.p) == "m2"
			end) ~= nil).toBe(true)
			expect(phone.c:Problems()).toEqual({})
		end)
	end)
end
