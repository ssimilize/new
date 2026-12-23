-- The cover of the first seconds (boot/first) and the opening: when it goes, and what lies behind it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)
	local ALL = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" }

	describe("Opening client, the cover", function()
		it("goes as soon as she lies there, with half an eye, and nobody waits a second longer", function()
			local me = Child.join({ cover = true, clients = ALL })
			local first = me.c.world.game:GetService("ReplicatedFirst")
			local waited = 0
			while not first:GetAttribute("Open") and waited < 5 do
				me.c:Advance(0.05, 1 / 60)
				waited += 0.05
			end
			expect(first:GetAttribute("Ready")).toBe("asleep")
			expect(waited < 1).toBe(true)
			me.c:Advance(0.6, 1 / 60)
			expect(me.c.playerGui:FindFirstChild("Cover")).toBeNil()
			expect({ me.phase(), me.c:Problems() }).toEqual({ "first", {} })
		end)

		it("looks at a player who comes back, once the ranch stands", function()
			local me = Child.join({ cover = true, clients = ALL, save = "home" })
			local first = me.c.world.game:GetService("ReplicatedFirst")
			me.c:Advance(4, 1 / 60)
			expect(first:GetAttribute("Ready")).toBe("awake")
			expect(me.c.playerGui:FindFirstChild("Cover")).toBeNil()
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
