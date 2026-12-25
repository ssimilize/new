-- Whoever comes back in her first evening stands in a quiet place: near what is next, looking at it, and her first steps begin nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Config = t.Shared("Story", "Config")
	local STEPS = { "mama", "horse", "bridge", "friend", "touch", "gap", "hole", "pocket", "place" }

	local function start(): (any, any)
		local names = table.clone(Phone.SERVER)
		for _, id in { "bag", "ring", "hold", "tasks", "home" } do
			if not table.find(names, id) then
				table.insert(names, id)
			end
		end
		local h = t.TestKernel.new({ systems = names })
		return h, h:Join()
	end

	describe("Coming back in the first evening", function()
		it("begins in a quiet place at every step, and her first steps begin nothing", function()
			for n = 2, #STEPS do
				local h, p = start()
				h:Advance(1)
				h:Call(p, "Story.Seen", { step = "mama" })
				h:Advance(1)
				local seen = h:Section(p, "Story").seen
				for i = 1, n - 1 do
					seen[STEPS[i]] = true
				end
				h:System("Mount"):Put(p, Config.BRIDGE.x + 12, 0, Config.BRIDGE.z, "test") -- she left right in front of it
				h:Advance(1)
				p = h:Rejoin(p, 100)
				h:Advance(4)
				local Mount, step = h:System("Mount"), STEPS[n]
				local at = Mount:Where(p)
				local put = h:Client(p).session.Mount.put
				if step == "place" then
					expect(put.why == "back" or put.why == "home").toBe(true)
				else
					expect(step .. " " .. put.why).toBe(step .. " back")
				end
				for _, one in h:System("Wild"):Near(at.x, at.z, 40) do -- a kitten that grazes there is only company
					expect(one.way or false).toBe(false)
				end
				-- Eight studs to whatever she looks at: no fight, nothing in her hands.
				h:Advance(1)
				Mount:Put(p, at.x - math.sin(at.r) * 8, at.y, at.z - math.cos(at.r) * 8, "test")
				h:Advance(6)
				expect(h:System("Ring"):Of(p)).toBe(nil)
				expect(Mount:Busy(p)).toBe(nil)
				if step == "friend" then -- and what she had won already waits for her on the bridge, without a second fight
					Mount:Put(p, Config.BRIDGE.x + 12, 0, Config.BRIDGE.z, "test")
					h:Advance(3)
					expect(h:System("Ring"):Of(p)).toBe(nil)
					expect(Mount:Busy(p)).toBe("hold")
				end
			end
		end)
	end)
end
