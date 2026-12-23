--# selene: allow(unused_variable)
-- Small life: fish, frog, bell, footprints, the soft belly; and the morning of a new day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME
	local Sky = t.Content("Sky")
	local CFrame = t.Roblox.CFrame

	describe("Small life", function()
		it("fish jump, the frog finds a head and goes home, the bell is heard", function()
			local h, p, c, ranch, parts =
				Yard.world({ lines = { "staticat", "budling" }, clients = { "ranch", "pets" }, settle = 2.5 })
			local small = parts.small
			Yard.stand(c, Vector3.new(-24, 0, -4))
			c:Advance(0.2, FRAME)
			c:Click(Yard.named(c, "Pond"))
			c:Advance(0.6, FRAME)
			local up = 0
			for _, fish in small.fish do
				up += if fish.from then 1 else 0
			end
			expect(up).toBe(3)
			c:Click(Yard.named(c, "Frog"))
			expect(small.head).toBe("player")
			c:Advance(1, FRAME)
			local head = c.character.PrimaryPart.Position
			expect((small.frog:GetPivot().Position - head).Magnitude < 6).toBe(true)
			c:Advance(11, FRAME)
			expect(small.head == nil).toBe(true)
			c:Click(Yard.named(c, "Frog"))
			c:Advance(1, FRAME)
			expect(small.head ~= "player").toBe(true)
			c:Click(Yard.named(c, "Bell"))
			expect(parts.own.ringing).toBe(true)
			c:Advance(6, FRAME)
			expect(next(parts.friends.guests) == nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("a giant leaves prints, they fill, one can splash in them, and at most ten stay", function()
			local h, p, c, ranch, parts = Yard.world()
			local small = parts.small
			local plot = Sky.plot(c:Store("session.Ranch.plot"))
			local folder = parts.own.Folder
			Yard.inside(c, function()
				for index = 1, 14 do
					small:Print(plot * CFrame.new(-20 + index * 3, 0, 20), 30)
				end
			end)
			expect(#small.prints).toBe(10)
			c:Advance(6, FRAME)
			expect(small.prints[1].full).toBe(1)
			local at = small.prints[5].at.Position
			Yard.stand(c, at)
			c:Advance(0.1, FRAME)
			expect(small.prints[5].full < 0.6).toBe(true)
			c:Advance(70, 1 / 20)
			expect(#small.prints).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("who runs into Big Mama is thrown back softly", function()
			local h, p, c, ranch, parts = Yard.world()
			Yard.stand(c, Vector3.new(-33, 7, 33))
			c:Advance(0.05, FRAME)
			expect(c.character.PrimaryPart.AssemblyLinearVelocity.Y > 40).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Morning", function()
		local function flown(best: number)
			return function(h, p)
				h:Section(p, "Worlds").best = best
				h.kernel.State:Dirty(p, { "profile", "Worlds", "best" })
				h.kernel.State:FlushAll()
			end
		end
		it("the first time a day: the socks rise one by one, she yawns; not on a first visit", function()
			local h, p, c, ranch, parts =
				Yard.world({ before = flown(900), settle = 0.6, clients = { "ranch", "pets" } })
			c:Advance(1.2, FRAME)
			local function blowing(): number
				local count = 0
				for _, sock in parts.own.socks do
					count += if sock.blows then 1 else 0
				end
				return count
			end
			expect(parts.morning.t ~= nil).toBe(true)
			expect(blowing() < 6).toBe(true)
			c:Advance(10, FRAME)
			expect(parts.morning.t).toBe(nil)
			expect(blowing()).toBe(6)
			expect(c:Problems()).toEqual({})
			local _, _, new, _, fresh = Yard.world({ settle = 1.2 })
			expect(fresh.morning.t).toBe(nil)
		end)
	end)
end
