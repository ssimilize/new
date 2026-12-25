-- Two friends on the bridge: whoever comes a little later walks into the fight that has begun, and her own comes right after it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Config = t.Shared("Story", "Config")

	local function start(friends: boolean): (any, any, any)
		local names = table.clone(Phone.SERVER)
		for _, id in { "ring", "hold" } do
			table.insert(names, id)
		end
		local h = t.TestKernel.new({ systems = names })
		if friends then -- who knows whom is asked when they come
			h.adapters.friends[901], h.adapters.friends[902] = { [902] = true }, { [901] = true }
		end
		local a, b = h:Join(901), h:Join(902)
		h:Advance(1)
		for n, p in { a, b } do
			h:Call(p, "Story.Seen", { step = "mama" })
			h:System("Mount"):Put(p, Config.BRIDGE.x, 0, Config.BRIDGE.z - 200 * n, "test")
		end
		h:Advance(2)
		return h, a, b
	end
	local function to(h: any, p: any, off: number)
		h:System("Mount"):Put(p, Config.BRIDGE.x + off, 0, Config.BRIDGE.z, "test")
	end
	local function own(h: any, p: any): number -- how many wait for her alone on the bridge
		local n = 0
		for _, one in h:System("Wild"):Near(Config.BRIDGE.x, Config.BRIDGE.z, 40) do
			n += if one.only == p.UserId then 1 else 0
		end
		return n
	end

	describe("A friend who comes late", function()
		it("walks into the fight on the bridge that has just begun", function()
			local h, a, b = start(true)
			local Ring = h:System("Ring")
			to(h, a, 6)
			h:Advance(3) -- it is glad first
			local fight = Ring:Of(a)
			expect(fight ~= nil).toBe(true)
			expect(Ring:Of(b)).toBe(nil)
			to(h, b, -6)
			h:Advance(1.5)
			expect(Ring:Of(b) ~= nil and Ring:Of(b).id).toBe(fight.id)
			expect(own(h, b)).toBe(0) -- one of them is enough in one picture
			Ring:Stop(fight.id)
			h:Advance(3)
			expect(own(h, b)).toBe(1) -- and there hers sits again
		end)

		it("has a fight of her own beside somebody she does not know", function()
			local h, a, b = start(false)
			local Ring = h:System("Ring")
			to(h, a, 6)
			h:Advance(3) -- it is glad first
			to(h, b, -6)
			h:Advance(3.5)
			expect(Ring:Of(b) ~= nil and Ring:Of(b).id ~= Ring:Of(a).id).toBe(true)
		end)
	end)
end
