-- Every row of content/Firsts has a place in an open land. Without one it is skipped at every sunrise, for ever, and nobody notices.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../../scripts/lib/layout")
	local Firsts, Lands, Release = t.Content("Firsts"), t.Content("Lands"), t.Content("Release")

	describe("Caps, where everything is", function()
		it("the whole game together knows a place for every row that is built", function()
			local names = {}
			for _, system in Layout.systems(t.Root) do
				if system.server and table.find(Release.Only.wild, system.name) then
					table.insert(names, system.name)
				end
			end
			local h = t.TestKernel.new({ systems = names })
			local her = h:Join(1)
			h:Join(2) -- some things are at somebody else's
			for n = 1, 3 do -- a lamp too many needs a yard in which something stands
				expect(h:System("Home"):Add(her, "home_brick", 0, n * 8) ~= nil).toBe(true)
			end
			h:Advance(3)
			local Caps, nowhere = h:System("Caps"), {}
			for _, row in Firsts.List do
				if row.built then
					local at = Caps:Place(her, row.id)
					if not at then
						table.insert(nowhere, row.id)
					elseif
						not Lands.open(at.land)
						or row.land and Lands.open(row.land) and at.land ~= row.land
					then
						table.insert(nowhere, row.id .. " in " .. at.land)
					end
				end
			end
			table.sort(nowhere)
			-- A name in here: its system calls Caps:Register(id, fn) in Start, or it gets a line in caps/src/server/Places.
			expect(nowhere).toEqual({})
		end)
	end)
end
