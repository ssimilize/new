-- The hearts of the land as the player sees them: a spark that flies to the dog, and a bed that opens there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local FRAME = 1 / 30

	local function start(x: number, z: number, friend: boolean?)
		local phone = Phone.start(t, { x = x, z = z, friend = friend })
		return phone, phone.c, phone.h, phone.p
	end
	local function part(c, shelf: string): any
		return c.globals.workspace:FindFirstChild("Story"):FindFirstChild(shelf)
	end

	describe("The hearts of the land", function()
		it("bloom on the dog, one after the other, and stand there when one comes back", function()
			local phone, c, h, p = start(0, -60)
			expect(phone.story:Opening()).toBe(false) -- no film for whoever has seen it: the cover need not wait
			local Story, shelf = h:System("Story"), part(c, "Hearts_toon")
			local function beds(): string
				local list = {}
				for _, thing in shelf:GetChildren() do
					local n = string.match(thing.Name, "bed_(%d+)")
					if n then
						table.insert(list, tonumber(n))
					end
				end
				table.sort(list)
				return table.concat(list, " ")
			end
			expect(beds()).toBe("")
			Story:Sew(p, "toon", "hill")
			c:Advance(0.5, FRAME)
			expect(beds()).toBe("") -- the spark is still on its way
			c:Advance(3, FRAME)
			expect(beds()).toBe("1")
			Story:Sew(p, "toon", "champion1")
			Story:Sew(p, "toon", "champion2")
			c:Advance(4, FRAME)
			expect(beds()).toBe("1 2 3")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
