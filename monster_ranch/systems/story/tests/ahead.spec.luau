-- What the light on her shoulder may call her to for the first time: toys that stand there, not the ones that come with their cap.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local C = t.Shared("Toon", "Config")

	describe("What she could do and never has", function()
		it("are the toys near by, and only what she can see", function()
			local names = table.clone(Phone.SERVER)
			for _, id in { "bag", "caps", "toon" } do
				if not table.find(names, id) then
					table.insert(names, id)
				end
			end
			local h = t.TestKernel.new({ systems = names })
			local p = h:Join()
			h:Advance(1)
			Phone.seen(h, p)
			local function first(): any
				return (h:Client(p).session.Story or {}).first
			end
			h:System("Mount"):Put(p, C.STALK.x + 60, 0, C.STALK.z, "test")
			h:Advance(3)
			expect(first()).toBe(nil) -- in her first minutes there is enough
			h:Section(p, "Story").seen.place = true
			h:Advance(3)
			local stalk, last = nil, 0
			for _, one in first() do
				local row = t.Content("Firsts").ById[one.id]
				local by = string.match(row.when, "^%w+")
				expect(by == "Odd" or by == "Chords" or by == "Tasks" or by == "Stowaway").toBe(false)
				local far = math.sqrt((one.x - C.STALK.x - 60) ^ 2 + (one.z - C.STALK.z) ^ 2)
				expect(far >= last - 1 and far < 1001).toBe(true) -- the nearest first
				last = far
				stalk = if one.id == "stalk" then one else stalk
			end
			expect(stalk ~= nil and math.abs(stalk.x - C.STALK.x) < 1).toBe(true)
		end)
	end)
end
