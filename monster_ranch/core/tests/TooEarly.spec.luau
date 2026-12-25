-- Nobody asks in Init for a system that begins later. The answer is nil without a word, and what hangs on it is simply not in the game:
-- on 25 December 2026 the rule "First look under a Hill." (home), the way of the lost egg (nests) and the first times of friends
-- were missing for that reason, while every spec was green because a stand-in was there from the start.
-- The cure: ask in Start, or at the moment it is needed.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../scripts/lib/layout")

	describe("Asked too early", function()
		it("no Init is told nil by a system that begins after it", function()
			local Release = t.Content("Release")
			local set = {}
			for _, system in Layout.systems(t.Root) do
				if system.server and not Release.Off[system.name] then
					table.insert(set, system.name)
				end
			end
			local Context = t.Core("server", "Context")
			local was = Context.GetSystem
			local early, starting = {}, true
			Context.GetSystem = function(self, name)
				local api = was(self, name)
				if starting and api == nil and table.find(set, name) then
					local from = debug.info(2, "l")
					table.insert(early, string.format("%s:%d asks for %s", self.Name or "?", from or 0, name))
				end
				return api
			end
			local h = t.TestKernel.new({ systems = set })
			starting = false
			Context.GetSystem = was
			expect(h ~= nil).toBe(true)
			table.sort(early)
			expect(early).toEqual({})
		end)
	end)
end
