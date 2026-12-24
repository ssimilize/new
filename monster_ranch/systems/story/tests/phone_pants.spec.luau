-- After the first minute, in the real game on a phone: the underpants from the first rope to the wind over the land, with one
-- thumb. Nothing here is told to the systems that a player could not do himself.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Config = t.Shared("Story", "Config")
	local C, FRAME = Config.TOON, 1 / 30

	local function start(x: number, z: number, friend: boolean?)
		local phone = Phone.start(t, { x = x, z = z, friend = friend })
		return phone, phone.c, phone.h, phone.p
	end
	local function land(h, p)
		return h:System("Story"):Land(p, "toon")
	end
	local function part(c, shelf: string): any
		return c.globals.workspace:FindFirstChild("Story"):FindFirstChild(shelf)
	end

	local function heads(c, recipe: string): number
		local n = 0
		for _, one in part(c, "Washing"):GetChildren() do
			n += if one.Name == recipe then 1 else 0
		end
		return n
	end

	describe("The biggest underpants of the world, on a phone", function()
		it("lets the mole go with one tap, whatever size she had", function()
			local mole = C.PLACES.mole
			local phone, c, h, p = start(mole.x + 8, mole.z + 4, true)
			phone:Be(1)
			c:Advance(1, FRAME)
			expect(phone.mount:Size()).toBe(1)
			local lines = #part(c, "Washing"):GetChildren()
			phone:Tap()
			c:Advance(3, FRAME)
			expect(phone.mount:Size()).toBe(0)
			expect(land(h, p).done.mole).toBe(true)
			c:Advance(1, FRAME)
			expect(#part(c, "Washing"):GetChildren() < lines).toBe(true) -- his rope is gone
			expect(c:Problems()).toEqual({})
		end)

		it("pulls the rope that lies in the grass", function()
			local rope = C.PLACES.rope
			local phone, c, h, p = start(rope.x + 4, rope.z, true)
			phone:Tap()
			c:Advance(2, FRAME)
			expect(phone.mount:Size()).toBe(1)
			for step = 1, 6 do
				phone:Go(rope.x + step * 15, rope.z)
				c:Advance(0.4, FRAME)
			end
			c:Advance(0.6, FRAME)
			expect(land(h, p).done.rope).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("goes from the pants to the mill as a hill, and the whole land feels it", function()
			local phone, c, h, p = start(Config.WASHING.x, Config.WASHING.z + 20, true)
			local Story = h:System("Story")
			for _, id in { "mole", "snail", "rope", "wind" } do
				Story:Turn(p, "toon", 0, id)
			end
			c:Advance(1.6, FRAME)
			expect(heads(c, "toon/street_sad")).toBe(7) -- evening at noon below the cloth
			Story:Turn(p, "toon", 4)
			c:Advance(4, FRAME)
			expect(phone.story:Mill().fly > 0.8).toBe(true)
			expect(heads(c, "toon/street_bloom")).toBe(7) -- and the sunflowers have lifted theirs
			phone:Tap()
			c:Advance(1.5, FRAME)
			expect(phone.big:Size("s_pants", 3)).toBe(0)
			phone:Go(Config.MILL.x + 30, Config.MILL.z + 40)
			c:Advance(1.5, FRAME)
			phone:Tap()
			c:Advance(3, FRAME)
			expect(land(h, p).step).toBe(5)
			expect(phone.story:Mill().size.x > 0.98).toBe(true)
			expect(phone.story:Mill().pants.x < 0.02).toBe(true)
			c:Advance(8, FRAME)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
